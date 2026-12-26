import { createHash } from "node:crypto";
import { readFile, writeFile } from "node:fs/promises";
import { basename, dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const headers = {
  Accept: "application/vnd.github+json",
  "User-Agent": "apoorvdarshan-homebrew-tap",
  "X-GitHub-Api-Version": "2022-11-28",
};

if (process.env.GITHUB_TOKEN) {
  headers.Authorization = `Bearer ${process.env.GITHUB_TOKEN}`;
}

const projects = [
  {
    repository: "apoorvdarshan/coincide",
    recipe: "Casks/coincide.rb",
    assets(version) {
      return { universal: `Coincide-${version}.dmg` };
    },
    update: updateUniversal,
  },
  {
    repository: "apoorvdarshan/dot-bridge",
    recipe: "Casks/dot-bridge.rb",
    assets() {
      return { universal: "dot-bridge-macos.zip" };
    },
    update: updateUniversal,
  },
  {
    repository: "apoorvdarshan/TetherShot",
    recipe: "Casks/tethershot.rb",
    assets(version) {
      return {
        universal: `TetherShot-${version}-universal.dmg`,
      };
    },
    update: updateUniversal,
  },
  {
    repository: "apoorvdarshan/browser-cookie-bridge",
    recipe: "Casks/browser-cookie-bridge.rb",
    assets() {
      return {
        arm: "Browser-Cookie-Bridge-arm64.dmg",
        intel: "Browser-Cookie-Bridge-x64.dmg",
      };
    },
    update(content, version, digests) {
      return replaceOnce(
        replaceOnce(content, /version "[^"]+"/, `version "${version}"`),
        /sha256 arm:\s+"[a-f0-9]{64}",\n\s+intel: "[a-f0-9]{64}"/,
        `sha256 arm:   "${digests.arm}",\n         intel: "${digests.intel}"`,
      );
    },
  },
  {
    repository: "apoorvdarshan/macbook-24x7-agents",
    recipe: "Formula/macbook-24x7-agents.rb",
    assets(version) {
      return { archive: `macbook-24x7-agents-${version}.tar.gz` };
    },
    update: updateFormula("macbook-24x7-agents"),
  },
  {
    repository: "apoorvdarshan/review-desk",
    recipe: "Formula/review-desk.rb",
    assets(version) {
      return { archive: `review_desk-${version}.tar.gz` };
    },
    update: updateFormula("review_desk"),
  },
  {
    repository: "apoorvdarshan/DesktopWorm",
    recipe: "Casks/desktopworm.rb",
    assets(version) {
      return { universal: `DesktopWorm-v${version}-macOS-universal.zip` };
    },
    update: updateUniversal,
  },
  {
    repository: "apoorvdarshan/prepay-bar",
    recipe: "Casks/prepay-bar.rb",
    assets(version) {
      return { universal: `Prepay-Bar-${version}.dmg` };
    },
    update: updateUniversal,
  },
  {
    // Its GitHub repository also has the phone apps' releases, so npm says which version is the latest.
    npm: "fud-ai",
    recipe: "Formula/fud-ai.rb",
    sums: (version) => `https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v${version}/SHA256SUMS`,
    update(content, version, digests) {
      let updated = replaceOnce(content, /version "[^"]+"/, `version "${version}"`);
      for (const system of ["macos", "linux"]) {
        for (const cpu of ["arm64", "x64"]) {
          const file = `fud-ai-${system}-${cpu}.tar.gz`;
          if (!digests[file]) throw new Error(`fud-ai ${version} has no checksum for ${file}`);
          updated = replaceOnce(
            updated,
            new RegExp(`computer-v\\d+\\.\\d+\\.\\d+/${file.replaceAll(".", "\\.")}"(\\s+)sha256 "[a-f0-9]{64}"`),
            `computer-v${version}/${file}"$1sha256 "${digests[file]}"`,
          );
        }
      }
      return updated;
    },
  },
];

// A formula has its version only in the download URL.
function updateFormula(name) {
  return (content, version, digests) =>
    replaceOnce(
      replaceOnce(
        content,
        new RegExp(`releases/download/v[\\d.]+/${name}-\\d+\\.\\d+\\.\\d+\\.tar\\.gz`),
        `releases/download/v${version}/${name}-${version}.tar.gz`,
      ),
      /sha256 "[a-f0-9]{64}"/,
      `sha256 "${digests.archive}"`,
    );
}

function updateUniversal(content, version, digests) {
  return replaceOnce(
    replaceOnce(content, /version "[^"]+"/, `version "${version}"`),
    /sha256 "[a-f0-9]{64}"/,
    `sha256 "${digests.universal}"`,
  );
}

const filter = process.env.CASK;
const selected = projects.filter(p => !filter || basename(p.recipe, ".rb") === filter);
if (!selected.length) throw new Error("Unknown package");
let changed = false;

for (const project of selected) {
  const { version, digests } = project.npm
    ? await npmRelease(project)
    : await githubRelease(project);

  const recipePath = resolve(root, project.recipe);
  const before = await readFile(recipePath, "utf8");
  const after = project.update(before, version, digests);
  // Casks declare a version; formulae only have it in the download URL.
  const current = before.match(
    /version "(\d+\.\d+\.\d+)"|releases\/download\/v(\d+\.\d+\.\d+)\/|-(\d+\.\d+\.\d+)\.tgz/,
  )?.slice(1).find(Boolean);
  if (!current || current.localeCompare(version, "en", { numeric: true }) > 0) {
    throw new Error(`Refusing to downgrade ${project.recipe} from ${current} to ${version}`);
  }
  if (after !== before && current === version) {
    throw new Error(`Release checksum changed for ${project.recipe} ${version}; inspect manually`);
  }
  if (after !== before) {
    await writeFile(recipePath, after);
    changed = true;
    console.log(`Updated ${project.recipe} to ${version}`);
  } else {
    console.log(`${project.recipe} is current at ${version}`);
  }
}

console.log(changed ? "Homebrew package updates written." : "All packages are already current.");

async function githubRelease(project) {
  const release = await getJSON(
    `https://api.github.com/repos/${project.repository}/releases/latest`,
  );
  const version = release.tag_name?.match(/^v(\d+\.\d+\.\d+)$/)?.[1];
  if (!version) {
    throw new Error(
      `${project.repository} latest tag is not a stable semantic version: ${release.tag_name}`,
    );
  }

  const digests = {};
  for (const [key, assetName] of Object.entries(project.assets(version))) {
    const asset = release.assets.find((candidate) => candidate.name === assetName);
    if (!asset) {
      throw new Error(`${project.repository} is missing release asset ${assetName}`);
    }
    digests[key] = await assetSHA256(asset);
  }
  return { version, digests };
}

async function npmRelease({ npm: name, sums }) {
  const { version } = await getJSON(`https://registry.npmjs.org/${name}/latest`, {
    "User-Agent": headers["User-Agent"],
  });
  if (!/^\d+\.\d+\.\d+$/.test(version)) {
    throw new Error(`${name} latest npm version is not a stable semantic version: ${version}`);
  }
  const response = await fetch(sums(version), { headers: { "User-Agent": headers["User-Agent"] } });
  if (!response.ok) throw new Error(`Request failed (${response.status}): ${sums(version)}`);
  const lines = (await response.text()).trim().split("\n").map((line) => line.split(/\s+/));
  return { version, digests: Object.fromEntries(lines.map(([digest, file]) => [file, digest])) };
}

async function getJSON(url, requestHeaders = headers) {
  const response = await fetch(url, { headers: requestHeaders });
  if (!response.ok) {
    throw new Error(`Request failed (${response.status}): ${url}`);
  }
  return response.json();
}

async function assetSHA256(asset) {
  const declared = asset.digest?.match(/^sha256:([a-f0-9]{64})$/)?.[1];
  if (declared) return declared;

  const response = await fetch(asset.browser_download_url, {
    headers: {
      "User-Agent": headers["User-Agent"],
    },
    redirect: "follow",
  });
  if (!response.ok || !response.body) {
    throw new Error(`Could not download ${asset.name} for hashing`);
  }

  return streamSHA256(response.body);
}

async function streamSHA256(body) {
  const hash = createHash("sha256");
  for await (const chunk of body) hash.update(chunk);
  return hash.digest("hex");
}

function replaceOnce(content, pattern, replacement) {
  if (!pattern.test(content)) {
    throw new Error(`Expected pattern was not found: ${pattern}`);
  }
  return content.replace(pattern, replacement);
}

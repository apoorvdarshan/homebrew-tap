import { createHash } from "node:crypto";
import { readFile, writeFile } from "node:fs/promises";
import { dirname, resolve } from "node:path";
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
    cask: "Casks/coincide.rb",
    assets(version) {
      return { universal: `Coincide-${version}.dmg` };
    },
    update: updateUniversal,
  },
  {
    repository: "apoorvdarshan/dot-bridge",
    cask: "Casks/dot-bridge.rb",
    assets() {
      return { universal: "dot-bridge-macos.zip" };
    },
    update: updateUniversal,
  },
  {
    repository: "apoorvdarshan/TetherShot",
    cask: "Casks/tethershot.rb",
    assets(version) {
      return {
        universal: `TetherShot-${version}-universal.dmg`,
      };
    },
    update: updateUniversal,
  },
  {
    repository: "apoorvdarshan/browser-cookie-bridge",
    cask: "Casks/browser-cookie-bridge.rb",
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
];

function updateUniversal(content, version, digests) {
  return replaceOnce(
    replaceOnce(content, /version "[^"]+"/, `version "${version}"`),
    /sha256 "[a-f0-9]{64}"/,
    `sha256 "${digests.universal}"`,
  );
}

const filter = process.env.CASK;
const selected = projects.filter(p => !filter || p.cask === `Casks/${filter}.rb`);
if (!selected.length) throw new Error("Unknown cask");
let changed = false;

for (const project of selected) {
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

  const caskPath = resolve(root, project.cask);
  const before = await readFile(caskPath, "utf8");
  const after = project.update(before, version, digests);
  const current = before.match(/version "([0-9]+\.[0-9]+\.[0-9]+)"/)?.[1];
  if (!current || current.localeCompare(version, "en", { numeric: true }) > 0) {
    throw new Error(`Refusing to downgrade ${project.cask} from ${current} to ${version}`);
  }
  if (after !== before && current === version) {
    throw new Error(`Release checksum changed for ${project.cask} ${version}; inspect manually`);
  }
  if (after !== before) {
    await writeFile(caskPath, after);
    changed = true;
    console.log(`Updated ${project.cask} to ${version}`);
  } else {
    console.log(`${project.cask} is current at ${version}`);
  }
}

console.log(changed ? "Homebrew package updates written." : "All packages are already current.");

async function getJSON(url, requestHeaders = headers) {
  const response = await fetch(url, { headers: requestHeaders });
  if (!response.ok) {
    throw new Error(`GitHub API request failed (${response.status}): ${url}`);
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
    throw new Error(`Expected cask pattern was not found: ${pattern}`);
  }
  return content.replace(pattern, replacement);
}

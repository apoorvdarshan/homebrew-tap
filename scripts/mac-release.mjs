/**
 * Local maintainer commands only. Never invoked by the tap workflows.
 * App checkouts supply the build, tests and package-specific checks.
 */
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { createHash } from "node:crypto";
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";

export const run = (...args) => execFileSync(args[0], args.slice(1), { stdio: "inherit" });
export const text = (...args) => execFileSync(args[0], args.slice(1), { encoding: "utf8" }).trim();
export const json = path => JSON.parse(readFileSync(path, "utf8"));
export const save = (path, value) => writeFileSync(path, JSON.stringify(value, null, 2) + "\n");
export const sha = data => createHash("sha256").update(data).digest("hex");
export const unpack = (file, name) =>
  execFileSync("tar", ["-xOzf", file, `package/${name}`], { maxBuffer: 64 * 1024 * 1024 });

export function nodeTests(...paths) {
  const tap = text("node", "--test", "--test-reporter=tap", ...paths);
  console.log(tap);
  assert.match(tap, /^# pass [1-9]\d*$/m, "No passing Node tests");
  assert.match(tap, /^# skipped 0$/m, "Skipped Node tests");
  assert.match(tap, /^# todo 0$/m, "Pending Node tests");
}

function requireNotary() {
  const { NOTARY_PROFILE, ASC_KEY_PATH, ASC_KEY_ID, ASC_ISSUER_ID } = process.env;
  if (NOTARY_PROFILE) return;
  assert(ASC_KEY_PATH && ASC_KEY_ID && ASC_ISSUER_ID, "Configure Apple notarization first");
}

const registry = "https://registry.npmjs.org";
const tap = "apoorvdarshan/homebrew-tap";
const api = (...args) => JSON.parse(text("gh", "api", ...args));

async function download(url) {
  const response = await fetch(url, { cache: "no-store", signal: AbortSignal.timeout(120_000) });
  assert(response.ok, `HTTP ${response.status} for ${url}; verify again after propagation`);
  return Buffer.from(await response.arrayBuffer());
}

function cask(name) {
  const path = `Casks/${name}.rb`;
  // A first release has no cask yet.
  if (!api(`repos/${tap}/contents/Casks?ref=main`).some(f => f.path === path)) return {};
  const file = api(`repos/${tap}/contents/${path}?ref=main`);
  const body = Buffer.from(file.content, "base64").toString();
  const field = key => body.match(new RegExp(`^  ${key} "([^"]+)"`, "m"))?.[1];
  const version = field("version");
  return { version, sha256: field("sha256"), url: field("url")?.replaceAll("#{version}", version) };
}

function syncCask(name, expected, publish) {
  const current = cask(name);
  assert(current.version, `Add Casks/${name}.rb to the tap (sha256 ${expected.sha256}), then run this again`);
  if (publish && current.version !== expected.version) {
    const result = text("gh", "workflow", "run", "update-casks.yml", "-R", tap,
      "--ref", "main", "-f", `cask=${name}`);
    const id = result.match(/\/actions\/runs\/(\d+)/)?.[1];
    assert(id, "Tap update dispatched; check its status and retry verification");
    run("gh", "run", "watch", id, "-R", tap, "--exit-status", "--compact");
  }
  assert.deepEqual(publish ? cask(name) : current, expected, `Tap mismatch for ${name}`);
  console.log(`Homebrew: https://github.com/${tap}/blob/main/Casks/${name}.rb`);
}

const stable = /^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)$/;

export async function release(app) {
  const [mode, version, notes, ...extra] = process.argv.slice(2);
  const publish = mode === "--publish";
  const prepare = mode === "--prepare";
  const dry = mode === "--dry-run";
  assert((publish || prepare || dry || mode === "--verify") && stable.test(version) &&
    !extra.length && (publish ? notes : !notes),
    "Use --dry-run VERSION, --prepare VERSION, --publish VERSION NOTES_FILE or --verify VERSION");
  app.validate(version);
  const repo = `apoorvdarshan/${app.name}`;
  const tag = `v${version}`;
  const tgz = `${app.pkg}-${version}.tgz`;
  const names = app.assets(version, tgz);
  const url = `https://github.com/${repo}/releases/download/${tag}/${names[0]}`;
  const work = resolve(app.output, `release-${version}`);
  const receipt = join(work, "receipt.json");
  const files = [...new Set([...names, tgz])];
  const hashes = () => Object.fromEntries([...files.map(f => join(work, f)), ...app.generated]
    .map(f => [f, sha(readFileSync(f))]));
  const head = text("git", "rev-parse", "HEAD");
  const clean = () => {
    assert.equal(text("git", "status", "--porcelain"), "", "Commit changes before releasing");
    assert.equal(text("git", "rev-parse", "HEAD"), head);
  };

  if (dry || prepare) {
    if (prepare) {
      clean();
      assert(!existsSync(work), `Preserving existing preparation: ${work}`);
      assert(!api(`repos/${repo}/releases`, "--paginate", "--slurp").flat()
        .some(r => r.tag_name === tag), "Release already exists");
      requireNotary();
    }
    app.test();
    const dir = dry ? mkdtempSync(join(tmpdir(), `${app.name}-`)) : work;
    try {
      if (prepare) {
        mkdirSync(app.output, { recursive: true });
        mkdirSync(dir);
      }
      app.build({ dir, dry, version, url });
      app.checkPackage(join(dir, tgz), version, sha(readFileSync(join(dir, names[0]))));
      if (prepare) {
        assert.equal(text("git", "rev-parse", "HEAD"), head);
        const edits = text("git", "diff", "--name-only", "HEAD").split("\n").filter(Boolean);
        assert(edits.every(f => app.generated.includes(f)), "Sources changed during preparation");
        save(receipt, { head, hashes: hashes() });
      }
      console.log(dry ? "Dry run passed. No upload." : `Prepared ${work}; review and push before publishing.`);
    } finally {
      if (dry) rmSync(dir, { recursive: true, force: true });
    }
    return;
  }

  const metadata = async () => {
    // A first release has no npm package yet.
    const { status } = await fetch(`${registry}/${app.pkg}`, { cache: "no-store" });
    if (status === 404) return { versions: {}, "dist-tags": {} };
    return JSON.parse(await download(`${registry}/${app.pkg}`));
  };
  const latest = () => api(`repos/${repo}/releases/latest`);
  const tagCommit = () => text("git", "ls-remote", "--refs", `https://github.com/${repo}.git`,
    `refs/tags/${tag}`).split(/\s/)[0];
  const asset = (r, name) => r.assets.find(a => a.name === name);
  const verifyAsset = (r, name, digest) => {
    assert.equal(asset(r, name)?.state, "uploaded", `Missing ${name}`);
    assert.equal(asset(r, name).digest, `sha256:${digest}`, `Mismatched ${name}`);
  };
  const verifyNpm = async (meta, digest, expected) => {
    const dist = meta.versions[version]?.dist;
    assert(dist, `${app.pkg}@${version} is not public yet`);
    assert.equal(dist.tarball, `${registry}/${app.pkg}/-/${tgz}`);
    const bytes = await download(dist.tarball);
    assert.equal(dist.integrity, `sha512-${createHash("sha512").update(bytes).digest("base64")}`);
    if (expected) assert.equal(sha(bytes), expected, "npm tarball mismatch");
    const dir = mkdtempSync(join(tmpdir(), "verify-npm-"));
    try {
      writeFileSync(join(dir, tgz), bytes);
      app.checkPackage(join(dir, tgz), version, digest);
    } finally {
      rmSync(dir, { recursive: true, force: true });
    }
    assert.equal(meta["dist-tags"].latest, version, "npm latest does not match");
    console.log(`npm: https://www.npmjs.com/package/${app.pkg}/v/${version}`);
  };

  let prepared;
  const sent = join(work, "npm-submitted");
  if (publish) {
    clean();
    prepared = json(receipt);
    const changed = text("git", "diff", "--name-only", prepared.head, head).split("\n").filter(Boolean);
    assert(changed.every(f => app.generated.includes(f)), "Source changed since preparation");
    assert.deepEqual(hashes(), prepared.hashes, "Prepared files changed");
    const digest = f => prepared.hashes[join(work, f)];
    const body = readFileSync(notes, "utf8").trim();
    assert(body, "Release notes are required");
    const checkRemote = () => {
      clean();
      assert.equal(api(`repos/${repo}/commits/${app.branch}`).sha, head, "Push the release commit first");
      const remote = tagCommit();
      assert(!remote || remote === head, "Tag points elsewhere");
      return remote;
    };
    checkRemote();
    const meta = await metadata();
    const releases = api(`repos/${repo}/releases`, "--paginate", "--slurp").flat();
    const matches = releases.filter(r => r.tag_name === tag);
    assert(matches.length <= 1, "Duplicate releases");
    let r = matches[0];
    const released = releases.some(x => !x.draft && !x.prerelease) ? latest().tag_name.slice(1) : undefined;
    for (const old of [released, meta["dist-tags"].latest, cask(app.name).version].filter(Boolean)) {
      assert(stable.test(old) && version.localeCompare(old, "en", { numeric: true }) >= 0,
        `Cannot release ${version} over ${old}`);
    }
    if (meta.versions[version]) await verifyNpm(meta, digest(names[0]), digest(tgz));
    else {
      assert(!existsSync(sent), "Already submitted to npm; check registry propagation");
      run("npm", "whoami", "--registry", registry);
    }
    app.test();
    assert.deepEqual(hashes(), prepared.hashes);
    app.checkPackage(join(work, tgz), version, digest(names[0]));
    if (!checkRemote()) {
      assert(!r, "Release exists without its tag");
      api(`repos/${repo}/git/refs`, "-f", `ref=refs/tags/${tag}`, "-f", `sha=${head}`);
    }
    const reload = () => api(`repos/${repo}/releases/${r.id}`);
    if (!r) {
      r = api(`repos/${repo}/releases`, "-f", `tag_name=${tag}`, "-f", `target_commitish=${head}`,
        "-f", `name=${app.title} ${version}`, "-f", `body=${body}`, "-F", "draft=true");
    }
    assert(!r.prerelease && r.body?.trim() === body, "Unexpected release type or notes");
    if (r.draft) {
      assert.equal(r.target_commitish, head);
      assert(r.assets.every(a => names.includes(a.name)), "Unexpected draft assets");
      for (const name of names) {
        if (asset(r, name)) verifyAsset(r, name, digest(name));
        else run("gh", "release", "upload", tag, join(work, name), "-R", repo);
      }
      r = reload();
      assert(r.draft && !r.prerelease && r.body?.trim() === body && r.assets.length === names.length);
      for (const name of names) verifyAsset(r, name, digest(name));
      assert.equal(checkRemote(), head);
      run("gh", "release", "edit", tag, "--draft=false", "--verify-tag", "--latest", "-R", repo);
    }
    for (const name of names) verifyAsset(r, name, digest(name));
  }

  const live = latest();
  assert.equal(live.tag_name, tag, "GitHub latest does not match");
  assert(!live.draft && !live.prerelease && live.body?.trim() && tagCommit(), "Incomplete release");
  const digest = sha(await download(url));
  for (const name of names) {
    const hash = name === names[0] ? digest : sha(await download(new URL(name, url)));
    verifyAsset(live, name, hash);
    if (publish) assert.equal(hash, prepared.hashes[join(work, name)], "Release changed");
    if (name !== tgz) assert.equal(hash, digest, "Download alias mismatch");
  }
  console.log(`GitHub: ${live.html_url} (${digest})`);
  const meta = await metadata();
  if (publish && !meta.versions[version]) {
    clean();
    assert.equal(tagCommit(), head);
    assert(!existsSync(sent), "Already submitted to npm");
    assert.deepEqual(hashes(), prepared.hashes);
    run("npm", "publish", join(work, tgz), "--registry", registry, "--access", "public", "--ignore-scripts");
    writeFileSync(sent, version);
  }
  const expected = asset(live, tgz)?.digest.slice(7) ?? prepared?.hashes[join(work, tgz)];
  await verifyNpm(publish ? await metadata() : meta, digest, expected);
  syncCask(app.name, { version, sha256: digest, url }, publish);
}

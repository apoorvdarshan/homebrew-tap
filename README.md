# Apoorv Darshan's Homebrew Tap

Homebrew packages for open-source apps and tools by
[Apoorv Darshan](https://github.com/apoorvdarshan).

## Install

Install a package directly; Homebrew adds the tap automatically:

```bash
brew install --cask apoorvdarshan/tap/tethershot
brew install --cask apoorvdarshan/tap/browser-cookie-bridge
brew install --cask apoorvdarshan/tap/dot-bridge
brew install --cask apoorvdarshan/tap/coincide
brew install --cask apoorvdarshan/tap/desktopworm
brew install --cask apoorvdarshan/tap/prepay-bar
brew install --cask apoorvdarshan/tap/mac24x7
brew install apoorvdarshan/tap/macbook-24x7-agents
brew install apoorvdarshan/tap/hannya
brew install apoorvdarshan/tap/review-desk
```

The Casks install their application into `/Applications` and use immutable
GitHub Release assets with SHA-256 verification.

`mac24x7` is an app that includes the `mac24x7` command. `macbook-24x7-agents` is only
the command: run `mac24x7 on` after installing it. Install one of them, and run
`mac24x7 off` before uninstalling it.

Fud AI is in Homebrew itself now: `brew install fud-ai`. A copy from this tap
moves there with the next `brew update`, and the diary stays.

## Upgrade

```bash
brew update
brew upgrade --cask --greedy tethershot browser-cookie-bridge coincide
```

To upgrade dot-bridge, DesktopWorm, Prepay Bar or Mac24x7, run
`brew upgrade --cask dot-bridge desktopworm prepay-bar mac24x7`.
For Review desk, run `brew upgrade review-desk`. For the 24x7 tool, run
`brew upgrade macbook-24x7-agents`, then `mac24x7 status`.
TetherShot, Browser Cookie Bridge and Coincide also include their own signed update checkers. Homebrew marks them as
self-updating Casks, so `--greedy` includes them in an explicit Homebrew
upgrade.

## Uninstall

```bash
brew uninstall --cask tethershot
```

Use `--zap` only when you also want to remove local preferences and support
files:

```bash
brew uninstall --zap --cask browser-cookie-bridge
```

## Maintenance

The tap checks upstream GitHub releases every six hours and updates package
versions and SHA-256 digests when a stable release changes. Run **Audit Homebrew Packages**
manually in GitHub Actions to check style, audit results, and livecheck.
To update one package immediately, run **Update Homebrew Packages** with
its cask or formula name. The updater refuses downgrades and checksum changes for
an existing version. Investigate those changes before editing a package.

- [TetherShot](https://github.com/apoorvdarshan/TetherShot)
- [Browser Cookie Bridge](https://github.com/apoorvdarshan/browser-cookie-bridge)
- [MacBook 24x7 Agents](https://github.com/apoorvdarshan/macbook-24x7-agents)
- [DesktopWorm](https://github.com/apoorvdarshan/DesktopWorm)
- [Review desk](https://github.com/apoorvdarshan/review-desk)

Coincide and dot-bridge also import `scripts/mac-release.mjs` from this checkout
for their local maintainer commands. This helper runs only when a maintainer
invokes an app's release script. See the release instructions in each app:

- [Coincide](https://github.com/apoorvdarshan/coincide/blob/main/scripts/RELEASE.md)
- [dot-bridge](https://github.com/apoorvdarshan/dot-bridge/blob/master/scripts/RELEASE.md)
- [Prepay Bar](https://github.com/apoorvdarshan/prepay-bar/blob/main/scripts/RELEASE.md)

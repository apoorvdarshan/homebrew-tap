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
```

The Casks install their application into `/Applications` and use immutable
GitHub Release assets with SHA-256 verification.

## Upgrade

```bash
brew update
brew upgrade --cask --greedy tethershot browser-cookie-bridge
```

To upgrade dot-bridge, run `brew upgrade --cask dot-bridge`.
TetherShot and Browser Cookie Bridge also include their own signed update checkers. Homebrew marks them as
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

The tap checks upstream GitHub releases every six hours and updates Cask
versions and SHA-256 digests when a stable release changes. Run **Audit Homebrew Packages**
manually in GitHub Actions to check style, audit results, and livecheck.

- [TetherShot](https://github.com/apoorvdarshan/TetherShot)
- [Browser Cookie Bridge](https://github.com/apoorvdarshan/browser-cookie-bridge)

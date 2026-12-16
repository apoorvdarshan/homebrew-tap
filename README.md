# Apoorv Darshan’s Homebrew tap

Install and update [Apoorv Darshan’s](https://github.com/apoorvdarshan) open-source Mac apps with [Homebrew](https://brew.sh/). Pick an app and run its command in Terminal. Homebrew adds the tap automatically.

| App | Minimum macOS | Install |
| --- | --- | --- |
| [TetherShot](https://github.com/apoorvdarshan/TetherShot) — capture iPhone screenshots | 14 Sonoma | `brew install --cask apoorvdarshan/tap/tethershot` |
| [Browser Cookie Bridge](https://github.com/apoorvdarshan/browser-cookie-bridge) — transfer cookies and signed-in sessions locally | 13 Ventura | `brew install --cask apoorvdarshan/tap/browser-cookie-bridge` |
| [dot-bridge](https://github.com/apoorvdarshan/dot-bridge) — connect ChatGPT to local tools through MCP | 15 Sequoia | `brew install --cask apoorvdarshan/tap/dot-bridge` |
| [Coincide](https://github.com/apoorvdarshan/coincide) — filter spam in Apple Mail with AI | 26 Tahoe | `brew install --cask apoorvdarshan/tap/coincide` |

Homebrew verifies each GitHub release download against the SHA-256 checksum in its [cask](Casks) and installs the app in `/Applications` by default.

- **dot-bridge:** Homebrew also installs `node` and `cloudflared` if needed.
- **Coincide:** Open Mail, choose **Mail → Settings → Extensions**, and select **Coincide** to start filtering.

## Upgrade

Run `brew update` first. For dot-bridge, use `brew upgrade --cask dot-bridge`.

Homebrew normally skips self-updating apps. To upgrade one through Homebrew, use `--greedy` with its cask name:

```bash
brew upgrade --cask --greedy tethershot
```

The same command works with `browser-cookie-bridge` or `coincide` in place of `tethershot`. TetherShot and Browser Cookie Bridge also have built-in signed update checkers.

## Uninstall

To remove the app and keep its preferences:

```bash
brew uninstall --cask tethershot
```

**Use `--zap` only if you also want to remove local data.** For example, this removes Browser Cookie Bridge along with its preferences, support files, and login agents:

```bash
brew uninstall --zap --cask browser-cookie-bridge
```

## Tap maintenance

Every six hours, [Update Homebrew Packages](.github/workflows/update-casks.yml) checks stable GitHub releases for TetherShot, Browser Cookie Bridge, and dot-bridge. It commits changed versions and SHA-256 checksums to the tap.

Run [Audit Homebrew Packages](.github/workflows/audit.yml) manually in GitHub Actions for style checks, strict audits, and livecheck. Both workflows currently cover the same three casks; Coincide is outside their scope.

The tap is available under the [MIT License](LICENSE).

cask "dot-bridge" do
  version "0.1.0"
  sha256 "0920f2bde026c0de5e9a97804903b4e059ecba6c99db443a361881367ea2cf98"

  url "https://github.com/apoorvdarshan/dot-bridge/releases/download/v#{version}/dot-bridge-macos.zip"
  name "dot-bridge"
  desc "Connect ChatGPT to local Mac tools through MCP"
  homepage "https://github.com/apoorvdarshan/dot-bridge"

  depends_on macos: ">= :sequoia"
  depends_on formula: "cloudflared"
  depends_on formula: "node"

  app "dot-bridge.app"

  uninstall quit: "com.apoorvdarshan.dotbridge"
end

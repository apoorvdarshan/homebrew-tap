cask "mac24x7" do
  version "1.3.0"
  sha256 "33da791c4a1dd8ce5d015b24d14032be7eb65bbf43f3142242052e4c0a9c1319"

  url "https://github.com/apoorvdarshan/macbook-24x7-agents/releases/download/v#{version}/Mac24x7.dmg"
  name "Mac24x7"
  desc "Keeps a MacBook running with the lid closed and the display off"
  homepage "https://mac24x7.apoorvdarshan.com/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :ventura

  app "Mac24x7.app"
  binary "#{appdir}/Mac24x7.app/Contents/Resources/mac24x7"

  uninstall quit: "com.apoorvdarshan.mac24x7"

  zap trash: [
    "~/Library/Application Support/macbook-24x7-agents",
    "~/Library/Preferences/com.apoorvdarshan.mac24x7.plist",
  ]

  caveats <<~EOS
    Before you uninstall, turn it off, or this Mac will keep staying awake:
      mac24x7 off

    After an upgrade, open Mac24x7 once to update its background helper.
  EOS
end

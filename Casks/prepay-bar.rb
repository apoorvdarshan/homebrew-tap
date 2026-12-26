cask "prepay-bar" do
  version "1.0.1"
  sha256 "7845f14ffa979f473079e25c19777294b26ceaae1ef942ea4e734120734a60f5"

  url "https://github.com/apoorvdarshan/prepay-bar/releases/download/v#{version}/Prepay-Bar-#{version}.dmg"
  name "Prepay Bar"
  desc "Shows Gemini API prepaid credit in the menu bar and warns when it runs low"
  homepage "https://github.com/apoorvdarshan/prepay-bar"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :sonoma

  app "Prepay Bar.app"

  uninstall quit: "com.apoorvdarshan.prepaybar"

  zap trash: "~/Library/Preferences/com.apoorvdarshan.prepaybar.plist"

  caveats <<~EOS
    On first launch, allow Full Disk Access and "Chrome Safe Storage", so it
    can read your balance with the Google sign-in in your browser.
  EOS
end

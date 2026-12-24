cask "desktopworm" do
  version "0.9.5"
  sha256 "414950ed7c90d3e7273f244c76e8732509b40c84bb3f243c4fab82532a4b618c"

  url "https://github.com/apoorvdarshan/DesktopWorm/releases/download/v#{version}/DesktopWorm-v#{version}-macOS-universal.zip"
  name "DesktopWorm"
  desc "Worm that crawls across the screen, driven by the C. elegans connectome"
  homepage "https://github.com/apoorvdarshan/DesktopWorm"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :ventura

  app "DesktopWorm.app"

  uninstall quit: "com.apoorvdarshan.DesktopWorm"

  zap trash: "~/Library/Preferences/com.apoorvdarshan.DesktopWorm.plist"
end

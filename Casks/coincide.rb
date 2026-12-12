cask "coincide" do
  version "0.1.6"
  sha256 "82bd2c3d46689c26263136c2f66981d139ae6aa11402f7c7f48dd09bb10d6e64"

  url "https://github.com/apoorvdarshan/coincide/releases/download/v#{version}/Coincide-#{version}.dmg"
  name "Coincide"
  desc "AI spam filter for Apple Mail"
  homepage "https://coincide.dev/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :tahoe

  app "Coincide.app"

  uninstall quit: "com.apoorvdarshan.coincide"

  zap trash: [
    "~/Library/Application Scripts/com.apoorvdarshan.coincide.mail",
    "~/Library/Containers/com.apoorvdarshan.coincide.mail",
    "~/Library/Group Containers/23RV7FYH36.com.apoorvdarshan.coincide",
  ]

  caveats <<~EOS
    To start filtering, open Mail, choose Mail > Settings > Extensions
    and select Coincide.
  EOS
end

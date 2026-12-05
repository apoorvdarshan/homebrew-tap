cask "coincide" do
  version "0.1.4"
  sha256 "1b9e91920699ba67de29d315f677226de6a7853c7f0fe8a921a91fff03ef6be5"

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

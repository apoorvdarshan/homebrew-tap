cask "coincide" do
  version "0.3.0"
  sha256 "51271024b27043ebc500d1080a7013c601359960537863be2f09d9795069a774"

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

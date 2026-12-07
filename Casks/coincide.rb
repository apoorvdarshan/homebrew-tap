cask "coincide" do
  version "0.1.5"
  sha256 "7240d60c574c5954d33beb00f8988488b436c311724b016a247408a2b811afea"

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

cask "coincide" do
  version "0.1.0"
  sha256 "8a454dffc36096a92b8e3bd020ba3c1b2e8a59986a9b93dc9d76e0077bbd5110"

  url "https://github.com/apoorvdarshan/coincide/releases/download/v#{version}/Coincide-#{version}.dmg",
      verified: "github.com/apoorvdarshan/coincide/"
  name "Coincide"
  desc "AI spam filter for Apple Mail"
  homepage "https://coincide.dev/"

  livecheck do
    url :url
    strategy :github_latest
  end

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

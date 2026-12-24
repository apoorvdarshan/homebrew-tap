class Macbook24x7Agents < Formula
  desc "Keep a MacBook awake for AI agents with the lid closed and display off"
  homepage "https://github.com/apoorvdarshan/macbook-24x7-agents"
  url "https://github.com/apoorvdarshan/macbook-24x7-agents/releases/download/v1.1.0/macbook-24x7-agents-1.1.0.tar.gz"
  sha256 "654d05300d0f620ce5b32b4d006ce56b5e113e6c32cb3d441c5e0d0c8f22e042"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on :macos

  def install
    libexec.install Dir["*"] - %w[LICENSE README.md]
    bin.write_exec_script libexec/"mac24x7"
  end

  def caveats
    <<~EOS
      Turn it on (asks for your password):
        mac24x7 on

      Before you uninstall, turn it off, or this Mac will keep staying awake:
        mac24x7 off

      After an upgrade, check whether the lid watcher needs updating:
        mac24x7 status
    EOS
  end

  test do
    assert_equal "mac24x7 #{version}", shell_output("#{bin}/mac24x7 --version").strip
    assert_match "mac24x7 off", shell_output("#{bin}/mac24x7 --help")
  end
end

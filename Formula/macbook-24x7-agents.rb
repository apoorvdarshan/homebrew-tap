class Macbook24x7Agents < Formula
  desc "Keep a MacBook awake for AI agents with the lid closed and display off"
  homepage "https://github.com/apoorvdarshan/macbook-24x7-agents"
  url "https://github.com/apoorvdarshan/macbook-24x7-agents/releases/download/v1.0.0/macbook-24x7-agents-1.0.0.tar.gz"
  sha256 "9e4634d8caa05d08652ae464232ca37c943539b0a759cbd579645cee9228b63b"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on :macos

  def install
    libexec.install "mac24x7", "install.sh", "uninstall.sh", "lid-display-off.sh", "lidwatch.plist.template"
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

class Macbook24x7Agents < Formula
  desc "Keep a MacBook awake for AI agents with the lid closed and display off"
  homepage "https://github.com/apoorvdarshan/macbook-24x7-agents"
  url "https://github.com/apoorvdarshan/macbook-24x7-agents/releases/download/v1.2.0/macbook-24x7-agents-1.2.0.tar.gz"
  sha256 "b07507c8842df7bece9da98bfc2f70a1bd0c2a6e36d782e03d8ff52c2926df47"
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

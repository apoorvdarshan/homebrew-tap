class Hannya < Formula
  desc "Angry Japanese mask that says things in your terminal"
  homepage "https://www.npmjs.com/package/hannya"
  url "https://registry.npmjs.org/hannya/-/hannya-0.0.1.tgz"
  sha256 "82335ddd374d2abe4fbd6dabe15f7003aeae327fe3653ae44611f8dab7ac14c7"
  license "MIT"

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/hannya --version").strip
    assert_match "who broke this", shell_output("#{bin}/hannya who broke this")
  end
end

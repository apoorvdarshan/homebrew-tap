class ReviewDesk < Formula
  include Language::Python::Virtualenv

  desc "App Store and Google Play reviews of your apps on one local page"
  homepage "https://github.com/apoorvdarshan/review-desk"
  url "https://github.com/apoorvdarshan/review-desk/releases/download/v1.0.1/review_desk-1.0.1.tar.gz"
  sha256 "8702a50867595e13a7984f16395bb1a53a789d0e9d3d1a22845056ca02121c6d"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "python@3.15"

  def install
    virtualenv_install_with_resources
  end

  def caveats
    <<~EOS
      Create the config for your keys and apps, then open the page:
        review-desk init
        review-desk
    EOS
  end

  test do
    ENV["REVIEW_DESK_DATA"] = testpath/"desk"
    assert_equal "review-desk #{version}", shell_output("#{bin}/review-desk --version").strip
    system bin/"review-desk", "init"
    assert_path_exists testpath/"desk/config.json"
  end
end

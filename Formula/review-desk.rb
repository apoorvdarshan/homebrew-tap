class ReviewDesk < Formula
  include Language::Python::Virtualenv

  desc "App Store and Google Play reviews of your apps on one local page"
  homepage "https://github.com/apoorvdarshan/review-desk"
  url "https://github.com/apoorvdarshan/review-desk/releases/download/v1.0.4/review_desk-1.0.4.tar.gz"
  sha256 "57dab236cb4c4fc99302941bbb6a69d3225134f0780a910c55033d233705d521"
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

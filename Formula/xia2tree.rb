class Xia2tree < Formula
  desc "Toolkit for analysis of raw data from XIA Pixie-16 DGFs"
  homepage "https://github.com/vetlewi/XIA2tree"
  url "https://github.com/vetlewi/XIA2tree/archive/refs/tags/v1.8.1.tar.gz"
  sha256 "861917ec59c7e72325adf6efabec09a68bbf80c67a2c7554d444629b0d8eab60"

  bottle do
    root_url "https://ghcr.io/v2/vetlewi/formula"
    manifest_sha256 "15095f7c9541c27185b8c28777d8a27d7e1448e2c1784583a68474d969d45ced"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8f3e8c7cfbb609159787db22c300f42b629f34761c3f8ecbfe57d547b49a9ee3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "462176116ef78f6328a73da590fd10e445ef83dbf348e59c6590a161cd817ca1"
  end

  depends_on "cmake" => [:build, :test]

  def install
    mkdir "XIA2tree-build" do
      args = std_cmake_args + %w[
        ../
        -DHOMEBREW_ALLOW_FETCHCONTENT=ON
      ]
      args.map! do |arg|
        arg.gsub("-DCMAKE_BUILD_TYPE=Release", "-DCMAKE_BUILD_TYPE=RelWithDeb")
      end
      system "cmake", *args
      system "cmake", "--build", ".", "-j"
      system "cmake", "--install", "."
    end
  end

  test do
    assert_predicate bin/"XIA2tree", :executable?
  end
end

class Xia2tree < Formula
  desc "Toolkit for analysis of raw data from XIA Pixie-16 DGFs"
  homepage "https://github.com/vetlewi/XIA2tree"
  url "https://github.com/vetlewi/XIA2tree/archive/refs/tags/v1.7.0.tar.gz"
  sha256 "6a93db5cc7254fe634b44899d681c6b4d2fc3f9e07bf13a412d38af746523fb2"

  bottle do
    root_url "https://ghcr.io/v2/vetlewi/formula"
    manifest_sha256 "42ef77b8846fb888a45159180090c6f15b44e36d37701ca10dc0e66851fb9cda"
    sha256 cellar: :any, arm64_tahoe:   "fc7162b7daa9025876abd3e87b2bf6be65415086bf3f62bb56e2626ceb0f9ff3"
    sha256 cellar: :any, arm64_sequoia: "d11fdad09a157cde830f2d4037b6bcf91e3589f0b4746c03a410461ff1a6ec91"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "root"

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

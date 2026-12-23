class Xia2tree < Formula
  desc "Toolkit for analysis of raw data from XIA Pixie-16 DGFs"
  homepage "https://github.com/vetlewi/XIA2tree"
  url "https://github.com/vetlewi/XIA2tree/archive/refs/tags/v1.8.1.tar.gz"
  sha256 "861917ec59c7e72325adf6efabec09a68bbf80c67a2c7554d444629b0d8eab60"

  bottle do
    root_url "https://ghcr.io/v2/vetlewi/formula"
    manifest_sha256 "c34f983b0520a4e1bcdb097268729c46b2091397ef074da4be7ff4df48f4e43c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "cd371c4c4d92db15bab54329fb878e36f7466233a5772e2dfcf777b6f471d85d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "40e4508f2dd31e54f7814ea47611967af07cb0c55075262a2ff208bc846528c0"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "zstd" # NoROOTo writes the output files with zstd when it is available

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

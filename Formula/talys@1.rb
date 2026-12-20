class TalysAT1 < Formula
  desc "Open source software package for the simulation of nuclear reactions"
  homepage "http://talys.eu"
  url "https://github.com/oslocyclotronlab/Talys-code/archive/refs/tags/v1.96TfKeyword.tar.gz"
  sha256 "8397e9e7c3d5595bf6e0afe3b10dc114dd65b627b2717187f21242b551799f98"
  license "GPL-1.0-or-later"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/vetlewi/formula"
    rebuild 1
    manifest_sha256 "2c9aa2e4fe7bd6cb3f518215f9d31acf85754a0d9420a3d591d5694761360ee5"
    sha256               arm64_tahoe:   "782e34ff8647500b5c103cddd8e608369dd48bb6493c161a1fcd7d53b9c75836"
    sha256               arm64_sequoia: "3d12c8bc73721e7bb1bd356d9b57bf3fd6597cfe22a73d08cdf2f26f92fbee83"
    sha256               arm64_linux:   "34ba29dcbf71e584844d4e6f2d7e58c0c4a68da289d520d38fc781468a3052a5"
    sha256 cellar: :any, x86_64_linux:  "0d967b1d209108f9b1079d2cc2c37318d9921a91c1974806892111e306dc666f"
  end

  depends_on "cmake" => :build
  depends_on "gcc"

  def install
    # TALYS looks for <prefix>/share/talys/structure, but the database lives in pkgshare
    # (share/talys@1). Use the linked HOMEBREW_PREFIX path: the Cellar path exceeds
    # the 60-character limit TALYS 1.96 places on it on Linux.
    inreplace "source/machine.f.in" do |s|
      s.gsub! "home='@CMAKE_INSTALL_PREFIX@/share/'", "home='#{HOMEBREW_PREFIX}/share/'"
      s.gsub! "path=trim(home)//'talys/structure/'", "path=trim(home)//'talys@1/structure/'"
    end
    system "cmake", "-S", ".", "-B", "talys_build", *std_cmake_args
    system "cmake", "--build", "talys_build"
    system "cmake", "--install", "talys_build"
    pkgshare.install "LICENSE"
    pkgshare.install "test/simple.txt"
  end

  # The structure database is downloaded after install so it is not baked into the bottle.
  post_install_steps do
    unless_path_exists "structure", base: :pkgshare do
      run "/bin/sh", network_access: true, writable_paths: ["structure"], writable_base: :pkgshare,
                     args: ["-c", <<~SH, "sh", "{{pkgshare}}"]
                       set -eu
                       url="https://github.com/vetlewi/Homebrew-formula/releases/download/v1.0/talysDB1.96.tar.gz"
                       sha256="d6da65baa463db0f9753ff1286bcde58e1cb22a238ae71cf3b976ee3f794ba7f"
                       tmp="$(mktemp -d)"
                       trap 'rm -rf "$tmp"' EXIT
                       curl -fL --retry 3 -o "$tmp/db.tar" "$url"
                       if command -v sha256sum >/dev/null 2>&1; then
                         actual="$(sha256sum "$tmp/db.tar")"
                       else
                         actual="$(shasum -a 256 "$tmp/db.tar")"
                       fi
                       [ "${actual%% *}" = "$sha256" ] || { echo "sha256 mismatch for $url" >&2; exit 1; }
                       tar -xf "$tmp/db.tar" -C "$tmp"
                       mv "$tmp/structure" "$1/structure"
                     SH
    end
  end

  test do
    assert_match "The TALYS team congratulates you with this successful calculation.",
      shell_output("#{bin}/talys < #{pkgshare}/simple.txt")
  end
end

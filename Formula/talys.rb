class Talys < Formula
  desc "Open source software package for the simulation of nuclear reactions"
  homepage "http://talys.eu"
  url "https://github.com/oslocyclotronlab/Talys-code/archive/refs/tags/v2.2.tar.gz"
  sha256 "824adb072f9a2f7fc3cf5720533af9de0552e137d8ed7209916821a618dc44a8"
  license "MIT"
  revision 2

  bottle do
    root_url "https://ghcr.io/v2/vetlewi/formula"
    rebuild 1
    manifest_sha256 "f1e9f0dfaaaf78f82d16ef90e3b88c697cfd7013d2a1a7f764001c90f5717aa9"
    sha256               arm64_tahoe:   "24a81d58b32962941d9207b6b9b412b61e91cdbc94b4cc389e3c8e26d2317ad8"
    sha256               arm64_sequoia: "4c475c86f6fe4ad1cab0e3a40e45a4a3932e9f031c86edb69b3f99d7bdc98af3"
    sha256               arm64_linux:   "98220e2b6dcb9be1387b12c9b1109ccd2cdcf92f0df9d4e5550ddfd3cf9680a7"
    sha256 cellar: :any, x86_64_linux:  "1298bf599f48f72749645d95c3f49af2eae62277f79ab1615a98a080288dc246"
  end

  depends_on "cmake" => :build
  depends_on "gcc"

  def install
    system "cmake", "-S", ".", "-B", "talys_build", *std_cmake_args
    system "cmake", "--build", "talys_build"
    system "cmake", "--install", "talys_build"
    pkgshare.install "LICENSE"
    pkgshare.install "test/simple.txt"
  end

  # The structure database is downloaded after install so it is not baked into the bottle.
  # Mirrored from https://nds.iaea.org/talys/misc/structure.tar (same file and checksum),
  # which is behind a bot challenge that blocks scripted downloads.
  post_install_steps do
    unless_path_exists "structure", base: :pkgshare do
      run "/bin/sh", network_access: true, writable_paths: ["structure"], writable_base: :pkgshare,
                     args: ["-c", <<~SH, "sh", "{{pkgshare}}"]
                       set -eu
                       url="https://github.com/vetlewi/Homebrew-formula/releases/download/v1.0/talysDB2.22.tar.gz"
                       sha256="ad2f9b356c391bd615c19d493cc241b47a6c51d0bf77e283cb59661f4ee78568"
                       tmp="$(mktemp -d)"
                       trap 'rm -rf "$tmp"' EXIT
                       curl -fL --retry 3 -o "$tmp/db.tar.gz" "$url"
                       if command -v sha256sum >/dev/null 2>&1; then
                         actual="$(sha256sum "$tmp/db.tar.gz")"
                       else
                         actual="$(shasum -a 256 "$tmp/db.tar.gz")"
                       fi
                       [ "${actual%% *}" = "$sha256" ] || { echo "sha256 mismatch for $url" >&2; exit 1; }
                       tar -xf "$tmp/db.tar.gz" -C "$tmp"
                       mv "$tmp/structure" "$1/structure"
                     SH
    end
  end

  test do
    assert_predicate bin/"talys", :executable?
  end
end

class Talys < Formula
  desc "Open source software package for the simulation of nuclear reactions"
  homepage "http://talys.eu"
  url "https://github.com/oslocyclotronlab/Talys-code/archive/refs/tags/v2.2.tar.gz"
  sha256 "824adb072f9a2f7fc3cf5720533af9de0552e137d8ed7209916821a618dc44a8"
  license "MIT"
  revision 3

  bottle do
    root_url "https://ghcr.io/v2/vetlewi/formula"
    manifest_sha256 "05ec34fd64394c67dfee87e7e80a7a9a76881ac02fbd7c5f6d3b99f046c539e8"
    sha256               arm64_tahoe:   "4d32741a55b1e50ab59dfca5b8c5bade8e3a9c59d55def15e7cd0edc2f636907"
    sha256               arm64_sequoia: "be211121a74bd7261db2bac4c9d3ccb365365e84b95d92e9a8d1f71a70c00878"
    sha256               arm64_linux:   "f655dabaa261b3045fbea0344a25cb247726ccab8f1211c37e49b03d6387959e"
    sha256 cellar: :any, x86_64_linux:  "fb17dd4a3d5a973639cbbad517a3b3b5934b79a5f489e94dbd5f4bc809397d53"
  end

  depends_on "cmake" => :build
  depends_on "gcc"
  depends_on "zstd"

  def install
    system "cmake", "-S", ".", "-B", "talys_build", *std_cmake_args
    system "cmake", "--build", "talys_build"
    system "cmake", "--install", "talys_build"
    pkgshare.install "LICENSE"
    pkgshare.install "test/simple.txt"
  end

  # The structure database is downloaded after install so it is not baked into the bottle.
  # It is the structure/ directory of the TALYS-2.2 release (https://nds.iaea.org/talys/codes/talys.tar),
  # repacked with zstd and mirrored here, because nds.iaea.org blocks scripted downloads.
  # TALYS 2.2 needs this release's database: the older misc/structure.tar has an
  # incompatible thermal cross section format.
  post_install_steps do
    unless_path_exists "structure", base: :pkgshare do
      run "/bin/sh", network_access: true, writable_paths: ["structure"], writable_base: :pkgshare,
                     args: ["-c", <<~SH, "sh", "{{pkgshare}}", "{{HOMEBREW_PREFIX}}"]
                       set -eu
                       url="https://github.com/vetlewi/Homebrew-formula/releases/download/v1.0/talysDB2.2.tar.zst"
                       sha256="617a1e9ba4a37988aeedc8398dd7b87a53ef163a851e49043b17e5aca92387ef"
                       tmp="$(mktemp -d)"
                       trap 'rm -rf "$tmp"' EXIT
                       curl -fL --retry 3 -o "$tmp/db.tar.zst" "$url"
                       if command -v sha256sum >/dev/null 2>&1; then
                         actual="$(sha256sum "$tmp/db.tar.zst")"
                       else
                         actual="$(shasum -a 256 "$tmp/db.tar.zst")"
                       fi
                       [ "${actual%% *}" = "$sha256" ] || { echo "sha256 mismatch for $url" >&2; exit 1; }
                       "$2/opt/zstd/bin/zstd" -dc "$tmp/db.tar.zst" | tar -xf - -C "$tmp"
                       mv "$tmp/structure" "$1/structure"
                     SH
    end
  end

  test do
    assert_match "The TALYS team congratulates you with this successful calculation.",
      shell_output("#{bin}/talys < #{pkgshare}/simple.txt")
  end
end

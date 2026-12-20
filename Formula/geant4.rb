class Geant4 < Formula
  desc "Simulation toolkit for particle transport through matter"
  homepage "https://geant4.web.cern.ch"
  url "https://gitlab.cern.ch/geant4/geant4/-/archive/v11.5.0/geant4-v11.5.0.tar.bz2"
  sha256 "dc2d0275bd569d23b6e13f734bad81916efdbb402ef400bbffa64baa0a6087fd"

  bottle do
    root_url "https://ghcr.io/v2/vetlewi/formula"
    manifest_sha256 "b175f17a02a9ccce59d597dbe570413be5a1450143eb0f45260fc2c1ac7c6133"
    sha256 arm64_sequoia: "29048ee489d7a732c131a1eef5a10de232ca6cd7f64de951b9773ae4a99bc259"
    sha256 arm64_linux:   "bd8a64aab16cb7a0478191ed1eb94b8a5ef1b33db4a5ed52afefa55e0788d5ad"
    sha256 x86_64_linux:  "b77aa4007804376a3fe8e978cc68b59328c26d4cf9faa5f137b8888588e77473"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "expat"
  depends_on "qtbase"
  depends_on "xerces-c"

  on_linux do
    depends_on "mesa"
  end

  def install
    args = %w[
      -DGEANT4_USE_GDML=ON
      -DGEANT4_BUILD_MULTITHREADED=ON
      -DGEANT4_USE_QT=ON
      -DGEANT4_USE_QT_QT6=ON
      -DGEANT4_USE_SYSTEM_EXPAT=OFF
    ]

    system "cmake", "-S", ".", "-B", "geant-build", *args, *std_cmake_args
    system "cmake", "--build", "geant-build"
    system "cmake", "--install", "geant-build"
  end

  # Datasets are downloaded after install so they are not baked into the bottle.
  post_install_steps do
    run "geant4-config", base: :bin, args: ["--install-datasets"], network_access: true,
                        writable_paths: ["Geant4/data"], writable_base: :share
  end

  def caveats
    <<~EOS
      Because Geant4 expects a set of environment variables for
      datafiles, you should source:
        . #{HOMEBREW_PREFIX}/bin/geant4.sh (or .csh)
      before running an application built with Geant4.
    EOS
  end

  test do
    system "cmake", share/"Geant4/examples/basic/B1"
    system "make"
    (testpath/"test.sh").write <<~EOS
      . #{bin}/geant4.sh
      ./exampleB1 run2.mac
    EOS
    assert_match "Number of events processed : 1000",
                 shell_output("/bin/bash test.sh")
  end
end

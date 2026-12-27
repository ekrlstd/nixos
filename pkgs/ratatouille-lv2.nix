{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  xxd,
  cairo,
  libx11,
  libsndfile,
  lv2,
}:

stdenv.mkDerivation {
  pname = "ratatouille-lv2";
  version = "0.9.12-unstable-2026-11-15";

  src = fetchFromGitHub {
    owner = "brummer10";
    repo = "Ratatouille.lv2";
    rev = "44c905c77f1e4328b33efd915a24a39001125fe7";
    hash = "sha256-Emxpdc9Hx1rKgn3sGjS926/EWlhidOqCzZ3gS/RCKxU=";
    fetchSubmodules = true;
  };

  nativeBuildInputs = [
    pkg-config
    xxd
  ];
  buildInputs = [
    cairo
    libx11
    libsndfile
    lv2
  ];

  postPatch = "patchShebangs .";

  # Fixed CPU level (AVX2) so the build does not depend on the building machine
  makeFlags = [
    "SSE_CFLAGS=-march=x86-64-v3"
    "AR=gcc-ar"
  ];
  buildFlags = [ "lv2" ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/lv2
    cp -r bin/Ratatouille.lv2 $out/lib/lv2/
    runHook postInstall
  '';

  meta = {
    description = "Neural amp model and impulse response loader (LV2)";
    homepage = "https://github.com/brummer10/Ratatouille.lv2";
    license = lib.licenses.bsd3;
    platforms = [ "x86_64-linux" ];
  };
}

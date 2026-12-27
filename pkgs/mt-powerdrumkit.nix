{
  lib,
  stdenvNoCC,
  requireFile,
  unzip,
  libx11,
  libxcb,
  libxcb-util,
  libxcb-cursor,
  libxkbcommon,
  glib,
  cairo,
  pango,
  fontconfig,
  stdenv,
}:

stdenvNoCC.mkDerivation rec {
  pname = "mt-powerdrumkit";
  version = "2.1.5.3";

  src = requireFile rec {
    name = "MTPDK-${version}-VST3-64bit-Linux-FULL.zip";
    hash = "sha256-0D8C2Yl/bchyE5Vx0XWZ9ZxP5U1H+tIXj5837xCyZFY=";
    message = ''
      Download ${name} from https://www.powerdrumkit.com/linux.php
      (a copy is kept in ~/music/reaper/installers), then run:
        nix-store --add-fixed sha256 ~/music/reaper/installers/${name}
    '';
  };

  nativeBuildInputs = [ unzip ];
  sourceRoot = ".";
  dontFixup = true;

  # The last line keeps the download from being garbage collected
  installPhase = ''
    mkdir -p $out/lib/vst3 $out/nix-support
    cp -r MT-PowerDrumKit.vst3 $out/lib/vst3/
    rm -r $out/lib/vst3/MT-PowerDrumKit.vst3/Contents/aarch64-linux
    echo $src > $out/nix-support/source
  '';

  passthru.libs = [
    libx11
    libxcb
    libxcb-util
    libxcb-cursor
    libxkbcommon
    glib
    cairo
    pango
    fontconfig
    stdenv.cc.cc
  ];

  meta = {
    description = "Acoustic drum sampler (VST3)";
    homepage = "https://www.powerdrumkit.com";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
  };
}

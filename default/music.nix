{ pkgs, ... }:

let
  reaper = (pkgs.reaper.override { jackLibrary = pkgs.pipewire.jack; }).overrideAttrs {
    version = "7.85";
    src = pkgs.fetchurl {
      url = "https://www.reaper.fm/files/7.x/reaper785_linux_x86_64.tar.xz";
      hash = "sha256-uWLEClFTXS+vl5b1YnD54zHJ1CS1dBRyJ317/WxIk6w=";
    };
  };

  drumkit = pkgs.callPackage ../pkgs/mt-powerdrumkit.nix { };

  # Add more plugins here
  plugins = pkgs.symlinkJoin {
    name = "reaper-plugins";
    paths = [
      (pkgs.callPackage ../pkgs/ratatouille-lv2.nix { }) # NAM amps + cabinets
      pkgs.airwin2rack
      pkgs.dragonfly-reverb
      pkgs.surge-xt
      pkgs.drumgizmo
      drumkit
      # Only the Tube Screamer from guitarix
      (pkgs.runCommand "gxts9-lv2" { } ''
        mkdir -p $out/lib/lv2
        cp -r ${pkgs.guitarix}/lib/lv2/gxts9.lv2 $out/lib/lv2/
      '')
    ];
  };

  # GDK_SCALE=1 stops REAPER from drawing everything double size.
  reaperMusic = pkgs.symlinkJoin {
    name = "reaper-music";
    paths = [ reaper ];
    postBuild = ''
      rm $out/bin/reaper
      cat > $out/bin/reaper <<EOF
      #!${pkgs.runtimeShell}
      export GDK_SCALE=1
      export PIPEWIRE_QUANTUM=\''${PIPEWIRE_QUANTUM:-256/48000}
      export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath drumkit.libs}\''${LD_LIBRARY_PATH:+:\$LD_LIBRARY_PATH}"
      mkdir -p "\$HOME/music/reaper"
      exec ${reaper}/bin/reaper -cfgfile "\$HOME/music/reaper/reaper.ini" "\$@"
      EOF
      chmod +x $out/bin/reaper
    '';
  };
in
{
  environment.systemPackages = [ reaperMusic ];

  # UMC202HD: becomes the default speaker and mic when plugged in
  services.pipewire.wireplumber.extraConfig."51-umc202hd"."monitor.alsa.rules" = [
    {
      # Without this it stays switched off: "pro-audio" is never chosen by itself
      matches = [ { "device.name" = "~alsa_card.usb-BEHRINGER_UMC202HD.*"; } ];
      actions.update-props."device.profile" = "pro-audio";
    }
    {
      matches = [ { "node.name" = "~alsa_(output|input).usb-BEHRINGER_UMC202HD.*"; } ];
      actions.update-props = {
        "node.description" = "UMC202HD";
        "audio.position" = "FL,FR";
        "priority.session" = 3000;
        "priority.driver" = 3000;
      };
    }
  ];

  # Fixed path for REAPER's plugin settings, so updates never break it
  environment.etc."reaper-plugins".source = "${plugins}/lib";
}

{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule rec {
  pname = "nmtui-go";
  version = "0.2.7";

  src = fetchFromGitHub {
    owner = "doeixd";
    repo = "nmtui-go";
    rev = "v${version}";
    hash = "sha256-2X1npAiE4OvlLQgdDKLCAWdjG3yZcVst7Q+ZyI2IYys=";
  };

  vendorHash = "sha256-FYrLLZHd7C98LzmIUuEpJxLEqT2j/7GWHTcjNRRV4xY=";

  subPackages = [ "cmd" ];
  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${version}"
  ];

  # The build names the program after its folder ("cmd")
  postInstall = ''
    mv $out/bin/cmd $out/bin/nmtui-go
  '';

  meta = {
    description = "Terminal UI for managing Wi-Fi with NetworkManager";
    homepage = "https://github.com/doeixd/nmtui-go";
    license = lib.licenses.mit;
    mainProgram = "nmtui-go";
  };
}

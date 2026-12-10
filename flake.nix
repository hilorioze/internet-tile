{
  nixConfig = {
    # keep-sorted start block=yes newline_separated=yes
    extra-substituters = [
      # https://cache.nixos.org/ has priority 40
      "https://nix-cache.hilorioze.com?priority=41"
    ];

    extra-trusted-public-keys = ["nix-cache.hilorioze.com-1:vKKWGjVDgXl/TXbUWuPWTnDhhDit6hqkTcuoGfter5Y="];
    # keep-sorted end
  };

  # the apk is built by gradle in the devenv shell; the flake only carries `nixConfig` for the shared workflows
  outputs = _: {};
}

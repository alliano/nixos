{ pkgs, inputs, ... }:
let
  vscodePkgs = import inputs.nixpkgs-vscode {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
in
{
  home.packages = [ vscodePkgs.vscode ];
  home.file.".config/code-flags.conf" = {
    enable = true;
    text = ''--ozone-platform=wayland'';
  };
}
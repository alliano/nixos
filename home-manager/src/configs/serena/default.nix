{ pkgs, lib, inputs, ... }:

let
  isEnable = true;
in
lib.mkIf isEnable {
  # `serena` and `serena-hooks`, from the flake input pinned in flake.nix
  home.packages = [ inputs.serena.packages.${pkgs.system}.default ];
}

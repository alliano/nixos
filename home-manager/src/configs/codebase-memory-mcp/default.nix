{ pkgs, lib, ... }:

let
  isEnable = true;

  # The upstream flake (github:DeusData/codebase-memory-mcp) only builds the
  # `cbm` make target, which has no UI, so `--ui=true` fails with "built without
  # UI support". Use the official release binary instead: the `-ui-` asset is
  # the one that serves the graph visualisation. The `-portable` build is
  # statically linked, so it needs no patchelf and does not depend on the
  # system glibc (the plain linux-amd64 build wants glibc 2.43).
  version = "0.13.0";
  codebaseMemoryMcp = pkgs.stdenvNoCC.mkDerivation {
    pname = "codebase-memory-mcp";
    inherit version;

    src = pkgs.fetchurl {
      url = "https://github.com/DeusData/codebase-memory-mcp/releases/download/v${version}/codebase-memory-mcp-ui-linux-amd64-portable.tar.gz";
      # matches checksums.txt of the v${version} release
      hash = "sha256-HV+qFaGduSN/xcy6WCD5yMCXueUAHijpnfevmGFMdoE=";
    };

    # the tarball is flat: codebase-memory-mcp, LICENSE, install.sh, ...
    sourceRoot = ".";
    dontConfigure = true;
    dontBuild = true;
    # static binary: stripping or patching it only costs time
    dontFixup = true;

    installPhase = ''
      runHook preInstall
      install -Dm755 codebase-memory-mcp $out/bin/codebase-memory-mcp
      runHook postInstall
    '';

    meta = {
      description = "Code knowledge graph MCP server, with the graph UI";
      homepage = "https://github.com/DeusData/codebase-memory-mcp";
      platforms = [ "x86_64-linux" ];
      mainProgram = "codebase-memory-mcp";
    };
  };
in
lib.mkIf isEnable {
  home.packages = [ codebaseMemoryMcp ];
}

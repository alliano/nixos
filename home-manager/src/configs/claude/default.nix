{ config, pkgs, lib, ... }:

let
  isEnable = true;
  # binaries come from home.packages (serena/, codebase-memory-mcp/), reached
  # through the profile so the path does not go stale when they are upgraded
  bin = "${config.home.profileDirectory}/bin";
  fetchedPinnedPkgs = builtins.fetchTarball rec {
    url = "https://github.com/NixOS/nixpkgs/archive/243895692ae2a2fbd08a05141462c0cc0d3ca10f.tar.gz";
    sha256 = "1x375yl26aw8gwdcm7jqpc5c87dz8hizhxkwzkfrjf60cqd0ibg0";
  };
  pinnedPkgs = import fetchedPinnedPkgs {
    inherit (pkgs) system config;
  };
in
lib.mkIf (isEnable) {
  home.packages = [ pinnedPkgs.claude-code ];

  # Register the MCP servers in the user scope of ~/.claude.json. That file also
  # holds history, projects and login state, so it is never written as a whole:
  # `claude mcp add` only adds the entries that are missing, and one that is
  # already there (even with other arguments) is left alone.
  home.activation.claudeMcpServers = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    claude=${pinnedPkgs.claude-code}/bin/claude
    state="$HOME/.claude.json"

    ensure_mcp() {
      name="$1"
      shift
      # `claude mcp get` would start the server to test it, so read the file
      if [ -f "$state" ] && ${pkgs.jq}/bin/jq -e --arg n "$name" '.mcpServers[$n] != null' "$state" >/dev/null 2>&1; then
        return 0
      fi
      run "$claude" mcp add --scope user "$name" -- "$@" \
        || echo "claude: could not register the MCP server '$name', run it again by hand"
    }

    ensure_mcp codebase-memory ${bin}/codebase-memory-mcp
    ensure_mcp serena ${bin}/serena start-mcp-server --context claude-code --project-from-cwd
  '';
}

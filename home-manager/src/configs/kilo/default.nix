{ config, pkgs, lib, ... }:

let
  isEnable = true;
  bin = "${config.home.profileDirectory}/bin";
  cfg = "${config.xdg.configHome}/kilo/kilo.jsonc";

  # same two servers as Claude Code, but serena runs in its `ide` context here
  servers = {
    codebase-memory = {
      type = "local";
      command = [ "${bin}/codebase-memory-mcp" ];
      enabled = true;
      timeout = 30000;
    };
    serena = {
      type = "local";
      command = [ "${bin}/serena" "start-mcp-server" "--context" "ide" "--project-from-cwd" ];
      enabled = true;
      timeout = 30000;
    };
  };
in
lib.mkIf isEnable {
  # kilo.jsonc is NOT managed as a file: it holds the provider apiKey, which
  # must never reach this repo. Activation only merges the `mcp` entries that
  # are missing into whatever file is already there.
  home.activation.kiloMcpServers = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    cfg=${lib.escapeShellArg cfg}
    servers=${lib.escapeShellArg (builtins.toJSON servers)}
    jq=${pkgs.jq}/bin/jq

    if [[ ! -v DRY_RUN ]]; then
      if [ ! -e "$cfg" ]; then
        mkdir -p "$(dirname "$cfg")"
        echo '{ "$schema": "https://app.kilo.ai/config.json" }' > "$cfg"
      fi

      # nothing to do when both servers are already there
      if "$jq" -e --argjson s "$servers" '(.mcp // {}) as $m | $s | keys | all(. as $k | $m | has($k))' "$cfg" >/dev/null 2>&1; then
        :
      else
        # existing entries win ($m is on the right of the +); plain jq cannot
        # read comments, in which case the file is left untouched
        if merged="$("$jq" --argjson s "$servers" '.mcp = ($s + (.mcp // {}))' "$cfg")" && [ -n "$merged" ]; then
          printf '%s\n' "$merged" > "$cfg"
        else
          echo "kilo: $cfg could not be parsed as plain JSON, add the MCP servers by hand"
        fi
      fi
    fi
  '';
}

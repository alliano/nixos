{ config, pkgs, lib, ... }:

let
  isEnable = true;
  bin = "${config.home.profileDirectory}/bin";
  cfg = "${config.home.homeDirectory}/.continue/config.yaml";

  # the names match the entries that already exist in config.yaml, so those
  # count as present and are not duplicated
  servers = {
    "Codebase Memory" = {
      name = "Codebase Memory";
      command = "${bin}/codebase-memory-mcp";
      args = [ ];
    };
    "Serena" = {
      name = "Serena";
      command = "${bin}/serena";
      args = [ "start-mcp-server" "--context" "ide" "--project-from-cwd" ];
    };
  };

  ensureServer = name: server: ''
    ensure_server ${lib.escapeShellArg name} ${lib.escapeShellArg (builtins.toJSON server)}
  '';
in
lib.mkIf isEnable {
  # config.yaml is NOT managed as a file: it also holds the models and rules,
  # which are personal. Activation only appends the `mcpServers` entries that
  # are missing, matched by name, and leaves everything else as it is.
  home.activation.continueMcpServers = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    cfg=${lib.escapeShellArg cfg}
    yq=${pkgs.yq-go}/bin/yq

    ensure_server() {
      export NAME="$1" SERVER="$2"
      if [ "$("$yq" '[.mcpServers[]? | select(.name == strenv(NAME))] | length' "$cfg")" != 0 ]; then
        return 0
      fi
      # env() parses the JSON in flow style, `style=""` turns it into block
      # style so it reads like the rest of the file
      "$yq" -i '.mcpServers = ((.mcpServers // []) + [env(SERVER)]) | (.mcpServers[-1] | ...) style=""' "$cfg" \
        || echo "continue: could not add the MCP server '$NAME' to $cfg, add it by hand"
    }

    if [[ ! -v DRY_RUN ]]; then
      if [ ! -e "$cfg" ]; then
        mkdir -p "$(dirname "$cfg")"
        printf 'name: Main Config\nversion: 1.0.0\nschema: v1\n' > "$cfg"
      fi
      ${lib.concatStrings (lib.mapAttrsToList ensureServer servers)}
    fi
  '';
}

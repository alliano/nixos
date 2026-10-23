{ config, lib, ... }:

# Stockbit tidak punya build Linux dan web-nya bukan PWA (tidak ada manifest
# maupun service worker), jadi dijalankan sebagai site-specific browser lewat
# mode --app= milik Brave. --class dipisah supaya punya windowrule sendiri.
#
# Yang dibuka adalah Stockbit Terminal, bukan stockbit.com biasa: di halaman
# web, klik emiten pindah ke /symbol/<kode> sehingga terasa seperti browsing
# web, sedangkan Terminal punya tab sendiri di dalam app.
#
# Tab Terminal itu aslinya dibuka sebagai jendela browser baru lewat
# window.open(). Di dalam addNewTab(), window.open yang gagal membuat Stockbit
# jatuh ke jalur bikin tab di dalam app -- itu yang dipakai [extension]:
# window.open dikembalikan null khusus untuk URL boot tab. Karena --load-extension
# hanya dihormati saat Brave memulai instance baru, SSB ini wajib punya
# --user-data-dir sendiri (artinya juga profil dan sesi login terpisah dari
# Brave biasa).
#
# Ditulis via home.file, bukan xdg.desktopEntries, karena xdg.enable = false
# di config ini membuat desktopEntries tidak pernah ter-generate.
let
  isEnabled = true;
  icon = ./assets/stockbit.png;

  homeDir = config.home.homeDirectory;
  profileDir = "${homeDir}/.local/share/stockbit-ssb";
  extensionDir = "${homeDir}/.local/share/stockbit-terminal-extension";
in
lib.mkIf (isEnabled) {
  home.file.".local/share/stockbit-terminal-extension/manifest.json".source =
    ./extension/manifest.json;

  home.file.".local/share/stockbit-terminal-extension/in-app-tabs.js".source =
    ./extension/in-app-tabs.js;

  home.file.".local/share/applications/stockbit.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Version=1.4
    Name=Stockbit
    GenericName=Stock Trading
    Comment=Stockbit Terminal sebagai jendela terpisah
    Exec=brave --app=https://terminal.stockbit.com/main --class=stockbit --user-data-dir=${profileDir} --load-extension=${extensionDir}
    Icon=${icon}
    Terminal=false
    Categories=Office;Finance;
    StartupWMClass=stockbit
  '';
}

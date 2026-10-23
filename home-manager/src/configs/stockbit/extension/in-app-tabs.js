// Terminal membuka tab barunya sebagai jendela browser lewat window.open().
// Kalau window.open gagal, addNewTab() jatuh ke jalur membuat tab di dalam app
// -- jalur itulah yang kita mau. Jadi cukup kembalikan null untuk URL boot tab
// (selalu punya param `symbol`), dan biarkan window.open asli menangani sisanya,
// termasuk menu konteks "Open in New Tab" yang memang disengaja membuka jendela
// baru dan URL-nya tidak pernah punya `symbol`.
(() => {
  const nativeOpen = window.open.bind(window);

  window.open = function (url, target, features) {
    try {
      const u = new URL(String(url), location.href);
      if (
        u.origin === location.origin &&
        u.pathname === "/main" &&
        u.searchParams.get("symbol")
      ) {
        return null;
      }
    } catch (e) {
      // URL tidak bisa diurai: biarkan perilaku aslinya.
    }
    return nativeOpen(url, target, features);
  };
})();

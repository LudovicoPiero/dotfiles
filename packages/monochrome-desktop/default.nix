{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  dpkg,
  wrapGAppsHook3,
  alsa-lib,
  dbus,
  glib-networking,
  gst_all_1,
  gtk3,
  libayatana-appindicator,
  webkitgtk_4_1,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "monochrome-desktop";
  version = "2.0.62";

  src = fetchurl {
    url = "https://github.com/monochrome-music/desktop-app/releases/download/v${finalAttrs.version}/Monochrome.Desktop_${finalAttrs.version}_amd64.deb";
    hash = "sha256-Q5N8AnMA0Tk2eCZWve9RQFw2r+lPBqTxpiHGHvmijwQ=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    dpkg
    wrapGAppsHook3
  ];

  buildInputs = [
    alsa-lib
    dbus
    glib-networking
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-libav
    gtk3
    stdenv.cc.cc.lib
    webkitgtk_4_1
  ];

  # Tauri loads the tray indicator with dlopen.
  runtimeDependencies = [ libayatana-appindicator ];

  installPhase = ''
    runHook preInstall

    install -Dm755 usr/bin/monochromedesktop "$out/bin/monochrome-desktop"
    install -Dm644 "usr/lib/Monochrome Desktop/gstreamer-1.0/libgsttauriasset.so" \
      "$out/lib/gstreamer-1.0/libgsttauriasset.so"
    cp -r usr/share "$out/"
    desktop="$out/share/applications/monochrome-desktop.desktop"
    mv "$out/share/applications/Monochrome Desktop.desktop" "$desktop"
    substituteInPlace "$desktop" \
      --replace-fail 'Exec=monochromedesktop' 'Exec=monochrome-desktop' \
      --replace-fail 'StartupWMClass=monochromedesktop' 'StartupWMClass=Monochrome-desktop' \
      --replace-fail 'Categories=' 'Categories=AudioVideo;Audio;Music;Player;'

    runHook postInstall
  '';

  # Match nixpkgs' Tauri hook for local media playback and NVIDIA support.
  preFixup = ''
    gappsWrapperArgs+=(
      --prefix WEBKIT_GST_ALLOWED_URI_PROTOCOLS : asset
      --prefix GST_PLUGIN_SYSTEM_PATH_1_0 : "$out/lib/gstreamer-1.0"
      --set-default __NV_DISABLE_EXPLICIT_SYNC 1
      # GStreamer probes both GPUs. Let libva pick the driver for each device.
      --unset LIBVA_DRIVER_NAME
    )
  '';

  meta = {
    description = "Desktop client for the Monochrome music streaming service";
    homepage = "https://github.com/monochrome-music/desktop-app";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "monochrome-desktop";
  };
})

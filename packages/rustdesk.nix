{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  wrapGAppsHook3,
  at-spi2-atk,
  cairo,
  dbus,
  fontconfig,
  gdk-pixbuf,
  glib,
  gst_all_1,
  gtk3,
  libayatana-appindicator,
  libdrm,
  libepoxy,
  libglvnd,
  libpulseaudio,
  libva,
  libx11,
  libxcb,
  libxfixes,
  libxkbcommon,
  libxtst,
  pango,
  pipewire,
  wayland,
  xdotool,
  zlib,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "rustdesk";
  version = "1.5.4";

  src = fetchurl {
    url = "https://github.com/rustdesk/rustdesk/releases/download/${finalAttrs.version}/rustdesk-${finalAttrs.version}-x86_64.deb";
    hash = "sha256-ohG7wbyQxhP8M309kwMPDpIqN7tsUxJvOjajxnjwppY=";
  };

  dontUnpack = true;
  dontWrapGApps = true;

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    at-spi2-atk
    cairo
    dbus
    fontconfig
    gdk-pixbuf
    glib
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gtk3
    libdrm
    libepoxy
    libpulseaudio
    libx11
    libxcb
    libxfixes
    libxkbcommon
    libxtst
    pango
    stdenv.cc.cc.lib
    wayland
    zlib
  ];

  # Libraries dlopen'd by librustdesk.so (VA-API, appindicator, xdotool) and
  # libdrmtap.so.0 (EGL/GLES for tiled scanout buffers). Using appendRunpaths
  # applies them to shared libraries as well as executables, including when the
  # root service spawns the real binary directly via sudo.
  appendRunpaths = map (pkg: "${lib.getLib pkg}/lib") [
    libayatana-appindicator
    libglvnd
    libva
    xdotool
  ];

  installPhase = ''
    runHook preInstall
    dpkg-deb -x "$src" unpacked
    mkdir -p "$out"
    cp -r unpacked/usr/share unpacked/usr/lib "$out/"
    rm -rf "$out/share/rustdesk/files"
    runHook postInstall
  '';

  passthru.gstPluginPath = lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" [
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    pipewire
  ];

  postFixup = ''
    # Keep the original executable unwrapped for Flutter asset lookup and
    # --service process discovery; expose the GTK/GStreamer-wrapped entry in bin/.
    makeWrapper "$out/share/rustdesk/rustdesk" "$out/bin/rustdesk" \
      --argv0 rustdesk \
      --prefix GST_PLUGIN_SYSTEM_PATH_1_0 : ${finalAttrs.passthru.gstPluginPath} \
      "''${gappsWrapperArgs[@]}"
  '';

  meta = {
    description = "Open-source remote desktop client with native Linux DRM/KMS capture";
    homepage = "https://rustdesk.com";
    changelog = "https://github.com/rustdesk/rustdesk/releases/tag/${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "rustdesk";
  };
})

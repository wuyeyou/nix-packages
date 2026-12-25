{
  lib, stdenvNoCC, fetchurl, unzip, autoPatchelfHook, makeWrapper,
  makeDesktopItem, copyDesktopItems, xkeyboard-config,
  pango, cairo, glib, fontconfig, freetype, dbus, libpulseaudio, pipewire, alsa-lib,
  wayland, libGL, vulkan-loader, libxkbcommon, libxcb, libx11, libva, gtk3, webkitgtk_4_1,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "astragram";
  version = "7.5.3.8";

  src = fetchurl {
    url = "https://github.com/Kindness-Net/AstraGram-Desktop/releases/download/v${finalAttrs.version}/AstraGram-v${finalAttrs.version}-linux-x64.zip";
    hash = "sha256-Y78H9Q1H3zfnm7LfcvlTHmjjulU7WnGGKZmsOFacS6k=";
  };

  icon = fetchurl {
    url = "https://raw.githubusercontent.com/Kindness-Net/AstraGram-Desktop/41ec619f4c3c97c4cf0c14198bd5802eb090f329/Telegram/Resources/art/logo_256.png";
    hash = "sha256-OCMUNqycqpn8AtmgVnp5yE8TAcbRk8iJxO677W0GSmc=";
  };

  sourceRoot = ".";
  nativeBuildInputs = [ unzip autoPatchelfHook makeWrapper copyDesktopItems ];
  buildInputs = [ pango cairo glib fontconfig freetype dbus libpulseaudio pipewire alsa-lib ];
  runtimeDependencies = map lib.getLib [
    wayland libGL vulkan-loader libxkbcommon libxcb libx11 libva gtk3 webkitgtk_4_1
  ];

  desktopItems = [
    (makeDesktopItem {
      # AstraGram retains AyuGram's Wayland app ID when externally updated.
      name = "com.ayugram.desktop";
      desktopName = "AstraGram";
      exec = "AstraGram -- %U";
      icon = "astragram";
      startupWMClass = "AstraGram";
      categories = [ "Network" "InstantMessaging" "Qt" ];
      mimeTypes = [ "x-scheme-handler/tg" "x-scheme-handler/tonsite" "x-scheme-handler/ton" ];
    })
  ];

  installPhase = ''
    runHook preInstall
    dir="$out/lib/astragram"
    mkdir -p "$out/bin" "$dir/externalupdater.d"
    install -m755 AstraGram "$dir/"
    install -Dm755 TelegramHelpers/TelegramWidgetHelper "$dir/TelegramHelpers/TelegramWidgetHelper"

    # Upstream checks the absolute executable path to disable its own updater.
    echo "$dir/AstraGram" > "$dir/externalupdater.d/nix"
    makeWrapper "$dir/AstraGram" "$out/bin/AstraGram" \
      --set-default XKB_CONFIG_ROOT "${xkeyboard-config}/share/X11/xkb"
    install -Dm644 "$icon" "$out/share/icons/hicolor/256x256/apps/astragram.png"
    runHook postInstall
  '';

  meta = {
    description = "Telegram Desktop client based on AyuGram";
    homepage = "https://github.com/Kindness-Net/AstraGram-Desktop";
    changelog = "https://github.com/Kindness-Net/AstraGram-Desktop/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    platforms = [ "x86_64-linux" ];
    mainProgram = "AstraGram";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})

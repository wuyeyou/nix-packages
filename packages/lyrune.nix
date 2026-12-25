{
  lib, stdenvNoCC, fetchurl, dpkg, autoPatchelfHook, libgcc,
  alsa-lib, libxcb, libxkbcommon,
  dbus, fontconfig, glib, libglvnd, libx11, libxcursor, libxi, libxrandr,
  vulkan-loader, wayland,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "lyrune";
  version = "1.12.0";

  src = fetchurl {
    url = "https://github.com/amtoaer/lyrune/releases/download/v${finalAttrs.version}/lyrune-v${finalAttrs.version}-linux-amd64.deb";
    hash = "sha256-tGGWTnuv5Os5xmMEqi0a16XWRa63SNwrDzH24yKwvQU=";
  };

  dontUnpack = true;
  nativeBuildInputs = [ dpkg autoPatchelfHook ];
  buildInputs = [ libgcc alsa-lib libxcb libxkbcommon ];
  # Graphics and desktop libraries may be opened dynamically.
  runtimeDependencies = map lib.getLib [
    dbus fontconfig glib libglvnd libx11 libxcursor libxi libxrandr
    vulkan-loader wayland
  ];

  installPhase = ''
    runHook preInstall
    dpkg-deb -x "$src" unpacked
    mkdir -p "$out"
    cp -r unpacked/usr/. "$out/"
    runHook postInstall
  '';

  meta = {
    description = "Linux QQ Music desktop client";
    homepage = "https://github.com/amtoaer/lyrune";
    platforms = [ "x86_64-linux" ];
    mainProgram = "lyrune";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})

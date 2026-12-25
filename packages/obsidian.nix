{
  lib, stdenvNoCC, fetchurl, autoPatchelfHook, dpkg,
  gtk3, nss, nspr, at-spi2-core, cups, dbus, cairo, pango, glib,
  libx11, libxcomposite, libxdamage, libxext, libxfixes, libxrandr,
  libgbm, expat, libxcb, libxkbcommon, systemd, alsa-lib, libgcc,
  wayland, libGL, vulkan-loader,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "obsidian";
  version = "1.16.2";

  src = fetchurl {
    url = "https://github.com/obsidianmd/obsidian-releases/releases/download/v${finalAttrs.version}/obsidian_${finalAttrs.version}_amd64.deb";
    hash = "sha256-6UI63Dftpf1gq7M1pMO14AjCBOyQ37WberaNxVe8rq8=";
  };

  nativeBuildInputs = [ autoPatchelfHook dpkg ];
  buildInputs = [
    gtk3 nss nspr at-spi2-core cups dbus cairo pango glib
    libx11 libxcomposite libxdamage libxext libxfixes libxrandr
    libgbm expat libxcb libxkbcommon systemd alsa-lib libgcc
  ];
  runtimeDependencies = map lib.getLib [ wayland libGL vulkan-loader ];

  unpackPhase = ''
    dpkg-deb -x "$src" .
  '';

  # Keep the bundled Electron paired with Obsidian (NixOS/nixpkgs#594743).
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/lib" "$out/bin" "$out/share"
    mv opt/Obsidian "$out/lib/obsidian"
    ln -s "$out/lib/obsidian"/obsidian{,-cli} "$out/bin/"
    cp -r usr/share/{applications,icons} "$out/share/"
    substituteInPlace "$out/share/applications/md.obsidian.Obsidian.desktop" \
      --replace-fail "/opt/Obsidian/obsidian" "obsidian"
    runHook postInstall
  '';

  meta = {
    description = "Knowledge base for local Markdown files";
    homepage = "https://obsidian.md";
    changelog = "https://github.com/obsidianmd/obsidian-releases/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.obsidian;
    platforms = [ "x86_64-linux" ];
    mainProgram = "obsidian";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})

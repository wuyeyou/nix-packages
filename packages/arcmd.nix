{
  lib,
  stdenvNoCC,
  fetchurl,
  dpkg,
  patchelf,
  glibc,
  wrapGAppsHook4,
  makeWrapper,
  gsettings-desktop-schemas,
  gtk4,
  glib,
  cairo,
  pango,
  gdk-pixbuf,
  vulkan-loader,
  libsecret,
  poppler,
}:

let
  runtimeLibraries = map lib.getLib [
    gtk4
    glib
    cairo
    pango
    gdk-pixbuf
    vulkan-loader
    libsecret
    poppler
  ];
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "arcmd";
  version = "0.9.2";

  src = fetchurl {
    url = "https://github.com/Ciao1019/ArcMD/releases/download/v${finalAttrs.version}/arcmd_${finalAttrs.version}_amd64.deb";
    hash = "sha256-9iYy9UkwB+kdz1+RH7mw95vgXCEL4sGX5WxxaVGxDbo=";
  };

  dontUnpack = true;
  dontBuild = true;
  dontStrip = true;
  # Wrap into $out/bin/arcmd while keeping the real binary basename "arcmd"
  # so GTK4 sets Wayland app_id to "arcmd" (matching arcmd.desktop).
  dontWrapGApps = true;

  nativeBuildInputs = [
    dpkg
    patchelf
    wrapGAppsHook4
    makeWrapper
  ];

  buildInputs = [
    gtk4
    gsettings-desktop-schemas
  ];

  installPhase = ''
    runHook preInstall

    dpkg-deb -x "$src" unpacked

    mkdir -p "$out/libexec/arcmd" "$out/share"
    install -Dm755 unpacked/opt/arcmd/arcmd "$out/libexec/arcmd/arcmd"
    # Patch only the ELF interpreter: adding RUNPATH via patchelf relocates
    # Go's PT_DYNAMIC into the read-only LOAD segment and triggers SIGSEGV.
    patchelf --set-interpreter "${lib.getLib glibc}/lib/ld-linux-x86-64.so.2" \
      "$out/libexec/arcmd/arcmd"
    cp -r unpacked/opt/arcmd/LICENSE unpacked/opt/arcmd/third_party "$out/libexec/arcmd/"
    cp -r unpacked/usr/share/. "$out/share/"
    substituteInPlace "$out/share/applications/arcmd.desktop" \
      --replace-fail "Exec=/opt/arcmd/arcmd" "Exec=arcmd"

    runHook postInstall
  '';

  postFixup = ''
    makeWrapper "$out/libexec/arcmd/arcmd" "$out/bin/arcmd" \
      "''${gappsWrapperArgs[@]}" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibraries}"
  '';

  meta = {
    description = "Native Markdown and rich-text editor built with MyGo";
    homepage = "https://github.com/Ciao1019/ArcMD";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "arcmd";
  };
})

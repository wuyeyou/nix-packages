{
  lib, stdenvNoCC, fetchurl, autoPatchelfHook, libgcc, alsa-lib,
  dbus, libx11, libxcb, libxcursor, libxi, libxkbcommon, libxrandr,
  vulkan-loader, wayland,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "deckcraft";
  version = "0.21.0";

  src = fetchurl {
    url = "https://github.com/storytold/deckcraft/releases/download/v${finalAttrs.version}/deckcraft-${finalAttrs.version}-linux-x86_64.tar.gz";
    hash = "sha256-0qFoeJLWFKoi5ye5uQ1FnOVj/CcJx6P0dGLPcOFkpl4=";
  };

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ libgcc alsa-lib ];
  # Match the Nixpkgs package's libraries loaded by winit, wgpu and rfd.
  runtimeDependencies = map lib.getLib [
    dbus libx11 libxcb libxcursor libxi libxkbcommon libxrandr vulkan-loader wayland
  ];

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    cp -r bin share "$out/"
    runHook postInstall
  '';

  meta = {
    description = "Presentation app with PPTX support";
    homepage = "https://github.com/storytold/deckcraft";
    changelog = "https://github.com/storytold/deckcraft/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; AND [ (OR [ mit asl20 ]) ofl ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "deckcraft";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})

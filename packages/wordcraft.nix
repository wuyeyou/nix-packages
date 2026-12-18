{
  lib, stdenvNoCC, fetchurl, autoPatchelfHook, libgcc,
  dbus, libx11, libxcb, libxcursor, libxi, libxkbcommon, libxrandr,
  vulkan-loader, wayland,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "wordcraft";
  version = "0.21.0";

  src = fetchurl {
    url = "https://github.com/storytold/wordcraft/releases/download/v${finalAttrs.version}/wordcraft-${finalAttrs.version}-linux-x86_64.tar.gz";
    hash = "sha256-wlKKkqGO7Te9GUOTI8+G+2fQUIi1ye+SWlEFwum13ec=";
  };

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ libgcc ];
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
    description = "Word processor with DOCX, ODT and RTF support";
    homepage = "https://github.com/storytold/wordcraft";
    changelog = "https://github.com/storytold/wordcraft/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; AND [ (OR [ mit asl20 ]) ofl cc0 publicDomain ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "wordcraft";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})

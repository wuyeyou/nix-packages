{
  lib, stdenvNoCC, fetchurl, autoPatchelfHook, desktop-file-utils, libgcc,
  dbus, libx11, libxcb, libxcursor, libxi, libxkbcommon, libxrandr,
  vulkan-loader, wayland,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "gridcraft";
  version = "0.20.0";

  src = fetchurl {
    url = "https://github.com/storytold/gridcraft/releases/download/v${finalAttrs.version}/gridcraft-${finalAttrs.version}-linux-x86_64.tar.gz";
    hash = "sha256-yZC7gRaNUDgqxRlLCcuT20zTeiHM1RfBkPVVf1cjMWU=";
  };

  nativeBuildInputs = [ autoPatchelfHook desktop-file-utils ];
  buildInputs = [ libgcc ];
  # Match the Nixpkgs package's libraries loaded by winit, wgpu and rfd.
  runtimeDependencies = map lib.getLib [
    dbus libx11 libxcb libxcursor libxi libxkbcommon libxrandr vulkan-loader wayland
  ];

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    cp -r bin share "$out/"
    # GridCraft imports legacy XLS files, omitted from the upstream desktop entry.
    desktop-file-edit --add-mime-type=application/vnd.ms-excel \
      "$out/share/applications/ai.storyteller.gridcraft.desktop"
    runHook postInstall
  '';

  meta = {
    description = "Spreadsheet app with XLSX, CSV and TSV support";
    homepage = "https://github.com/storytold/gridcraft";
    changelog = "https://github.com/storytold/gridcraft/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; OR [ mit asl20 ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "gridcraft";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})

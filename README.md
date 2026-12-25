# nix-packages

面向 NixOS 用户的公开社区软件包集合，提供桌面应用、网络工具、输入法数据、引导器和字体。支持 **`x86_64-linux`**，使用前请确保 Nix 已启用 `nix-command` 和 `flakes`。

## 可用软件

| 软件 | 上游 | Flake 包名 | 打包方式 |
| --- | --- | --- | --- |
| Cherry Studio | [CherryHQ/cherry-studio](https://github.com/CherryHQ/cherry-studio) | `cherry-studio` | 官方 AppImage |
| Obsidian | [obsidianmd/obsidian-releases](https://github.com/obsidianmd/obsidian-releases) | `obsidian` | 官方 .deb，保留内置 Electron、CLI 和桌面资源 |
| WordCraft | [storytold/wordcraft](https://github.com/storytold/wordcraft) | `wordcraft` | 官方 TAR.GZ |
| GridCraft | [storytold/gridcraft](https://github.com/storytold/gridcraft) | `gridcraft` | 官方 TAR.GZ |
| DeckCraft | [storytold/deckcraft](https://github.com/storytold/deckcraft) | `deckcraft` | 官方 TAR.GZ |
| Lyrune | [amtoaer/lyrune](https://github.com/amtoaer/lyrune) | `lyrune` | 官方 DEB |
| ArcMD | [Ciao1019/ArcMD](https://github.com/Ciao1019/ArcMD) | `arcmd` | 官方 DEB（MyGo / GTK 4） |
| freshGram | [Snowy-Fluffy/freshGram](https://github.com/Snowy-Fluffy/freshGram) | `freshgram` | 官方 AppImage |
| AstraGram | [Kindness-Net/AstraGram-Desktop](https://github.com/Kindness-Net/AstraGram-Desktop) | `astragram` | 官方 Linux x64 ZIP，保留 WidgetHelper，由 Nix 管理更新 |
| RustDesk | [rustdesk/rustdesk](https://github.com/rustdesk/rustdesk) | `rustdesk` | 官方 DEB（含 `libdrmtap`） |
| Mihomo | [MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo) | `mihomo` | 官方 `linux-amd64` 二进制（`x86-64-v3`） |
| 万象拼音标准版 | [amzxyz/rime-wanxiang](https://github.com/amzxyz/rime-wanxiang) | `rime-wanxiang` | 官方标准版 ZIP |
| 万象语法模型 | [amzxyz/RIME-LMDG](https://github.com/amzxyz/RIME-LMDG)（快照：[OrdChaos/RIME-LMDG.snapshot](https://github.com/OrdChaos/RIME-LMDG.snapshot)） | `rime-lmdg` | 版本化 `.gram` 快照 |
| Visor BootManager | [IO-ZetZor/Visor-BootManager](https://github.com/IO-ZetZor/Visor-BootManager) | `visor` | 从源码构建 x86_64 EFI 程序 |
| HarmonyOS Sans VF | [华为官方设计资源](https://developer.huawei.com/consumer/cn/design/resource/) | `harmonyos-sans` | 官方 ZIP |

## 安装与使用

以下以 Lyrune 为例。安装其他桌面应用时，把 `lyrune` 换成表中的 Flake 包名。Mihomo、万象拼音、Visor 和 HarmonyOS Sans 的集成方式见本节下方。

### 直接运行

```sh
nix run github:wuyeyou/nix-packages#lyrune
```

### 安装到用户 Profile

```sh
nix profile install github:wuyeyou/nix-packages#lyrune
```

### NixOS Flake 声明式安装

在自己的 `flake.nix` 中添加 `nix-packages` 输入，通过 `specialArgs` 将 `inputs` 传给模块。将对应部分合入现有配置，沿用原来的 Nixpkgs 输入、主机名和模块列表。

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-packages = {
      url = "github:wuyeyou/nix-packages";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ nixpkgs, ... }: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [ ./configuration.nix ];
    };
  };
}
```

将 Lyrune 加入 `configuration.nix` 的 `environment.systemPackages`。

```nix
{ pkgs, inputs, ... }:
{
  environment.systemPackages = [
    inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.lyrune
  ];
}
```

在系统配置目录激活，将 `nixos` 换成自己的配置名。

```sh
sudo nixos-rebuild switch --flake .#nixos
```

`follows` 让软件包使用系统锁定的 Nixpkgs。省略它时，软件包使用本仓库的 Nixpkgs 锁。已有配置也可以继续使用 `personal-packages` 等别名，在模块引用和更新命令中使用同一个输入名即可。

### RustDesk 系统服务与 DRM/KMS 捕获

`rustdesk` 打包官方稳定版 DEB，包含 Flutter 前端与 `lib/rustdesk/libdrmtap.so.0`，并通过 `passthru.gstPluginPath` 提供 GStreamer/PipeWire 插件路径。

如需在 NixOS 上以系统服务方式运行无人值守 Wayland / DRM 捕获，除将包加入 `environment.systemPackages` 外，还需在系统配置中配置 `systemd.services.rustdesk`（直接执行 `${rustdesk}/share/rustdesk/rustdesk --service`）、通过 `systemd.tmpfiles.rules` 将 `${rustdesk}/lib/rustdesk/libdrmtap.so.0` 链接到 `/usr/lib/rustdesk/libdrmtap.so.0`（上游 root 服务仅从该绝对路径加载 `libdrmtap`），并在服务环境中启用 `RUSTDESK_DRM_CAPTURE = "Y"` 或在设置中开启 `allow-drm-capture`。

### Mihomo 系统服务集成

`mihomo` 直接打包 [MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo) 官方 Release 的 `mihomo-linux-amd64-v<版本>.gz` 静态二进制文件，要求 CPU 支持 **`x86-64-v3`** 指令集（`GOAMD64=v3`，如 Intel Haswell / AMD Excavator 及更新架构）。

在 NixOS 中通过原生的 `services.mihomo.package` 切换内核，并将 `config.services.mihomo.package` 加入 `environment.systemPackages`，即可让系统服务与 CLI 共享同一软件包：

```nix
{ config, pkgs, inputs, ... }:
{
  services.mihomo = {
    enable = true;
    package = inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.mihomo;
    tunMode = true;
    configFile = "/etc/mihomo/config.yaml";
  };

  environment.systemPackages = [ config.services.mihomo.package ];
}
```

### Fcitx5-Rime 集成

`rime-wanxiang` 提供万象拼音标准版及发行包内预编译的 OpenCC 词典，`rime-lmdg` 提供 `amzxyz` 发布的简体中文语法模型 `wanxiang-lts-zh-hans.gram`（CC BY 4.0，通过 `OrdChaos/RIME-LMDG.snapshot` 固定版本化下载源）。已有 `fcitx5-rime` 配置时，将下列数据包合入现有 Rime 插件配置。

```nix
{ pkgs, inputs, ... }:
{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = [
      (pkgs.fcitx5-rime.override {
        rimeDataPkgs = [
          pkgs.rime-data
          inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.rime-wanxiang
          inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.rime-lmdg
        ];
      })
    ];
  };
}
```

将以下补丁合入 Fcitx5-Rime 用户数据目录（默认是 `~/.local/share/fcitx5/rime/`）的 `default.custom.yaml`，再重新部署 Rime。[万象语法模型官方发布页](https://github.com/amzxyz/RIME-LMDG/releases/tag/LTS)

```yaml
patch:
  __include: wanxiang_suggested_default:/
  schema_list:
    - schema: wanxiang
```

### Visor BootManager 集成

```sh
nix build github:wuyeyou/nix-packages#visor
```

`result/share/visor/` 包含 `visor_x64.efi`、图标、标志和默认背景。使用 NixOS systemd-boot 管理 EFI 系统分区（ESP）时，可通过 `extraFiles` 将 Visor 和自备的 `visor-boot.conf` 部署到 `EFI/visor/`。固件启动项由系统管理员设置，可继续保留 systemd-boot 作为恢复入口。

```nix
{ pkgs, inputs, ... }:
let
  visor = inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.visor;
in
{
  boot.loader.systemd-boot.extraFiles = {
    "EFI/visor/visor_x64.efi" = "${visor}/share/visor/visor_x64.efi";
    "EFI/visor/boot.conf" = ./visor-boot.conf;
  };
}
```

### HarmonyOS Sans VF 集成

`harmonyos-sans` 直接从华为下载官方归档，安装拉丁正体、拉丁斜体、简体中文、繁体中文及 Naskh 阿拉伯文五款可变字体，并保留随附许可证。

```nix
{ pkgs, inputs, ... }:
{
  fonts.packages = [
    inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.harmonyos-sans
  ];
}
```

## 自动更新

GitHub Actions 定期检查上游，构建验证通过后逐包更新本仓库。NixOS 声明式安装使用自己的 `flake.lock`。要采用新版本，在系统配置目录运行 `nix flake update nix-packages`（或使用实际输入名），审阅锁文件后重建并激活系统。

## 维护

打包、更新脚本和字体许可约束见 [维护指南](MAINTAINING.md)。

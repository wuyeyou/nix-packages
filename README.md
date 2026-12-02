# nix-packages

个人维护的公开 Nix Flake 软件包集合，供自己日常使用。软件、输入法数据和字体来自上游正式发行版或官方附件。当前只支持 `x86_64-linux`。

不同软件发布的安装包后缀，在依赖数量和维护成本上差别很大。为减少这些麻烦并保持较好的可维护性，各软件分别采用更合适的 Deb 或 AppImage，而不是统一成同一种格式。

## 可用软件

| 软件 | 上游 | Flake 包名 | 打包方式 |
| --- | --- | --- | --- |
| Cherry Studio | <https://github.com/CherryHQ/cherry-studio> | `cherry-studio` | AppImage |
| WordCraft | <https://github.com/storytold/wordcraft> | `wordcraft` | Deb |
| GridCraft | <https://github.com/storytold/gridcraft> | `gridcraft` | Deb |
| Lyrune | <https://github.com/amtoaer/lyrune> | `lyrune` | Deb |
| FreshGram | <https://github.com/Snowy-Fluffy/freshGram> | `freshgram` | AppImage |
| 万象拼音标准版 | <https://github.com/amzxyz/rime-wanxiang> | `rime-wanxiang` | 官方标准版 ZIP |
| Visor BootManager | <https://github.com/IO-ZetZor/Visor-BootManager> | `visor` | 源码构建 x86_64 EFI 程序 |
| HarmonyOS Sans VF | [华为官方设计资源](https://developer.huawei.com/consumer/cn/design/resource/) | `harmonyos-sans` | 官方 ZIP |

## 安装与使用

桌面应用示例中的 `包名` 对应上一节表格中的 Flake 包名。万象拼音、Visor 和 HarmonyOS Sans 的集成方式见下文。

### 直接运行

```bash
nix run github:wuyeyou/nix-packages#包名
```

例如：

```bash
nix run github:wuyeyou/nix-packages#cherry-studio
```

### 安装到用户 Profile

```bash
nix profile install github:wuyeyou/nix-packages#包名
```

例如：

```bash
nix profile install github:wuyeyou/nix-packages#cherry-studio
```

### NixOS Flake 声明式安装

在系统 Flake 中加入输入，并用 `specialArgs` 把 `inputs` 传给 NixOS 模块：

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

在模块中安装：

```nix
{ pkgs, inputs, ... }:
{
  environment.systemPackages = [
    inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.包名
  ];
}
```

例如，安装 Cherry Studio 时写成：

```nix
inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.cherry-studio
```

`inputs.nixpkgs.follows` 让这些软件使用系统的 Nixpkgs。不设置 `follows` 时，软件使用本仓库 `flake.lock` 锁定的 Nixpkgs。

### Fcitx5-Rime 集成

`rime-wanxiang` 将官方 `rime-wanxiang-base.zip` 解压到 `share/rime-data`，并将建议默认配置改名为 `wanxiang_suggested_default.yaml`，供用户配置按需引用。OpenCC 词典使用发行包中已编译的版本。

```nix
{ pkgs, inputs, ... }:
{
  i18n.inputMethod.fcitx5.addons = [
    (pkgs.fcitx5-rime.override {
      rimeDataPkgs = [
        pkgs.rime-data
        inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.rime-wanxiang
      ];
    })
  ];
}
```

在 `rimeDataPkgs` 中同时加入提供 `wanxiang-lts-zh-hans.gram` 的语法模型包。在用户的 `default.custom.yaml` 中通过 `__include: wanxiang_suggested_default:/` 引用建议配置，并在 `schema_list` 中启用 `wanxiang`。

### Visor BootManager 集成

```bash
nix build github:wuyeyou/nix-packages#visor
```

产物位于 `result/share/visor/`，包括上游 Makefile 默认 full profile 构建的 `visor_x64.efi`、图标、标志和默认背景。NixOS 可通过 `boot.loader.systemd-boot.extraFiles` 将这些文件和自用 `boot.conf` 一起部署到 ESP 的 `EFI/visor/`。EFI 启动项由系统管理员管理。

### HarmonyOS Sans VF 集成

`harmonyos-sans` 从华为 CDN 获取固定哈希的 ZIP，原样安装拉丁正体和斜体、简体中文、繁体中文及 Naskh 阿拉伯文五款可变字体，并保留随附许可证。字体文件由下载方直接获取。

```nix
{ pkgs, inputs, ... }:
{
  fonts.packages = [
    inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.harmonyos-sans
  ];
}
```

## 自动更新

GitHub Actions 每天北京时间 09:37 检查上游更新，也可手动运行。GitHub 软件包采用正式 Release 的 `x.y.z` 或 `vx.y.z` 标签。HarmonyOS Sans 从华为设计资源发现附件，以附件日期标示版本，按内容哈希识别同日更新。字体归档、五款可变字体和许可证通过检查后才会尝试构建。下载、文件结构或许可证异常会报告在日志中。

每个包在临时 worktree 中独立检查，日志显示所选版本、资源和结果。单包构建通过并确认只改动其定义后，Actions 单独提交并推送。某个包更新失败时继续检查其余软件包。

这些提交只更新本仓库。把本仓库用作 Flake input 时，具体提交由使用者的 `flake.lock` 锁定；需要自行运行 `nix flake update nix-packages` 才会采用新版本。

## 维护

在仓库目录中更新全部软件，或只更新其中一款：

```bash
./update --list
nix develop -c ./update
nix develop -c ./update harmonyos-sans
```

有包定义变更时才构建对应输出。失败会还原该包更新前的定义。本地更新后可用 `git diff` 审阅变更。

构建但不安装：

```bash
nix build --no-link .#cherry-studio
```

新增软件时：

1. 添加 `packages/<名称>.nix`。Deb 包使用 `dpkg` 和 `autoPatchelfHook`，AppImage 使用 `appimageTools`。
2. 在 `packages.nix` 中增加同名输出。
3. 把名称加入 `./update` 的更新清单。
4. 在上面的软件表中增加一行。

# nix-packages

本仓库维护桌面应用、输入法数据、引导器和字体的包定义。Flake 导出 `packages.x86_64-linux.<包名>`，更新工具由 `nix develop` 加载。 [包定义入口](packages.nix)

## 使用与部署

命令行可直接运行桌面应用，例如 `nix run github:wuyeyou/nix-packages#cherry-studio`。

NixOS 在自己的 Flake 中声明输入，并通过 `specialArgs` 将 `inputs` 传给模块。

```nix
inputs.personal-packages = {
  url = "github:wuyeyou/nix-packages";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

模块通过 `inputs.personal-packages.packages.x86_64-linux` 选择包。桌面应用加入 `environment.systemPackages`，`harmonyos-sans` 加入 `fonts.packages`。上例让这些包复用系统锁定的 Nixpkgs。直接使用本 Flake 时采用本仓库的 Nixpkgs 锁。

- `rime-wanxiang` 供 Fcitx5-Rime 的 `rimeDataPkgs` 使用，同时加入基础 Rime 数据和提供 `wanxiang-lts-zh-hans.gram` 的模型包。按需在 `default.custom.yaml` 中引用 `wanxiang_suggested_default:/`，并启用 `wanxiang` 方案。
- `visor` 在 `share/visor/` 提供 EFI 程序和资源，系统可通过 `boot.loader.systemd-boot.extraFiles` 把它们与自用 `boot.conf` 一同部署到 ESP。

NixOS 通过自己的 `flake.lock` 固定 `personal-packages` 提交。在系统仓库执行 `nix flake update personal-packages`，审阅锁文件差异后重建并激活。

## 维护软件包

```sh
./update --list
nix develop -c ./update cherry-studio
nix develop -c ./update
nix build --no-link .#cherry-studio
```

新增包时，在 `packages/` 编写定义，由 `packages.nix` 导出同名包。需要自动更新时，将包名加入 `update` 的清单。打包优先复用 Nixpkgs 辅助函数。使用 `autoPatchelfHook` 声明动态加载的库时，以 `lib.getLib` 选取实际库输出，确保 RUNPATH 指向正确目录。 [更新入口](update)

本地和 Actions 共用 `./update --list` 的清单。运行 `./update` 时省略包名会检查整份清单。常规包用 `nix-update` 选择 GitHub 正式 Release 的 `x.y.z` 或 `vx.y.z` 标签。定义发生变化时构建单包。失败会恢复该包原定义并继续检查其余包。日志记录选中的版本、来源和结果。本地更新后用 `git diff` 审阅，再自行提交。

## GitHub Actions

工作流每天北京时间 09:37 排程，也可手动触发。每个包在独立的临时 worktree 中检查。构建通过、差异检查通过且变更仅涉及该包定义时，自动逐包提交并推送。工作流在处理完整份清单后汇总失败包。 [工作流](.github/workflows/update.yml) · [执行脚本](.github/scripts/update.sh)

## HarmonyOS Sans VF

更新脚本从华为设计资源页发现官方 CDN 附件，以附件日期生成 `0-unstable-YYYY-MM-DD` 版本，以 ZIP 的 SHA-256 哈希识别同日变化。包定义锁定下载地址和哈希，保留 CDN 路径中的字面冒号及原查询参数。 [华为设计资源](https://developer.huawei.com/consumer/cn/design/resource/) · [字体更新脚本](.github/scripts/update-harmonyos-sans.py)

有变化时校验归档、五款可变字体和许可证哈希。校验和构建通过后，Actions 自动提交。遇到来源、归档、字体、许可证或构建异常，查看日志处理，现有定义仍保留。许可证变化时先核对新条款，再决定是否更新校验值。

官方许可要求保留原版权声明和许可证，禁止修改、单独再分发或销售字体。公开仓库保存包定义，使用方直接从华为下载。字体 ZIP、TTF 和独立字体 NAR 不得上传到公开仓库、构建产物或二进制缓存。许可原文随包安装在 `share/doc/harmonyos-sans/LICENSE-update.txt`。 [包定义](packages/harmonyos-sans.nix)

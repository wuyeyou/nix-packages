# nix-packages

面向 `x86_64-linux` 的个人 Nix Flake，维护桌面应用、输入法数据、引导器和字体的包定义。软件包通过 `packages.x86_64-linux.<包名>` 导出，更新工具由 `devShells.x86_64-linux.default` 提供。包名及对应定义见 [packages.nix](packages.nix)。

## 使用与部署

命令行可直接运行桌面应用，例如 `nix run github:wuyeyou/nix-packages#cherry-studio`。

NixOS 在自己的 Flake 中声明输入，并通过 `specialArgs` 将 `inputs` 传给模块。

```nix
inputs.personal-packages = {
  url = "github:wuyeyou/nix-packages";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

在模块中从 `inputs.personal-packages.packages.x86_64-linux` 取包。桌面应用加入 `environment.systemPackages`，`harmonyos-sans` 加入 `fonts.packages`。跟随主 `nixpkgs` 时，包使用系统的 Nixpkgs 锁定版本。独立使用时，包使用本仓库的 Nixpkgs 锁。

- `rime-wanxiang` 供 Fcitx5-Rime 的 `rimeDataPkgs` 使用，同时加入基础 Rime 数据和提供 `wanxiang-lts-zh-hans.gram` 的模型包。按需在 `default.custom.yaml` 中引用 `wanxiang_suggested_default:/`，并启用 `wanxiang` 方案。
- `visor` 在 `share/visor/` 提供 EFI 程序和资源，系统可通过 `boot.loader.systemd-boot.extraFiles` 把它们与自用 `boot.conf` 一同部署到 ESP。

自动更新提交先进入本仓库。系统从自己的 `flake.lock` 读取部署版本，在系统仓库执行 `nix flake update personal-packages`、审阅锁定差异并重建后才采用更新。

## 维护软件包

```sh
./update --list
nix develop -c ./update cherry-studio
nix develop -c ./update
nix build --no-link .#cherry-studio
```

新增软件包时，在 `packages/` 编写定义，在 `packages.nix` 导出同名包。需要自动检查更新时，把包名加入 [update](update) 的清单。构建阶段优先复用对应的 Nixpkgs 打包辅助函数。

`./update` 是本地和 GitHub Actions 共用的更新入口。不传包名时检查整个更新清单。常规包用 `nix-update` 选择 GitHub 正式 Release 的 `x.y.z` 或 `vx.y.z` 标签。日志记录选中的版本、来源和结果。定义有变化才执行单包构建，失败时恢复该包的原定义并继续处理其余包。本地检查完成后用 `git diff` 审阅候选修改，再自行提交。

## GitHub Actions

工作流每天北京时间 09:37 排程，也可以手动触发。它从 `./update --list` 读取清单，为每个包创建单独的临时 worktree。构建通过且变更仅涉及该包定义时，检查差异后逐包提交并推送。失败会在日志中标出包名，其余包继续检查。 [工作流](.github/workflows/update.yml) · [执行脚本](.github/scripts/update.sh)

## HarmonyOS Sans VF

更新脚本从华为设计资源页的内嵌数据找到官方 CDN 附件。用附件日期生成 `0-unstable-YYYY-MM-DD` 版本，以 ZIP 的 SHA-256 哈希识别同日变化。下载地址保留 CDN 路径中的字面冒号及原查询参数。 [华为设计资源](https://developer.huawei.com/consumer/cn/design/resource/) · [字体更新脚本](.github/scripts/update-harmonyos-sans.py)

有候选变化时，检查归档的完整性、五款可变字体和随附许可证的哈希，再由常规更新流程构建单包。发现附件结构、下载、字体、许可证或构建异常时，现有定义保持可用。许可证有变化时先核对新条款，再决定是否更新校验值。

官方许可禁止修改字体、独立再分发或销售字体，并要求保留原版权声明和许可证。公开仓库只存包定义，使用方从华为直接下载。字体 ZIP、TTF 及包含字体的 NAR 禁止上传到公开仓库、构建产物或二进制缓存。许可原文随包安装在 `share/doc/harmonyos-sans/LICENSE-update.txt`。 [包定义](packages/harmonyos-sans.nix)

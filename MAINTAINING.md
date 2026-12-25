# 软件包维护指南

安装、系统接入和可用软件列表见 [README.md](README.md)。

## 添加或修改软件包

1. 在 `packages/<包名>.nix` 编写定义，固定上游来源和哈希。优先使用 Nixpkgs 的打包辅助函数，例如 Deb 包的 `autoPatchelfHook` 或 AppImage 的 `appimageTools`。
2. 在 `packages.nix` 导出同名 Flake 包，并在 README 的软件表中登记。可以直接运行的应用应设置 `meta.mainProgram`。
3. 需要自动更新时，将包名加入 `update` 的清单。本地更新和 Actions 共用这份清单，可用 `./update --list` 查看。 [包定义入口](packages.nix) · [更新脚本](update)

为 `autoPatchelfHook` 声明程序动态加载的库时，用 `map lib.getLib` 从 `runtimeDependencies` 中的包选择实际库输出。这样 `RUNPATH` 会指向多输出包的库目录。 [WordCraft 包定义](packages/wordcraft.nix)

## 本地更新与构建

```sh
./update --list
nix develop -c ./update lyrune
nix develop -c ./update
nix build --no-link --no-update-lock-file --no-write-lock-file .#lyrune
```

不传包名时检查整份清单。常规包用 `nix-update` 选择 GitHub 正式发行版的 `x.y.z` 或 `vx.y.z` 标签；`astragram` 仅匹配四段式正式标签 `vX.Y.Z.W`，排除 Beta；`rime-lmdg` 使用 `^([0-9]{14})$` 匹配 `OrdChaos/RIME-LMDG.snapshot` 的十四位时间戳快照版本。定义有变更时构建对应包。某个包更新失败时恢复其原定义，再继续检查其余包。日志记录选中的版本、来源和结果。提交前用 `git diff` 审阅改动。 [更新脚本](update)

## GitHub Actions

工作流每天北京时间 09:37 排程，也可手动触发。每个包在单独的临时 worktree 中检查。构建通过后，只有改动限于本包定义且通过差异检查，工作流才会逐包提交并推送。处理完清单后汇总失败包。 [工作流](.github/workflows/update.yml) · [执行脚本](.github/scripts/update.sh)

## HarmonyOS Sans VF

字体更新脚本读取华为设计资源页的内嵌数据，定位唯一的官方 CDN 附件。附件路径中的时间戳生成 `0-unstable-YYYY-MM-DD` 版本，ZIP 的 SHA-256 用于识别同日内容变化。包定义固定附件 URL 和哈希。URL 路径中的字面冒号和原查询参数必须保留。 [华为设计资源](https://developer.huawei.com/consumer/cn/design/resource/) · [字体更新脚本](.github/scripts/update-harmonyos-sans.py)

候选附件发生变化时，脚本检查 ZIP 完整性、五款字体的家族和可变属性以及随附许可证的哈希。校验与单包构建通过后才会自动提交。发现来源、下载、文件结构、字体或许可异常时，查看日志并保留现有定义。许可证变更需核对新条款后再更新校验值。

官方许可要求保留版权声明和许可证，禁止修改字体或单独再分发、销售字体。字体 ZIP、TTF 和独立字体 NAR 不得上传到公开仓库、构建产物或二进制缓存。许可原文随包安装在 `share/doc/harmonyos-sans/LICENSE-update.txt`。 [字体包定义](packages/harmonyos-sans.nix)

## AstraGram

[包定义](packages/astragram.nix) 保留 `TelegramHelpers/TelegramWidgetHelper` 的相对路径，通过 `externalupdater.d/nix` 登记主程序绝对路径，省略内置 Updater。Wayland 启动依赖 `XKB_CONFIG_ROOT`。ZIP 不带桌面图标，品牌变更时单独更新图标的源码提交和哈希。

应用沿用 AyuGram 的桌面 ID。与 freshGram 共存时，可在首次启动前将 `~/.local/share/AstraGramDesktop/tdata/experimental_options.json` 中的 `skip-url-scheme-register` 设为 `true`，避免首次启动或升级时抢占已有协议关联。保留其他选项。

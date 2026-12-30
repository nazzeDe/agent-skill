---
name: aur-pkgbuild
description: 编写、修复或升级可提交 AUR 的 PKGBUILD，并完成干净环境构建与发布前验证。
disable-model-invocation: true
---

# AUR PKGBUILD 工作流

新建、修复或升级 AUR 包，交付实际文件和验证结果。未经用户另行授权，不执行 Git 提交/推送、AUR 上传、宿主机软件安装或服务启停。

## 完成标准

- **可提交（已验证）**：第 3 步全部通过，警告均有处置结论。
- **已修改但未验证**：任一验证失败、受阻或未执行；报告具体缺口，不宣称能在他机构建。

普通 `makepkg` 成功不等于完成。

## 1. 调研

1. 确定包目录、任务模式和目标版本；新建包还需上游地址。检查现有文件与 `git status --short`，保留用户改动。
2. 阅读当前 [PKGBUILD](https://wiki.archlinux.org/title/PKGBUILD)、[Arch package guidelines](https://wiki.archlinux.org/title/Arch_package_guidelines) 和 [AUR submission guidelines](https://wiki.archlinux.org/title/AUR_submission_guidelines)。特殊项目再读对应的 VCS、语言或非自由软件指南。
3. 检查官方仓库和 AUR，避免重复包；变体必须有实际功能或构建差异。官方仓库已有相同应用时停止新建提交。
4. 从上游确认发布物、许可证、直接依赖、构建/安装方法、测试和签名。参考一个最接近的官方包；没有时再参考维护活跃的同类 AUR 包，不照抄旧写法。

**完成判据**：名称、来源、版本、许可证、依赖、构建、测试和安装路径均有依据。

## 2. 编写

以最小改动完成 `PKGBUILD` 和必要的辅助文件：

- 固定版本优先使用上游正式发布物；预编译、VCS、split package 按各自官方指南处理。
- 下载源码使用 SHA-256 或更强校验；上游提供签名时配置签名文件和经核实的 `validpgpkeys`。校验不匹配先查原因，不直接刷新散列。
- `depends` 包含全部直接运行依赖，`makedepends`/`checkdepends` 只放额外构建/测试依赖；不重复声明 `base-devel`，不依赖传递依赖碰巧存在。
- 在 `prepare()`、`build()`、`check()`、`package()` 中各做对应阶段；引用路径变量，安装到 `${pkgdir}`，遵循 `/usr`、`/etc`、`/var` 的 Arch 布局。
- 构建不依赖宿主机文件、个人环境、未锁定下载或 AUR helper；`PKGBUILD` 内不使用 root/sudo，不写 `${pkgdir}` 之外的系统路径。
- 上游有测试就运行；失败时修复根因，不用 `--nocheck` 或空 `check()` 掩盖。
- 补丁注明原因和上游追踪地址。`.install`、补丁和构建选项例外只保留确有必要的内容。
- 上游许可证使用当前 SPDX 写法；自定义许可证安装对应文本。`.SRCINFO` 由 `PKGBUILD` 生成，不手编。

**完成判据**：每个字段、补丁和例外都有依据，构建输入不依赖某台机器的偶然状态。

## 3. 验证

在包目录执行：

```bash
makepkg --verifysource
makepkg --printsrcinfo > .SRCINFO
namcap PKGBUILD
pkgctl license check
pkgctl build --clean
```

通常让 `pkgctl` 自动识别仓库；只有确需为未进入官方仓库的新包指定构建仓库时，才追加 `--repo extra`，已有官方包不能使用该参数。也可用 `extra-x86_64-build -c` 代替 `pkgctl build --clean`。AUR 依赖按顺序构建并注入 chroot，不能靠安装到宿主机解决。

随后：

1. 对本次生成的每个 `*.pkg.tar.zst` 运行 `namcap`，并用 `pacman -Qip`、`pacman -Qlp` 审查元数据、依赖和文件清单；处理每条警告。
2. 在一次性干净 Arch 环境中，仅按声明依赖安装产物，执行符合包类型的核心功能冒烟测试。测试专用工具单独记录，不能用来掩盖缺失依赖。
3. 最终重新生成 `.SRCINFO`，运行 `pkgctl license check` 和 `git diff --check`。提交集合只保留 `PKGBUILD`、`.SRCINFO`、本地辅助文件和打包源文件许可，排除 `src/`、`pkg/`、构建产物、下载缓存及日志。

任何修改后重跑受影响的验证，最终干净构建必须使用最终文件。上游没有测试套件时明确记录；其他强制验证不可用则保持“已修改但未验证”。

**完成判据**：来源、最终干净构建、每个产物、隔离安装运行和提交文件集合均已实际检查。

## 4. 汇报

简要列出：状态、变更文件、验证命令与结果、警告处置、残余风险，以及未执行的发布操作。首次提交或规范判断存在分歧时，建议用户先寻求 AUR 社区公开审查。

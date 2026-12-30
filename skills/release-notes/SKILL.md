---
name: release-notes
description: 从两个 tag 之间的 commit 写面向用户的更新日志、定版本号，同意后打新 tag。
disable-model-invocation: true
---

# release-notes

把 commit 翻译成用户可感知的变化，产出新 tag 名和更新日志，并在用户明确同意后打 tag。

## 步骤

1. **圈区间**
   用用户给的 `<旧tag> <新tag>`；没给就取当前仓库最近 tag 到 `HEAD`；仓库里还没有 tag 就取全部历史，并说明区间是「初始..HEAD」。列出 `git log --no-merges --oneline <旧>..<新>`。
   *完成判据*：明确了唯一的 `旧tag..新tag` 区间，并列出区间内每条 commit。

2. **筛用户可感知**
   逐条看 commit message，message 说不清用户场景的再看 diff，给每个 commit 一个判定：保留 / 合并到某条 / 丢弃。
   用户可感知指用户能看到或感受到的行为变化。测试、重构、构建、依赖、文档、类型、纯内部清理丢弃；同一功能的多个 commit（含 fixup）合并成一条。
   *完成判据*：区间内每个 commit 都有判定；每条保留项都能说出用户在什么功能、做什么事时会遇到它。

3. **写条目**
   一条一句话。主语是用户用的页面、按钮、命令或数据，用产品自己显示给用户的叫法称呼它，必要时点名位置。
   写用户得到的结果：现在能做什么、什么不再出错、哪里变了。内部叫法只用来定位 diff，正文只用用户看得见的词。
   *完成判据*：每条都能让普通用户指着产品复述出来；没有任何一条在讲内部怎么实现。

4. **定版本号**
   形如 `{project}-<major>.<minor>.<patch>`。前缀用用户给的；没给就沿用仓库旧 tag 的前缀，仓库还没有 tag 就用仓库名。没有旧 tag 时版本取 `0.1.0`；之后相对旧 tag：只有修复升 patch，有新增或改进升 minor 且 patch 归零，有必须改变用法的变化升 major 且其余归零。用户给了版本就用用户的。
   *完成判据*：得到一个比旧 tag 新的 tag 名，且该名字在 `git tag` 里不存在。

5. **成稿**

   ```markdown
   ### 新增
   - ...

   ### 改进
   - ...

   ### 修复
   - ...
   ```

   标题下面直接是条目：只列变化，不写导语，不介绍版本或产品。空分类省略；只剩一个分类就不分节。没有任何用户可感知变化时只写「本版没有用户可感知的变化。」。
   *完成判据*：每条都对应第 2 步保留的一个 commit（组），没有重复，没有空分类。

6. **交确认，打 tag**
   把新 tag 名和要附加在 tag 上的更新日志正文一起发给用户，等用户明确同意。同意后执行 `git tag -a <新tag> --cleanup=verbatim -m "<更新日志正文>"`（默认指向 `HEAD`，用户指定目标就指向目标）并回报结果；`--cleanup=verbatim` 保住正文里的 `##`、`###` 标题。只打本地 tag，推送等用户另说。
   *完成判据*：用户同意前没有执行 `git tag`；同意后 `git show <新tag>` 的 message 与交付的正文一致。

## 范文

> - Added an option when creating a vault on desktop to copy settings, plugins, themes, snippets, and hotkeys from another vault.
> - Tags: Added "Rename" and "Move to…" to the tag menu in the Tags view... Both update the tag and any nested tags in every note.
> - Added `#invert` for image embeds (e.g. `![[Drawing.png#invert]]`) to invert images in dark mode so black ink on a transparent background stays readable.

照这个粒度写：每条只讲一个具体行为，提名称、提位置、提结果，不讲实现。

---
name: cli-first
description: 动手写脚本前先找现成命令——一次性任务用 CLI 和管道。当要对文件做批量替换/改名/统计、处理 JSON/CSV/YAML/HTML、下载或调 API、转图片音视频 PDF、并行跑命令、查 git 历史和磁盘占用时使用；用户说「别写脚本」「one-liner」时也使用。
---

# CLI first

一次性任务优先用现成 CLI。脚本要写、要调、要等输出，三轮往返的 token 比一条管道多一个量级。要进仓库、要被复用或被测试的代码才写脚本——那是交付物，不是浪费。

参数拿不准就 `tldr <tool>` 或 `--help`；工具没装先问一句装不装，不静默 `pip`/`brew`。需要状态和分支超过两三步，再写脚本。

| 当…时 | 用 | 例 |
|---|---|---|
| 按内容找 | rg | `rg -n 'TODO' --type py` |
| 按名字/后缀/大小找 | fd | `fd -e log -S +10M` |
| 全项目文本替换 | sd | `sd 'old' 'new' **/*.md` |
| 批量改名 | rename | `fd -e jpeg -x rename 's/jpeg$/jpg/' {}` |
| 对每个文件跑命令、并行 | fd -x / xargs -P | `fd -e png -x magick {} -resize 50% {.}_s.png` |
| 排序去重计数 | sort+uniq | `sort f \| uniq -c \| sort -rn \| head` |
| 按列过滤聚合 | awk | `awk -F, '$3>10 {s+=$2} END{print s}' f.csv` |
| 取/改 JSON | jq | `jq -r '.items[].name' f.json` |
| 校验或格式化 JSON | jq | `jq empty f.json`；`jq -S .` |
| 查 CSV/Parquet/JSON（写 SQL） | duckdb | `duckdb -c "select a,count(*) from 'f.csv' group by 1"` |
| CSV ↔ JSON | duckdb / jq | `jq -r '.[] \| [.a,.b] \| @csv'` |
| 取 YAML/TOML 值 | yq / dasel | `yq '.a.b' f.yaml` |
| 从 HTML 抽元素 | pup | `pup 'a attr{href}'` |
| 下载、断点续传、批量 | aria2c | `aria2c -x16 -c -i urls.txt -j4` |
| 调 API、看状态码/头 | curl | `curl -fsS -D- -o/dev/null URL` |
| 读网页正文 | pandoc | `pandoc -f html -t gfm URL` |
| 缩放、转格式、压图、批量 | magick | `magick in.png -resize 1200x -quality 82 out.webp` |
| 音视频转码/裁剪/抽帧 | ffmpeg | `ffmpeg -i in.mp4 -vf scale=1280:-1 -crf 28 out.mp4` |
| 抽 PDF 文字 | pdftotext | `pdftotext -layout in.pdf -` |
| 合并拆分 PDF | qpdf | `qpdf --split-pages in.pdf out.pdf` |
| 文档互转 md/docx/html/epub | pandoc | `pandoc -f docx -t gfm in.docx -o out.md` |
| 图片/PDF 转文字 | tesseract | `tesseract f.png - -l chi_sim` |
| 解压任意归档 | 7z | `7z x a.zip` |
| 找大目录/大文件 | du+sort | `du -ah \| sort -rh \| head` |
| 找重复文件 | fdupes | `fdupes -r .` |
| 查端口占用 | ss | `ss -tulpn \| rg :3000` |
| 比谁快 | hyperfine | `hyperfine 'rg x' 'grep -r x .'` |
| 数代码行数 | tokei | `tokei` |
| 校验和 | sha256sum | `sha256sum -c sums.txt` |
| 目录同步备份 | rsync | `rsync -av --delete src/ dst/` |
| 哪个 commit 引入/删了某串 | git log -S | `git log -S'foo' --oneline` |
| 某段代码的历史 | git log -L | `git log -L 10,40:src/a.ts` |
| 谁改的这行 | git blame -L | `git blame -L 10,20 f` |
| 日期计算、时间戳 | date | `date -d '-7 days' +%F` |
| 带单位换算 | qalc | `qalc '3 GiB / 1.5 Mbps'` |
| 看证书有效期 | openssl | `openssl s_client -connect h:443 </dev/null \| openssl x509 -noout -dates` |

# Release preflight / 发布前复核

Date / 日期: 2026-12-06. These checks were run for the local release candidate. / 以下为本地候选版本的实际检查，未上传或发布。

| Check / 检查 | Observed result / 实测结果 |
|:--|:--|
| Windows Node.js v24.16.0: `node scripts/reproduce.mjs check`; independent `verify-local.ps1` | All 17 original certificate packages matched SHA-256 and exact lengths (670,328,249 bytes total). The manifest and original aggregate log both matched pinned hashes. / 17 包及清单、日志全数匹配。 |
| Windows Node: `node scripts/reproduce.mjs small` | `PORTABLE_SIDECARS_OK`: short baseline enumeration 1,366 placements, all-cut and strict 64-cycle packing optimum seven, thresholds 88/96, and prescribed extension at all 4,096 placements. / 本地重跑圆环、铺砌和指定尺扩展。 |
| Original archives compared on Windows | The Lean baseline's 37 files match its original archive; all 17 members of the span-46 package, six circular extension items and four audit-kit files matched the extracted repository bytes. / 历史证据逐文件比对通过。 |
| Lean 4.14.0, `--trust=0` | Four new construction theorems verified from source on Windows. The original main theorem reran on Linux and Windows with source-matched, previously built dependencies. See [actual axiom transcript](../formal/local-verification.log) and [scope and commands](lean-verification.md). / 本轮重验主模块，不冒称全部依赖从零重编。 |
| Linux, Debian g++ 14.2.0, C++20 with `-O3` | Rebuilt both linear verifiers, audited spans 37–46 using the archived text witnesses, then checked SHA-256 and extracted and audited the 17 packages one at a time for spans 47–63. Each per-span output matched its original audit log byte-for-byte; 32,278,224 placements, zero missing. See [actual replay log](release-cpp-replay.log). / 云端从发布压缩包重跑独立核验，无遗漏。 |
| Offline publication readiness / 离线发布准备 | Both Markdown reports parse with Pandoc. Current MiKTeX lacks packages required by the PDF build, so the complete Markdown sources are canonical. Large bundles remain Git-ignored. / 当前 TeX 缺包，交付完整 Markdown 源文件；大包不入 Git。 |

The command `node scripts/reproduce.mjs replay` combines these checks and uses a clean temporary Lean build. The release preparation ran its constituent verification steps as described above; it did not run the combined command from an empty Lean build cache this time. The historical clean build is retained in the baseline logs. The mathematical assessment of the general lower bound is in the reports and the written audit, not a software success marker.

完整一键入口会从空 Lean 临时目录开始；本次按上表分别实跑各层，没有把复核缓存的主模块当作新一轮全量清洁编译。本次核验在公开发布前完成。署名和许可分别以顶层 README、LICENSE 与 LICENSE-DATA 为准。正式操作见 [发布指南](release.md)。

## PDF from a complete TeX installation / 在完整 TeX 环境中生成 PDF

From this directory, install no packages implicitly during an audit. With Pandoc, a working XeLaTeX installation and a CJK font, use for example:

~~~sh
pandoc report.en.md --standalone --toc --pdf-engine=xelatex -o report.en.pdf
pandoc report.zh.md --standalone --toc --pdf-engine=xelatex -V CJKmainfont="Noto Serif CJK SC" -o report.zh.pdf
~~~

If your font has a different name, use that installed name. Check printed mathematical symbols and CJK fonts before publication. / 字体按本机调整，发布前检查数学符号及中日韩字符显示。

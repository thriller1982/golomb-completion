# Reproduce, package, and publish / 复现、打包与发布

**Status / 状态:** Local preparation only. No GitHub release, Zenodo deposit, tag, or DOI is implied by these instructions. / 当前仅做好本地发布准备；本文不代表已创建 GitHub Release、Zenodo 记录、标签或 DOI。

## Reader workflow / 读者复现

Use the source archive or clone for one exact Git tag, and download the **17 individual** `golomb-span-47.tar.gz` through `golomb-span-63.tar.gz` assets into a directory outside the source tree. No Git LFS is needed. The tag contains the verifiers, baseline and early certificates; the release attachments contain the later certificates, 670,328,249 bytes in total. The [manifest](../research/2026-12-06/round-2/final-linear/golomb-final-manifest.json) gives the expected byte length and SHA-256 for each.

从同一个明确的 Git 标签取源码，把跨度 47–63 的 17 个原始压缩包全部下载到源码树之外的同一目录。不需要 Git LFS。源码标签含复核器、Lean 基线和早期证书；后期证书作为附件单独分发。清单给出每个文件的字节数和 SHA-256。

Integrity on Windows, Linux or macOS / 校验字节完整性（Windows、Linux 或 macOS）：

~~~sh
node scripts/reproduce.mjs check --assets /path/to/assets
~~~

Omit `--assets` if the archives are in `research/2026-12-06/round-2/final-linear/certificates/`. This checks bytes, not whether the mathematical witnesses are valid. It also checks the pinned manifest and aggregate-audit log and reconciles their statistics. It never downloads anything.

如果附件已放入上述 `certificates/` 目录，可省略 `--assets`。该命令只检查文件、清单与已保存日志的一致性，不重证数学结论，也不会自行下载。

One-command replay / 一键复核（Linux / WSL2）：

~~~sh
node scripts/reproduce.mjs replay --assets /path/to/assets
~~~

Requirements: Node.js 20+, Linux or WSL2, Bash, GNU `tar`, `flock` (util-linux), Lean **4.14.0** available via the `lean` command (e.g. Elan with the included pin), and a C++20 compiler (`g++` by default, or set `CXX` to a compiler executable). Lean starts from a clean scratch copy with one worker and the historical verifier's 8 GiB compiler cap; allow **at least 12 GiB available memory** for a clean run. Keep both the source and scratch on a normal Linux filesystem; there is no need to unpack all certificates together. Set `TMPDIR` if necessary and allow **at least 2 GiB free scratch space** beyond the archives. Do not start multiple full verifications simultaneously. In WSL2, use the Linux filesystem rather than `/mnt/c` for the working copy.

前置环境：Node.js 20+、Linux 或 WSL2、Bash、GNU `tar`、`flock`（util-linux）、可通过 `lean` 调用的 Lean **4.14.0**、C++20 编译器（默认 `g++`，也可用 `CXX` 指定可执行文件）。Lean 基线在无旧缓存的临时源码副本里从零构建，按历史脚本使用单进程、8 GiB 编译器限额；从零开始复核建议至少预留 **12 GiB 可用内存**。压缩包之外另留 **2 GiB 以上临时磁盘**；每次只展开一个跨度。机器内存不足时不要并行运行复核；用 WSL2 时建议把工作副本放在 Linux 文件系统。

The expected final line is `FULL_RELEASE_REPLAY_OK 32279590 placements`. Before printing it, the script checks the hashes, reruns the Lean kernel baseline including its printed axiom list, reruns the four explicit constructions in [Witnesses.lean](../formal/Witnesses.lean) (each reports exactly propext and Quot.sound), checks the `H(7,8)=56` construction, runs the independent C++ verifiers for spans 37–46 and 47–63, and reruns the separate Node sidecars for circular packing, the two translational-tiling thresholds, and optimal prescribed-ruler extension. It does **not** rerun search and does **not** turn the hand proof into a Lean theorem. Retain the output from your own run when reviewing.

最终成功标记为上述 `FULL_RELEASE_REPLAY_OK`。它先核对附件，再重跑 Lean 基线和公理报告、[Witnesses.lean](../formal/Witnesses.lean) 中的四个显式构造（均只报告 propext 与 Quot.sound）、`H(7,8)=56` 的构造核验、跨度 37–63 的独立 C++ 证书核验，以及圆环堆积、两种平移铺满门槛和指定尺扩展的独立 Node 检查。无需重跑搜索；人写证明仍须阅读，不属于 Lean 形式化证明。建议保留本次复核输出。

Portable sidecars only, without downloading the big archives / 无大附件时可重跑便携的有限检查：

~~~sh
node scripts/reproduce.mjs small
~~~

The `small` mode checks the 1,366 short-ruler placements independently and reruns the circular computational checks. It is not a Lean kernel rerun or a full-interval proof replay. / 此模式独立复核短尺的 1,366 个摆放及圆环计算，但不重跑 Lean 内核，也不是全区间证书复核。

If you have the **five original outer tar files** instead, place them in a single directory and run:

~~~sh
node scripts/reproduce.mjs import --assets /path/to/outer-bundles
node scripts/reproduce.mjs replay
~~~

The `import` mode checks the fixed outer hashes and exact permitted members, then checks all inner files before installation. It also accepts the 17 direct attachments. It rejects an existing inner archive if its bytes disagree. / 如果手头是五个原始外层 tar，也可以用上述命令导入；脚本核验外层哈希、成员清单、所有内层哈希后才安装，不会替换不匹配的已有文件。

## Maintainer workflow / 维护者发布步骤

1. **Prepare offline / 离线准备.** Review authorship, any code/data/text licenses, and the intended visibility. Remove credentials, private paths or unneeded recordings from the to-be-public tracked files. Confirm the inner certificate files remain ignored and are not already tracked. An ignore rule does not remove a previously tracked asset. Commit only the sources, documentation, small fixtures and logs, and the manifest after review. / 公开前核实人员署名、代码/数据/文字许可证、可见范围；检查待发布文件无凭据和私人信息，确认大证书不在 Git 跟踪列表中。
2. **Stage assets outside the repository / 在仓库外暂存附件.** With all certificates present, run the command below. It creates a new directory containing 17 unmodified original archives, plus the manifest and saved aggregate log; the copies are checked again. Do not gzip or regenerate the inner files, since this would change the archived bytes and their digests. / 命令建立新的暂存目录，原字节复制 17 个证书及清单、日志，并再次校验；不要重压缩证书。
3. **Test a fresh export / 验证干净源码快照.** Compare against the intended tag/commit, extract a source-only archive without local build caches, and run the one-command replay against the staging directory. In release notes report exact command, compiler/Lean/Node versions, date, and actual outcome, not only the expected markers. / 用对应版本的干净源码快照对发布附件复核，并记录环境及实际结果，不把期望标记当日志。
4. **GitHub Releases, after separate approval / GitHub Releases，另行核准后.** Create the versioned release from the reviewed tag, initially as a draft. Attach all staged files as release assets, not as Git objects. Keep the GitHub-generated source archive distinct from these proof-data attachments. Round-trip download and verify all assets before relying on them (the 17 certificate files are each below GitHub's 2 GiB asset limit). See [About releases](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases) and [Managing releases](https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository). / 先对同一标签创建发布草稿，再逐件上传发布附件，和自动生成的源码压缩包区分；上线后从公开页面下载并复核。
5. **Zenodo, after separate approval / Zenodo，另行核准后.** Prefer a manual deposit of the exact source-tag archive plus the staged manifest, log and 17 assets; this makes the certificate files present in the archival record itself rather than assuming that a GitHub integration collected attachments. Include the version, creators, licenses, and relationship to the GitHub tag. Reserve a DOI only if needed before publication, and use the actual version DOI in the final citation. If using the GitHub integration for the software record, inspect its actual archived contents and create a linked data deposit if the 17 assets are absent. Later byte changes warrant a new version, not silent replacement. See Zenodo's [upload workflow](https://help.zenodo.org/docs/deposit/create-new-upload/), [DOI reservation](https://help.zenodo.org/docs/deposit/describe-records/reserve-doi/), and [versioning](https://help.zenodo.org/docs/deposit/manage-versions/). / 建议手动存档同一标签的源码、17 个证书及清单、日志；如自动集成未包含附件，应补齐关联的数据记录。正式引用使用真实的版本 DOI。

~~~sh
node scripts/reproduce.mjs package --output /path/to/new/release-assets
node scripts/reproduce.mjs check --assets /path/to/new/release-assets
~~~

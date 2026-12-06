# Lean 4.14.0 verification / Lean 4.14.0 内核复核

## What the kernel verifies / 内核证明的范围

- **Completion through span 36.** The preserved baseline is [research/2026-12-06/lean-baseline](../research/2026-12-06/lean-baseline/README-kernel.md), not the legacy top-level `Golomb.lean`. Its theorem [`Golomb.short_ruler_completion`](../research/2026-12-06/lean-baseline/Golomb.lean) quantifies over each sorted eight-mark ruler normalized to start at zero, with span at most 36, and every translation fitting in `[0,63]`. The separate JavaScript check counts 48 normalized shapes and 1,366 actual placements. The verified Lean coverage and certificate-bank modules use definitional reduction; they are not generated native checks.
- **Small exact constructions.** [`formal/Witnesses.lean`](../formal/Witnesses.lean) checks a partition of `[0,55]` into seven ordinary rulers, a 64-point partition with seven folded rulers and one ordinary but non-folded ruler, and translational tilings of the 88-point folded and 96-point strict circles. For the last two it checks the underlying ruler, number of translates and exact cover by the listed offsets. The 64-point data comes from line 63 of [the first orbit template file](../research/2026-12-06/round-2/circular/exact-0-0.txt). The other witnesses come from [the 56-point log](../research/2026-12-06/span-46/H78-witness.log), [the 88-point log](../research/2026-12-06/span-46/tile-eight.log), and [the 96-point log](../research/2026-12-06/span-46/tile-eight-strict.log).
- **Not formalized.** All placements of spans 37–63, the circular exclusions and orbit classifications, and the general lower bound for translational tilings are outside this Lean boundary. The 88/96 files check the exhibited tilings, not the nonexistence of smaller tilings. Likewise, the 64-point witness alone does not establish optimality or arbitrary prescribed-seed extension.

**中文版。** 正式 Lean 基线是上面链接的研究目录，不是历史顶层 `Golomb.lean`。它证明所有跨度不超过 36 的合法摆放可补全；独立 JavaScript 核验统计为 48 个归一化形状、1,366 个摆放。新文件仅验证若干可直接检查的构造：56 点上七把普通尺；64 点上七把折叠距离互异的尺和一把普通但非折叠尺；88 点折叠尺平移铺满和 96 点严格有向差尺平移铺满。跨度 37–63、圆环的不可能性和轨道分类，以及平移铺砌的一般下界均不属于 Lean 证明范围。公开内核重放不依赖任何旧二进制缓存。

## Fresh replay / 从源代码重放

Use Lean **4.14.0** (commit `410fab728470`). The small checks require only the Lean standard library and work on Windows/Linux:

```sh
lean -j 1 -M 1024 --trust=0 -DwarningAsError=true formal/Witnesses.lean
```

For the old baseline, on Linux or WSL with the pinned Lean, Bash, Node.js and `flock`, use a fresh checkout with no pre-existing `.proof-build` under the baseline directory:

```sh
bash research/2026-12-06/lean-baseline/verify-linux.sh
```

The baseline runner uses one Lean worker, an 8 GiB Lean memory limit, and a 10 GiB process virtual-address cap. The historical Linux replay rebuilt modules; the coverage sidecar built some coverage modules used by the final main script. Expect tens of minutes for a fresh replay. There is no need to run the historical top-level Lake experiment.

小构造只依赖 Lean 标准库，在仓库根目录运行第一条命令。完整基线请在 Linux/WSL 的干净副本中执行第二条命令，勿复用未知来源的 `.olean`；预计数十分钟，请留出足够内存。原始基线及其复现脚本未改动。

## Recorded checks / 已执行的检查

See the [Windows replay and axiom transcript](../formal/local-verification.log) and the original [kernel log](../research/2026-12-06/lean-baseline/kernel-home-run.log) and [coverage-sidecar log](../research/2026-12-06/lean-baseline/coverage-sidecar.log).

- The four new theorems use kernel evaluation via `decide`, not `native_decide`, and report only `[propext, Quot.sound]` via `#print axioms`.
- All 37 local files in the original baseline archive were byte-identical to their archived counterparts. The archive SHA-256 matched on Windows and the Linux host.
- The release recheck replayed the baseline's main `Golomb.lean` twice, on Linux and Windows, with `--trust=0` and the already-built dependencies from the earlier successful Linux run. The Lean source files on the Linux cache host were byte-compared against the archived source before the replay. The cache-only recheck is **not** a new clean rebuild of all imports; no archive of compiled modules is required for public replay. Both runs reported only `[propext, Classical.choice, Quot.sound]`. The independent baseline enumeration also reran on Windows.

本轮在 Windows 重新运行四个小构造和独立基线枚举，并核对归档中 37 个文件。基线主模块在 Linux 与 Windows 均重跑 `--trust=0`，使用了来源已核对的历史依赖缓存，不把这次检查冒称为从零重编全部依赖。公理输出分别见原始日志与本轮记录。

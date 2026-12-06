# Golomb 尺补全：全区间核验

在整数区间 `0,…,63` 上，任意指定一把 8 点 Golomb 尺，都可与另外七把互不相交的 8 点 Golomb 尺一起划分整个区间。

| 跨度 | 已核验摆放 | 核验方式 |
|---|---:|---|
| ≤36 | 1,366 | Lean 内核复核 |
| 37–46 | 796,922 | 独立 C++ 证书核验 |
| 47–63 | 31,481,302 | 独立 C++ 证书核验 |
| **全部** | **32,279,590** | **无遗漏** |

`golomb-final-independent-audit.log` 记录了 37–63 的汇总复核：32,278,224 个摆放，未覆盖数为 0。累加 Lean 基线 1,366 个。复核程序重新枚举合法输入，并直接检查每把尺的 28 个正差互不相同、每个分割由八把互不相交的 8 点尺组成，且并集为整个区间。证书按平移窗口存储，输入枚举只在计算摆放数时利用镜像对称。不是全范围 Lean 形式化证明。

- Windows：在此目录执行 `pwsh -File verify-local.ps1`，核对 17 个归档的大小和 SHA-256。只读压缩包，不运行枚举。
- Linux / WSL：`bash verify-linux.sh` 逐跨度重跑独立核验。每次只展开一个跨度。Lean 基线按 [内核复核说明](../../lean-baseline/README-kernel.md) 运行。
- 证书在 `certificates/golomb-span-47.tar.gz` 至 `certificates/golomb-span-63.tar.gz`；`golomb-final-manifest.json` 给出对应统计与哈希。先前跨度的证书位于 [span-46](../../span-46/README-repro.md)。

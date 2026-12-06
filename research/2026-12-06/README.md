# Golomb 尺研究归档（2026-12-06）

| 材料 | 内容 |
| --- | --- |
| [研究记录.md](研究记录.md) | 结果、证明思路、构造、边界及文献 |
| [lean-baseline/](lean-baseline/README-kernel.md) | 跨度 ≤36 的 Lean 4.14 内核验证源码及原核验日志（1,366 个摆放；无 native_decide） |
| [span-46/](span-46/README-repro.md) | 跨度 37–46 的计算机辅助证明：796,922 个摆放、111,802 条证书；含 C++20 核验器及云端日志 |
| [audit-circular.mjs](audit-circular.mjs)、[audit-tiling.mjs](audit-tiling.mjs) | 圆环装填与平移铺砌的独立 Node.js 核验 |

第一轮累计至跨度 46 的 798,288 个摆放。第二轮已完成跨度 47–63，全区间共 32,279,590 个摆放通过核验；见 [最终证书与复核](round-2/final-linear/README.md) 及 [统一技术报告](../../docs/report.zh.md)。跨度 37–63 为计算机辅助证明，不是 Lean 内核证明。

## 复算

- Lean ≤36：进入 lean-baseline/，依 [基线说明](lean-baseline/README-kernel.md) 在 Linux 上运行 `bash verify-linux.sh`。这是独立 Lean 项目，与仓库根目录旧版分开。
- 直线 37–46：在 span-46/ 中运行 `g++ -std=c++20 -O3 audit-windows.cpp -o audit-windows`，然后运行 `./audit-windows 46 cert-38.txt cert-hall-39-46.txt`。成功时输出 `FULL_WINDOW_AUDIT_OK`。无须重跑搜索。
- 圆环结论：在本目录中运行 `node audit-circular.mjs` 和 `node audit-tiling.mjs`。如需另一实现，见 [C++ 复算说明](span-46/README-repro.md)。

## 原始归档校验

解包前校验了两个原压缩包；源压缩包仍保留在仓库外，仓库内只放解包后的材料。

- `golomb-kernel-verified-20261206.tar.gz`: `2e37ad2889049a806d75a05f09b7e624018a973e4c27b3e661bcf0e0559875e3`
- `golomb-research-through46.tar.gz`: `22927d381b8fc4244ed6314bcc870ce656e071ae0a93cabdf911a73980f7768d`

## 后续研究

[第二轮：直线补全扩展与最优全切口补全](round-2/README.md)

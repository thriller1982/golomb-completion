# Golomb ruler completion / Golomb 尺补全

**32,279,590 个合法摆放全区间核验通过。** 在整数板 0–63 上，任意预先指定的八点 Golomb 尺都可扩成覆盖全板的八尺划分。

**All 32,279,590 legal placements are covered.** Every prescribed eight-mark Golomb ruler on the board 0–63 extends to a partition into eight such rulers. This is the fixed-interval (7,8) case of [Xiu–Fan–Liang, Conjecture 4](https://arxiv.org/pdf/1405.4535), not the general conjecture over arbitrary sets or parameters.

[中文技术报告](docs/report.zh.md) · [English technical report](docs/report.en.md) · [文献与优先权 / Literature](docs/literature.md) · [复现与发布 / Reproduction and release](docs/release.md)

| 结果 / Result | 证据层级 / Verification |
|:--|:--|
| 直线跨度 ≤36，1,366 个摆放 / Line, spans ≤36 | Lean 4.14.0 纯内核；另有独立 JS 核验 / Lean kernel and independent JS |
| 直线跨度 37–63，32,278,224 个摆放 / Line, spans 37–63 | 独立于搜索的 C++ 证书核验 / C++ certificate audit independent of search |
| 64 点圆环最多 7 把（全切口与严格版）；任意指定全切口尺可补成含 7 把全切口的直线划分 / Maximum seven on the 64-cycle and optimal prescribed-ruler extension | 仿射分类、精确覆盖与显式模板核验 / Affine classification, exact cover, explicit witnesses |
| 单一尺形平移铺砌的最小阶数 88（全切口）与 96（严格） / Minimum cyclic tiling orders | 有限下界核验与显式构造 / Finite exclusion and explicit constructions |
| m≥3 时至少需 m+1 个平移副本 / Universal translate lower bound | 手写证明 / Hand proof |

全切口允许一个反极点对，严格模 Golomb 尺要求有向非零差全部不同。These notions differ on even cycles. Published modular rulers imply the two upper bounds; see the literature review for exact overlap. No priority claim is made.

## 复核 / Reproduce

From the repository root, with Node.js:

```sh
node scripts/reproduce.mjs check
node scripts/reproduce.mjs replay --assets /path/to/verified-release-assets
```

The first command checks local evidence integrity (it does not reprove the mathematics). The second replays verification on Linux with the published prerequisites; see [command modes, limits and release packaging](docs/release.md). With all 17 compressed archives already in the historical certificate directory, the local data may be used directly, as detailed in that guide. The large files stay outside Git; use release assets plus the pinned manifest. One can verify witnesses without repeating the searches. No release URL or DOI has been minted in this local checkout.

## 可审计材料 / Evidence map

[本地发布前实测 / Recorded preflight](docs/preflight.md)

- [Trusted Lean baseline](research/2026-12-06/lean-baseline/README-kernel.md) · [Lean 4.14.0 verification and finite witnesses](docs/lean-verification.md).
- [Straight-board evidence through span 46](research/2026-12-06/span-46/README-repro.md) · [Full interval log and final manifest](research/2026-12-06/round-2/final-linear/README.md).
- [Circular evidence and the two affine orbits](research/2026-12-06/round-2/README.md) · [Mathematical and checker audit](docs/technical-audit.md).
- [Historical archive](research/2026-12-06/README.md) · [Legacy repository-root Lean implementation](docs/legacy-root.md). The root Lean files are kept for reproducibility; they are not the trusted kernel baseline cited above.

The two reports give the same statements and evidence boundaries. Hashes establish byte identity, not proof validity. The repository is prepared **locally**, with no remote publication implied.

## 署名与许可 / Attribution and licensing

Author and maintainer / 作者与维护者：[thriller1982](https://github.com/thriller1982)。代码：[MIT](LICENSE)。报告、文档和证书数据：[CC BY 4.0](LICENSE-DATA)。Citation metadata: [CITATION.cff](CITATION.cff).

## How to cite

**thriller1982** ([ORCID 0009-0005-9968-512X](https://orcid.org/0009-0005-9968-512X)). Cite the archived version via [DOI 10.5281/zenodo.24887855](https://doi.org/10.5281/zenodo.24887855) or use [CITATION.cff](CITATION.cff).

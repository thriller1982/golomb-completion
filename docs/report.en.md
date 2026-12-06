---
title: "Completion and translational tiling of Golomb rulers"
subtitle: "The 64-point (7, 8) instance, all-cut packing, and square-order obstructions"
lang: en
---

[中文](report.zh.md) · [Verification and release](release.md) · [Literature and priority](literature.md) · [Technical audit](technical-audit.md)

## Abstract

Every eight-mark Golomb ruler prescribed in the interval 0–63 extends to a partition of the interval into eight eight-mark rulers. The proof covers all 32,279,590 placements, with a Lean kernel proof for spans at most 36 and direct certificate checks for the rest. On the cyclic group of order 64, at most seven pairwise disjoint eight-mark rulers can be valid at every linear cut; seven are possible even if all are required to have distinct directed differences. Every prescribed all-cut ruler can be included in a partition at a fixed cut with exactly seven all-cut parts. Tiling a cycle with translates of a single eight-mark ruler first becomes possible at order 88 for all-cut rulers, and 96 for strict modular rulers. Finally, a hand proof shows that for every m ≥ 3, an m-mark all-cut ruler needs at least m+1 translates in any exact cyclic tiling.

## 1. Definitions and scope

A line ruler is a finite integer set whose positive pairwise differences are distinct. Its span is its maximum minus its minimum. A normalized ruler has minimum zero. Here a placement specifies the entire subset of the fixed board, not an orbit; reflected normalized shapes count separately unless they coincide.

In the cyclic group ℤ/Nℤ, write δ(e) = min(r,N−r) for the folded distance of an unordered pair e, with r its positive directed modular difference in either orientation. A set is **all-cut** if every cut between consecutive residues, followed by linearization, makes it a line ruler. A **strict modular ruler** has distinct nonzero ordered differences. Strictness is equivalent to being all-cut and having no antipodal pair. In particular, the all-cut definition permits one antipodal pair when N is even.

To see the equivalence with distinct folded distances, fix a pair with folded distance d < N/2. Its line distance is N−d precisely for cuts on its short arc, whose d edges are well-defined, and d elsewhere. If two pairs share d, they agree outside the union of their short arcs, which has size at most 2d < N. For d = N/2 they agree at every cut. Pairs with different folded distances cannot agree at any cut. This proves both directions.

## 2. Completion on the fixed 64-point line

**Theorem 1.** If A ⊆ {0,…,63} is any eight-mark line ruler, its complement is a disjoint union of seven eight-mark line rulers.

In [Xiu–Fan–Liang (2014), Conjecture 4 and §IV.D](https://arxiv.org/pdf/1405.4535), this is precisely the (I,J) = (7,8) assertion, translated from one-based coordinates and using H(7,8)=56. A partition of 0–55 into seven rulers is checked by [H78-witness.cpp](../research/2026-12-06/span-46/H78-witness.cpp); fewer than 56 points cannot contain seven disjoint eight-element sets. The assertion is about a fixed interval after prescribing one ruler; it does not prove the conjecture for other parameters or the conjecture for arbitrary sets of size H(I,J). See the [2024 restatement, §2.2](https://arxiv.org/pdf/2409.14409).

| Span | Normalized shapes | Board placements | Evidence |
|:--|--:|--:|:--|
| ≤36 | 48 | 1,366 | Lean 4.14.0 kernel and independent JS coverage |
| 37–46 | 40,814 | 796,922 | C++ certificate audit |
| 47–63 | 7,026,056 | 31,481,302 | C++ certificate audit |
| **Total** | **7,066,918** | **32,279,590** | **No uncovered placement** |

**Certificate semantics.** A text row gives a normalized hexadecimal 64-bit seed mask, a decimal start t and length ℓ, then seven hexadecimal witness masks. Bit x means the point x. The initial seed is the mask shifted left by t. For each j = 0,…,ℓ−1 all eight rows are rotated by j modulo 64. The checker verifies row sizes, disjointness and union, and recomputes all 28 ordinary positive differences in each rotated row at the fixed board cut. It admits a window only when the prescribed seed does not wrap: 0 ≤ t and t+ℓ−1 ≤ 63−d, where d is the seed span. The generator's locality and short-arc filters are not used in that check.

**Coverage.** Every legal input normalizes to one of the checked eight-point subsets containing 0. For a normalized ruler R of span d, reflection on the board sends R+t to (d−R)+(63−d−t). Thus it is enough to store all start positions for the smaller bit mask of R and d−R. The auditor independently enumerates the inputs and checks that every allowed start has a witnessed bit; the denominator counts both reflected shapes as appropriate and weights each shape by 64−d. No search failure is treated as an impossibility proof. The combined 37–63 run reports 553,270,671 candidate subsets visited, 14,625,875 certificate records and zero holes. A certificate record may cover several placements, and windows may overlap. The validated 37–63 placement count is 32,278,224, to which the audited Lean baseline contributes 1,366.

The trusted [Lean baseline](../research/2026-12-06/lean-baseline/README-kernel.md) is not the legacy Lean implementation at the repository root. See its source and axiom log; it uses kernel checking, not the legacy implementation's native reduction. Beyond span 36, the proof relies on the stated combinatorial reductions, C++ checkers and explicit certificates, not Lean.

## 3. Packing on the 64-cycle and prescribed-ruler extension

**Theorem 2.** The maximum number of disjoint eight-mark all-cut rulers on the 64-cycle is seven. The same maximum holds for strict modular rulers.

The enumeration finds 4,096 all-cut rulers, 512 containing 0. Their two disjoint affine orbits under x ↦ ux+t, u odd, each have size 2,048. Representatives are {0,4,5,17,19,25,28,35} and {0,1,5,11,13,20,34,37}. The first orbit is strict, the second has an antipodal pair. The first representative already appears in [Buratti–Stinson’s table of modular Golomb rulers](https://arxiv.org/abs/2007.01908). An affine map permutes folded difference classes and preserves disjointness. To rule out eight, fix one ruler of a hypothetical exact cover and reduce it to one of the representatives. An exact-cover search then chooses an uncovered point and branches on every admissible ruler containing that point; every exact cover must take one such branch. Both normalized cases exhaust without a solution. Explicit seven-row witnesses, including a strict witness, are checked by [the Node auditor](../research/2026-12-06/audit-circular.mjs). The [C++ circular audit](../research/2026-12-06/span-46/audit-circular.cpp) separately reproduces the all-cut upper bound.

**Theorem 3.** For any prescribed all-cut eight-mark ruler, at a fixed linear cut there is a partition into eight line rulers containing it, with exactly seven all-cut parts.

The 65 and 69 templates for the two affine representatives have seven all-cut rows and one remaining row. Under each of the 2,048 affine maps in each orbit, at least one template's last row passes a direct line-distance test at the fixed cut. The [template auditor](../research/2026-12-06/round-2/audit-circular-extension.mjs) recomputes this for all maps and checks each template. Theorem 2 excludes eight all-cut parts. This is not a claim that the same partition works at every cut or that an arbitrary ordinary line ruler is included in such a seven-all-cut partition.

## 4. Exact translational tiling thresholds

**Theorem 4.** For eight marks, the least cyclic order allowing an exact tiling by translates of one ruler is 88 (all-cut) and 96 (strict). Here the translations need not be a subgroup in the lower-bound search.

Let A and B be the ruler and offset set with |A||B|=N. The sum map is bijective iff the nonzero folded difference sets of A and B are disjoint: a repeated sum rearranges to a shared nonzero directed difference, and the two orientations make folded equality equivalent to some directed equality. Normalize both sets to contain 0 by independent translations, which preserve the tiling property. For each allowed A, admissible nonzero members of B are the residues whose difference to 0 is not used by A; connect two vertices iff their difference is also allowed. A tiling corresponds exactly to a clique of size N/8−1. One may cache by the difference set of A, as it alone determines the graph. Theorem 5 eliminates all orders at most 64; the explicit audits exclude all-cut tilings at 72 and 80 and strict tilings at 88.

| N | Ruler type searched | Candidates containing 0 | Distinct difference masks | Tiling |
|--:|:--|--:|--:|:--|
| 72 | All-cut | 47,520 | 2,952 | no |
| 80 | All-cut | 743,296 | 46,128 | no |
| 88 | Strict | 2,570,240 | 160,620 | no |

For N = 88 use {0,1,10,15,21,28,51,54}, and for N = 96 use {0,1,3,10,15,28,54,77}; in each case use all multiples of 8 as offsets. Each ruler is a transversal modulo 8, proving exact cover. All 28 folded differences are distinct. The 88 witness has one antipodal pair (10,54); the 96 witness has none. See [independent Node checker](../research/2026-12-06/audit-tiling.mjs) and [C++ source and logs](../research/2026-12-06/span-46/README-repro.md). As a corollary the 88 tiling partitions every complete integer residue system modulo 88 into eleven ordinary eight-mark rulers: equal ordinary distances after lifting would force equal folded distances in the residue partition.

**Priority boundary.** [Buratti–Stinson, Table 1 and Lemma 4.4](https://arxiv.org/pdf/2004.04088) already give a strict 96-point upper bound via their RGR(8,45). Their published ruler {0,1,3,15,28,34,38,45} also has distinct folded distances modulo 88 with one antipodal pair, and is a transversal modulo 8, so the weak 88 upper bound follows directly from publicly available data. Neither existence bound is claimed as new. Their related strict nonexistence result at order 80 is discussed in the [literature record](literature.md).

## 5. A hand proof for all m ≥ 3

**Theorem 5.** Let A be an m-element all-cut ruler in ℤ/(mk)ℤ, m ≥ 3. If A+ B is a unique sum representation of the whole cycle with |B|=k, then k ≥ m+1.

The nonzero difference classes up to sign number ⌊mk/2⌋, and A uses m(m−1)/2. This rules out k < m−1; for k=m−1 all classes are used by A, but B has at least two elements and must use a disjoint class. It remains to rule out k=m.

Put N=m² and D=B−B. The unused folded classes number ⌊m/2⌋; hence m ≤ |D| ≤ 1+2⌊m/2⌋ ≤ m+1. The lower bound follows from B−b ⊆ D for b∈B; the upper bound also covers a singleton antipodal class. For each g=b−b′∈D, B−b and B−b′ are m-element subsets of D, so after translation |B∩(B+g)|≥m−1. The set differences satisfy
|B ∖ (B+g+h)| ≤ |B ∖ (B+g)| + |(B+g) ∖ (B+g+h)| ≤ 2.
Consequently g+h∈D as m≥3. Now D is a subgroup (it contains 0 and is symmetric); its order divides m². Since m²≡1 (mod m+1), the order is m. The inclusion B−b⊆D with equality of sizes proves that B is one coset. The sum decomposition forces A to be a transversal modulo m.

Index that transversal as a_i≡i (mod m), with i cyclic. The m differences a_(i+1)−a_i are all congruent to 1 modulo m, and are distinct because the cyclic adjacent unordered pairs are distinct for m≥3 and A is all-cut. Thus they exhaust the residues 1,1+m,…,1+(m−1)m modulo m². Their sum by telescoping is 0, but the sum of those residues is m+m²(m−1)/2. This is congruent to m for odd m, and m+m²/2 for even m≥4, neither zero. Contradiction.

The hypothesis m≥3 matters: {0,1}+{0,2} tiles the 4-cycle. The bound is attained when p=m+1 is prime by the [Ruzsa construction](https://matwbn.icm.edu.pl/ksiazki/aa/aa65/aa6537.pdf): in ℤ/mℤ × 𝔽ₚ represented additively, take A={(i,g^i)} for a generator g and B={0}×𝔽ₚ. The first coordinate makes the sum unique. For a nonzero ordered difference (d,y) of A, d≠0 and y=g^j(g^d−1), so y determines j and then both endpoints. More generally a prime p≡1 mod m and an element g of order m give k=p. This sharpness construction is prior work; no claim is made that the lower bound is attained for general composite m+1. The lower bound concerns identical translates, not arbitrary mixtures of rulers.

The identical-translate partition of the Ruzsa construction is explicit in [Roldán-Pensado, Raggi and Garibay, §3.2](https://arxiv.org/pdf/2611.41715). In the square-order proof, once the complement is a coset of the order-m subgroup, the even-order antipode lies in that subgroup, so A cannot use it. A hypothetical all-cut tiling would therefore also yield a strict cyclic relative difference set. The reviewed literature and its remaining coverage limits are documented separately.

**Direct prior obstruction.** [Elliott and Butson (1966), Theorem 6.2, §6, p. 524](https://doi.org/10.1215/ijm/1256055004) already rule out cyclic semiregular relative difference sets. Their proof sums differences along residue classes, the same mechanism as the square-case contradiction here. Once the unrestricted offset set is forced to be a subgroup coset, their theorem applies outright. The reduction also follows from classical [Kneser addition theory](https://www.mathnet.ru/php/archive.phtml?jrnid=mat&option_lang=eng&paperid=182&wshow=paper): with H the stabilizer of D=B−B, |H|≥2m−|D|. For m≥4, two or more H-cosets in D would imply |D|≥2(m−1)>m+1; the case m=3 has |D|≤3 and gives D=H as well. Thus there is a derivation of the bound from classical results; the self-contained argument is included without claiming priority.

## 6. Reproduction and attribution

Four standalone construction witnesses (the 56-point regular partition, one seven-plus-one partition of the 64-board, and the 88- and 96-point tilings) also have a [pure-kernel Lean check](lean-verification.md). This does not formalize the finite exclusions, universal prescribed-ruler results beyond span 36, or the hand proof.

Start with the [repository guide](../README.md) and [release notes](release.md). The 17 large archives contain the 47–63 witnesses; they are attached separately from Git. Hash checks establish byte integrity, not mathematical validity. Mathematical replays independently examine the content. The hand proof above needs neither the certificates nor Lean. The [literature record](literature.md) distinguishes matching witnesses and neighboring results from exact theorem-level overlap; this report makes no priority claim. All conclusions apply to the stated definitions and parameters only.

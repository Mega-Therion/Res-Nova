# External Source Ledger — Corpus Formalization Batch 1

**Access date:** 2026-08-25

## Item 1: IBM Washington calibration snapshot and Moran's I

| Source | URL | Facts used |
|---|---|---|
| Official IBM Quantum fake-provider documentation | https://quantum.cloud.ibm.com/docs/api/qiskit-ibm-runtime/fake-provider | States that fake backends mimic IBM Quantum systems using system snapshots; snapshots include coupling maps and qubit properties such as T1 and T2. Lists `FakeWashington` as a fake 127-qubit backend. |
| Official IBM Quantum backend-information guide | https://quantum.cloud.ibm.com/docs/en/guides/qpu-information | Explains dynamic properties, historical `backend.properties(datetime=...)`, per-qubit T1/T2 properties, their units/meaning, and coupling map as QPU connectivity. |
| Official Qiskit Runtime repository — properties snapshot | https://github.com/Qiskit/qiskit-ibm-runtime/blob/264f660f6220fb7c958cd2a3d8d7202adac7de23/qiskit_ibm_runtime/fake_provider/backends/washington/props_washington.json | Exact raw calibration data source. JSON metadata: `backend_name: ibm_washington`, `backend_version: 1.1.0`, `last_update_date: 2022-04-12T23:42:47+09:00`; qubit-level T1/T2 entries in microseconds. Retained local copy SHA-256: `7c30d6c731810719438df47fc7695d5e1275f156221fe28d4bbeb7c74c9b5190`. |
| Official Qiskit Runtime repository — configuration snapshot | https://github.com/Qiskit/qiskit-ibm-runtime/blob/264f660f6220fb7c958cd2a3d8d7202adac7de23/qiskit_ibm_runtime/fake_provider/backends/washington/conf_washington.json | Exact actual configuration source. JSON specifies `n_qubits: 127` and directed CX `coupling_map`; analysis symmetrizes and deduplicates it into 142 unique undirected edges. Retained local copy SHA-256: `bb40aae075936a74422e3661c9d135f01d0d4aca20ee05911848cf2161a91561`. |
| Qiskit Runtime repository source revision | https://github.com/Qiskit/qiskit-ibm-runtime/commit/264f660f6220fb7c958cd2a3d8d7202adac7de23 | Exact Git revision used to retrieve the two raw JSON files. |
| Qiskit Experiments Tphi documentation | https://qiskit-community.github.io/qiskit-experiments/stubs/qiskit_experiments.library.characterization.Tphi.html | Defines \(T_\varphi=1/\Gamma_\varphi\) and states \(1/T_\varphi=1/T_2-1/(2T_1)\); this directly supports the supplied \(\Gamma_\varphi\) conversion. |
| Moran statistic reference | https://r-spatial.org/python/15-Measures.html | Gives global Moran's I formula and cites Cliff & Ord (1981), p. 17. |
| PySAL Moran API documentation | https://pysal.org/esda/stable/generated/esda.Moran.html | Documents permutation-based, one-tailed Moran inference terminology; implementation here is standalone and does not depend on PySAL. |

## Item 2: one-generation Standard Model beta coefficients

| Source | URL | Exact location / facts used |
|---|---|---|
| J. Roy, *Calculating beta-function coefficients of Renormalization Group Equations*, arXiv:1907.10238v1 (2019) | https://arxiv.org/html/1907.10238 | Eq. (I.5) is the general one-/two-loop gauge beta function; Eq. (I.6) gives the one-loop b_i formula; Eq. (I.8) defines the Dynkin index; Eq. (I.9) relates index and Casimir; Eq. (II.14) gives SM Casimirs and SU(5)-normalized U(1) factor; Eqs. (II.18), (II.19), (II.20) give respectively `b1=4N_f/3+N_H/10`, `b2=4N_f/3+N_H/6-22/3`, and `b3=4N_f/3-11`. Eq. (II.2) gives the standard three-generation vector, and Eq. (II.3) gives the standard three-generation gauge-only two-loop matrix. |
| L. N. Mihaila, J. Salomon, M. Steinhauser, *Renormalization constants and beta functions for the gauge couplings of the Standard Model to three-loop order*, Phys. Rev. D 86, 096008 (2012), arXiv:1208.3357v2 | https://arxiv.org/pdf/1208.3357 | Eq. (2) supplies the SU(5)-normalization boundary conversion. Eqs. (22)-(24) give beta_1, beta_2, beta_3 through three loops including explicit `n_G` two-loop gauge terms. The accompanying text after Eq. (24) states `n_G` is the number of fermion generations. In the paper's alpha convention, coefficient multiplying `alpha_i^2 alpha_j/(4pi)^3` is `4B_ij`, which yields the B(N_G) functions implemented in `one_generation_sm_running.py`. |
| PDG 2024 physical constants | https://pdg.lbl.gov/2024/reviews/rpp2024-rev-phys-constants.pdf | Table 1.1 used for `M_Z=91.1880 GeV`; lists `alpha_s(M_Z)=0.1180(9)`. |
| PDG 2024 electroweak model review | https://pdg.lbl.gov/2024/reviews/rpp2024-rev-standard-model.pdf | Eqs. (10.2)-(10.3) give `theta_W=tan^{-1}(g'/g)` and `e=g sin theta_W`, useful for boundary conversion. Note that task-specified alpha_em inverse 127.951 and sin^2 theta_W 0.23122 are retained as fixed task inputs, not silently replaced by current PDG-fit values. |

## Found values already produced by retained scripts

* `moran_ibm_washington.py` (10,000 permutations, default RNG seed 20260825) reported: 127 qubits, 142 undirected edges, one component, observed Moran I `-0.013844901875071139`, null SD `0.054688263987691464`, two-sigma `0.10937652797538293`, one-sided positive p `0.4223577642235776`.
* `one_generation_sm_running.py` is source-complete but must be executed after this ledger write; it has b(N_G=1) expected as `(43/30, -35/6, -29/3)` and source-supported two-loop B(N_G=1) expected as `[[217/150, 3/2, 44/15], [1/2, -161/6, 4], [11/30, 3/2, -230/3]]`.

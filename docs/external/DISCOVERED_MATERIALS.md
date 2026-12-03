# Discovered Materials Grand Challenges

> **Unranked applied annex.** These five challenges are not part of the Composite Severity Score
> ranking. The curated mathematical catalog remains **120** problems. Nothing here is a claim that
> a challenge has been solved, and a sponsor's later decision is not mathematical consensus.
>
> Source: [Discovered Materials Grand Challenges](https://discoveredmaterials.com/grand-challenges/), opened November 2026.
> Sponsor: Matforge, Inc., doing business as Discovered Materials.
> Official Rules (last updated 2026-11-05): https://discoveredmaterials.com/grand-challenges/official-rules.html.
> Submissions: `grandchallenges@discoveredmaterials.com`.
> Not affiliated with Discovered Materials or Matforge, Inc.

The atlas is a ranked collection of open mathematical problems. These challenges are
materials-science prize problems whose mathematical content is many-body theory, electronic
structure, nonequilibrium dynamics, and transport. Scoring them would change the audited order
of the 120 mathematical problems, so they are catalogued beside that ranking rather than inside it.

Prize pool stated in the Official Rules: up to **USD 1,000,000**.
Each amount below is a maximum taken from the rules table, not a guarantee.
Pages and rules were fetched on 2026-12-03.
Bibliographic identifiers were resolved that day against Crossref and arXiv
(30 verified, 0 retractions,
1 publisher erratum). The log is
`data/external/discovered-materials/citation-verification.json`, separate from the 537-row
dossier bijection in `data/citation-verification-log.json`.

This is a curated snapshot. Discovered Materials does not publish a problems API comparable
to Left to Solve, so the annex is not part of the daily mirror in `scripts/sync_external_programs.py`.

| # | Challenge | Mathematical core | Maximum prize (USD) | Status |
|---:|---|---|---:|---|
| 1 | [A Predictive Theory of Cuprate Superconductivity](https://discoveredmaterials.com/grand-challenges/cuprate-superconductivity/) | many-body theory | 400,000 | `open` |
| 2 | [Interfacial Electrical Properties from Processing History](https://discoveredmaterials.com/grand-challenges/interfacial-electrical-properties/) | reaction-diffusion process models | 200,000 | `open` |
| 3 | [Breaking the Speed–Accuracy Barrier in Quantum Chemistry](https://discoveredmaterials.com/grand-challenges/speed-accuracy-barrier/) | electronic structure | 200,000 | `open` |
| 4 | [Tuning Materials with Light](https://discoveredmaterials.com/grand-challenges/tuning-materials-with-light/) | nonequilibrium dynamics | 100,000 | `open` |
| 5 | [Predicting Heat Transport across Solid Interfaces](https://discoveredmaterials.com/grand-challenges/interfacial-heat-transport/) | transport | 100,000 | `open` |

## 1. A Predictive Theory of Cuprate Superconductivity

- **Page:** https://discoveredmaterials.com/grand-challenges/cuprate-superconductivity/
- **Rules label:** Cuprate superconductivity
- **Tags:** Superconductivity, Condensed matter physics, Many-body theory
- **Status:** `open`
- **Maximum prize:** USD 400,000
- **Statement (quoted from the challenge page):** Explain how superconductivity emerges from the cuprates' unusual normal state, and predict their phase diagram from a microscopic theory.
- **Mathematical core:** Equilibrium many-body theory of doped copper-oxide planes. A microscopic Hamiltonian, either a three-band charge-transfer model or a controlled reduction to a one-band Hubbard or t-J model, whose response functions predict the doping-temperature phase diagram: Tc as a function of doping, the superconducting gap including its sign structure, the single-particle spectral function, electronic specific heat, superfluid density, and the spin and charge structure factors.
- **What a submission is asked to do:** Develop a predictive theory of cuprate superconductivity that explains existing experimental observations and provides a foundation for discovering new high-temperature superconductors. The challenge page requires one microscopic framework to address, together, the superconducting dome, d-wave gap symmetry, pseudogap spectra, strange-metal transport, specific heat, superfluid density, antiferromagnetism, magnetic excitations, charge-density-wave correlations, and local pairing.
- **Named on the page:** Andrew Millis, Inna Vishik. Named on the challenge page as commentators on the text, not as originators of cuprate physics.

References linked from the challenge page. Titles and years are the Crossref or arXiv records
resolved on 2026-12-03, not reconstructed bibliographic guesses.

| Year | Authors | Title | Identifier |
|---:|---|---|---|
| 2019 | Proust et al. | The Remarkable Underlying Ground States of Cuprate Superconductors | [10.1146/annurev-conmatphys-031218-013210](https://doi.org/10.1146/annurev-conmatphys-031218-013210) |
| 2016 | Rybicki et al. | Perspective on the phase diagram of cuprate high-temperature superconductors | [10.1038/ncomms11413](https://doi.org/10.1038/ncomms11413) |
| 2003 | Damascelli et al. | Angle-resolved photoemission studies of the cuprate superconductors | [10.1103/RevModPhys.75.473](https://doi.org/10.1103/RevModPhys.75.473) |
| 2019 | Chen et al. | Incoherent strange metal sharply bounded by a critical doping in Bi2212 | [10.1126/science.aaw8850](https://doi.org/10.1126/science.aaw8850) |
| 2019 | Legros et al. | Universal T-linear resistivity and Planckian dissipation in overdoped cuprates | [10.1038/s41567-018-0334-2](https://doi.org/10.1038/s41567-018-0334-2) |
| 2001 | Tallon et al. | The doping dependence of T* – what is the real high-Tc phase diagram? | [10.1016/S0921-4534(00)01524-0](https://doi.org/10.1016/S0921-4534(00)01524-0) |
| 2001 | Loram et al. | Evidence on the pseudogap and condensate from the electronic specific heat | [10.1016/S0022-3697(00)00101-3](https://doi.org/10.1016/S0022-3697(00)00101-3) |
| 2014 | Cooper et al. | Pseudogap in YBa2Cu3O6+δ is not bounded by a line of phase transitions: Thermodynamic evidence | [10.1103/PhysRevB.89.201104](https://doi.org/10.1103/PhysRevB.89.201104) |
| 2011 | Tacon et al. | Intense paramagnon excitations in a large family of high-temperature superconductors | [10.1038/nphys2041](https://doi.org/10.1038/nphys2041) |
| 2009 | Dahm et al. | Strength of the spin-fluctuation-mediated pairing interaction in a high-temperature superconductor | [10.1038/nphys1180](https://doi.org/10.1038/nphys1180) |
| 2013 | Shekhter et al. | Bounding the pseudogap with a line of phase transitions in YBa2Cu3O6+δ | [10.1038/nature12165](https://doi.org/10.1038/nature12165) |
| 2022 | O’Mahony et al. | On the electron pairing mechanism of copper-oxide high temperature superconductivity | [10.1073/pnas.2207449119](https://doi.org/10.1073/pnas.2207449119) |
| 2013 | Dean et al. | Persistence of magnetic excitations in La2−xSrxCuO4 from the undoped insulator to the heavily overdoped non-superconducting metal | [10.1038/nmat3723](https://doi.org/10.1038/nmat3723) |

## 2. Interfacial Electrical Properties from Processing History

- **Page:** https://discoveredmaterials.com/grand-challenges/interfacial-electrical-properties/
- **Rules label:** Si/oxide interfaces
- **Tags:** Semiconductors, Interfaces, Process modeling
- **Status:** `open`
- **Maximum prize:** USD 200,000
- **Statement (quoted from the challenge page):** Predict how industrially relevant semiconductor interfaces form, evolve and acquire their electrical properties from the fabrication history: growth, cooling and annealing.
- **Mathematical core:** Moving-boundary reaction-diffusion and kinetic process models. Given materials, geometry, orientation, composition, doping, surface preparation, and the temperature and ambient history, predict oxide and interlayer thicknesses, the composition profile, and the electrical defect densities (interface-trap density and fixed oxide charge). The same model form must transfer across planar Si/SiO2, silicon nanowires and nanosheets, SiC/SiO2, an HfO2/SiO2/Si gate stack, and Ge/GeO2 together with SiGe/oxide.
- **What a submission is asked to do:** Build a computationally tractable framework that predicts how semiconductor interfaces form, evolve, and acquire their electrical properties from fabrication history.
- **Named on the page:** Tibor Grasser, Theresia Knobloch, Peter Schindler. Named on the challenge page as sources of written input, with the affiliations stated there (TU Wien; TU Wien; Northeastern University).

References linked from the challenge page. Titles and years are the Crossref or arXiv records
resolved on 2026-12-03, not reconstructed bibliographic guesses.

| Year | Authors | Title | Identifier |
|---:|---|---|---|
| 1990 | Vitkavage et al. | An investigation of Si-SiO2 interface charges in thermally oxidized (100), (110), (111), and (511) silicon | [10.1063/1.347042](https://doi.org/10.1063/1.347042) |
| 1988 | Kao et al. | Two-dimensional thermal oxidation of silicon. II. Modeling stress effects in wet oxides | [10.1109/16.2412](https://doi.org/10.1109/16.2412) |
| 2004 | Song et al. | Modified Deal Grove model for the thermal oxidation of silicon carbide | [10.1063/1.1690097](https://doi.org/10.1063/1.1690097) |
| 2011 | Goncharova et al. | Diffusion and interface growth in hafnium oxide and silicate ultrathin films on Si(001) | [10.1103/PhysRevB.83.115329](https://doi.org/10.1103/PhysRevB.83.115329) |
| 2017 | Wang et al. | Thermal oxidation kinetics of germanium | [10.1063/1.4997298](https://doi.org/10.1063/1.4997298) |
| 2005 | Rabie et al. | A kinetic model for the oxidation of silicon germanium alloys | [10.1063/1.2060927](https://doi.org/10.1063/1.2060927) |

## 3. Breaking the Speed–Accuracy Barrier in Quantum Chemistry

- **Page:** https://discoveredmaterials.com/grand-challenges/speed-accuracy-barrier/
- **Rules label:** Exchange-correlation (XC) functional
- **Tags:** Quantum chemistry, Density functional theory, Computational chemistry
- **Status:** `open`
- **Maximum prize:** USD 200,000
- **Statement (quoted from the challenge page):** Compute reaction energies, transition states and electron-transfer kinetics with unprecedented accuracy at a fraction of today's computational cost, enabling reliable simulations at scale.
- **Mathematical core:** Electronic-structure approximation theory for Kohn-Sham density functional theory. The required object is an exchange-correlation functional that lowers error on reaction energies, transition states, binding energies, and bond-dissociation energies, measured on the public GMTKN55 benchmark by WTMAD-2 and on a hidden atomic-layer and chemical-vapor deposition suite referenced to CCSD(T) extrapolated to the complete basis set limit, at a cost reported relative to PBE.
- **What a submission is asked to do:** Develop a more accurate exchange-correlation functional that improves DFT predictions without sacrificing computational efficiency. The challenge page points to a beta Docker image, discoveredmaterials/grandchallenge-03:0.1, as the public harness.
- **Named on the page:** Stefan Grimme. Named on the challenge page as a source of written input (University of Bonn).

References linked from the challenge page. Titles and years are the Crossref or arXiv records
resolved on 2026-12-03, not reconstructed bibliographic guesses.

| Year | Authors | Title | Identifier |
|---:|---|---|---|
| 2017 | Goerigk et al. | A look at the density functional theory zoo with the advanced GMTKN55 database for general main group thermochemistry, kinetics and noncovalent interactions | [10.1039/C7CP04913G](https://doi.org/10.1039/C7CP04913G) |

## 4. Tuning Materials with Light

- **Page:** https://discoveredmaterials.com/grand-challenges/tuning-materials-with-light/
- **Rules label:** Driven systems
- **Tags:** Many-body theory, Condensed matter physics, Ultrafast dynamics
- **Status:** `open`
- **Maximum prize:** USD 100,000
- **Statement (quoted from the challenge page):** Compute what a laser pulse does to a real material, with electrons and lattice vibrations treated together, in a computationally tractable way over long time scales.
- **Mathematical core:** Nonequilibrium many-body dynamics. The exact setting named on the challenge page is the Kadanoff-Baym equations of nonequilibrium Green's function theory, which evolve electron-electron, electron-phonon, and phonon-phonon scattering together under a laser drive. The challenge asks for a method orders of magnitude faster than a direct solution, valid for real materials rather than only a model Hamiltonian, and able to return total energy, quasiparticle excitations, and superconducting pair correlations through the drive and the relaxation that follows.
- **What a submission is asked to do:** Reproduce a Hubbard chain and ladder benchmark against density-matrix renormalization group, exact diagonalization, and Bethe-ansatz references, then transfer to time-resolved data for WSe2, graphite, and MgB2.
- **Named on the page:** Felipe H. da Jornada. Named on the challenge page as a source of written input (Stanford University).

References linked from the challenge page. Titles and years are the Crossref or arXiv records
resolved on 2026-12-03, not reconstructed bibliographic guesses.

| Year | Authors | Title | Identifier |
|---:|---|---|---|
| 2026 | Schroedter et al. | Nonequilibrium Green Functions Simulations for Large Correlated Systems | [arXiv:2606.10773](https://arxiv.org/abs/2606.10773) |
| 2020 | Madéo et al. | Directly visualizing the momentum-forbidden dark excitons and their dynamics in atomically thin semiconductors | [10.1126/science.aba1029](https://doi.org/10.1126/science.aba1029) (publisher erratum [10.1126/science.adz0178](https://doi.org/10.1126/science.adz0178), not a retraction) |
| 2019 | Cotret et al. | Time- and momentum-resolved phonon population dynamics with ultrafast electron diffuse scattering | [10.1103/PhysRevB.100.214115](https://doi.org/10.1103/PhysRevB.100.214115) |
| 2025 | Katsumi et al. | Amplitude Mode in a Multigap Superconductor MgB2 | [10.1103/g5rp-6vb1](https://doi.org/10.1103/g5rp-6vb1) |

## 5. Predicting Heat Transport across Solid Interfaces

- **Page:** https://discoveredmaterials.com/grand-challenges/interfacial-heat-transport/
- **Rules label:** Interfacial heat transport
- **Tags:** Thermal transport, Interfaces, Semiconductors
- **Status:** `open`
- **Maximum prize:** USD 100,000
- **Statement (quoted from the challenge page):** Enable energy-efficient compute by understanding heat transport across interfaces in devices.
- **Mathematical core:** Interfacial transport theory for the thermal boundary conductance G(T), equivalently the boundary resistance 1/G(T). The acoustic mismatch model and the diffuse mismatch model fix the answer from bulk phonon properties and, on the challenge page's account, do not reproduce measured resistances. The required framework must improve on both without fitting a conductance to each specimen, including phonon transmission and electron-phonon coupling on the metal side.
- **What a submission is asked to do:** Predict G(T) for specified solid-solid interfaces, reproduce published metal/semiconductor, Cu/diamond-with-TiC, and metal/polymer measurements, and transfer to hidden interfaces.
- **Named on the page:** Andrew Kummel. Named on the challenge page as a source of written input (UC San Diego).

References linked from the challenge page. Titles and years are the Crossref or arXiv records
resolved on 2026-12-03, not reconstructed bibliographic guesses.

| Year | Authors | Title | Identifier |
|---:|---|---|---|
| 1959 | Little | THE TRANSPORT OF HEAT BETWEEN DISSIMILAR SOLIDS AT LOW TEMPERATURES | [10.1139/p59-037](https://doi.org/10.1139/p59-037) |
| 1989 | Swartz et al. | Thermal boundary resistance | [10.1103/RevModPhys.61.605](https://doi.org/10.1103/RevModPhys.61.605) |
| 2022 | Li et al. | Inelastic phonon transport across atomically sharp metal/semiconductor interfaces | [10.1038/s41467-022-32600-w](https://doi.org/10.1038/s41467-022-32600-w) |
| 2019 | Chang et al. | Regulated Interfacial Thermal Conductance between Cu and Diamond by a TiC Interlayer for Thermal Management Applications | [10.1021/acsami.9b08106](https://doi.org/10.1021/acsami.9b08106) |
| 2020 | Sandell et al. | Enhancement of Thermal Boundary Conductance of Metal–Polymer System | [10.3390/nano10040670](https://doi.org/10.3390/nano10040670) |
| 2010 | Losego et al. | Interfacial thermal conductance in spun-cast polymer films and polymer brushes | [10.1063/1.3458802](https://doi.org/10.1063/1.3458802) |

## What this annex does not do

- It does not add a row to `data/problems.yaml`, `RANKING.md`, or the master table in `README.md`.
- It does not assign difficulty, centrality, tractability, or a Composite Severity Score.
- It does not treat a sponsor prize decision as a resolution of a mathematical conjecture.
- It does not copy the long explanatory prose of the challenge pages. Statements above are the
  one-sentence formulations published on those pages, plus an atlas description of the mathematical core.

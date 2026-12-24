# Effects of laser energy and annealing temperature on the microstructure and tensile properties of Cu–Mo alloys: a molecular dynamics study

This repository provides the LAMMPS input scripts, 2NN-MEAM interatomic potential files, and simulation/figure datasets supporting the manuscript:

> **Effects of laser energy and annealing temperature on the microstructure and tensile properties of Cu–Mo alloys: a molecular dynamics study**  
> Lijie Sun, Conglin Zhang\*, Changqi Yang, Xin Jin, Zirun Yang and Yuxin Li  
> Submitted to *Modelling and Simulation in Materials Science and Engineering* (IOP Publishing)  
> \*Corresponding author: `conglin_zhang@126.com`

---

## Repository Structure

```text
.
├── README.md
├── potential/                     # 2NN-MEAM interatomic potential files for Cu–Mo [1]
│   ├── library.meam
│   └── CuMo.meam
├── scripts/
│   ├── 01_modeling/               # Initial Cu substrate + 12 spherical Cu/Mo nanoparticle powder bed
│   │   ├── in.mo                  # Create 6 BCC Mo spherical nanoparticles
│   │   └── in.cumo                # Add FCC Cu substrate & 6 Cu nanoparticles, energy minimization, 300 K NVT equilibration
│   ├── 02_laser_melting/          # Dual-track moving spherical laser heating (100–500 eV) & rapid cooling
│   │   ├── in.laser_100eV
│   │   ├── in.laser_200eV
│   │   ├── in.laser_300eV
│   │   ├── in.laser_400eV
│   │   └── in.laser_500eV
│   ├── 03_annealing/              # Isothermal NPT annealing, MSD calculation, and post-annealing tension (400 eV specimen)
│   │   ├── in.anneal_300K         # 300 K annealing + Cu/Mo MSD logging
│   │   ├── in.anneal_500K         # 500 K annealing + Cu/Mo MSD logging
│   │   ├── in.anneal_1000K        # 1000 K annealing + Cu/Mo MSD logging
│   │   └── in.anneal_tensile_500K # Combined 500 K annealing, cooling to 300 K, and uniaxial tension
│   └── 04_tensile/                # 300 K NPT relaxation followed by 300 K constant-velocity uniaxial tension (1.0 Å/ps)
│       ├── in.tensile_100eV
│       ├── in.tensile_200eV
│       ├── in.tensile_300eV
│       ├── in.tensile_400eV
│       └── in.tensile_500eV
└── data/
    ├── stress_strain/             # Raw LAMMPS uniaxial tensile engineering strain vs. stress (GPa) for 100–500 eV
    ├── laser_temperature/         # Time-averaged melt-pool temperature logs during heating and cooling
    ├── msd/                       # Cu and Mo mean squared displacement (MSD) CSV files at 300 K, 500 K, and 1000 K
    └── figure_datasets/           # Processed plotting datasets (OriginPro .opju / Excel .xlsx) for manuscript figures
```

---

## Software Requirements

- **LAMMPS** (built with the `MEAM` package) — used for all molecular dynamics simulations (`units metal`, timestep `0.001 ps`).
- **OVITO** — used for Common Neighbor Analysis (CNA), Dislocation Extraction Algorithm (DXA), Centrosymmetry Parameter (CSP), local atomic shear strain (von Mises strain), and visualization.

---

## Reproducing the Simulations

Place `potential/library.meam` and `potential/CuMo.meam` in the working directory before running each stage in sequence:

1. **Initial Powder-Bed Modeling**
   ```bash
   lmp -in scripts/01_modeling/in.mo
   lmp -in scripts/01_modeling/in.cumo
   ```
   Generates the equilibrated initial configuration (`restart.equil` and `mx.cumo.data`).

2. **Laser Melting and Rapid Solidification (100–500 eV)**
   ```bash
   lmp -in scripts/02_laser_melting/in.laser_400eV
   ```
   Reads `restart.equil`, scans two antiparallel tracks (`75 ps` each at `4 Å/ps`) with a `25 Å` radius spherical heat source, and cools to `300 K`, outputting `restart.laser-cool`. (Replace `400eV` with `100eV`, `200eV`, `300eV`, or `500eV` for other laser energies.)

3. **Isothermal Annealing, MSD Analysis, and Post-Annealing Tension (400 eV Specimen)**
   ```bash
   lmp -in scripts/03_annealing/in.anneal_500K
   lmp -in scripts/03_annealing/in.anneal_tensile_500K
   ```
   `in.anneal_*K` reads `restart.laser-cool`, heats to the target annealing temperature, holds under NPT, cools back to `300 K`, and logs Cu/Mo MSD (`msdCu.dat`, `msdMo.dat`). `in.anneal_tensile_500K` performs annealing, cooling to `300 K`, and subsequent constant-velocity uniaxial tension in one workflow. For additional annealing temperatures (`400 K`, `650 K`, `800 K`), modify the target temperature in the `fix ... npt` commands accordingly.

4. **Uniaxial Tensile Testing**
   ```bash
   lmp -in scripts/04_tensile/in.tensile_400eV
   ```
   Performs `100 ps` NPT relaxation at `300 K`, then fixes the left boundary layer and pulls the right boundary layer along the $x$-axis at `1.0 Å/ps` under NVT at `300 K`, outputting `stress.txt` (columns: `engineering_strain`, `stress_GPa`).

---

## Notes on Data Files

- **Large trajectory files:** Raw atomic dump files (`.xyz`, `.lammpstrj`, ~0.5–1.8 GB each) and binary `.restart` files exceed GitHub repository size limits and are omitted; all trajectories can be regenerated directly from the provided LAMMPS input scripts and 2NN-MEAM potential files.
- **MSD datasets (`data/msd/`):** Extracted from the full 1-fs LAMMPS outputs (`msdCu.dat` / `msdMo.dat`) by sampling every 100 timesteps (`0.1 ps`) into compact CSV files with columns `step,stage_id,msd_x_A2,msd_y_A2,msd_z_A2,msd_total_A2`.
- **Figure datasets (`data/figure_datasets/`):** Contain processed datasets corresponding to the quantitative plots in the manuscript (figures 4–6 and 9–11).

---

## Reference for Interatomic Potential

[1] Wang J, Oh S H and Lee B J 2020 Second-nearest-neighbor modified embedded-atom method interatomic potential for Cu–M (M = Co, Mo) binary systems *Computational Materials Science* **178** 109627

---

## License

This repository is released under the MIT License.

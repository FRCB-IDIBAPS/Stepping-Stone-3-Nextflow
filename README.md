# Stepping Stone 3: Nextflow & Pipeline Sharing

[![Nextflow](https://img.shields.io/badge/nextflow-%E2%89%A525.10.4-23aa62?logo=nextflow&logoColor=white)](https://www.nextflow.io/)
[![run with apptainer](https://img.shields.io/badge/run%20with-apptainer-1d355c)](https://apptainer.org/)
[![run with singularity](https://img.shields.io/badge/run%20with-singularity-1d355c)](https://sylabs.io/docs/)
[![HPC: Nord4 at BSC](https://img.shields.io/badge/HPC-Nord4%20%C2%B7%20BSC-662383)](https://www.bsc.es/)
[![License: CC BY-NC-SA 4.0](https://img.shields.io/badge/license-CC%20BY--NC--SA%204.0-lightgrey)](https://creativecommons.org/licenses/by-nc-sa/4.0/)

Training material of the **IDIBAPS BioData Series**, by the Research Computing Platform of IDIBAPS. In two days you go from your first Nextflow process to a small RNA-seq pipeline that runs on your laptop and on **Nord4**, the HPC cluster of the **Barcelona Supercomputing Center (BSC)**.

![The two lines of the workshop: Day 1, five Nextflow scripts; Day 2, an RNA-seq pipeline from the samplesheet to one report](docs/images/subway_map.svg)

## The two days

| Day | Folder | Slides | What you do |
|---|---|---|---|
| **1** · 02.12.2026 | [`1.Nextflow_Basics`](1.Nextflow_Basics) | [`Part1.pdf`](Part1.pdf) | Five small scripts, each one step more: process and workflow, channels, modules, containers, config and profiles |
| **2** · 03.12.2026 | [`2.Pipeline_Development`](2.Pipeline_Development) | [`Part2.pdf`](Part2.pdf) | Build `main.nf` from five TODOs: TRIM_GALORE, FASTQC, SALMON and MULTIQC, on yeast test data. The complete pipeline, with a DESeq2 step, is in `src/solution.nf` |

## What you need

- Git, Java 17 or later, and **Nextflow 25.10.4** (`export NXF_VER=25.10.4`)
- **Apptainer** on your laptop. On Windows, inside WSL. On macOS, inside a Linux virtual machine such as Lima
- For Nord4: a BSC account. Nextflow, Java and Singularity are loaded there with `ml`

## Quick start

```bash
git clone https://github.com/FRCB-IDIBAPS/Stepping-Stone-3-Nextflow.git
cd Stepping-Stone-3-Nextflow
```

**Day 1**: run each script inside its folder.

```bash
cd 1.Nextflow_Basics
nextflow run 1.Hello_World.nf
nextflow run 4.Hello_Containers.nf -profile singularity
```

**Day 2**: get the images once, then run the pipeline.

```bash
cd 2.Pipeline_Development
bash Singularity/pull_images.sh                  # about 1 GB, needs internet
nextflow run main.nf -profile apptainer          # the exercise
nextflow run src/solution.nf -profile apptainer  # the solution
```

On Nord4, copy your clone there with the images (Nord4 has no internet), fill in the template `rnaseq.sbatch`, and send it with `sbatch rnaseq.sbatch`. All the steps are in [`2.Pipeline_Development/README.md`](2.Pipeline_Development/README.md).

## Profiles of Day 2

| Profile | Where the tasks run | Images |
|---|---|---|
| `apptainer` | your laptop | `Singularity/<tool>.sif`, or downloaded by Nextflow |
| `singularity` | this computer | the same, with Singularity |
| `singularity,slurm` | one SLURM job per task (Nord4) | only `Singularity/<tool>.sif`: nothing is downloaded |

## Branches

`main` and `Season2` are the same: this edition. `Season1` keeps the material of the first edition.

## Credits and licence

- Day 1 is adapted from [Hello Nextflow](https://training.nextflow.io/latest/hello_nextflow/), and Day 2 is inspired by [Nextflow for RNAseq](https://training.nextflow.io/latest/nf4_science/rnaseq/), both by Seqera (CC BY-NC-SA 4.0).
- Reads and Salmon index: [nf-core test datasets](https://github.com/nf-core/test-datasets) (yeast, GSE110004). Images: the [Galaxy Project depot](https://depot.galaxyproject.org/singularity/) (BioContainers).
- The map follows the style of the nf-core subway maps.
- This material is shared under [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/): credit the source, no commercial use, and share under the same licence. Seqera and nf-core have not reviewed or endorsed it.

Made by **Leonardo Claudin**, Research Computing Platform, IDIBAPS.

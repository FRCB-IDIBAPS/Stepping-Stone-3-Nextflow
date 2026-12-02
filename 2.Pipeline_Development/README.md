# 2. Develop a simple pipeline

Day 2, 03.12.2026. A small RNA-seq pipeline: TRIM_GALORE, FASTQC, SALMON and MULTIQC. The solution also runs DESEQ2.

| File | What it is |
|---|---|
| `main.nf` | the exercise: fill in the five `TODO` |
| `src/solution.nf` | the complete pipeline |
| `modules/` | the processes (DESEQ2 only in `src/solution.nf`; its R script is in `modules/templates/`) |
| `nextflow.config` | parameters, results folders and profiles |
| `samplesheet.csv`, `data/` | three paired-end samples |
| `assets/` | for DESEQ2: the condition of each sample, and the genes to show |
| `reference/salmon_index/` | the Salmon index |
| `Singularity/` | the images (`<tool>.sif`): `pull_images.sh` downloads them, `build_images.sh` builds them, `images.tsv` lists them |
| `containers/` | made by Nextflow: the images it pulls itself (with internet) |
| `rnaseq.sbatch` | the job for Nord4 (a template) |

Always run `nextflow` inside `2.Pipeline_Development`: the paths in `nextflow.config` and in the samplesheet start from this folder.

```bash
nextflow run main.nf -profile apptainer           # the exercise
nextflow run src/solution.nf -profile apptainer   # the solution
```

| Profile | Where | Images |
|---|---|---|
| `apptainer` | your laptop | `Singularity/<tool>.sif` if it is there, else Nextflow downloads it into `containers/` (internet) |
| `singularity` | a computer with Singularity | the same |
| `singularity,slurm` | Nord4 | only `Singularity/<tool>.sif` (`slurm` sets `download_images = false`: no download) |

Without `-profile` there is no container, and the tasks fail with `command not found`.

## 1. Get the new files

From your Day 1 clone (branch `Season2`):

```bash
cd Stepping-Stone-3-Nextflow
git pull
cd 2.Pipeline_Development
```

No clone yet? `git clone -b Season2 https://github.com/FRCB-IDIBAPS/Stepping-Stone-3-Nextflow.git`

## 2. Get the images (one of three ways)

Each way needs internet, and each way puts the five images in `Singularity/<tool>.sif`.

```bash
bash Singularity/pull_images.sh     # a. download them (about 1 GB)
bash Singularity/build_images.sh    # b. or build them with Apptainer (about 4 minutes, 1.4 GB)
```

c. Or by hand: download the five files listed in `Singularity/images.tsv` into `Singularity/`, with the names of the column `file`. For example:

```bash
curl -fL -o Singularity/trim_galore.sif https://depot.galaxyproject.org/singularity/trim-galore:2.1.0--h9ee0642_0
```

## 3. On your laptop (Apptainer)

```bash
nextflow run main.nf -profile apptainer
```

Each module uses `Singularity/<tool>.sif` when the file is there. A missing image is downloaded by Nextflow into `containers/` (with internet), unless `download_images` is `false`: then the task fails.

## 4. On Nord4 (Singularity)

Nord4 has no internet, so no `git clone` there: copy your clone, with the images, from your laptop. On the laptop, mount Nord4 on another folder and copy the clone without the run files. Run `rsync` from the folder that contains `Stepping-Stone-3-Nextflow`. `--no-owner --no-group` keeps Nord4's own user and group: without them, `rsync` tries to give the files your laptop's group and stops with `chgrp ... Permission denied`. `2.Pipeline_Development/containers/` only has the images that Nextflow downloaded on the laptop: Nord4 does not use them. For Nord4, way a (the download) is the safest: those images are the ones tested with Singularity.

```bash
mkdir ~/nord4
sshfs -o workaround=rename <username>@n4login1.bsc.es:<your-folder>/ ~/nord4
rsync -a --no-owner --no-group --exclude work --exclude '.nextflow.log*' --exclude results \
    --exclude 2.Pipeline_Development/containers Stepping-Stone-3-Nextflow ~/nord4/
```

On Nord4, `rnaseq.sbatch` is a template. Open it and replace every `<...>`:

| In `rnaseq.sbatch` | What to type |
|---|---|
| `<your-group>` (2 times) | your SLURM account (your group) |
| `<your-qos>` (2 times) | your SLURM qos |
| `<true-or-false>` | `true`, in lowercase (Nord4 has no internet). With `TRUE`, Nextflow tries to look online and prints `curl: (7) Couldn't connect to server` |
| `<path-to>/Stepping-Stone-3-Nextflow/.nextflow` | the folder `.nextflow` of your copy: it already has Nextflow 25.10.4, the version that `NXF_VER` chooses, so Nord4 does not need to download it |
| `<path-to>` | `<your-folder>/Stepping-Stone-3-Nextflow` |

Your group and qos go to the job (`#SBATCH` lines) and to every task (`--account` and `--qos` on the `nextflow` line). The profile `slurm` sets `download_images = false`: the job uses only the images in `Singularity/`, and never tries to download. Then, inside `2.Pipeline_Development`:

```bash
sbatch rnaseq.sbatch
```

## Sources

- Inspired by Seqera's "Nextflow for RNAseq" training (CC BY-NC-SA 4.0): https://training.nextflow.io/latest/nf4_science/rnaseq/
- Reads and Salmon index: nf-core test datasets for rnaseq (yeast, GSE110004, 50,000 read pairs per sample): https://github.com/nf-core/test-datasets

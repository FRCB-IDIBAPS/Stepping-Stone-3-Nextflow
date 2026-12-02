#!/bin/bash
#SBATCH --job-name=rnaseq
#SBATCH --output=rnaseq_%j.out
#SBATCH --error=rnaseq_%j.err
#SBATCH --account=<your-group>
#SBATCH --qos=<your-qos>
#SBATCH --time=01:00:00

# Send it from 2.Pipeline_Development: sbatch rnaseq.sbatch

ml java/17.0.12 nextflow/26.04.6 singularity

# true on Nord4 (no internet)
export NXF_OFFLINE="<true-or-false>"
# the folder .nextflow of the clone: it has Nextflow 26.04.6
export NXF_HOME="<path-to>/Stepping-Stone-3-Nextflow/.nextflow"
#export NXF_SINGULARITY_LIBRARYDIR="<path-to>/2.Pipeline_Development/Singularity"

# Full process names in the job log (there is no terminal in a job)
export TERMINAL_WIDTH=130

nextflow run main.nf -profile singularity,slurm -resume --account "<your-group>" --qos "<your-qos>"

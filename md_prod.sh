#!/bin/bash
#PBS -N md_production
#PBS -q bix
#PBS -e md_prod.err
#PBS -l ncpus=16
#PBS -l mem=128GB
#PBS -l walltime=24:00:00

cd $PBS_O_WORKDIR
module purge
module load app/GROMACS/2024.2-CPU

# Run with thread pinning enabled to fix the performance warning
gmx_mpi mdrun -v -deffnm md_0_1 

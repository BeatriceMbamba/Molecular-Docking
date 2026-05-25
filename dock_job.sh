#!/bin/bash
#PBS -N docking_job
#PBS -l walltime=02:00:00
#PBS -l ncpus=1
#PBS -e docking_job.err
#PBS -j oe
#PBS -o docking_output.log

cd $PBS_O_WORKDIR

module load app/autodock/1.2.2

for i in {2..21}   # adjust to your ligand count
do
  vina --config runfile.conf \
       --receptor receptor.pdbqt \
       --ligand fix_${i}.pdbqt \
       --cpu=1 \
       --out result_$i.out \
       --log result_$i.log
done

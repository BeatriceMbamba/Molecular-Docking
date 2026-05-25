#!/bin/bash
#PBS -N gromacs_test
#PBS -l walltime=24:00:00
#PBS -l select=1:ncpus=16:ngpus=1:mem=32gb
#PBS -q bix
#PBS -o gromacs_text.out
#PBS -e gromacs_test.err
#PBS -m ae
#PBS -M 31046045@sun.ac.za

cd $PBS_O_WORKDIR

module purge
module load app/GROMACS/2024.2-CPU

#STEP 1: GENERATE TOPOLOGY
gmx_mpi pdb2gmx -f H3_H4.pdb -o H3_H4_processed.gro -water spce

#STEP 2: DEFINE SIMULATION BOX
gmx_mpi editconf -f H3_H4_processed.gro -o H3_H4_box.gro -c -d 1.0 -bt cubic

#STEP 3: SOLVATE THE SYSTEM
gmx_mpi solvate -cp H3_H4_box.gro -cs spc216.gro -o H3_H4_solv.gro -p topol.top

#STEP 4: ADDING IONS
gmx_mpi grompp -f ions.mdp -c H3_H4_solv.gro -p topol.top ions.tpr

#STEP 5: ADDING IONS TO NEUTRALIZE THE SYSTEM
gmx_mpi genion -s ions.tpr -o H3_H4_solv_ions.gro -p topol.top -pname NA -nname CL -neutral

#STEP 6: ENERGY MINIMIZATION
gmx_mpi grompp -f minimum.mdp -c H3_H4_solv_ions.gro -p topol.top -o em.tpr
gmx_mpi mdrun -v -deffnm em

#STEP 7:NVT EQUILIBRATION
gmx_mpi grompp -f nvt.mdp -c em.gro -r em.gro -p topol.top -o nvt.tpr
gmx_mpi mdrun -deffnm nvt

#STEP 8: NPT EQUILIBRATION
gmx_mpi grompp -f npt.mdp -c nvt.gro -r nvt.gro -t nvt.cpt -p topol.top -o npt.tpr
gmx_mpi mdrun -deffnm npt

#STEP 9: PRODUCTION OF MD RUNS
gmx_mpi grompp -f md.mdp -c npt.gro -t npt.cpt -p topol.top -o md_0_1.tpr
gmx_mpi mdrun -deffnm md_0_1

#POST PROCESSING TRAJECTORY
gmx_mpi trijconv -s md_0_1.tpr -f md_0_1.xtc -o md_0_1noPBC.xtc -pbc mol -center  

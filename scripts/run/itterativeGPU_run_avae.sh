#!/bin/bash

# Ensure the results directory exists
#mkdir -p /iridisfs/ddnb/affinity/experiments/optimisation-VAE-experiment/results/
# change the working directory to the correct experiment results directory
cd /iridisfs/ddnb/affinity/experiments/optimisation-VAE-experiment/results/
# print the working directory
echo working directory set to: `pwd`


# Define arrays for the parameters
limits=(10000)                         # values for --limit
betas=(0.001 0.0025 0.005 0.01 0.05 0.1)                                     # values for --beta
depths=(1 2 4 6 8 16)                                    # values for --depth
channels=(128 512 1024)                        # values for --channels
latent_dims=(12 16 20 32 64 128)                 # values for --latent_dims
lrs=(0.00025)                          # values for --learning
batch=(128)                                       # values for --batch
epochs=(120)                                      # values for --epochs



# Print the number of jobs to be submitted
echo "Number of jobs to be submitted: $((${#betas[@]} * ${#depths[@]} * ${#channels[@]} * ${#latent_dims[@]} * ${#limits[@]} * ${#batch[@]} * ${#epochs[@]} * ${#lrs[@]}))"


# Iterate through the combinations of parameters
for beta in "${betas[@]}"; do
    for depth in "${depths[@]}"; do
        for channel in "${channels[@]}"; do
            for latent_dim in "${latent_dims[@]}"; do
                for limit in "${limits[@]}"; do
                    for b in "${batch[@]}"; do
                        for epoch in "${epochs[@]}"; do
                            for lr in "${lrs[@]}"; do
                                # Construct a unique job name for each combination
                                job_name="avae_b_${beta}_dep_${depth}_chan_${channel}_lat_${latent_dim}_lim_${limit}_batch_${b}_ep_${epoch}_lr_${lr}"
                                
                                # Submit the job with the current combination of parameters
                                sbatch <<- EOF
#!/bin/bash
#SBATCH --job-name=${job_name}
#SBATCH --partition=scavenger_l4
#SBATCH --nodes=1
#SBATCH --gres=gpu:1 
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=6
#SBATCH --time=05:00:00
#SBATCH --mail-type=NONE
#SBATCH --mail-user=mtn1n22@soton.ac.uk
#SBATCH --output=/iridisfs/ddnb/affinity/experiments/optimisation-VAE-experiment/slurm_outputs/run/%j.out

source /iridisfs/ixsoftware/conda/miniconda-py3/etc/profile.d/conda.sh
source activate affinity

# print the conda active environment
echo "conda environment \" "$CONDA_DEFAULT_ENV" \" is active."

# print starting message
echo "Starting affinity-vae-omics script with parameters: beta=${beta}, depth=${depth}, channels=${channel}, latent_dims=${latent_dim}, limit=${limit}, batch=${b}, epochs=${epoch}, lr=${lr}...."

# run the affinity-vae-omics script.
python /iridisfs/ddnb/affinity/affinity-vae-omics/run.py \
    --config_file /iridisfs/ddnb/affinity/experiments/optimisation-VAE-experiment/config.yml \
    --datafile /home/mtn1n22/affinity/experiments/optimisation-VAE-experiment/data/tabulaSapiensbroad_qcbroad_cellType_balanced.h5ad \
    --cell_type_column_name broad_cell_class \
    --new_out \
    --beta ${beta} \
    --depth ${depth} \
    --channels ${channel} \
    --latent_dims ${latent_dim} \
    --limit ${limit} \
    --batch ${b} \
    --epochs ${epoch} \
    --learning ${lr} \
    --gpu
EOF
                            done
                        done
                    done
                done
            done
        done
    done
done
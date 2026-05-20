#!/bin/bash

# Output CSV file
output_csv="/home/mtn1n22/affinity/experiments/optimisation-VAE-experiment/results_parsed.csv"

# List of config keys to extract in the desired order (model and split removed, classifier added)
config_keys=(channels depth latent_dims learning beta gamma affinity pose_dims batch epochs limit classifier)

# Write header in the desired order, now including classifier, n_celltypes, f1_train, f1_valid, and new loss columns
echo "job_id,channels,depth,latent_dims,learning,beta,gamma,affinity,pose_dims,batch,epochs,limit,classifier,partition,gpu,num_cores,elapsed_time,state,n_celltypes,f1_train,f1_valid,train_Loss,train_Recon,train_KLdiv,val_Loss,val_Recon,val_KLdiv" > "$output_csv"

# Find result directories and extract job ids
find /home/mtn1n22/affinity/experiments/optimisation-VAE-experiment/results -maxdepth 1 -type d -name 'results_*' | while read dir; do
    basename=$(basename "$dir")
    job_id=$(echo "$basename" | sed -E 's/^results_([0-9]+)_.*/\1/')

    # Path to slurm output file
    slurm_file="/home/mtn1n22/affinity/experiments/optimisation-VAE-experiment/slurm_outputs/run/${job_id}.out"

    # Default values
    partition=""
    num_cores=""
    state=""
    elapsed_time=""
    gpu=""

    if [[ -f "$slurm_file" ]]; then
        partition=$(grep -m1 '^Partition' "$slurm_file" | awk -F':' '{print $2}' | xargs)
        num_cores=$(grep -m1 '^Num cores' "$slurm_file" | awk -F':' '{print $2}' | xargs)
        state=$(grep -m1 '^State' "$slurm_file" | awk -F':' '{print $2}' | xargs)
        # Extract elapsed time up to the first '(' (not including it), trim whitespace
        elapsed_time=$(grep -m1 '^Elapsed time' "$slurm_file" | awk -F'[: ]+' '{print $3":"$4":"$5}' | xargs)
        gpu=$(grep -m1 '^GPU' "$slurm_file" | awk -F':' '{print $2}' | xargs)
    fi

    # Find config YAML file
    config_dir="$dir/configs"
    config_file=$(find "$config_dir" -maxdepth 1 -type f -name '*.yaml' | head -n 1)

    # Extract config values in the new order
    config_values=()
    if [[ -f "$config_file" ]]; then
        for key in "${config_keys[@]}"; do
            value=$(grep -E "^$key:" "$config_file" | head -n 1 | awk -F':' '{sub(/^ +/, "", $2); print $2}' | xargs)
            config_values+=("$value")
        done
    else
        for key in "${config_keys[@]}"; do
            config_values+=("")
        done
    fi

    # Extract f1_train and f1_valid (last value, last line, last column)
    f1_train_file="$dir/plots/f1_train.csv"
    f1_valid_file="$dir/plots/f1_valid.csv"
    f1_train=""
    f1_valid=""
    n_celltypes=""
    if [[ -f "$f1_train_file" ]]; then
        f1_train=$(tail -n 1 "$f1_train_file" | awk -F',' '{print $NF}' | xargs)
        # Compute n_celltypes as number of columns in header minus 2
        n_celltypes=$(head -n 1 "$f1_train_file" | awk -F',' '{print NF-2}')
    fi
    if [[ -f "$f1_valid_file" ]]; then
        f1_valid=$(tail -n 1 "$f1_valid_file" | awk -F',' '{print $NF}' | xargs)
    fi

    # Extract train/val Loss, Recon, KLdiv from last occurrence in slurm output
    train_Loss=""; train_Recon=""; train_KLdiv=""
    val_Loss=""; val_Recon=""; val_KLdiv=""
    if [[ -f "$slurm_file" ]]; then
        # Get last Training line
        train_line=$(tac "$slurm_file" | grep -m1 'Training : Epoch:' | tac)
        # Get last Validation line
        val_line=$(tac "$slurm_file" | grep -m1 'Validation : Epoch:' | tac)
        if [[ -n "$train_line" ]]; then
            train_Loss=$(echo "$train_line" | awk -F'Loss: ' '{print $2}' | awk -F'|' '{print $1}' | xargs)
            train_Recon=$(echo "$train_line" | awk -F'Recon: ' '{print $2}' | awk -F'|' '{print $1}' | xargs)
            train_KLdiv=$(echo "$train_line" | awk -F'KLdiv: ' '{print $2}' | awk -F'|' '{print $1}' | xargs)
        fi
        if [[ -n "$val_line" ]]; then
            val_Loss=$(echo "$val_line" | awk -F'Loss: ' '{print $2}' | awk -F'|' '{print $1}' | xargs)
            val_Recon=$(echo "$val_line" | awk -F'Recon: ' '{print $2}' | awk -F'|' '{print $1}' | xargs)
            val_KLdiv=$(echo "$val_line" | awk -F'KLdiv: ' '{print $2}' | awk -F'|' '{print $1}' | xargs)
        fi
    fi

    # Write row to CSV in the new order, now including classifier, n_celltypes, f1_train, f1_valid, and new loss columns
    echo -n "$job_id" >> "$output_csv"
    for value in "${config_values[@]}"; do
        echo -n ",$value" >> "$output_csv"
    done
    echo -n ",$partition,$gpu,$num_cores,$elapsed_time,$state,$n_celltypes,$f1_train,$f1_valid,$train_Loss,$train_Recon,$train_KLdiv,$val_Loss,$val_Recon,$val_KLdiv" >> "$output_csv"
    echo "" >> "$output_csv"
done

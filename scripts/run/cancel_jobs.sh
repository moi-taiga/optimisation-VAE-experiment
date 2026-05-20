#!/bin/bash

# Read all running or queued job IDs for this user from Slurm.
mapfile -t all_jobs < <(squeue -u mtn1n22 -h -o "%A")

if [[ ${#all_jobs[@]} -eq 0 ]]; then
  echo "No jobs found for user mtn1n22."
  exit 0
fi

# Calculate how many to cancel 
total=${#all_jobs[@]}
to_cancel=$((total * 30 / 100))

if [[ $to_cancel -eq 0 ]]; then
  to_cancel=1
fi

# Shuffle and pick.
mapfile -t cancel_jobs < <(printf "%s\n" "${all_jobs[@]}" | shuf | head -n "$to_cancel")

# Print jobs being cancelled.
echo "Cancelling $to_cancel out of $total jobs..."

# Cancel each job.
for job in "${cancel_jobs[@]}"; do
  echo "Cancelling job $job"
  scancel "$job"
done

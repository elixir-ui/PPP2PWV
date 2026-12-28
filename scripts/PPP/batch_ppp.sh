#!/usr/bin/env bash

# ============================================================
# PPP2PWV - Batch PPP Processing
#
# Description:
#   Batch processing of daily RINEX observation files
#   using PRIDE PPP-AR.
#
# Usage:
#   bash batch_ppp.sh CONFIG OBS_ROOT YEAR START_DOY END_DOY
#
# Example:
#   bash batch_ppp.sh config_template ./data/obs/2026 2026 242 246
# ============================================================

set -u
shopt -s nullglob

# ------------------------------------------------------------
# 1. Parse input arguments
# ------------------------------------------------------------

if (( $# != 5 )); then
    echo "Usage: $0 CONFIG OBS_ROOT YEAR START_DOY END_DOY"
    exit 1
fi

cfg="$1"
obs_root="$2"
year="$3"
start_doy="$4"
end_doy="$5"

# ------------------------------------------------------------
# 2. Check environment and input parameters
# ------------------------------------------------------------

if ! command -v pdp3 >/dev/null 2>&1; then
    echo "[ERROR] pdp3 command not found."
    exit 1
fi

if [[ ! -f "$cfg" || ! -r "$cfg" ]]; then
    echo "[ERROR] Configuration file is not readable: $cfg"
    exit 1
fi

if [[ ! -d "$obs_root" ]]; then
    echo "[ERROR] Observation directory not found: $obs_root"
    exit 1
fi

if [[ ! "$year" =~ ^[1-9][0-9]{3}$ ||
      ! "$start_doy" =~ ^[0-9]{1,3}$ ||
      ! "$end_doy" =~ ^[0-9]{1,3}$ ]]; then
    echo "[ERROR] Invalid year or DOY format."
    exit 1
fi

start_doy=$((10#$start_doy))
end_doy=$((10#$end_doy))

max_doy=365

if (( year % 400 == 0 ||
      (year % 4 == 0 && year % 100 != 0) )); then
    max_doy=366
fi

if (( start_doy < 1 || end_doy > max_doy ||
      start_doy > end_doy )); then
    echo "[ERROR] Invalid DOY range."
    exit 1
fi

yy="${year: -2}"

# ------------------------------------------------------------
# 3. Initialize statistics
# ------------------------------------------------------------

total=0
success=0
failed=0
missing_days=0

start_time=$SECONDS

echo "========================================"
echo "        PPP2PWV | Batch PPP"
echo "========================================"
echo "Year       : $year"
echo "Start DOY  : $start_doy"
echo "End DOY    : $end_doy"
echo "Config     : $cfg"
echo "Obs root   : $obs_root"
echo "========================================"

# ------------------------------------------------------------
# 4. Process daily RINEX observation files
# ------------------------------------------------------------

for ((d=start_doy; d<=end_doy; d++)); do

    printf -v day "%03d" "$d"

    files=("$obs_root/$day/"*"${day}0.${yy}o")

    if (( ${#files[@]} == 0 )); then
        echo "[WARNING] No observation files for DOY $day"
        ((missing_days += 1))
        continue
    fi

    echo "[INFO] DOY $day: ${#files[@]} files found."

    for file in "${files[@]}"; do

        ((total += 1))

        echo "----------------------------------------"
        echo "[INFO] Processing: ${file##*/}"

        if pdp3 -cfg "$cfg" "$file"; then
            echo "[SUCCESS] ${file##*/}"
            ((success += 1))
        else
            echo "[ERROR] ${file##*/}"
            ((failed += 1))
        fi

    done

done

# ------------------------------------------------------------
# 5. Print processing summary
# ------------------------------------------------------------

elapsed=$((SECONDS - start_time))

echo "========================================"
echo "          Processing Summary"
echo "========================================"
echo "Total files    : $total"
echo "Successful     : $success"
echo "Failed         : $failed"
echo "Missing days   : $missing_days"
echo "Elapsed time   : ${elapsed} s"
echo "========================================"

if (( failed > 0 || total == 0 || missing_days > 0 )); then
    exit 1
fi

exit 0

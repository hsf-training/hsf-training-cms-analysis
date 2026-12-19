#!/bin/bash

INPUT_DIR=$1
OUTPUT_DIR=$2
shift 2
# Optional: names of samples to skim (default: all samples in skim.csv)
SELECTED_SAMPLES=("$@")

# Sanitize input path, XRootD breaks if we double accidentally a slash
if [ "${INPUT_DIR: -1}" = "/" ];
then
    INPUT_DIR=${INPUT_DIR::-1}
fi

# Compile executable
echo ">>> Compile skimming executable ..."
COMPILER=$(root-config --cxx)
FLAGS=$(root-config --cflags --libs)
time $COMPILER -g -O3 -Wall -Wextra -Wpedantic -o skim skim.cxx $FLAGS

# On interrupt (e.g. Ctrl+C), remove the partially written output so that
# only complete skims are picked up by the following steps
CURRENT_OUTPUT=""
trap 'echo ">>> Skimming aborted"; [ -n "${CURRENT_OUTPUT}" ] && rm -f "${CURRENT_OUTPUT}"; exit 130' INT TERM

# Skim samples
while IFS=, read -r SAMPLE XSEC
do
    if [ ${#SELECTED_SAMPLES[@]} -gt 0 ] && [[ ! " ${SELECTED_SAMPLES[*]} " =~ " ${SAMPLE} " ]];
    then
        continue
    fi
    echo ">>> Skim sample ${SAMPLE}"
    INPUT=${INPUT_DIR}/${SAMPLE}.root
    OUTPUT=${OUTPUT_DIR}/${SAMPLE}Skim.root
    LUMI=11467.0 # Integrated luminosity of the unscaled dataset
    SCALE=0.1 # Same fraction as used to down-size the analysis
    CURRENT_OUTPUT=${OUTPUT}
    ./skim $INPUT $OUTPUT $XSEC $LUMI $SCALE
    CURRENT_OUTPUT=""
done < skim.csv

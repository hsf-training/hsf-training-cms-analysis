#!/bin/bash

OUTPUT_DIR=$1


while IFS=, read -r SAMPLE UNUSED
do
    echo ">>> Download sample ${SAMPLE}"
    curl -fSL -o "${OUTPUT_DIR%/}/${SAMPLE}.root" "https://root.cern/files/HiggsTauTauReduced/${SAMPLE}.root"
done < skim.csv

#!/bin/bash

# Configuration
PDI_HOME=/usr/local/pdi
KITCHEN=$PDI_HOME/kitchen.sh
PAN=$PDI_HOME/pan.sh

# Get the directory where this script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
# Assuming the file structure is standard: ../pdi/ingest_pipeline.ktr
TRANSFORMATION="$SCRIPT_DIR/../pdi/ingest_pipeline.ktr"

LOG_FILE="etl_job.log"

echo "Starting PDI ETL Job at $(date)" >> $LOG_FILE

# Run Transformation
# -file: The file to run
# -level: Logging level
$PAN -file="$TRANSFORMATION" -level=Basic >> $LOG_FILE

if [ $? -eq 0 ]; then
    echo "ETL Job Completed Successfully"
else
    echo "ETL Job Failed! Check logs."
fi

#!/bin/bash
# filepath: /Users/harshavardhankuthadi/Desktop/SER502-HAAS-Team14-main/run_haas.sh

# Check if the user provided a file to run
if [ $# -eq 0 ]; then
    echo "Starting HAAS REPL..."
    # Path to the HAAS runner
    HAAS_RUNNER="src/runtime/haas_runner.pl"

    # Check if the HAAS runner exists
    if [ ! -f "$HAAS_RUNNER" ]; then
        echo "Error: HAAS runner not found at $HAAS_RUNNER"
        exit 1
    fi

    # Start the REPL
    swipl -s "$HAAS_RUNNER"
else
    # Path to the HAAS runner
    HAAS_RUNNER="src/runtime/haas_runner.pl"

    # Check if the HAAS runner exists
    if [ ! -f "$HAAS_RUNNER" ]; then
        echo "Error: HAAS runner not found at $HAAS_RUNNER"
        exit 1
    fi

    # Run the HAAS interpreter with the provided file
    swipl -s "$HAAS_RUNNER" -- "$1"
fi
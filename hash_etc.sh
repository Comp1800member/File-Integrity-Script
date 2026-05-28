#!/bin/bash

# Configuration
BASELINE_FILE="/home/jonathanliu/school/COMP8003-assign6/source/etc_hashes.txt"
REPORT_FILE="/home/jonathanliu/school/COMP8003-assign6/source/integrity_report.log"

# Function to generate SHA-256 hashes for files in /etc
make_hashes() {
    find /etc -type f \
    ! -name "$BASELINE_FILE" \
    ! -name '*.tmp' \
    -exec sha256sum {} + 2>/dev/null
}

# Function to generate SHA-256 hashes and create a baseline
create_baseline() {
    echo "Generating baseline..."
    make_hashes > "$BASELINE_FILE"
    echo "Baseline saved to $BASELINE_FILE"
}

# Function to check file integrity
check_integrity() {
    if [ ! -f "$BASELINE_FILE" ]; then
        echo "Error: Baseline file not found. Run with --baseline first."
        exit 1
    fi

    echo "Checking file integrity..."
    TEMP_FILE="temp_hashes.txt"
    make_hashes > "$TEMP_FILE"
    DIFF_OUTPUT=$(diff "$BASELINE_FILE" "$TEMP_FILE")
    if [ -n "$DIFF_OUTPUT" ]; then
        echo "Changes detected! Logging details..."
        echo "$(date): Changes detected" >> "$REPORT_FILE"
        echo "$DIFF_OUTPUT" >> "$REPORT_FILE"
        echo "Integrity check completed. See $REPORT_FILE for details."
    else
        echo "No changes detected."
    fi
    rm "$TEMP_FILE"
}

# Function to display the integrity report
show_report() {
    if [ -f "$REPORT_FILE" ]; then
        cat "$REPORT_FILE"
    else
        echo "No report found. Run --check first."
    fi
}

# Function to parse arguments and execute appropriate function
parse_arguments() {
    if [ -z "$1" ]; then
        echo "Error: No arguments provided."
        echo "Usage: $0 [--baseline] [--check] [--report]"
        exit 1
    fi

    while [ -n "$1" ]; do
        case "$1" in
            --baseline)
                create_baseline
                ;;
            --check)
                check_integrity
                ;;
            --report)
                show_report
                ;;
            *)
                echo "Error: Invalid argument '$1'"
                echo "Usage: $0 [--baseline] [--check] [--report]"
                exit 1
                ;;
        esac
        shift  # Move to the next argument
    done
}

# Main script execution
parse_arguments "$@"

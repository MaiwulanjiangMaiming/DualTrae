#!/bin/bash

SOURCE_APP="/Applications/Trae CN.app"
USER_DATA_DIR_1="$HOME/Library/Application Support/Trae CN"
USER_DATA_DIR_2="$HOME/Library/Application Support/DualTrae CN"

BOLD='\033[1m'
DIM='\033[2m'
RESET='\033[0m'

print_header() {
    printf "\n"
    printf "  ${BOLD}DualTrae${RESET}  —  Quick Launch\n"
    printf "\n"
}

print_success() {
    printf "\n  %s\n" "$1"
}

print_info() {
    printf "  %s\n" "$1"
}

print_header

if [ ! -d "$SOURCE_APP" ]; then
    printf "  Trae CN not found. Please install it first.\n"
    exit 1
fi

if [ ! -d "$USER_DATA_DIR_2" ]; then
    print_info "Creating second instance data directory..."
    mkdir -p "$USER_DATA_DIR_2"
fi

printf "\n"
printf "  ${DIM}─────────────────────────────────────${RESET}\n"
printf "\n"
print_success "Launching second Trae CN instance"
printf "\n"
printf "  Instance 1: %s\n" "$USER_DATA_DIR_1"
printf "  Instance 2: %s\n" "$USER_DATA_DIR_2"
printf "\n"
printf "  Instances are fully isolated:\n"
printf "    - Separate settings and plugins\n"
printf "    - Separate login sessions\n"
printf "    - Separate workspace history\n"
printf "\n"

nohup "$SOURCE_APP/Contents/MacOS/Electron" \
    --user-data-dir="$USER_DATA_DIR_2" \
    > /dev/null 2>&1 &

sleep 2

if pgrep -f "user-data-dir.*DualTrae CN" > /dev/null; then
    print_success "Second instance launched"
else
    printf "  Launch may have failed, please check for errors\n"
fi

printf "\n"

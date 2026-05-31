#!/bin/bash
set -e

APP_NAME="DualTrae CN"
SOURCE_APP="/Applications/Trae CN.app"
TARGET_APP="/Applications/DualTrae CN.app"
BUNDLE_ID="cn.trae.app.dual"

BOLD='\033[1m'
DIM='\033[2m'
RESET='\033[0m'

print_header() {
    printf "\n"
    printf "  ${BOLD}DualTrae${RESET}  —  Trae Multi-Instance Installer\n"
    printf "\n"
}

print_step() {
    printf "  %s  %s\n" "$1" "$2"
}

print_done() {
    printf "  ${DIM}✓${RESET} %s\n" "$1"
}

print_success() {
    printf "\n  %s\n" "$1"
}

print_warn() {
    printf "  %s\n" "$1"
}

print_error() {
    printf "  %s\n" "$1"
    exit 1
}

print_header

if [ ! -d "$SOURCE_APP" ]; then
    print_error "Trae CN not found. Please install it first."
fi

if [ -d "$TARGET_APP" ]; then
    print_warn "Existing DualTrae CN.app detected"
    read -p "  Overwrite? [y/N] " -n 1 -r
    printf "\n"
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        printf "  Cancelled.\n"
        exit 0
    fi
    sudo rm -rf "$TARGET_APP"
fi

print_step "1/8" "Copying Trae CN.app"
sudo cp -R "$SOURCE_APP" "$TARGET_APP"
print_done "Copy complete"

print_step "2/8" "Updating Bundle Identifier"
sudo /usr/libexec/PlistBuddy \
    -c "Set :CFBundleIdentifier $BUNDLE_ID" \
    "$TARGET_APP/Contents/Info.plist"
print_done "Bundle ID set"

print_step "3/8" "Updating app name"
sudo /usr/libexec/PlistBuddy \
    -c "Set :CFBundleDisplayName '$APP_NAME'" \
    "$TARGET_APP/Contents/Info.plist"
sudo /usr/libexec/PlistBuddy \
    -c "Set :CFBundleName '$APP_NAME'" \
    "$TARGET_APP/Contents/Info.plist"

for strings_file in "$TARGET_APP"/Contents/Resources/*.lproj/InfoPlist.strings; do
    if [ -f "$strings_file" ]; then
        sudo /usr/libexec/PlistBuddy \
            -c "Set :CFBundleDisplayName '$APP_NAME'" "$strings_file" 2>/dev/null || true
        sudo /usr/libexec/PlistBuddy \
            -c "Set :CFBundleName '$APP_NAME'" "$strings_file" 2>/dev/null || true
    fi
done
print_done "Name updated"

print_step "4/8" "Removing old signatures"
sudo rm -rf "$TARGET_APP/Contents/_CodeSignature"
print_done "Signatures removed"

print_step "5/8" "Fixing permissions"
sudo chown -R "$(whoami):staff" "$TARGET_APP"
sudo chmod -R u+rwX "$TARGET_APP"
print_done "Permissions fixed"

print_step "6/8" "Removing quarantine attributes"
sudo xattr -rd com.apple.quarantine "$TARGET_APP" 2>/dev/null || true
print_done "Quarantine removed"

print_step "7/8" "Re-signing Helper apps"
for helper in "$TARGET_APP"/Contents/Frameworks/*Helper*.app; do
    if [ -d "$helper" ]; then
        sudo rm -rf "$helper/Contents/_CodeSignature" 2>/dev/null || true
        sudo codesign --force --sign - --options runtime "$helper" 2>/dev/null || true
    fi
done
print_done "Helpers signed"

print_step "8/8" "Re-signing main app"
sudo codesign --force --deep --sign - --options runtime "$TARGET_APP" 2>&1 | tail -5
print_done "App signed"

sudo touch "$TARGET_APP"
sudo killall Dock 2>/dev/null || true

printf "\n"
printf "  ${DIM}─────────────────────────────────────${RESET}\n"
printf "\n"
print_success "Installation complete"
printf "\n"
printf "  Trae CN      → Instance 1 (original)\n"
printf "  DualTrae CN  → Instance 2 (duplicate)\n"
printf "\n"

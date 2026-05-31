#!/bin/bash
set -e

APP_NAME="DualTrae CN"
LAUNCHER_APP="/Applications/DualTrae CN.app"
SOURCE_APP="/Applications/Trae CN.app"
ICON_SOURCE="/Applications/Trae CN.app/Contents/Resources/Trae CN.icns"

BOLD='\033[1m'
RESET='\033[0m'

print_header() {
    printf "\n"
    printf "  ${BOLD}DualTrae${RESET}  —  Launcher Creator\n"
    printf "\n"
}

print_done() {
    printf "  %s\n" "$1"
}

print_success() {
    printf "\n  %s\n" "$1"
}

print_header

if [ -d "$LAUNCHER_APP" ]; then
    printf "  Removing old launcher...\n"
    sudo rm -rf "$LAUNCHER_APP"
fi

print_done "Creating app structure..."
mkdir -p "$LAUNCHER_APP/Contents/MacOS"

print_done "Creating launch script..."
cat > "$LAUNCHER_APP/Contents/MacOS/DualTrae CN" << 'EOF'
#!/bin/bash
SOURCE_APP="/Applications/Trae CN.app"
USER_DATA_DIR="$HOME/Library/Application Support/DualTrae CN"

mkdir -p "$USER_DATA_DIR"

exec "$SOURCE_APP/Contents/MacOS/Electron" \
    --user-data-dir="$USER_DATA_DIR" \
    "$@"
EOF

chmod +x "$LAUNCHER_APP/Contents/MacOS/DualTrae CN"

print_done "Creating Info.plist..."
cat > "$LAUNCHER_APP/Contents/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>DualTrae CN</string>
    <key>CFBundleIdentifier</key>
    <string>com.dualtrae.launcher</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>10.10</string>
    <key>LSUIElement</key>
    <false/>
</dict>
</plist>
EOF

if [ -f "$ICON_SOURCE" ]; then
    print_done "Copying icon..."
    cp "$ICON_SOURCE" "$LAUNCHER_APP/Contents/Resources/AppIcon.icns" 2>/dev/null || true
fi

print_done "Signing app..."
codesign --force --sign - "$LAUNCHER_APP" 2>/dev/null || true

sudo touch "$LAUNCHER_APP"
killall Dock 2>/dev/null || true

printf "\n"
printf "  ─────────────────────────────────────\n"
printf "\n"
print_success "Launcher created"
printf "\n"
printf "  Location: %s\n" "$LAUNCHER_APP"
printf "\n"
printf "  Usage:\n"
printf "    1. Find DualTrae CN in Launchpad\n"
printf "    2. Click to launch second Trae CN instance\n"
printf "    3. Independent icon appears in Dock\n"
printf "\n"
printf "  Data isolation:\n"
printf "    Instance 1: ~/Library/Application Support/Trae CN\n"
printf "    Instance 2: ~/Library/Application Support/DualTrae CN\n"
printf "\n"

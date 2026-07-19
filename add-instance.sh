#!/bin/bash
set -e

# ============================================================================
#  DualTrae — Trae Multi-Instance Manager
#  Run once → creates the next instance. Max 4 instances total.
#  Each instance gets a unique name, Bundle ID, data dir, and icon color.
# ============================================================================

SOURCE_APP="/Applications/Trae CN.app"
MAX_INSTANCES=4

# Instance #2..#4 metadata: prefix (for name + bundle id) and icon scheme.
# Index = instance number (2,3,4).
PREFIX[2]="Dual"      # DualTrae CN
PREFIX[3]="Tri"       # TriTrae CN
PREFIX[4]="Quad"      # QuadTrae CN

SCHEME[2]="aurora"
SCHEME[3]="neon"
SCHEME[4]="lava"

SCHEME_NAME[2]="Aurora (Blue)"
SCHEME_NAME[3]="Neon (Pink)"
SCHEME_NAME[4]="Lava (Orange)"

BOLD='\033[1m'
DIM='\033[2m'
RESET='\033[0m'

print_header() {
    printf "\n"
    printf "  ${BOLD}DualTrae${RESET}  —  Multi-Instance Manager\n"
    printf "\n"
}

print_step()  { printf "  ${DIM}%s${RESET}  %s\n" "$1" "$2"; }
print_done()  { printf "  ${DIM}✓${RESET} %s\n" "$1"; }
print_info()  { printf "  %s\n" "$1"; }
print_warn()  { printf "  %s\n" "$1"; }
print_fail()  { printf "  %s\n" "$1"; exit 1; }

app_path()   { echo "/Applications/${PREFIX[$1]}Trae CN.app"; }
bundle_id()  { echo "cn.trae.app.$(echo "${PREFIX[$1]}" | tr '[:upper:]' '[:lower:]')"; }
data_dir()   { echo "$HOME/Library/Application Support/${PREFIX[$1]}Trae CN"; }

# ----------------------------------------------------------------------------
# Pre-flight checks
# ----------------------------------------------------------------------------
print_header

if [ ! -d "$SOURCE_APP" ]; then
    print_fail "Trae CN not found at $SOURCE_APP. Install it first."
fi

# Check python deps for icon generation (non-fatal — icon is a nice-to-have)
HAS_ICON_DEPS=0
if python3 -c "import PIL, numpy" 2>/dev/null; then
    HAS_ICON_DEPS=1
fi

# ----------------------------------------------------------------------------
# Detect which instances already exist
# ----------------------------------------------------------------------------
EXISTING=()
for i in 2 3 4; do
    if [ -d "$(app_path "$i")" ]; then
        EXISTING+=("$i")
    fi
done

printf "  ${DIM}Existing instances:${RESET}\n"
printf "    1) Trae CN        (original)\n"
for i in "${EXISTING[@]}"; do
    printf "    %s) %sTrae CN\n" "$i" "${PREFIX[$i]}"
done
printf "\n"

# ----------------------------------------------------------------------------
# Pick the next instance number
# ----------------------------------------------------------------------------
NEXT=""
for i in 2 3 4; do
    if [ ! -d "$(app_path "$i")" ]; then
        NEXT="$i"
        break
    fi
done

if [ -z "$NEXT" ]; then
    print_warn "Already at the maximum of $MAX_INSTANCES instances."
    printf "  To create more, remove one of them first:\n"
    for i in 2 3 4; do
        printf "    rm -rf \"%s\"\n" "$(app_path "$i")"
    done
    printf "\n"
    exit 0
fi

TOTAL=$((NEXT))  # after creation, this many instances will exist
APP_NAME="${PREFIX[$NEXT]}Trae CN"
TARGET_APP="$(app_path "$NEXT")"
BUNDLE="$(bundle_id "$NEXT")"

printf "  Creating instance ${BOLD}%s${RESET} of %s...\n" "$NEXT" "$MAX_INSTANCES"
printf "    Name      : %s\n" "$APP_NAME"
printf "    Bundle ID : %s\n" "$BUNDLE"
printf "    Data dir  : %s\n" "$(data_dir "$NEXT")"
printf "\n"

# ----------------------------------------------------------------------------
# Build steps (dynamic numbering)
# ----------------------------------------------------------------------------
STEPS=()
STEPS+=("Copying Trae CN.app")
if [ "$HAS_ICON_DEPS" = "1" ]; then
    STEPS+=("Updating Bundle Identifier & name")
    STEPS+=("Removing old signatures")
    STEPS+=("Fixing permissions & quarantine")
    STEPS+=("Re-signing Helper apps")
    STEPS+=("Re-signing main app")
    STEPS+=("Generating unique icon (${SCHEME_NAME[$NEXT]})")
else
    STEPS+=("Updating Bundle Identifier & name")
    STEPS+=("Removing old signatures")
    STEPS+=("Fixing permissions & quarantine")
    STEPS+=("Re-signing Helper apps")
    STEPS+=("Re-signing main app")
fi
TOTAL_STEPS=${#STEPS[@]}

n=1
print_step "$n/$TOTAL_STEPS" "${STEPS[$((n-1))]}"
sudo cp -R "$SOURCE_APP" "$TARGET_APP"
print_done "Copy complete"
n=$((n+1))

print_step "$n/$TOTAL_STEPS" "${STEPS[$((n-1))]}"
sudo /usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier $BUNDLE" "$TARGET_APP/Contents/Info.plist"
sudo /usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName '$APP_NAME'" "$TARGET_APP/Contents/Info.plist"
sudo /usr/libexec/PlistBuddy -c "Set :CFBundleName '$APP_NAME'" "$TARGET_APP/Contents/Info.plist"
for strings_file in "$TARGET_APP"/Contents/Resources/*.lproj/InfoPlist.strings; do
    if [ -f "$strings_file" ]; then
        sudo /usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName '$APP_NAME'" "$strings_file" 2>/dev/null || true
        sudo /usr/libexec/PlistBuddy -c "Set :CFBundleName '$APP_NAME'" "$strings_file" 2>/dev/null || true
    fi
done
print_done "Identity updated"
n=$((n+1))

print_step "$n/$TOTAL_STEPS" "${STEPS[$((n-1))]}"
sudo rm -rf "$TARGET_APP/Contents/_CodeSignature"
print_done "Signatures removed"
n=$((n+1))

print_step "$n/$TOTAL_STEPS" "${STEPS[$((n-1))]}"
sudo chown -R "$(whoami):staff" "$TARGET_APP"
sudo chmod -R u+rwX "$TARGET_APP"
sudo xattr -rd com.apple.quarantine "$TARGET_APP" 2>/dev/null || true
print_done "Permissions & quarantine handled"
n=$((n+1))

print_step "$n/$TOTAL_STEPS" "${STEPS[$((n-1))]}"
for helper in "$TARGET_APP"/Contents/Frameworks/*Helper*.app; do
    if [ -d "$helper" ]; then
        sudo rm -rf "$helper/Contents/_CodeSignature" 2>/dev/null || true
        sudo codesign --force --sign - --options runtime "$helper" 2>/dev/null || true
    fi
done
print_done "Helpers signed"
n=$((n+1))

print_step "$n/$TOTAL_STEPS" "${STEPS[$((n-1))]}"
sudo codesign --force --deep --sign - --options runtime "$TARGET_APP" 2>&1 | tail -2
print_done "App signed"
n=$((n+1))

# ----------------------------------------------------------------------------
# Icon generation (unique per instance, guaranteed non-repeating)
# ----------------------------------------------------------------------------
if [ "$HAS_ICON_DEPS" = "1" ]; then
    print_step "$n/$TOTAL_STEPS" "${STEPS[$((n-1))]}"
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    if python3 "$SCRIPT_DIR/generate-icon.py" "$TARGET_APP" "${SCHEME[$NEXT]}" >/dev/null 2>&1; then
        print_done "Icon: ${SCHEME_NAME[$NEXT]}"
    else
        print_warn "Icon generation skipped (script error). App still works with default icon."
    fi
    n=$((n+1))
else
    printf "\n"
    print_warn "Python deps (Pillow, numpy) missing — skipping custom icon."
    printf "  Install them to get a unique color: ${DIM}pip install Pillow numpy${RESET}\n"
    printf "  Then re-run this script's icon step:\n"
    printf "    ${DIM}python3 generate-icon.py \"%s\" %s${RESET}\n" "$TARGET_APP" "${SCHEME[$NEXT]}"
fi

# ----------------------------------------------------------------------------
# Refresh Dock / Launchpad
# ----------------------------------------------------------------------------
sudo touch "$TARGET_APP"
sudo killall Dock 2>/dev/null || true

# ----------------------------------------------------------------------------
# Summary
# ----------------------------------------------------------------------------
printf "\n"
printf "  ${DIM}─────────────────────────────────────────${RESET}\n"
printf "\n"
printf "  ${BOLD}Instance %s ready${RESET}\n" "$NEXT"
printf "\n"
printf "  Your Trae instances now:\n"
printf "    1) Trae CN        ~/Library/Application Support/Trae CN\n"
for i in 2 3 4; do
    if [ -d "$(app_path "$i")" ]; then
        printf "    %s) %sTrae CN   %s\n" "$i" "${PREFIX[$i]}" "$(data_dir "$i")"
    fi
done
printf "\n"
REMAINING=$((MAX_INSTANCES - TOTAL))
if [ "$REMAINING" -gt 0 ]; then
    printf "  ${DIM}Run again to add more (%d slot%s left).${RESET}\n" "$REMAINING" "$([ $REMAINING -gt 1 ] && echo s || echo)"
else
    printf "  ${DIM}Maximum of %d instances reached.${RESET}\n" "$MAX_INSTANCES"
fi
printf "\n"

<div align="center">

# DualTrae

**Run multiple Trae instances on macOS with one click**

Duplicate and modify Bundle Identifier for truly independent Trae instances with fully isolated configurations.

[![Platform](https://img.shields.io/badge/platform-macOS%2010.15%2B-blue)](https://www.apple.com/macos)
[![License](https://img.shields.io/badge/license-CC%20BY--NC%204.0-lightgrey)](LICENSE)

[中文](README.md)

</div>

---

## Features

- **Fully Isolated**: Each instance has independent settings, plugins, login state, and workspace history
- **Multiple Methods**: App duplication, CLI quick launch, and standalone launcher
- **Custom Icons**: 8 color schemes to easily distinguish different instances
- **Safe & Secure**: Preserves Hardened Runtime, no system security compromise

## Use Cases

- Separate work and personal accounts
- Isolate different project environments
- Handle multiple codebases simultaneously
- Test different configurations or plugin combinations

---

## Quick Start

### Method 1: One-Click App Duplication (Recommended)

```bash
git clone https://github.com/yourusername/DualTrae.git
cd DualTrae
chmod +x install.sh
./install.sh
```

This creates `DualTrae CN.app` in `/Applications`, completely independent from the original Trae CN.

### Method 2: CLI Quick Launch

```bash
chmod +x launch.sh
./launch.sh
```

Launches a second Trae instance without creating a separate app. Both instances share the same app bundle.

### Method 3: Create Standalone Launcher

```bash
chmod +x create-launcher.sh
./create-launcher.sh
```

Creates an independent Automator app with its own icon in the Dock.

---

## Custom Icon Colors

After creating DualTrae CN.app with Method 1, run:

```bash
pip install Pillow numpy
python3 generate-icon.py
```

Choose a color scheme:

| # | Scheme | Style |
|---|--------|-------|
| 1 | **Aurora** — Aurora Blue | Cool tones, recommended |
| 2 | **Neon** — Neon Pink | Purple-pink gradient |
| 3 | **Lava** — Lava Orange | Orange-gold warm |
| 4 | **Cyber** — Cyber Purple | Purple tones |
| 5 | **Ocean** — Ocean Cyan | Cyan-green tones |
| 6 | **Sunset** — Sunset Red | Red-orange warm |
| 7 | **Forest** — Forest Green | Green tones |
| 8 | **Gold** — Luxury Gold | Gold tones |

---

## Why This Project

Trae on macOS (built on Electron) does not allow multiple instances of the same app by default. Double-clicking the icon twice only activates the existing window.

This project achieves multi-instance through:

1. Duplicating the original app bundle
2. Modifying Bundle Identifier (`cn.trae.app.dual`)
3. Changing the app display name
4. Cleaning and re-signing (preserving Hardened Runtime)
5. Removing macOS quarantine attributes (Gatekeeper)
6. Fixing Electron Helper subprocess signatures

### Comparison

| Method | Principle | Result |
|--------|-----------|--------|
| `open -n Trae.app` | Force new instance | ❌ Electron detects existing instance |
| `--user-data-dir` | Specify data directory | ⚠️ Works, but shares same app bundle |
| **Modify Bundle ID** | Duplicate & change ID | ✅ Fully independent, most stable |

---

## Manual Install (Optional)

If you prefer not to use the script:

```bash
# Duplicate app
sudo cp -R "/Applications/Trae CN.app" "/Applications/DualTrae CN.app"

# Change Bundle ID
sudo /usr/libexec/PlistBuddy \
    -c "Set :CFBundleIdentifier cn.trae.app.dual" \
    "/Applications/DualTrae CN.app/Contents/Info.plist"

# Rename
sudo /usr/libexec/PlistBuddy \
    -c "Set :CFBundleDisplayName 'DualTrae CN'" \
    "/Applications/DualTrae CN.app/Contents/Info.plist"
sudo /usr/libexec/PlistBuddy \
    -c "Set :CFBundleName 'DualTrae CN'" \
    "/Applications/DualTrae CN.app/Contents/Info.plist"

# Clean signatures
sudo rm -rf "/Applications/DualTrae CN.app/Contents/_CodeSignature"

# Remove quarantine
sudo xattr -rd com.apple.quarantine "/Applications/DualTrae CN.app"

# Fix Helper signatures
for helper in "/Applications/DualTrae CN.app"/Contents/Frameworks/*Helper*.app; do
    if [ -d "$helper" ]; then
        sudo rm -rf "$helper/Contents/_CodeSignature"
        sudo codesign --force --sign - --options runtime "$helper"
    fi
done

# Re-sign main app
sudo codesign --force --deep --sign - --options runtime "/Applications/DualTrae CN.app"

# Refresh Dock
sudo touch "/Applications/DualTrae CN.app" && sudo killall Dock
```

---

## Configuration Isolation

Data directories are completely independent:

| Instance | Data Directory |
|----------|----------------|
| Trae CN (Original) | `~/Library/Application Support/Trae CN` |
| DualTrae CN (Duplicate) | `~/Library/Application Support/DualTrae CN` |

This means:
- Different settings and preferences
- Different plugin installations
- Different login accounts
- Different workspace/project history
- Different AI conversation history

---

## Usage

- **Trae CN** — Log in to first account / work on first project
- **DualTrae CN** — Log in to second account / work on second project

Notifications are independent between the two apps. Different icons make them easy to tell apart. Notification settings can be configured separately in System Settings.

> **After Trae updates**: DualTrae CN won't auto-update. Re-run `install.sh` to ensure it's based on the latest version.

---

## Uninstall

```bash
sudo rm -rf "/Applications/DualTrae CN.app"
rm -rf ~/Library/Application Support/DualTrae CN
```

---

## Requirements

- macOS 10.15 or later
- [Trae CN](https://www.trae.ai/) installed
- Python 3.8+ (only needed for the icon generator)

---

## Disclaimer

This project is for personal learning and research purposes only. It is not affiliated with Trae official. Users assume all responsibility for any issues arising from the use of this tool.

---

## License

This project is licensed under [CC BY-NC 4.0](LICENSE).

- ✅ Personal use, learning, modification, and sharing allowed
- ❌ **Commercial use prohibited**
- ❌ Use for profit prohibited

See [LICENSE](LICENSE) for details.

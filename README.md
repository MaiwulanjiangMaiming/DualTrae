<div align="center">

# DualTrae

**macOS Trae 多开工具 · 一键安装**

通过复制应用并修改 Bundle Identifier，实现多个 Trae 实例独立运行，配置完全隔离。

[![Platform](https://img.shields.io/badge/platform-macOS%2010.15%2B-blue)](https://www.apple.com/macos)
[![License](https://img.shields.io/badge/license-CC%20BY--NC%204.0-lightgrey)](LICENSE)

[English](README_EN.md)

</div>

---

## 功能特性

- **智能多开**：每运行一次自动创建下一个实例，最多 4 个实例
- **完全隔离**：每个实例拥有独立的配置、插件、登录状态和工作区历史
- **自动配色**：每个实例自动分配唯一图标颜色，绝不重复
- **多种方案**：支持多开管理、应用复制、命令行快速启动、独立启动器
- **安全可靠**：保留 Hardened Runtime，不影响系统安全

## 适用场景

- 工作账号与个人账号分离
- 不同项目环境隔离
- 同时处理多个代码库
- 测试不同配置或插件组合

---

## 快速开始

### 方案一：智能多开（推荐）

每运行一次自动创建下一个 Trae 实例，最多 4 个，每个图标颜色不同：

```bash
git clone https://github.com/MaiwulanjiangMaiming/DualTrae.git
cd DualTrae
chmod +x add-instance.sh
./add-instance.sh        # 创建实例 2（DualTrae CN · 极光蓝）
./add-instance.sh        # 创建实例 3（TriTrae CN · 霓虹粉）
./add-instance.sh        # 创建实例 4（QuadTrae CN · 熔岩橙）
./add-instance.sh        # 已达上限，提示并退出
```

脚本会自动检测已有实例，补齐空缺编号，并给每个实例分配**固定且不重复**的图标颜色。

| 实例 | 应用名 | Bundle ID | 图标配色 |
|:---:|:---|:---|:---|
| 1 | Trae CN（原版） | `cn.trae.app` | 原版绿色 |
| 2 | DualTrae CN | `cn.trae.app.dual` | Aurora 极光蓝 |
| 3 | TriTrae CN | `cn.trae.app.tri` | Neon 霓虹粉 |
| 4 | QuadTrae CN | `cn.trae.app.quad` | Lava 熔岩橙 |

> 自定义图标需要 Python 依赖：`pip install Pillow numpy`。若未安装，脚本会跳过图标步骤但应用仍可正常使用。

### 方案二：一键复制单个应用

```bash
chmod +x install.sh
./install.sh
```

执行后会在 `/Applications` 目录创建 `DualTrae CN.app`，与原版 Trae CN 完全独立。

### 方案三：命令行快速启动

```bash
chmod +x launch.sh
./launch.sh
```

不创建独立应用，直接启动第二个 Trae 实例。两个实例共用同一个 App 包。

### 方案四：创建独立启动器

```bash
chmod +x create-launcher.sh
./create-launcher.sh
```

创建一个独立的 Automator 应用，Dock 中显示独立图标。

---

## 更换图标颜色

为任意已存在的 Trae 实例单独生成图标：

```bash
pip install Pillow numpy
# 交互模式
python3 generate-icon.py
# 或直接指定目标应用和配色
python3 generate-icon.py "/Applications/TriTrae CN.app" neon
```

可选配色方案：

| 编号 | 配色 | 风格 |
|:---:|:---|:---|
| 1 | **Aurora** — 极光蓝 | 冷色调，推荐 |
| 2 | **Neon** — 霓虹粉 | 紫粉渐变 |
| 3 | **Lava** — 熔岩橙 | 橙金暖色 |
| 4 | **Cyber** — 赛博紫 | 紫色系 |
| 5 | **Ocean** — 深海青 | 青绿色系 |
| 6 | **Sunset** — 日落红 | 红橙暖色 |
| 7 | **Forest** — 森林绿 | 绿色系 |
| 8 | **Gold** — 奢华金 | 金色系 |

---

## 为什么需要这个项目

macOS 上的 Trae（基于 Electron）默认不允许同一个 App 同时运行多个实例。直接双击图标两次，第二次只会激活已打开的窗口。

本项目通过以下技术手段实现多开：

1. 复制原始应用包
2. 修改 Bundle Identifier（`cn.trae.app.dual`）
3. 修改应用显示名称
4. 清理并重新签名（保留 Hardened Runtime）
5. 移除 macOS 隔离属性（Gatekeeper）
6. 修复 Electron Helper 子进程签名

### 与其他方案的对比

| 方案 | 原理 | 效果 |
|:---|:---|:---|
| `open -n Trae.app` | 强制新实例 | ❌ Electron 会检测已有实例 |
| `--user-data-dir` | 指定数据目录 | ⚠️ 可行，但共用同一个 App 包 |
| **修改 Bundle ID** | 复制应用并改 ID | ✅ 完全独立，最稳定 |

---

## 手动安装（可选）

如果你不想用脚本，可以手动执行每一步：

```bash
# 复制应用
sudo cp -R "/Applications/Trae CN.app" "/Applications/DualTrae CN.app"

# 修改 Bundle ID
sudo /usr/libexec/PlistBuddy \
    -c "Set :CFBundleIdentifier cn.trae.app.dual" \
    "/Applications/DualTrae CN.app/Contents/Info.plist"

# 修改名称
sudo /usr/libexec/PlistBuddy \
    -c "Set :CFBundleDisplayName 'DualTrae CN'" \
    "/Applications/DualTrae CN.app/Contents/Info.plist"
sudo /usr/libexec/PlistBuddy \
    -c "Set :CFBundleName 'DualTrae CN'" \
    "/Applications/DualTrae CN.app/Contents/Info.plist"

# 清理签名
sudo rm -rf "/Applications/DualTrae CN.app/Contents/_CodeSignature"

# 移除隔离属性
sudo xattr -rd com.apple.quarantine "/Applications/DualTrae CN.app"

# 修复 Helper 签名
for helper in "/Applications/DualTrae CN.app"/Contents/Frameworks/*Helper*.app; do
    if [ -d "$helper" ]; then
        sudo rm -rf "$helper/Contents/_CodeSignature"
        sudo codesign --force --sign - --options runtime "$helper"
    fi
done

# 重新签名主应用
sudo codesign --force --deep --sign - --options runtime "/Applications/DualTrae CN.app"

# 刷新 Dock
sudo touch "/Applications/DualTrae CN.app" && sudo killall Dock
```

---

## 配置隔离

两个实例的数据目录完全独立：

| 实例 | 数据目录 |
|:---|:---|
| Trae CN（原版） | `~/Library/Application Support/Trae CN` |
| DualTrae CN（复制版） | `~/Library/Application Support/DualTrae CN` |

这意味着：
- 不同的设置和偏好
- 不同的插件安装
- 不同的登录账号
- 不同的工作区/项目历史
- 不同的 AI 对话历史

---

## 使用说明

- **Trae CN** — 登录第一个账号 / 处理第一个项目
- **DualTrae CN** — 登录第二个账号 / 处理第二个项目
- **TriTrae CN** — 登录第三个账号 / 处理第三个项目
- **QuadTrae CN** — 登录第四个账号 / 处理第四个项目

各应用的通知相互独立，图标颜色不同，一眼就能区分。通知设置可在系统设置中分别配置。

> **Trae 更新后**：复制的实例不会自动更新。建议重新运行 `add-instance.sh`（或 `install.sh`）以基于最新版本。

---

## 卸载

卸载单个实例：

```bash
# 例如卸载实例 3
sudo rm -rf "/Applications/TriTrae CN.app"
rm -rf ~/Library/Application\ Support/TriTrae\ CN
```

卸载所有复制的实例：

```bash
sudo rm -rf "/Applications/DualTrae CN.app" "/Applications/TriTrae CN.app" "/Applications/QuadTrae CN.app"
rm -rf ~/Library/Application\ Support/DualTrae\ CN ~/Library/Application\ Support/TriTrae\ CN ~/Library/Application\ Support/QuadTrae\ CN
```

---

## 系统要求

- macOS 10.15 或更高版本
- 已安装 [Trae CN](https://www.trae.ai/)
- Python 3.8+（仅图标生成器需要）

---

## 免责声明

本项目为个人学习研究用途，与 Trae 官方无关。使用本工具产生的任何问题由使用者自行承担。

---

## 许可证

本项目采用 [CC BY-NC 4.0](LICENSE) 许可证授权。

- ✅ 允许个人使用、学习、修改、分享
- ❌ **禁止商业用途**
- ❌ 禁止用于盈利目的

详见 [LICENSE](LICENSE) 文件。

<div align="center">

# 🔍 FILE FINDER (`findfile.sh`)

### ✨ `BEYOND RAW VISION ── CRYSTAL CODE` ✨

[![Bash](https://img.shields.io/badge/Bash-4.4%2B-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)](https://www.gnu.org/software/bash/)
[![Platform](https://img.shields.io/badge/Platform-Termux%20%7C%20Linux%20%7C%20macOS%20%7C%20WSL%20%7C%20Windows-0078D6?style=for-the-badge)](#supported-platforms)
[![License](https://img.shields.io/badge/Status-Active-FF6F00?style=for-the-badge)](#quick-start)

**A fast, 256-color command-line file search utility built in pure Bash.**  
Find any file across your device or drives in seconds — zero external bloat.

</div>

---

## ⚡ Quick Start

```bash
chmod +x findfile.sh
./findfile.sh
```

> **Alternative:** Run directly with `bash findfile.sh` or view help via `bash findfile.sh -h`

---

## 🖥️ Terminal Preview

```text
  F I L E   F I N D E R
  ✨ BEYOND RAW VISION ── CRYSTAL CODE ✨
  <\> Code by Hansraj
  [h] Help    [e] or [0] Exit

Enter file name (h = help, e = exit): rep
Enter extension (Enter = skip, e = exit): pdf
Searching in: /sdcard /data/data/com.termux/files/home
Found 2 results.
----------------------------
  1) /sdcard/Documents/my_report.pdf
  2) /sdcard/Download/Report_2026.pdf
----------------------------
Select a number (h = help, e or 0 = exit): 1

Full Path: /sdcard/Documents/my_report.pdf
```

---

## ✨ Key Features

| Feature | Description |
| :--- | :--- |
| 🎨 **Folder Color-Coding** | Every folder gets a unique color from a **36-color bright palette** — files in the same folder always match. |
| 🌍 **Auto Platform Detection** | Automatically scans the right storage & drives for Termux, Linux, macOS, WSL, and Windows. |
| 🔎 **Smart Partial Search** | Case-insensitive matching (`rep` finds `Report.txt` & `my_report.pdf`). Special characters (`[ ] * ?`) work safely. |
| 📄 **Clean Pagination** | Displays results **20 at a time** so your terminal never floods. |
| 🪟 **Windows Path Support** | Automatically prints the converted Windows path alongside the Unix path when `cygpath` is available. |

---

## 🎮 Interactive Controls

| Key | Where | Action |
| :--- | :--- | :--- |
| **`Enter`** | Extension prompt | Skip extension filter (search all file types) |
| **`Enter`** | Results list | Load the next **20** results |
| **`1` – `N`** | Selection prompt | Pick a file number to view its full path |
| **`q`** | Results list | Stop listing early and jump to selection |
| **`h`** / **`?`** / **`help`** | Anywhere | Open the built-in help screen |
| **`e`** / **`0`** | Anywhere | Exit immediately |

---

## 📂 Supported Platforms & Scan Paths

| OS / Environment | Auto-Scanned Locations |
| :--- | :--- |
| 📱 **Termux** | `/sdcard`, `/storage/emulated/0`, `$HOME` |
| 🐧 **Linux** | `$HOME`, `/media`, `/mnt`, `/run/media` |
| 🍎 **macOS** | `$HOME`, `/Volumes` |
| 🪟 **WSL** | `$HOME`, `/mnt/c/Users`, `/mnt/d`, `/mnt/e`, `/mnt/f` |
| 💻 **Windows** *(Git Bash / MSYS2)* | `$HOME`, `/c/Users`, `/d`, `/e`, `/f`, `/g` |

> *Only existing, readable directories are scanned; duplicate and nested paths are automatically skipped.*

---

## 🛠️ Requirements & Tips

* **Requirements:** **Bash `4.4+`** (macOS users: `brew install bash`), `find`, and `sort`.
* **Termux Setup:** Run `termux-setup-storage` once and grant storage permission to scan `/sdcard`.
* **Searching `.h` files:** At the extension prompt, type `h` for `.h` files — use `?` or `help` for help.
* **Color Modes:** Disable colors with `NO_COLOR=1 ./findfile.sh` or force them with `FORCE_COLOR=1`.

---

<div align="center">

### 👤 Author

**HANSRAJ**

</div>
#!/usr/bin/env bash
# findfile.sh - file finder for Termux, Linux, macOS, WSL and Windows (Git Bash / MSYS2)

trap 'echo; exit 130' INT

# ---------- Requirements ----------
if [ -z "${BASH_VERSINFO:-}" ] || [ "${BASH_VERSINFO[0]}" -lt 4 ] || \
   { [ "${BASH_VERSINFO[0]}" -eq 4 ] && [ "${BASH_VERSINFO[1]}" -lt 4 ]; }; then
    echo "Error: bash 4.4 or newer is required (macOS: brew install bash)."
    exit 1
fi
for cmd in find sort; do
    command -v "$cmd" >/dev/null 2>&1 || { echo "Error: '$cmd' not found."; exit 1; }
done

# ---------- Colors ----------
if { [ -t 1 ] || [ -n "${FORCE_COLOR:-}" ]; } && [ -z "${NO_COLOR:-}" ]; then
    RESET=$'\e[0m'; BOLD=$'\e[1m'; GREEN=$'\e[1;32m'; USE_COLOR=1
    C_TITLE=$'\e[1;36m'; C_TAG=$'\e[1;35m'; C_BY=$'\e[1;33m'
    C_HELP=$'\e[32m'; C_HHEAD=$'\e[1;32m'
else
    RESET=""; BOLD=""; GREEN=""; USE_COLOR=0
    C_TITLE=""; C_TAG=""; C_BY=""; C_HELP=""; C_HHEAD=""
fi
# Bright, clearly different 256-colors
PALETTE=(196 46 33 226 201 51 208 118 129 214 39 199 154 45 165 220 82 63 203 49 99 190 209 87 135 148 213 81 172 121 105 178 169 79 141 184)

# ---------- Banner & Help ----------
show_banner() {
    echo
    printf '%s  F I L E   F I N D E R%s\n' "$C_TITLE" "$RESET"
    printf '%s  ✨ BEYOND RAW VISION ── CRYSTAL CODE ✨%s\n' "$C_TAG" "$RESET"
    printf '%s  <\\> Code by Hansraj%s\n' "$C_BY" "$RESET"
    printf '%s  [h] Help    [e] or [0] Exit%s\n' "$C_HELP" "$RESET"
    echo
}

help_head() { printf '%s%s%s\n' "$C_HHEAD" "$1" "$RESET"; }

show_help() {
    echo
    help_head "  ============================================================"
    help_head "   HELP  -  FILE FINDER"
    help_head "  ============================================================"
    echo
    help_head "   USAGE"
    printf '%s' "$C_HELP"
    cat <<'HELP_TEXT'
     bash findfile.sh        Start the finder
     bash findfile.sh -h     Show this help
     ./findfile.sh           Run directly (first: chmod +x findfile.sh)
HELP_TEXT
    printf '%s\n' "$RESET"
    help_head "   HOW TO USE"
    printf '%s' "$C_HELP"
    cat <<'HELP_TEXT'
     1. File name    Type the full name or only a few letters.
                     Upper/lower case does not matter.
                     Example: "rep" finds Report.txt and my_report.pdf
     2. Extension    Type txt, py, mp4 ... (with or without a dot).
                     Press Enter to skip and search all file types.
     3. Results      Every folder has its own color, so all files of
                     the same folder are shown in the same color.
     4. Select       Type a result number to see its full path.
HELP_TEXT
    printf '%s\n' "$RESET"
    help_head "   KEYS"
    printf '%s' "$C_HELP"
    cat <<'HELP_TEXT'
     h  or  ?        Show this help
     e  or  0        Exit
     Enter           Show the next 20 results
     q               Stop the results list
     1 - N           Select a result number
HELP_TEXT
    printf '%s\n' "$RESET"
    help_head "   WHERE IT SEARCHES"
    printf '%s' "$C_HELP"
    cat <<'HELP_TEXT'
     Termux          /sdcard (internal storage) and Termux home
     Linux           Home, /media, /mnt, /run/media
     macOS           Home, /Volumes
     WSL             Home and Windows drives (/mnt/c, /mnt/d ...)
     Windows         Use Git Bash: Home and drives (/c, /d ...)
HELP_TEXT
    printf '%s\n' "$RESET"
    help_head "   TIPS"
    printf '%s' "$C_HELP"
    cat <<'HELP_TEXT'
     - Termux: run "termux-setup-storage" once and allow permission.
     - Special characters like [ ] * ? in a name are searched as typed.
     - At the extension prompt use ? or help (the letter h means .h files).
     - Turn colors off:  NO_COLOR=1 bash findfile.sh
     - Needs bash 4.4 or newer (macOS: brew install bash).
HELP_TEXT
    printf '%s\n' "$RESET"
    help_head "  ============================================================"
    echo
}

declare -A DIRCOLOR
next_color=0
CODE=""
set_color() {   # sets global CODE for folder $1 (same folder = same color)
    local d=$1
    if [ -z "${DIRCOLOR[$d]+x}" ]; then
        DIRCOLOR[$d]=${PALETTE[$(( next_color % ${#PALETTE[@]} ))]}
        next_color=$(( next_color + 1 ))
    fi
    if [ "$USE_COLOR" -eq 1 ]; then CODE=$'\e[38;5;'"${DIRCOLOR[$d]}"'m'; else CODE=""; fi
}

# ---------- Arguments ----------
case "${1:-}" in
    -h|--help|help) show_banner; show_help; exit 0 ;;
    "") ;;
    *) echo "Unknown option: $1"; echo "Use: bash findfile.sh -h"; exit 1 ;;
esac
show_banner

# ---------- Platform detection ----------
case "$(uname -s 2>/dev/null)" in
    MINGW*|MSYS*|CYGWIN*) OS=windows ;;
    Darwin) OS=mac ;;
    Linux)
        if [[ "${PREFIX:-}" == *com.termux* ]]; then OS=termux
        elif grep -qi microsoft /proc/version 2>/dev/null; then OS=wsl
        else OS=linux; fi ;;
    *) OS=linux ;;
esac

case "$OS" in
    termux)  cands=(/sdcard /storage/emulated/0 "$HOME") ;;
    wsl)     cands=("$HOME" /mnt/c/Users /mnt/d /mnt/e /mnt/f) ;;
    windows) cands=("$HOME" /c/Users /d /e /f /g) ;;
    mac)     cands=("$HOME" /Volumes) ;;
    *)       cands=("$HOME" /media /mnt /run/media) ;;
esac

# Keep only existing, readable folders; remove duplicates / nested ones
dirs=()
for d in "${cands[@]}"; do
    [ -d "$d" ] && [ -r "$d" ] || continue
    r=$(cd "$d" 2>/dev/null && pwd -P) || continue
    skip=0
    for e in "${dirs[@]}"; do
        if [[ "$r" == "$e" || "$r" == "$e"/* ]]; then skip=1; break; fi
    done
    [ "$skip" -eq 0 ] && dirs+=("$r")
done

if [ "${#dirs[@]}" -eq 0 ]; then
    echo "Error: no readable search folder found."
    [ "$OS" = termux ] && echo "Run 'termux-setup-storage' once and allow storage permission."
    exit 1
fi

# ---------- Input ----------
trim() { local s=$1; s="${s#"${s%%[![:space:]]*}"}"; s="${s%"${s##*[![:space:]]}"}"; printf '%s' "$s"; }
escape_glob() {
    local s=$1
    s=${s//\\/\\\\}; s=${s//\*/\\*}; s=${s//\?/\\?}; s=${s//\[/\\[}
    printf '%s' "$s"
}

while true; do
    read -r -p "Enter file name (h = help, e = exit): " name || exit 0
    name=$(trim "$name"); k=${name,,}
    case "$k" in
        e|0) exit 0 ;;
        h|"?"|help|-h|--help) show_help; continue ;;
    esac
    [ -n "$name" ] && break
    echo "Name cannot be empty."
done

while true; do
    read -r -p "Enter extension (Enter = skip, e = exit): " ext || exit 0
    ext=$(trim "$ext"); k=${ext,,}
    case "$k" in
        e|0) exit 0 ;;
        "?"|help|-h|--help) show_help; continue ;;
    esac
    break
done
ext="${ext#\*}"; ext="${ext#.}"

pattern="*$(escape_glob "$name")*"
[ -n "$ext" ] && pattern="${pattern}.$(escape_glob "$ext")"

# ---------- Search ----------
echo "Searching in: ${dirs[*]}"
mapfile -d '' -t files < <(find "${dirs[@]}" -type f -iname "$pattern" -print0 2>/dev/null | LC_ALL=C sort -z -u)

total=${#files[@]}
if [ "$total" -eq 0 ]; then
    echo "No files found."
    exit 1
fi

echo "Found $total results."
echo "----------------------------"

# ---------- Listing (numbers start at 1) ----------
count=0
stop=0
for i in "${!files[@]}"; do
    f=${files[$i]}
    d=${f%/*}; b=${f##*/}
    [ -z "$d" ] && d=/
    set_color "$d"
    printf '%3d) %s%s/%s%s%s%s\n' "$((i + 1))" "$CODE" "${d%/}" "$RESET" "$BOLD" "$b" "$RESET"
    count=$((count + 1))
    if [ "$count" -eq 20 ] && [ $((i + 1)) -lt "$total" ]; then
        while true; do
            read -r -p "--- Enter = next 20 | q = stop | h = help | e = exit --- " key || { stop=1; break; }
            key=$(trim "$key"); k=${key,,}
            case "$k" in
                "")           break ;;
                q)            stop=1; break ;;
                e|0)          exit 0 ;;
                h|"?"|help)   show_help ;;
                *)            echo "Press Enter, q, h or e." ;;
            esac
        done
        [ "$stop" -eq 1 ] && break
        count=0
    fi
done

echo "----------------------------"

# ---------- Selection ----------
while true; do
    read -r -p "Select a number (h = help, e or 0 = exit): " sel || exit 0
    sel=$(trim "$sel"); k=${sel,,}
    case "$k" in
        e|q|0)        exit 0 ;;
        h|"?"|help)   show_help; continue ;;
    esac
    if [[ "$sel" =~ ^[0-9]{1,9}$ ]] && [ "$((10#$sel))" -ge 1 ] && [ "$((10#$sel))" -le "$total" ]; then
        idx=$((10#$sel - 1)); break
    fi
    echo "Error: Invalid selection. Enter a number from 1 to $total (or e to exit)."
done

f=${files[$idx]}
d=${f%/*}; b=${f##*/}
[ -z "$d" ] && d=/
set_color "$d"
printf '\nFull Path: %s%s/%s%s%s%s\n' "$CODE" "${d%/}" "$RESET" "$GREEN" "$b" "$RESET"
if command -v cygpath >/dev/null 2>&1; then
    echo "Windows Path: $(cygpath -w "$f")"
fi
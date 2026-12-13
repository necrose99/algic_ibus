#!/usr/bin/env bash
set -euo pipefail

echo "[*] xkb-algic.sh: still a work in progress..."

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
XKB_SYS_DIR="/usr/share/X11/xkb"
FRAGMENT_PY="$REPO_DIR/do-fragment.py"
EVDEV_FRAG="$REPO_DIR/rules/evdev.xml.algic"

# Use dialog if installed, fallback to whiptail
UI_TOOL=""
if command -v dialog >/dev/null 2>&1; then
    UI_TOOL="dialog"
elif command -v whiptail >/dev/null 2>&1; then
    UI_TOOL="whiptail"
else
    echo "[!] Neither 'dialog' nor 'whiptail' found. Install dev-util/dialog or newt."
    exit 1
fi

deploy_user_skel() {
    local target_home="$1"
    local owner="${2:-}"
    local dest="$target_home/.config/xkb"

    mkdir -p "$dest/symbols" "$dest/rules"
    # Symlink or copy symbol files from repo
    for sym in "$REPO_DIR"/symbols/*; do
        [[ -e "$sym" ]] || continue
        cp -f "$sym" "$dest/symbols/"
    done

    cat > "$dest/rules/evdev.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE xkbConfigRegistry SYSTEM "xkb.dtd">
<xkbConfigRegistry version="1.1">
  <layoutList>
  </layoutList>
</xkbConfigRegistry>
EOF
    if [[ -f "$EVDEV_FRAG" && -f "$FRAGMENT_PY" ]]; then
        python3 "$FRAGMENT_PY" "$dest/rules/evdev.xml" "$EVDEV_FRAG"
    fi

    [[ -n "$owner" ]] && chown -R "$owner:$owner" "$dest"
    "$UI_TOOL" --msgbox "Provisioned user XKB skeleton at:\n$dest" 8 55
}

activate_layout() {
    local label="$1"
    local xkb_sym="$2"

    if [[ "${XDG_SESSION_TYPE:-}" == "wayland" ]]; then
        "$UI_TOOL" --msgbox "Selected: $label ($xkb_sym)\n\nWayland session detected:\nEnsure ~/.config/xkb is deployed, then pick '$xkb_sym' in your compositor/DE input switcher." 11 62
    else
        setxkbmap "$xkb_sym"
        "$UI_TOOL" --msgbox "Active X11 layout switched to:\n$label -> $xkb_sym" 8 55
    fi
}

menu_eastern() {
    local choice
    choice=$("$UI_TOOL" --stdout --menu "Eastern Algonquian Languages" 16 64 7 \
        "1" "Mi'kmaq (mic)         [us(intl) + acute/bar]" \
        "2" "Western Abenaki (abe) [us(intl) + ô/ã]" \
        "3" "Penobscot (aaq)       [us(intl) + schwa]" \
        "4" "Maliseet-Passamaquoddy (pqm) [us(intl)]" \
        "5" "Narragansett / Massachusett (wam) [us(intl)]" \
        "B" "Back to Main Menu") || return

    case "$choice" in
        1) activate_layout "Mi'kmaq" "us(intl)" ;;
        2) activate_layout "Western Abenaki" "us(intl)" ;;
        3) activate_layout "Penobscot" "xkb_us_mia" ;;
        4) activate_layout "Maliseet-Passamaquoddy" "us(intl)" ;;
        5) activate_layout "Massachusett / Wampanoag" "us(intl)" ;;
        B) return ;;
    esac
}

menu_carolinas() {
    local choice
    choice=$("$UI_TOOL" --stdout --menu "Carolinas Algonquian Languages" 14 64 5 \
        "1" "Pamlico / Carolina Algonquian (crr) [us(intl)]" \
        "2" "Powhatan / Virginia Algonquian (pim) [us(intl)]" \
        "3" "Lumbee / Archival Phonetic Orthography [xkb_us_mia]" \
        "B" "Back to Main Menu") || return

    case "$choice" in
        1) activate_layout "Carolina Algonquian" "us(intl)" ;;
        2) activate_layout "Powhatan" "us(intl)" ;;
        3) activate_layout "Archival Phonetic" "xkb_us_mia" ;;
        B) return ;;
    esac
}

menu_central() {
    local choice
    choice=$("$UI_TOOL" --stdout --menu "Central Algonquian Languages" 17 66 8 \
        "1" "Myaamia / Miami-Illinois (mia) [xkb_us_mia: š/Š]" \
        "2" "Potawatomi (pot)               [xkb_us_pot -> us(intl)]" \
        "3" "Shawnee (sjw)                  [xkb_us_mia: š/θ]" \
        "4" "Anishinaabemowin / Ojibwe (oji) [us(intl) / xkb_us_mia]" \
        "5" "Meskwaki / Sauk-Fox (sac)      [us(intl)]" \
        "6" "Menominee (mez)                [us(intl) + æ/ē]" \
        "B" "Back to Main Menu") || return

    case "$choice" in
        1) activate_layout "Myaamia" "xkb_us_mia" ;;
        2) activate_layout "Potawatomi" "xkb_us_pot" ;;
        3) activate_layout "Shawnee" "xkb_us_mia" ;;
        4) activate_layout "Anishinaabemowin" "xkb_us_mia" ;;
        5) activate_layout "Meskwaki" "us(intl)" ;;
        6) activate_layout "Menominee" "us(intl)" ;;
        B) return ;;
    esac
}

menu_plains() {
    local choice
    choice=$("$UI_TOOL" --stdout --menu "Plains Algonquian Languages" 15 64 6 \
        "1" "Blackfoot / Siksiká (bla) [us(intl): á/í/ó + ']" \
        "2" "Cheyenne / Tsėhésenėstsestȯtse (chy) [xkb_us_mia: š]" \
        "3" "Arapaho / Hinónoʼeitíít (arp) [us(intl) + 3/θ]" \
        "4" "Gros Ventre / Aaniiih (ats) [us(intl)]" \
        "B" "Back to Main Menu") || return

    case "$choice" in
        1) activate_layout "Blackfoot" "us(intl)" ;;
        2) activate_layout "Cheyenne" "xkb_us_mia" ;;
        3) activate_layout "Arapaho" "us(intl)" ;;
        4) activate_layout "Gros Ventre" "us(intl)" ;;
        B) return ;;
    esac
}

menu_western() {
    local choice
    choice=$("$UI_TOOL" --stdout --menu "Western Algic Languages (California)" 14 64 5 \
        "1" "Wiyot (wiy) [xkb_us_mia / us(intl)]" \
        "2" "Yurok (yur) [xkb_us_mia / us(intl)]" \
        "B" "Back to Main Menu") || return

    case "$choice" in
        1) activate_layout "Wiyot" "xkb_us_mia" ;;
        2) activate_layout "Yurok" "xkb_us_mia" ;;
        B) return ;;
    esac
}

menu_canadian() {
    local choice
    choice=$("$UI_TOOL" --stdout --menu "Canadian Algonquian (Non-Syllabic / Roman)" 16 68 6 \
        "1" "Innu-aimun / Montagnais (moe) [us(intl) + ᵘ]" \
        "2" "Atikamekw (atj)               [us(intl): é/tc]" \
        "3" "Naskapi Roman (nsk)           [us(intl)]" \
        "4" "Cree Roman / SRO (crk)        [us(intl): â/î/ô/ê]" \
        "I" "Note: Canadian Aboriginal Syllabics already in XKB (ca/ike)" \
        "B" "Back to Main Menu") || return

    case "$choice" in
        1) activate_layout "Innu-aimun (Roman)" "us(intl)" ;;
        2) activate_layout "Atikamekw" "us(intl)" ;;
        3) activate_layout "Naskapi (Roman)" "us(intl)" ;;
        4) activate_layout "Plains/Woods Cree (SRO)" "us(intl)" ;;
        I) "$UI_TOOL" --msgbox "Upstream XKB already provides Canadian Aboriginal Syllabics under 'ca' / 'ike' variants; this menu covers Roman/Latin orthographies." 9 62 ;;
        B) return ;;
    esac
}

main_menu() {
    while true; do
        local choice
        choice=$("$UI_TOOL" --stdout --menu "Algic / Algonquian XKB & Skeleton Manager (WIP)" 19 68 10 \
            "1" "Eastern Algonquian Languages" \
            "2" "Carolinas Algonquian Languages" \
            "3" "Central Algonquian Languages (MIA, POT, SJW, OJI...)" \
            "4" "Plains Algonquian Languages (BLA, CHY, ARP...)" \
            "5" "Western Algic Languages (Wiyot, Yurok)" \
            "6" "Canadian Algonquian (Roman / Non-Syllabic)" \
            "S" "Deploy XKB Skeleton to Current User (~/.config/xkb)" \
            "K" "Deploy XKB Skeleton to /etc/skel (Root)" \
            "X" "Merge XML Fragment into System evdev.xml (Root)" \
            "Q" "Quit") || break

        case "$choice" in
            1) menu_eastern ;;
            2) menu_carolinas ;;
            3) menu_central ;;
            4) menu_plains ;;
            5) menu_western ;;
            6) menu_canadian ;;
            S) deploy_user_skel "$HOME" ;;
            K) deploy_user_skel "/etc/skel" "root" ;;
            X)
                ln -sf "$REPO_DIR"/symbols/* "$XKB_SYS_DIR/symbols/"
                python3 "$FRAGMENT_PY" "$XKB_SYS_DIR/rules/evdev.xml" "$EVDEV_FRAG"
                "$UI_TOOL" --msgbox "Symlinked symbols and merged XML fragment into $XKB_SYS_DIR" 8 60
                ;;
            Q) break ;;
        esac
    done
}

main_menu

######
#REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
#SYMBOLS_DIR="$REPO_DIR/symbols"
#RULES_FRAG_DIR="$REPO_DIR/rules"
#FRAGMENT_PY="$REPO_DIR/do-fragment.py"


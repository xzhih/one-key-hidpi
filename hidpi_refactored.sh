#!/bin/bash

# Improved version of hidpi.sh

# Exit on error
set -e

# Globals
currentDir="$(cd "$(dirname -- "$0")" && pwd)"
systemLanguage=$(locale | grep LANG | sed 's/LANG=//' | tr -d '"' | cut -d "." -f 1)
is_applesilicon=$([[ "$(uname -m)" == "arm64" ]] && echo true || echo false)
tmpDir="${currentDir}/tmp"
overridesDir="/Library/Displays/Contents/Resources/Overrides"
sysOverridesDir="/System${overridesDir}"
downloadHost="https://raw.githubusercontent.com/xzhih/one-key-hidpi/master"

# Icon definitions
imacicon="iMac"
mbicon="MacBook"
mbpicon="MacBook Pro"
lgicon="LG Display"
proxdricon="Pro Display XDR"

# i18n
source "${currentDir}/lib/i18n.sh"

# UI functions
source "${currentDir}/lib/ui.sh"

# Display functions
source "${currentDir}/lib/displays.sh"

# File functions
source "${currentDir}/lib/files.sh"

# Main logic
function main() {
    init
    show_main_menu
    local choice=$?
    
    if [[ $is_applesilicon == true ]]; then
        case $choice in
            1) enable_hidpi ;;
            2) disable_hidpi ;;
            *) exit 0 ;;
        esac
    else
        case $choice in
            1) enable_hidpi ;;
            2) enable_hidpi_with_edid_patch ;;
            3) disable_hidpi ;;
            *) exit 0 ;;
        esac
    fi
    
    cleanup
    show_reboot_message
}

main

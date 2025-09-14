#!/bin/bash

# UI functions

function show_main_menu() {
    echo ""
    let opt=0
    let opt++
    printf "${langEnableHIDPI}\n" $opt
    if [[ $is_applesilicon == false ]]; then
        let opt++
        printf "${langEnableHIDPIEDID}\n" $opt
    fi
    let opt++
    printf "${langDisableHIDPI}\n" $opt
    echo ""
    
    read -p "${langInputChoice} [1~$opt]: " input
    
    return $input
}

function get_custom_monitor_name() {
    echo ""
    read -p "Enter a custom name for the monitor (or press Enter to leave it as is): " custom_name
    echo "$custom_name"
}

function show_reboot_message() {
    echo "${langEnabled}"
    echo "${langEnabledLog}"
}

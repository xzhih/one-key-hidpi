#!/bin/bash

# Display functions

function get_edid() {
    local index=0
    local selection=0

    gDisplayInf=($(ioreg -lw0 | grep -i "IODisplayEDID" | sed -e "/[^<]*</s///" -e "s/\>//"))

    if [[ "${#gDisplayInf[@]}" -eq 0 ]]; then
      echo "$langNoMonitFound"
      exit 2
    fi

    if [[ "${#gDisplayInf[@]}" -ge 2 ]]; then

        # Multi monitors detected. Choose target monitor.
        echo ""
        echo "                      "${langMonitors}"                      "
        echo "--------------------------------------------------------"
        echo "   "${langIndex}"   |   "${langVendorID}"   |   "${langProductID}"   |   "${langMonitorName}"   "
        echo "--------------------------------------------------------"

        # Show monitors.
        local monitor_names=()
        for display in "${gDisplayInf[@]}"; do
            let index++
            local name="$(echo ${display:190:24} | xxd -p -r)"
            local vid=${display:16:4}
            local pid=${display:22:2}${display:20:2}

            if [[ ${vid} == 0610 ]]; then
                name="Apple Display"
            fi

            if [[ ${vid} == 1e6d ]]; then
                name="LG Display"
            fi
            monitor_names+=("$name")
            printf "    %d    |    ${vid}    |     ${pid}    |  ${name}\n" ${index}
        done

        echo "--------------------------------------------------------"

        # Let user make a selection.

        read -p "${langChooseDis}: " selection
        case $selection in
        [[:digit:]]*)
            # Lower selection (arrays start at zero).
            if ((selection < 1 || selection > index)); then
                echo "${langEnterError}"
                exit 1
            fi
            let selection-=1
            gMonitor=${gDisplayInf[$selection]}
            MonitorName=${monitor_names[$selection]}
            ;;

        *)
            echo "${langEnterError}"
            exit 1
            ;;
        esac
    else
        gMonitor=${gDisplayInf}
        MonitorName="$(echo ${gMonitor:190:24} | xxd -p -r)"
    fi

    # Get custom name
    local custom_name=$(get_custom_monitor_name)
    if [[ -n "$custom_name" ]]; then
        MonitorName="$custom_name"
    fi

    EDID=${gMonitor}
    VendorID=$((0x${gMonitor:16:4}))
    ProductID=$((0x${gMonitor:22:2}${gMonitor:20:2}))
    Vid=($(printf '%x\n' ${VendorID}))
    Pid=($(printf '%x\n' ${ProductID}))
}

# For Apple silicon there is no EDID. Get VID/PID in other way
function get_vidpid_applesilicon() {
    local index=0
    local prodnamesindex=0
    local selection=0

    local vends=($(ioreg -l | grep "DisplayAttributes" | sed -n 's/.*"LegacyManufacturerID"=\([0-9]*\).*/\1/p'))
    local prods=($(ioreg -l | grep "DisplayAttributes" | sed -n 's/.*"ProductID"=\([0-9]*\).*/\1/p'))

    if [[ "${#prods[@]}" -eq 0 ]]; then
      echo "$langNoMonitFound"
      exit 2
    fi

    set -o noglob
    IFS=$'\n' local prodnames_raw=($(ioreg -l | grep "DisplayAttributes" | sed -n 's/.*"ProductName"="\([^"]*\)".*/\1/p'))
    set +o noglob
    
    local monitor_names=()
    local vends_hex=()
    local prods_hex=()

    if [[ "${#prods[@]}" -ge 1 ]]; then
        # Create a clean list of names, as internal displays might not have one
        local current_name_idx=0
        for (( i=0; i<${#vends[@]}; i++ )); do
            local vid_dec=${vends[$i]}
            local vid_hex=$(printf "%04x" ${vid_dec})
            local pid_hex=$(printf "%04x" ${prods[$i]})
            vends_hex+=($vid_hex)
            prods_hex+=($pid_hex)

            if [[ ${vid_hex} == "0610" ]]; then # Apple Display
                monitor_names+=("Apple Display")
            else
                monitor_names+=("${prodnames_raw[$current_name_idx]}")
                let current_name_idx++
            fi
        done
    fi

    if [[ "${#prods[@]}" -ge 2 ]]; then
        # Multi monitors detected. Choose target monitor.
        echo ""
        echo "                      "${langMonitors}"                      "
        echo "------------------------------------------------------------"
        echo "   "${langIndex}"   |   "${langVendorID}"   |   "${langProductID}"   |   "${langMonitorName}"  "
        echo "------------------------------------------------------------"

        # Show monitors.
        for (( i=0; i<${#prods[@]}; i++ )); do
            local index=$((i+1))
            local vid=${vends_hex[$i]}
            local pid=${prods_hex[$i]}
            local name=${monitor_names[$i]}

            if [[ ${vid} == 1e6d ]]; then
                name="LG Display"
            fi
            monitor_names[$i]=$name # Update with corrected name

            printf "    %-3d    |     ${vid}     |  %-12s |  ${name}\n" ${index} ${pid}
        done

        echo "------------------------------------------------------------"

        # Let user make a selection.
        read -p "${langChooseDis}: " selection
        case $selection in
        [[:digit:]]*)
            if ((selection < 1 || selection > ${#prods[@]})); then
                echo "${langEnterError}"
                exit 1
            fi
            let selection-=1
            dispid=$selection
            ;;
        *)
            echo "${langEnterError}"
            exit 1
            ;;
        esac
    else
        # One monitor detected
        dispid=0
    fi

    VendorID=${vends[$dispid]}
    ProductID=${prods[$dispid]}
    Vid=($(printf '%x\n' ${VendorID}))
    Pid=($(printf '%x\n' ${ProductID}))
    MonitorName=${monitor_names[$dispid]}

    # Get custom name
    local custom_name=$(get_custom_monitor_name)
    if [[ -n "$custom_name" ]]; then
        MonitorName="$custom_name"
    fi
}

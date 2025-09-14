#!/bin/bash

# File functions

function init() {
    rm -rf "${tmpDir}"
    mkdir -p "${tmpDir}"
    
    if [[ ! -d "${overridesDir}" ]]; then
        sudo mkdir -p "${overridesDir}"
    fi
    
    if [[ $is_applesilicon == true ]]; then
        get_vidpid_applesilicon
    else
        get_edid
    fi

    # Check if monitor was found
    if [[ -z $VendorID || -z $ProductID || $VendorID == 0 || $ProductID == 0 ]]; then
        echo "$langNoMonitFound"
        exit 2
    fi

    echo "$langMonitVIDPID $Vid:$Pid"
}

function choose_icon() {
    local icon_path=""

    echo ""
    echo "-------------------------------------"
    echo "|********** ${langChooseIcon} ***********|"
    echo "-------------------------------------"
    echo ""
    echo "(1) iMac"
    echo "(2) MacBook"
    echo "(3) MacBook Pro"
    echo "(4) LG ${langDisplay}"
    echo "(5) Pro Display XDR"
    echo "(6) ${langNotChange}"
    echo "(7) Custom Icon"
    echo ""

    read -p "${langInputChoice} [1~7]: " logo
    case ${logo} in
    1)
        Picon=${imacicon}
        icon_path="${downloadHost}/displayIcons/iMac.icns"
        ;;
    2)
        Picon=${mbicon}
        icon_path="${downloadHost}/displayIcons/MacBook.icns"
        ;;
    3)
        Picon=${mbpicon}
        icon_path="${downloadHost}/displayIcons/MacBookPro.icns"
        ;;
    4)
        Picon=${lgicon}
        icon_path="${sysOverridesDir}/DisplayVendorID-1e6d/DisplayProductID-5b11.icns"
        ;;
    5)
        Picon=${proxdricon}
        icon_path="${downloadHost}/displayIcons/ProDisplayXDR.icns"
        ;;
    6)
        # Not changing icon
        return
        ;;
    7)
        read -p "Please provide the full path to your .icns file: " custom_icon_path
        if [[ -f "${custom_icon_path}" && "${custom_icon_path}" == *.icns ]]; then
            Picon=${MonitorName} # Use monitor name for custom icon
            icon_path="${custom_icon_path}"
        else
            echo "Invalid file path or not an .icns file. Aborting."
            exit 1
        fi
        ;;
    *)
        echo "${langEnterError}"
        exit 1
        ;;
    esac

    local target_icon_dir="${overridesDir}/DisplayVendorID-${Vid}"
    local target_icon_path="${target_icon_dir}/DisplayProductID-${Pid}.icns"
    sudo mkdir -p "${target_icon_dir}"

    if [[ "$icon_path" == http* ]]; then
        sudo curl -fsSL "${icon_path}" -o "${target_icon_path}"
    else
        sudo cp "${icon_path}" "${target_icon_path}"
    fi
    
    # Modify Icons.plist using PlistBuddy for safety
    local icons_plist="${overridesDir}/Icons.plist"
    sudo touch "${icons_plist}"

    # Add vendor dictionary if it doesn't exist
    sudo /usr/libexec/plistbuddy -c "Add :vendors dict" "${icons_plist}" 2>/dev/null || true
    sudo /usr/libexec/plistbuddy -c "Add :vendors:${VendorID} dict" "${icons_plist}" 2>/dev/null || true
    sudo /usr/libexec/plistbuddy -c "Add :vendors:${VendorID}:products dict" "${icons_plist}" 2>/dev/null || true
    
    # Add product entry
    sudo /usr/libexec/plistbuddy -c "Add :vendors:${VendorID}:products:${ProductID} dict" "${icons_plist}" 2>/dev/null || true
    sudo /usr/libexec/plistbuddy -c "Set :vendors:${VendorID}:products:${ProductID}:display_icon '${target_icon_path}'" "${icons_plist}"
    sudo /usr/libexec/plistbuddy -c "Set :vendors:${VendorID}:products:${ProductID}:display_product '${Picon}'" "${icons_plist}"
    sudo /usr/libexec/plistbuddy -c "Set :vendors:${VendorID}:products:${ProductID}:display_retina true" "${icons_plist}"
    sudo /usr/libexec/plistbuddy -c "Set :vendors:${VendorID}:products:${ProductID}:display_scaling false" "${icons_plist}"
}

function create_hidpi_config() {
    sudo mkdir -p "${tmpDir}/DisplayVendorID-${Vid}"
    local dpiFile="${tmpDir}/DisplayVendorID-${Vid}/DisplayProductID-${Pid}"
    sudo chmod -R 777 "${tmpDir}/"

    cat >"${dpiFile}" <<-\CCC
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
    <dict>
        <key>DisplayProductID</key>
            <integer>${ProductID}</integer>
        <key>DisplayVendorID</key>
            <integer>${VendorID}</integer>
        <key>DisplayProductName</key>
            <string>${MonitorName}</string>
        <key>IODisplayEDID</key>
            <data>EDid</data>
        <key>scale-resolutions</key>
            <array>
CCC

    echo ""
    echo "------------------------------------------"
    echo "|********** "${langChooseRes}" ***********|"
    echo "------------------------------------------"
    echo ${langChooseResOp1}
    echo ${langChooseResOp2}
    echo ${langChooseResOp3}
    echo ${langChooseResOp4}
    echo ${langChooseResOp5}
    echo ${langChooseResOp6}
    echo ${langChooseResOpCustom}
    echo ""

    read -p "${langInputChoice}: " res
    case ${res} in
    1)
        create_res_1 1680x945 1440x810 1280x720 1024x576
        create_res_2 1280x800 1280x720 960x600 960x540 640x360
        create_res_3 840x472 800x450 720x405 640x360 576x324 512x288 420x234 400x225 320x180
        create_res_4 1680x945 1440x810 1280x720 1024x576 960x540 840x472 800x450 640x360
        ;;
    2)
        create_res_1 1680x945 1424x802 1280x720 1024x576
        create_res_2 1280x800 1280x720 960x600 960x540 640x360
        create_res_3 840x472 800x450 720x405 640x360 576x324 512x288 420x234 400x225 320x180
        create_res_4 1680x945 1440x810 1280x720 1024x576 960x540 840x472 800x450 640x360
        ;;
    3)
        create_res_1 1680x1050 1440x900 1280x800 1024x640
        create_res_2 1280x800 1280x720 960x600 960x540 640x360
        create_res_3 840x472 800x450 720x405 640x360 576x324 512x288 420x234 400x225 320x180
        create_res_4 1680x1050 1440x900 1280x800 1024x640 960x540 840x472 800x450 640x360
        ;;
    4)
        create_res_1 2560x1440 2048x1152 1920x1080 1760x990 1680x945 1440x810 1360x765 1280x720
        create_res_2 1360x765 1280x800 1280x720 1024x576 960x600 960x540 640x360
        create_res_3 960x540 840x472 800x450 720x405 640x360 576x324 512x288 420x234 400x225 320x180
        create_res_4 2048x1152 1920x1080 1680x945 1440x810 1280x720 1024x576 960x540 840x472 800x450 640x360
        ;;
    5)
        create_res_1 3000x2000 2880x1920 2250x1500 1920x1280 1680x1050 1440x900 1280x800 1024x640
        create_res_2 1280x800 1280x720 960x600 960x540 640x360
        create_res_3 840x472 800x450 720x405 640x360 576x324 512x288 420x234 400x225 320x180
        create_res_4 1920x1280 1680x1050 1440x900 1280x800 1024x640 960x540 840x472 800x450 640x360
        ;;
    6)
        create_res_1 3440x1440 2752x1152 2580x1080 2365x990 1935x810 1720x720
        create_res_2 1720x720 1290x540
        create_res_3 1290x540
        create_res_4 2752x1152 2580x1080 2365x990 1935x810 1720x720 1290x540
        ;;
    7)
        custom_res
        create_res_2 1360x765 1280x800 1280x720 960x600 960x540 640x360
        create_res_3 840x472 800x450 720x405 640x360 576x324 512x288 420x234 400x225 320x180
        create_res_4 1680x945 1440x810 1280x720 1024x576 960x540 840x472 800x450 640x360
        ;;
    *)
        echo "${langEnterError}"
        exit 1
        ;;
    esac

    cat >>"${dpiFile}" <<-\FFF
            </array>
        <key>target-default-ppmm</key>
            <real>10.0699301</real>
    </dict>
</plist>
FFF
}

function install_hidpi_config() {
    sudo chown -R root:wheel "${tmpDir}/"
    sudo chmod -R 0755 "${tmpDir}/"
    sudo chmod 0644 "${tmpDir}/DisplayVendorID-${Vid}/"*
    sudo cp -r "${tmpDir}/"* "${overridesDir}/"
    sudo defaults write /Library/Preferences/com.apple.windowserver DisplayResolutionEnabled -bool YES
}

function custom_res() {
    echo "${langCustomRes}"
    read -p ":" input_resolutions
    
    # Split the input into an array
    IFS=' ' read -r -a resolution_array <<< "$input_resolutions"
    
    # Call the create_res function with the array elements
    create_res "${resolution_array[@]}"
}

function create_res() {
    local dpiFile="${tmpDir}/DisplayVendorID-${Vid}/DisplayProductID-${Pid}"
    for res in $@; do
        width=$(echo ${res} | cut -d x -f 1)
        height=$(echo ${res} | cut -d x -f 2)
        hidpi=$(printf '%08x %08x' $((${width} * 2)) $((${height} * 2)) | xxd -r -p | base64)
        cat <<OOO >>"${dpiFile}"
                <data>${hidpi:0:11}AAAAB</data>
                <data>${hidpi:0:11}AAAABACAAAA==</data>
OOO
    done
}

function create_res_1() {
    local dpiFile="${tmpDir}/DisplayVendorID-${Vid}/DisplayProductID-${Pid}"
    for res in $@; do
        width=$(echo ${res} | cut -d x -f 1)
        height=$(echo ${res} | cut -d x -f 2)
        hidpi=$(printf '%08x %08x' $((${width} * 2)) $((${height} * 2)) | xxd -r -p | base64)
        cat <<OOO >>"${dpiFile}"
                <data>${hidpi:0:11}A</data>
OOO
    done
}

function create_res_2() {
    local dpiFile="${tmpDir}/DisplayVendorID-${Vid}/DisplayProductID-${Pid}"
    for res in $@; do
        width=$(echo ${res} | cut -d x -f 1)
        height=$(echo ${res} | cut -d x -f 2)
        hidpi=$(printf '%08x %08x' $((${width} * 2)) $((${height} * 2)) | xxd -r -p | base64)
        cat <<OOO >>"${dpiFile}"
                <data>${hidpi:0:11}AAAABACAAAA==</data>
OOO
    done
}

function create_res_3() {
    local dpiFile="${tmpDir}/DisplayVendorID-${Vid}/DisplayProductID-${Pid}"
    for res in $@; do
        width=$(echo ${res} | cut -d x -f 1)
        height=$(echo ${res} | cut -d x -f 2)
        hidpi=$(printf '%08x %08x' $((${width} * 2)) $((${height} * 2)) | xxd -r -p | base64)
        cat <<OOO >>"${dpiFile}"
                <data>${hidpi:0:11}AAAAB</data>
OOO
    done
}

function create_res_4() {
    local dpiFile="${tmpDir}/DisplayVendorID-${Vid}/DisplayProductID-${Pid}"
    for res in $@; do
        width=$(echo ${res} | cut -d x -f 1)
        height=$(echo ${res} | cut -d x -f 2)
        hidpi=$(printf '%08x %08x' $((${width} * 2)) $((${height} * 2)) | xxd -r -p | base64)
        cat <<OOO >>"${dpiFile}"
                <data>${hidpi:0:11}AAAAJAKAAAA==</data>
OOO
    done
}

function enable_hidpi() {
    choose_icon
    create_hidpi_config
    local dpiFile="${tmpDir}/DisplayVendorID-${Vid}/DisplayProductID-${Pid}"
    sed -i "" "/.*IODisplayEDID/d" "${dpiFile}"
    sed -i "" "/.*EDid/d" "${dpiFile}"
    install_hidpi_config
}

function enable_hidpi_with_edid_patch() {
    choose_icon
    create_hidpi_config
    local dpiFile="${tmpDir}/DisplayVendorID-${Vid}/DisplayProductID-${Pid}"
    local version=${EDID:38:2}
    local basicparams=${EDID:40:2}
    local checksum=${EDID:254:2}
    local newchecksum=$(printf '%x' $((0x${checksum} + 0x${version} + 0x${basicparams} - 0x04 - 0x90)) | tail -c 2)
    local newedid=${EDID:0:38}0490${EDID:42:6}e6${EDID:50:204}${newchecksum}
    EDid=$(printf ${newedid} | xxd -r -p | base64)

    /usr/bin/sed -i "" "s:EDid:${EDid}:g" "${dpiFile}"
    install_hidpi_config
}

function disable_hidpi() {
    echo ""
    echo "${langDisableOpt1}"
    echo "${langDisableOpt2}"
    echo ""

    read -p "${langInputChoice} [1~2]: " input
    case ${input} in
    1)
        if [[ -f "${overridesDir}/Icons.plist" ]]; then
            sudo /usr/libexec/plistbuddy -c "Delete :vendors:${VendorID}:products:${ProductID}" "${overridesDir}/Icons.plist"
        fi
        local target_icon_dir="${overridesDir}/DisplayVendorID-${Vid}"
        if [[ -d "${target_icon_dir}" ]]; then
            sudo rm -rf "${target_icon_dir}"
        fi
        ;;
    2)
        sudo rm -rf "${overridesDir}"
        ;;
    *)

        echo "${langEnterError}"
        exit 1
        ;;
    esac

    echo "${langDisabled}"
}

function cleanup() {
    rm -rf "${tmpDir}"
}

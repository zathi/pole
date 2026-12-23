# What this computer is made of, read without root and without changing anything.
# hardware.sh still: what never changes while it is on. hardware.sh live: the numbers
# that do. A line is a kind and its fields, with tabs between them. Never a serial
# number, nor anything else that is of this one computer. $2 stands in for / in tests.
root=${2:-}
sys=$root/sys proc=$root/proc
tab=$(printf '\t')

say() { # say kind field…
    line=$1; shift
    for field; do line="$line$tab$field"; done
    printf '%s\n' "$line"
}
first() { # the first line of the first file that can be read
    for file; do
        if [ -r "$file" ] && IFS= read -r text 2>/dev/null < "$file"; then printf '%s' "$text"; return; fi
    done
}
property() { # property folder name: what udev knows of a device
    if [ -n "$root" ]; then sed -n "s/^$2=//p" "$1/udev" 2>/dev/null
    else udevadm info -q property -p "$1" 2>/dev/null | sed -n "s/^$2=//p"; fi
}
cards() {
    for card in "$sys"/class/drm/card[0-9]*; do
        case ${card##*/} in *-*) continue ;; esac
        [ -r "$card/device/vendor" ] && echo "$card/device"
    done
}
slot() { basename "$(readlink -f "$1")"; }

still() {
    [ ! -r "$proc/cpuinfo" ] || say cpu "$(sed -n 's/^model name[^:]*: //p;T;q' "$proc/cpuinfo")" \
        "$(sed -n 's/^physical id[^:]*: //p;s/^core id[^:]*: //p' "$proc/cpuinfo" | paste - - | sort -u | wc -l)" \
        "$(sed -n '/^processor/p' "$proc/cpuinfo" | wc -l)" \
        "$(first "$sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_max_freq")"

    for card in $(cards); do
        maker=$(first "$card/vendor") driver=$(basename "$(readlink "$card/driver")") name="" version=""
        if [ "$maker" = 0x10de ] && [ "$driver" = nvidia ]; then
            name=$(sed -n 's/^Model:[[:space:]]*//p' "$proc/driver/nvidia/gpus/$(slot "$card")/information" 2>/dev/null)
            version=$(first "$sys/module/nvidia/version")
        fi
        say gpu "$(slot "$card")" "$maker" "$driver" "$version" "$name" "$(property "$card" ID_MODEL_FROM_DATABASE)"
    done

    dmi=$sys/class/dmi/id
    say board "$(first $dmi/board_vendor)" "$(first $dmi/board_name)" "$(first $dmi/bios_version)" "$(first $dmi/bios_date)"
    say model "$(first $dmi/sys_vendor)" "$(first $dmi/product_name)"

    if [ -n "$root" ]; then cat "$dmi/udev" 2>/dev/null; else udevadm info -q property -p "$dmi" 2>/dev/null; fi |
        sed -n "s/^MEMORY_ARRAY_NUM_DEVICES=/slots$tab/p
            s/^MEMORY_DEVICE_\([0-9]*\)_\(SIZE\|TYPE\|CONFIGURED_SPEED_MTS\|MANUFACTURER\|PART_NUMBER\)=/module$tab\1$tab\2$tab/p"

    for disk in "$sys"/block/*; do
        case ${disk##*/} in loop* | zram* | ram* | dm-* | md* | sr* | fd* | nbd*) continue ;; esac
        size=$(first "$disk/size")
        [ "${size:-0}" -gt 0 ] || continue
        case $(readlink -f "$disk") in */usb[0-9]*) usb=1 ;; *) usb=0 ;; esac
        say disk "${disk##*/}" "$(first "$disk/device/model" "$disk/device/name")" "$size" "$(first "$disk/queue/rotational")" "$usb"
    done
}

live() {
    asked=""
    for card in $(cards); do
        id=$(slot "$card")
        # asking a card that sleeps, in a laptop with two, would wake it
        if [ "$(first "$card/power/runtime_status")" = suspended ]; then say asleep "$id"; continue; fi
        if [ "$(first "$card/vendor")" = 0x10de ]; then
            [ -z "$asked" ] || continue
            asked=1
            timeout 4 nvidia-smi --query-gpu=pci.bus_id,utilization.gpu,memory.used,memory.total,temperature.gpu,power.draw \
                --format=csv,noheader,nounits 2>/dev/null | sed "s/^/nvidia$tab/; s/, */$tab/g"
        else
            watts=$(first "$card"/hwmon/hwmon*/power1_average "$card"/hwmon/hwmon*/power1_input)
            say card "$id" "$(first "$card/gpu_busy_percent")" "$(first "$card/mem_info_vram_used")" \
                "$(first "$card/mem_info_vram_total")" "$(first "$card"/hwmon/hwmon*/temp1_input)" "$watts"
        fi
    done
    for sensor in "$sys"/class/hwmon/hwmon*; do
        case $(first "$sensor/name") in k10temp | zenpower | coretemp | cpu_thermal)
            # the first is the whole processor's in all of them
            say heat "$(first "$sensor/temp1_input")"; break ;;
        esac
    done
    for disk in "$sys"/block/*; do
        heat=$(first "$disk"/device/hwmon*/temp1_input "$disk"/device/hwmon/hwmon*/temp1_input)
        [ -z "$heat" ] || say diskheat "${disk##*/}" "$heat"
    done
}

"$1"

#!/usr/bin/env bash
set -euo pipefail


# NOTICE: to tear-down this established swap:
# sudo swapoff /swap/swapfile  # deactivate
# swapon --show  # make sure this prints nothing
# sudo rm -f /swap/swapfile  # remove (might not need the deactivation, but let's be sure)


SWAP_DIR="/swap"
SWAP_FILE="${SWAP_DIR}/swapfile"
HIBERNATION=true   # set true if you plan to use hibernation


error() {
    echo "ERROR: $1" >&2
    exit 1
}

info() {
    echo "INFO: $1"
}

[ $EUID -eq 0 ] || error "This script must be run as root."


info "Checking conditions..."
info "======================"
swapon --show | grep -q . && error "Active swap already exists. Aborting."
(( $(free -b | awk '/^Swap:/ {print $2}') == 0 )) || error "Kernel reports existing swap (free -h not zero). Aborting."
grep -qE '^\s*[^#].*\bswap\b' /etc/fstab && error "Swap entry found in /etc/fstab. Aborting."
[ "$(findmnt -n -o FSTYPE /)" == "btrfs" ] || error "Root filesystem is not Btrfs."
(( $(uname -r | cut -d. -f1) >= 5 )) || error "Kernel too old for Btrfs swap files."



info "Calculating desired swap size..."
info "================================"
info "Detecting installed RAM..."
RAM_KB=$(grep MemTotal /proc/meminfo | awk '{print $2}')
RAM_MB=$((RAM_KB / 1024))

info "Detecting available disk space..."
DISK_FREE_MB=$(df -Pm / | awk 'NR==2 {print $4}')

if $HIBERNATION; then
    info "Hibernation enabled: swap must be >= RAM"
    SWAP_SIZE_MB=$(( (RAM_MB * 11) / 10 ))
else
    if (( RAM_MB <= 4096 )); then
        SWAP_SIZE_MB=$(( RAM_MB * 2 ))
    elif (( RAM_MB <= 8192 )); then  # "sweet spot" - from here, more RAM means less need for swap-space (generally... depends on your usecase)
        SWAP_SIZE_MB=$RAM_MB
    elif (( RAM_MB <= 16384 )); then
        SWAP_SIZE_MB=8192
    else
        SWAP_SIZE_MB=4096  # default (and you have a lot of RAM, we shouldn't expect to rely on swap too much)
    fi
fi

# Disk space safety check (25% max)
MAX_SWAP_MB=$(( DISK_FREE_MB / 4 ))
(( SWAP_SIZE_MB <= MAX_SWAP_MB )) || error "Insufficient disk space for calculated swap size."
info "Calculated swap size: ${SWAP_SIZE_MB} MB"




info "Implementing..."
info "==============="
info "Creating swap directory..."
[[ -e "$SWAP_DIR" ]] && error "$SWAP_DIR already exists. Aborting to avoid conflicts."
mkdir "$SWAP_DIR"

info "Disabling Copy-on-Write on swap directory..."
chattr +C "$SWAP_DIR"

info "Creating swap file (${SWAP_SIZE_MB} MB)..."
dd if=/dev/zero of="$SWAP_FILE" bs=1M count="$SWAP_SIZE_MB" status=progress
lsattr "$SWAP_FILE" | awk '{print $1}' | grep -q 'C' || error "Swap file does not have NOCOW attribute"

info "Setting correct permissions..."
chmod 600 "$SWAP_FILE"

info "Formatting swap file..."
mkswap "$SWAP_FILE" > /dev/null

info "Enabling swap..."
swapon "$SWAP_FILE"

info "Verifying swap is active..."
swapon --show | grep -q "$SWAP_FILE" || error "Swap did not activate."

info "Adding swap to /etc/fstab..."
echo "$SWAP_FILE none swap sw 0 0" >> /etc/fstab

info "Testing swap persistence..."
swapoff "$SWAP_FILE"
swapon -a
swapon --show | grep -q "$SWAP_FILE" || error "Swap persistence test failed."

info "Swap successfully configured and verified."




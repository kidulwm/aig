#!/usr/bin/env bash
# Bob's Work Bench — the Aig lab's disposable machine.
#
#   tools/aig-lab/vm.sh up      start it (refuses if ksd-reset is running: the overlay's base is live)
#   tools/aig-lab/vm.sh down    shut it down
#   tools/aig-lab/vm.sh ssh     open a shell on it (finds the address, never guesses)
#   tools/aig-lab/vm.sh reset   throw the machine away and make a new one from the base
#   tools/aig-lab/vm.sh where   state + address, one line each
#
# Why a VM at all: the HOST compiles (16 cores, warm caches); this machine PROVES — a boot, a run, a
# binary that may be wrong on purpose. Anything an experiment leaves behind dies with one file.
set -u
VM=bobs-work-bench
BASE=ksd-reset            # the known-good VM; never the stale cachyos image, which stalls in firmware
IMGDIR=/var/lib/libvirt/images
NV=/var/lib/libvirt/qemu/nvram
URI=qemu:///system
# No key path is baked in: a public file must not name a private key. Use your ssh-agent/config
# default identity, or pass SSHKEY=/path/to/key for one call.
SSHKEY=${SSHKEY:-}
SSHUSER=${SSHUSER:-kidul}

v() { virsh -c "$URI" "$@"; }
state() { v domstate "$VM" 2>&1 | head -1; }

addr() {
  # the address knetd's DHCP handed out, matched by THIS domain's MAC — a stale lease for the base VM
  # carries the same line shape, so matching on "any lease" is how you ssh into the wrong machine.
  mac=$(v dumpxml "$VM" 2>/dev/null | sed -n "s/.*<mac address='\([^']*\)'.*/\1/p" | head -1)
  [ -n "$mac" ] || return 1
  v net-dhcp-leases default 2>/dev/null | awk -v m="$mac" '
    { gsub(/:/,"",$3); mm=m; gsub(/:/,"",mm) } $3==mm { split($5,a,"/"); print a[1] }' | tail -1
}

case "${1:-where}" in
  up)
    if [ "$(v domstate "$BASE" 2>&1 | head -1)" = running ]; then
      echo "REFUSED: $BASE is running — this machine is a COW overlay on it, and a live base diverges." >&2
      exit 1
    fi
    [ "$(state)" = running ] || v start "$VM" > /dev/null || exit 1
    for i in $(seq 1 12); do ip=$(addr); [ -n "$ip" ] && { echo "$VM up at $ip"; exit 0; }; sleep 10; done
    echo "$VM started but no DHCP lease after 120s (check the console)" >&2; exit 1 ;;
  down)
    [ "$(state)" = running ] && v shutdown "$VM" > /dev/null && echo "$VM shutting down" || echo "$VM not running" ;;
  ssh)
    ip=$(addr) || { echo "no address — run: $0 up" >&2; exit 1; }
    if [ -n "$SSHKEY" ]; then
      echo "ssh -i <key> $SSHUSER@$ip" >&2
      exec ssh -i "$SSHKEY" -o StrictHostKeyChecking=no "$SSHUSER@$ip"
    fi
    echo "ssh $SSHUSER@$ip  (agent/default identity; set SSHKEY=<path> to name one)" >&2
    exec ssh -o StrictHostKeyChecking=no "$SSHUSER@$ip" ;;
  where)
    echo "domain: $VM"
    echo "state : $(state)"
    echo "ip    : $(addr || echo '(none)')"
    echo "base  : $BASE  (overlay: $IMGDIR/$VM.qcow2)" ;;
  reset)
    v destroy "$VM" > /dev/null 2>&1; v undefine "$VM" --nvram > /dev/null 2>&1
    sudo rm -f "$IMGDIR/$VM.qcow2" "$NV/${VM}_VARS.fd"
    sudo qemu-img create -f qcow2 -F qcow2 -b "$IMGDIR/$BASE.qcow2" "$IMGDIR/$VM.qcow2" 64G > /dev/null || exit 1
    sudo chown libvirt-qemu:libvirt-qemu "$IMGDIR/$VM.qcow2"
    # the base's UEFI vars, copied — a fresh empty nvram leaves OVMF at its boot menu and no DHCP happens
    sudo cp "$NV/${BASE}_VARS.fd" "$NV/${VM}_VARS.fd" && sudo chown libvirt-qemu:libvirt-qemu "$NV/${VM}_VARS.fd"
    xml=$(v dumpxml "$BASE")
    xml=$(printf '%s' "$xml" \
      | sed -e "s|<name>$BASE</name>|<name>$VM</name>|" -e '/<uuid>/d' \
            -e "s|<source file='$IMGDIR/$BASE.qcow2'/>|<source file='$IMGDIR/$VM.qcow2'/>|" \
            -e "s|<nvram[^>]*>[^<]*</nvram>|<nvram>$NV/${VM}_VARS.fd</nvram>|" \
            -e 's|<vcpu placement=.static.>[0-9]*</vcpu>|<vcpu placement="static">8</vcpu>|' \
            -e 's|<memory unit=.KiB.>[0-9]*</memory>|<memory unit="KiB">12582912</memory>|' \
            -e 's|<currentMemory unit=.KiB.>[0-9]*</currentMemory>|<currentMemory unit="KiB">12582912</currentMemory>|')
    printf '%s\n' "$xml" > "/tmp/$VM.xml"
    v define "/tmp/$VM.xml" > /dev/null && echo "$VM reset from $BASE — run: $0 up" ;;
  *) sed -n '2,12p' "$0" ;;
esac

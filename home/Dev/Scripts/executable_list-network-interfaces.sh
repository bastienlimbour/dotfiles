#!/bin/bash

set -eufo pipefail

usage='Usage: list-network-interfaces.sh [interface]
List active macOS interfaces with an IP address. Pass an ID such as en0 to filter.'

case "${1:-}" in
    -h|--help) printf '%s\n' "$usage"; exit 0 ;;
esac
if [[ $# -gt 1 || ${1:-} == -* ]]; then
    printf '%s\n' "$usage" >&2
    exit 2
fi

if ! command -v networksetup >/dev/null || ! command -v ifconfig >/dev/null; then
    printf '%s\n' 'This script requires macOS networksetup and ifconfig.' >&2
    exit 1
fi

export LC_ALL=C
ports=$(networksetup -listallhardwareports)

ifconfig -u | awk -v filter="${1:-}" '
function value(text) { return text == "" ? "-" : text }

function flush(    label, i, rows, ip4, ip6) {
    if (inactive || (!n4 && !n6) || (filter != "" && id != filter))
        return

    label = names[id]
    if (label == "" && loopback) label = "Loopback"
    if (label == "" && id ~ /^(utun|tun|gif|stf)[0-9]+$/) label = "Tunnel"
    if (label == "" && id ~ /^bridge[0-9]+$/) label = "Bridge"

    if (!found++) print "IFACE", "NAME", "IPv4", "IPv6", "MAC"
    rows = (n4 > n6 ? n4 : n6)
    for (i = 1; i <= rows; i++) {
        ip4 = (i <= n4 ? ipv4[i] : "-")
        ip6 = (i <= n6 ? ipv6[i] : "-")
        if (i == 1) print id, value(label), ip4, ip6, value(mac)
        else print " ", " ", ip4, ip6, " "
    }
}

BEGIN { OFS = "\t" }
FILENAME == ARGV[1] {
    if (sub(/^Hardware Port: /, "")) port = $0
    if ($1 == "Device:") names[$2] = port
    next
}
/^[^[:space:]]/ {
    flush()
    id = $1
    sub(/:$/, "", id)
    loopback = ($2 ~ /[<,]LOOPBACK[,>]/)
    inactive = n4 = n6 = 0
    mac = ""
    next
}
$1 == "inet" { ipv4[++n4] = $2 }
$1 == "inet6" { ipv6[++n6] = $2 }
$1 == "ether" { mac = $2 }
$1 == "status:" && $2 == "inactive" { inactive = 1 }
END {
    flush()
    if (!found) {
        if (filter != "") print "No active IP address on interface " filter "." > "/dev/stderr"
        else print "No active interface with an IP address." > "/dev/stderr"
        exit 1
    }
}
' <(printf '%s\n' "$ports") - | column -t -s $'\t'

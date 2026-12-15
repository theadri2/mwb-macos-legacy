#!/bin/bash
set -eu
cd "$(dirname "$0")"
valid_ip() {
  [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]] && [[ "$1" != 0.0.0.0 ]]
}
read -r -p "Windows IPv4 address: " host
valid_ip "$host" || { echo "Invalid Windows address"; exit 1; }
read -r -p "Mode [listen/connect, default listen]: " mode
args=()
case "$mode" in
  listen|"")
    iface=$(route -n get "$host" 2>/dev/null | awk '/interface:/{print $2;exit}')
    ip=$(ipconfig getifaddr "$iface" 2>/dev/null || true)
    read -r -p "Mac LAN IPv4 [$ip]: " local_ip
    local_ip=${local_ip:-$ip}
    valid_ip "$local_ip" || { echo "Invalid local address"; exit 1; }
    args=(-listen "$local_ip");;
  connect) ;;
  *) echo "Choose listen or connect"; exit 1;;
esac
default=$(hostname)
read -r -p "Mac name resolvable from Windows [$default]: " name
name=${name:-$default}
[[ "$name" =~ ^[A-Za-z0-9._-]{1,32}$ ]] || { echo "Use 1-32 ASCII letters, digits, dots, underscores or hyphens."; exit 1; }
IFS= read -rs -p "PowerToys key (hidden): " key
echo
[[ -n "$key" ]] || exit 1
echo "Starting $name. Control-C stops sharing."
exec ./mwb "${args[@]+"${args[@]}"}" -config /dev/stdin < <(printf 'host = "%s"\nname = "%s"\nkey = "%s"\n' "$host" "$name" "$(printf '%s' "$key" | sed 's/\\/\\\\/g;s/"/\\"/g')")

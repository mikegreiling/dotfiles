#!/bin/bash
#
# Refresh the xbar ip-addr plugin as soon as the network changes, instead of
# waiting for its 10-minute timer. Run by the me.greiling.xbar-netwatch
# LaunchAgent; lives outside plugins/ so xbar doesn't run it as a plugin.
#
# `scutil`'s n.watch prints a few lines per change to a watched key. Changes
# come in bursts (link, DHCP, DNS, then VPNs reacting), so wait for 3s of
# quiet before refreshing -- and refresh again 5s and 10s later, since some
# state (exit-node routing, VPN routes, public IP) settles after the last
# notification. A new burst cancels the pending follow-ups. Watched:
#   Global IPv4/IPv6  primary connection or its address changed (Wi-Fi join or
#                     switch, tether, Ethernet, full-tunnel VPN / exit node)
#   Global DNS        resolver changes (Tailscale, Pritunl and most VPNs)
#   Interface IPv4    any interface gaining or losing an address
#   Interface Link    cable / Wi-Fi association up or down

KEYS='n.add State:/Network/Global/IPv4
n.add State:/Network/Global/IPv6
n.add State:/Network/Global/DNS
n.add State:/Network/Interface/[^/]+/IPv4 pattern
n.add State:/Network/Interface/[^/]+/Link pattern
n.watch'

PLUGIN=ip-addr.10m.sh

# Log each refresh here (written by us, not launchd, so trimming is safe; any
# errors go to xbar-netwatch.err.log via the plist). Keep it small: past
# 256 KB, keep the last 500 lines.
LOG="$HOME/Library/Logs/xbar-netwatch.log"
cap_log() {
    local size
    size=$(stat -f %z "$LOG" 2> /dev/null) || return 0
    [ "$size" -gt 262144 ] || return 0
    local kept
    kept=$(tail -n 500 "$LOG")
    printf '%s\n' "$kept" > "$LOG"
}

# Opening an xbar:// URL launches xbar if it isn't running, so check first: if
# it was quit, leave it quit. It refreshes everything itself when next opened.
refresh() {
    pgrep -xq -U "$UID" xbar || return 0
    cap_log
    echo "$(date '+%F %T') $1" >> "$LOG"
    open -g "xbar://app.xbarapp.com/refreshPlugin?path=$PLUGIN"
}

followups=
{ echo "$KEYS"; exec sleep 2147483647; } | /usr/sbin/scutil | while read -r _; do
    while read -r -t 3 _; do :; done
    [ -n "$followups" ] && kill "$followups" 2> /dev/null
    refresh "network changed; refreshing ip-addr"
    ( sleep 5; refresh "  follow-up (+5s)"; sleep 5; refresh "  follow-up (+10s)" ) < /dev/null &
    followups=$!
done

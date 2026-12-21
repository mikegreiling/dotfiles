#!/bin/bash
#
# Refresh the xbar ip-addr plugin as soon as the network changes, instead of
# waiting for its 30-minute timer. Run by the me.greiling.xbar-netwatch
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

refresh() {
    echo "$(date '+%F %T') $1"
    open -g 'xbar://app.xbarapp.com/refreshPlugin?path=ip-addr.30m.sh'
}

followups=
{ echo "$KEYS"; exec sleep 2147483647; } | /usr/sbin/scutil | while read -r _; do
    while read -r -t 3 _; do :; done
    [ -n "$followups" ] && kill "$followups" 2> /dev/null
    refresh "network changed; refreshing ip-addr"
    ( sleep 5; refresh "  follow-up (+5s)"; sleep 5; refresh "  follow-up (+10s)" ) < /dev/null &
    followups=$!
done

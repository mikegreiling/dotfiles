#!/bin/bash

# Shows the public IP in the menu bar, prefixed with a mark for its provenance:
#   ⤷  traffic leaves via a tunnel (Tailscale exit node, or a full-tunnel VPN)
#   ↯  tethered to a phone hotspot (shown only when no tunnel -- behind a
#      tunnel the public IP is the same either way)
#   ⚡︎ ?.?.?.?  no public IP; the dropdown says why
# Split-tunnel VPNs and tethering under a tunnel are noted in the dropdown only.
#
# Must stay compatible with macOS's /bin/bash 3.2.

# Handle copy/paste if requested
if [ "$1" = "copy" ]; then
    # Copy the requested string to clipboard
    echo -n "$2" | pbcopy
fi

PATH="/usr/bin:/bin:/usr/sbin:/sbin:$PATH"
IPV4_RE='^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$'

# Plain text glyphs (not emoji), so they take the menu bar's text color.
TUNNEL_MARK='⤷'
TETHER_MARK='↯'

# Run a command, killing it after $1 seconds. Pure bash, because xbar's PATH
# has no coreutils `timeout`.
#
# Every external command in this plugin must be bounded: xbar waits for the
# plugin's stdout to close, so a single hung descendant (e.g. a DNS lookup
# that never returns) wedges the plugin until it is killed by hand, and
# refreshes do nothing in the meantime. The watchdog's own stdio goes to
# /dev/null so it never holds a $(...) or xbar's pipe open.
with_timeout() {
    local secs=$1
    shift
    "$@" &
    local pid=$!
    ( sleep "$secs"; kill -9 "$pid" ) > /dev/null 2>&1 < /dev/null &
    local watchdog=$!
    wait "$pid"
    local rc=$?
    kill "$watchdog" 2> /dev/null
    return $rc
}

# Resolve the public IP, trying the fastest method first and falling back to
# HTTPS. Many public wifi networks (captive portals, hotel/restaurant APs,
# Cisco Umbrella-style filtering) block outbound DNS to anything but a few
# well-known resolvers, which kills the direct-to-authoritative DNS trick.
# Plain HTTPS to port 443 is almost never blocked.
#
# NOTE: do NOT fall back to "dig whoami.akamai.net" via the system resolver --
# that returns the recursive resolver's egress address (e.g. a Google IP when
# 8.8.8.8 is configured), not ours.
#
# With an interface (and optionally its IPv4 address) as $1/$2, every query is
# bound to that interface, which bypasses a full-tunnel VPN (e.g. a Tailscale
# exit node) for just these requests -- the tunnel itself is untouched.
get_public_ip() {
    local ip iface=$1 src=$2
    local dig_bind=() curl_bind=()
    [ -n "$iface" ] && curl_bind=(--interface "$iface")
    [ -n "$src" ] && dig_bind=(-b "$src")

    # 1. Direct DNS query to Akamai's authoritative server (~20ms when it works)
    if [ -z "$iface" ] || [ -n "$src" ]; then
        ip=$(with_timeout 3 dig whoami.akamai.net. @ns1-1.akamaitech.net. +time=1 +tries=1 +short "${dig_bind[@]}" 2> /dev/null)
        if [[ $ip =~ $IPV4_RE ]]; then
            echo "$ip"
            return 0
        fi
    fi

    # 2. HTTPS fallbacks, in order
    local url
    for url in \
        https://api.ipify.org \
        https://checkip.amazonaws.com \
        https://icanhazip.com \
        https://ifconfig.me/ip
    do
        ip=$(with_timeout 4 curl -4 -fsS --connect-timeout 2 --max-time 3 "${curl_bind[@]}" "$url" 2> /dev/null | tr -d '[:space:]')
        if [[ $ip =~ $IPV4_RE ]]; then
            echo "$ip"
            return 0
        fi
    done

    return 1
}

# If a Tailscale exit node is selected, print "online|offline <HostName>".
# Prints nothing if the CLI or jq is missing, slow, or Tailscale isn't running.
get_exit_node() {
    local cli
    for cli in \
        /Applications/Tailscale.app/Contents/MacOS/Tailscale \
        /usr/local/bin/tailscale \
        /opt/homebrew/bin/tailscale
    do
        [ -x "$cli" ] && break
        cli=
    done
    [ -n "$cli" ] && command -v jq > /dev/null || return 0

    with_timeout 2 "$cli" status --json 2> /dev/null < /dev/null \
        | jq -r '.ExitNodeStatus as $e
            | select($e != null)
            | (if $e.Online then "online" else "offline" end) + " "
              + ([.Peer[]? | select(.ID == $e.ID) | .HostName][0] // "exit node")' 2> /dev/null
}

# Print the hardware port name of adapter $1 (e.g. "Wi-Fi", "iPhone USB").
get_port() {
    with_timeout 2 networksetup -listallhardwareports 2> /dev/null \
        | awk -v d="$1" '/^Hardware Port:/ {sub(/^Hardware Port: /, ""); p = $0} $0 == "Device: " d {print p; exit}'
}

# Print what kind of phone tether adapter $1 is, else nothing. Local checks
# only; uses $PORT and $SUMMARY (`ipconfig getsummary $1`).
#   - iPhone over USB / Bluetooth PAN: identified by the hardware port name.
#   - iPhone Personal Hotspot over Wi-Fi (incl. Instant Hotspot): iOS hands out
#     172.20.10.0/28 with the phone at 172.20.10.1 -- unless the carrier is
#     IPv6-only (e.g. T-Mobile), when there is no DHCP at all and macOS runs
#     CLAT (192.0.0.2).
#   - Android hotspots send DHCP option 43 = "ANDROID_METERED".
#   - Anything else macOS itself flags as IsExpensive (cellular-backed).
# IPADDR_TEST_ROUTER / _PORT / _EXPENSIVE / _PACKET override for testing.
get_tether() {
    local iface=$1 router port expensive packet
    router=${IPADDR_TEST_ROUTER:-$(with_timeout 2 ipconfig getoption "$iface" router 2> /dev/null)}
    port=${IPADDR_TEST_PORT:-$PORT}
    expensive=${IPADDR_TEST_EXPENSIVE:-$(echo "$SUMMARY" | awk '$1 == "IsExpensive" {print $3; exit}')}
    packet=${IPADDR_TEST_PACKET:-$(with_timeout 2 ipconfig getpacket "$iface" 2> /dev/null)}

    case "$port" in
        *iPhone*) echo "$port"; return ;;
        "Bluetooth PAN") echo "Bluetooth tether"; return ;;
    esac
    if [ "$router" = "172.20.10.1" ]; then
        echo "iPhone hotspot"
    elif [[ $packet == *ANDROID_METERED* ]] \
        || [[ $(echo "$packet" | tr -cd '0-9a-fA-F' | tr 'A-F' 'a-f') == *414e44524f49445f4d455445524544* ]]; then
        echo "Android hotspot"
    elif [ "$expensive" = "TRUE" ]; then
        echo "Phone hotspot"
    fi
}

# awk helper: normalize a netstat destination ("10.10/20", "192.168.217",
# "35.247.85.19/32") to full a.b.c.d/len form.
AWK_NORM='function norm(d,  m, n, o, i, s) {
    m = ""
    if (index(d, "/")) { m = substr(d, index(d, "/") + 1); d = substr(d, 1, index(d, "/") - 1) }
    n = split(d, o, ".")
    if (m == "") m = n * 8
    s = o[1]
    for (i = 2; i <= 4; i++) s = s "." (i <= n ? o[i] : 0)
    return s "/" m
}'

# Print "<iface> <ipv4> <routes> <misrouted> <misrouted-via> <subnet-via>" for
# each VPN tunnel interface, skipping Tailscale's (CGNAT 100.64.0.0/10).
#   <routes>     gateway routes on the VPN's interface
#   <misrouted>  routes whose gateway is in the VPN's /24 but which sit on
#                another interface (<misrouted-via>), so the VPN is unreachable
#   <subnet-via> interface holding the VPN's own /24 if not the VPN ("-" if ok)
# How it happens: a Tailscale exit node without "Allow Local Network Access"
# claims the VPN's /24; or a reconnect after a network switch finds a stale
# /24 route via the old router ("File exists"). Either way the VPN's routes
# then resolve their gateway through the wrong interface.
get_vpns() {
    local routes
    routes=$(with_timeout 2 netstat -rn -f inet 2> /dev/null)
    with_timeout 2 ifconfig 2> /dev/null | awk '
        /^[a-z]/ { i = $1; sub(/:$/, "", i) }
        /^\tinet / && i ~ /^(utun|ipsec|ppp)/ {
            split($2, o, ".")
            if (!(o[1] == 100 && o[2] >= 64 && o[2] <= 127)) print i, $2
        }' | while read -r iface addr; do
        echo "$routes" | awk -v i="$iface" -v a="$addr" "$AWK_NORM"'
            BEGIN { split(a, o, "."); net = o[1] "." o[2] "." o[3] "."; sub24 = net "0/24" }
            $3 ~ /G/ && $NF == i { own++ }
            $3 ~ /G/ && $NF != i && index($2, net) == 1 && $2 != a { bad++; by = $NF }
            $1 !~ /^[a-z]/ && norm($1) == sub24 && $NF != i { sub_on = $NF }
            END { print i, a, own + 0, bad + 0, (by == "" ? "-" : by), (sub_on == "" ? "-" : sub_on) }'
    done
}

# Menu action: put VPN $1's routes back on its own interface, as root via the
# standard macOS admin prompt. Deletes a stale /24 route on another interface,
# re-adds the /24 on the VPN, then deletes and re-adds each misrouted route so
# its gateway resolves through the VPN again. No VPN reconnect needed.
repair_vpn() {
    local iface=$1 addr cmds
    [[ $iface =~ ^(utun|ipsec|ppp)[0-9]+$ ]] || exit 1
    addr=$(ifconfig "$iface" 2> /dev/null | awk '/^\tinet / {print $2; exit}')
    [[ $addr =~ $IPV4_RE ]] || exit 1
    cmds=$(netstat -rn -f inet | awk -v i="$iface" -v a="$addr" "$AWK_NORM"'
        BEGIN { split(a, o, "."); net = o[1] "." o[2] "." o[3] "."; sub24 = net "0/24" }
        $1 !~ /^[a-z]/ && norm($1) == sub24 {
            if ($NF == i) have = 1; else print "route -n delete -net " sub24 " " $2 ";"
        }
        $3 ~ /G/ && $NF != i && index($2, net) == 1 && $2 != a { d[norm($1)] = $2 }
        END {
            if (!have) print "route -n add -net " sub24 " -interface " i ";"
            for (k in d) print "route -n delete -net " k "; route -n add -net " k " " d[k] ";"
        }')
    # Everything in $cmds came from netstat/ifconfig; refuse anything but the
    # expected characters before handing it to a root shell.
    [ -n "$cmds" ] || exit 0
    if [[ $cmds =~ [^-a-z0-9./\;\ $'\n'] ]]; then
        exit 1
    fi
    osascript -e "do shell script \"$(echo "$cmds" | tr '\n' ' ')\" with administrator privileges" > /dev/null 2>&1
}

if [ "$1" = "repair-vpn" ]; then
    repair_vpn "$2"
    exit 0
fi

# Best-effort VPN name. Tunnels can't be tied to a utun without root, so name
# it only when exactly one non-Tailscale VPN is connected: a NetworkExtension
# VPN (WireGuard app, IKEv2, most corporate clients) from `scutil --nc list`,
# or Pritunl, which runs its own OpenVPN.
vpn_name() {
    local names
    names=$(
        with_timeout 2 scutil --nc list 2> /dev/null \
            | awk -F'"' '/\(Connected\)/ && !/tailscale/ {print $2}'
        with_timeout 2 pgrep -q pritunl-openvpn && echo "Pritunl"
    )
    if [ -n "$names" ] && [ "$(echo "$names" | wc -l)" -eq 1 ]; then
        echo "$names"
    else
        echo "VPN"
    fi
}

copy_item() {  # "[label  ]value" item that copies only the value
    echo "${2:+$2  }$1 | terminal=false bash='$0' param1=copy param2='$1'"
}

# The physical adapter: the first default route that isn't a tunnel. With a
# Tailscale exit node (or other full-tunnel VPN) the primary default route is
# a utun interface, which has no useful "local IP". `-n` everywhere so nothing
# here depends on DNS.
DEFAULT_ADAPTER=$(with_timeout 2 route -n get default 2> /dev/null | awk '/interface:/ {print $2}')
ACTIVE_ADAPTER=$(with_timeout 2 netstat -rn -f inet 2> /dev/null \
    | awk '$1 == "default" && $NF !~ /^(utun|ipsec|ppp|gif|stf)/ {print $NF; exit}')
[ -z "$ACTIVE_ADAPTER" ] && ACTIVE_ADAPTER=$DEFAULT_ADAPTER

if [ -z "$ACTIVE_ADAPTER" ]
then
    echo "⚡︎ ?.?.?.?"
    echo "---"
    SELF_ASSIGNED=$(with_timeout 2 ifconfig 2> /dev/null | awk '
        /^[a-z]/ { i = $1; sub(/:$/, "", i) }
        /^\tinet 169\.254\./ { print i, $2; exit }')
    if [ -n "$SELF_ASSIGNED" ]; then
        echo "No connection · DHCP failed"
        echo "Self-assigned  ${SELF_ASSIGNED#* } (${SELF_ASSIGNED%% *})"
    else
        echo "No connection"
    fi
    exit 0
fi

SUMMARY=$(with_timeout 2 ipconfig getsummary "$ACTIVE_ADAPTER" 2> /dev/null)
PORT=$(get_port "$ACTIVE_ADAPTER")
LOCAL_IP=$(with_timeout 2 ipconfig getifaddr "$ACTIVE_ADAPTER")
[ -z "$LOCAL_IP" ] && LOCAL_IP=$(with_timeout 2 ifconfig "$ACTIVE_ADAPTER" 2> /dev/null | awk '/^\tinet / {print $2; exit}')
CLAT=
echo "$SUMMARY" | grep -q 'CLAT46Active : TRUE' && CLAT=1
# Wi-Fi security, from the same summary. "Open" means no link-layer
# encryption; OWE ("Enhanced Open") is passwordless but encrypted.
WIFI_SECURITY=${IPADDR_TEST_SECURITY:-$(echo "$SUMMARY" | awk -F' : ' '$1 ~ /^ *Security$/ {print $2; exit}')}
OPEN_WIFI=
case "$(echo "$WIFI_SECURITY" | tr 'a-z' 'A-Z')" in
    NONE|OPEN) OPEN_WIFI=1 ;;
esac
LOCAL_IP6=
[ -n "$CLAT" ] && LOCAL_IP6=$(with_timeout 2 ifconfig "$ACTIVE_ADAPTER" 2> /dev/null \
    | awk '/^\tinet6 / && $2 !~ /^fe80/ && / secured/ && !/temporary|clat46/ {print $2; exit}')

PUBLIC_IP=$(get_public_ip)

read -r EXIT_NODE_STATE EXIT_NODE <<< "$(get_exit_node)"
TETHER=$(get_tether "$ACTIVE_ADAPTER")
TAILSCALE_IFACE=$(with_timeout 2 ifconfig 2> /dev/null | awk '
    /^[a-z]/ { i = $1; sub(/:$/, "", i) }
    /^\tinet 100\./ { split($2, o, "."); if (o[2] >= 64 && o[2] <= 127) { print i; exit } }')

# A full-tunnel VPN other than Tailscale owns the default route.
FULL_VPN=
if [[ $DEFAULT_ADAPTER =~ ^(utun|ipsec|ppp) ]] && [ -z "$EXIT_NODE" ]; then
    FULL_VPN=$DEFAULT_ADAPTER
fi

TITLE_PREFIX=
[ -n "$TETHER" ] && TITLE_PREFIX=$TETHER_MARK
TUNNEL_HEADER=
if [ -n "$EXIT_NODE" ]; then
    TUNNEL_HEADER="$TUNNEL_MARK Tailscale exit node · $EXIT_NODE"
elif [ -n "$FULL_VPN" ]; then
    TUNNEL_HEADER="$TUNNEL_MARK $(vpn_name) · full tunnel · $FULL_VPN"
fi
DIRECT_IP=
if [ -n "$TUNNEL_HEADER" ]; then
    TITLE_PREFIX=$TUNNEL_MARK
    # What our public IP would be without the tunnel.
    SRC=
    [[ $LOCAL_IP =~ $IPV4_RE ]] && SRC=$LOCAL_IP
    DIRECT_IP=$(get_public_ip "$ACTIVE_ADAPTER" "$SRC")
fi

# Why is there no public IP? Ask Apple's captive-portal probe (what macOS
# itself uses), bound to the physical adapter so a dead tunnel can't mask it.
WHY_NO_IP=
if [ -z "$PUBLIC_IP" ]; then
    PROBE=$(with_timeout 4 curl -sS --connect-timeout 2 --max-time 3 --interface "$ACTIVE_ADAPTER" \
        -w '\n%{http_code}' http://captive.apple.com/hotspot-detect.html 2> /dev/null)
    CODE=${PROBE##*$'\n'}
    if [ -z "$PROBE" ] || [ "$CODE" = "000" ]; then
        WHY_NO_IP="No internet access (LAN only?) | color=orange"
    elif [ "$CODE" = "200" ] && [[ $PROBE == *Success* ]]; then
        WHY_NO_IP="Internet reachable, but IP lookups failed | color=orange"
    else
        WHY_NO_IP="Captive portal: click to sign in | color=orange href=http://captive.apple.com/hotspot-detect.html"
    fi
fi

# --- Title
if [ -z "$PUBLIC_IP" ]; then
    echo "${TITLE_PREFIX}⚡︎ ?.?.?.?"
else
    echo "${TITLE_PREFIX}${PUBLIC_IP}"
fi
echo "---"

# --- Dropdown: sections in traffic-path order. Each is a grey header (no
# action, so xbar greys it), then clickable addresses that copy only the IP.

# 1. Where traffic leaves, and the public IP that results.
echo "${TUNNEL_HEADER:-Public IP}"
[ "$EXIT_NODE_STATE" = "offline" ] && echo "Exit node offline: traffic isn't getting out | color=red"
if [ -n "$PUBLIC_IP" ]; then
    echo "$PUBLIC_IP | color=green terminal=false bash='$0' param1=copy param2='$PUBLIC_IP'"
else
    echo "unavailable"
    echo "$WHY_NO_IP"
fi
echo "---"

# 2. The physical link.
LINK_HEADER="${PORT:-$ACTIVE_ADAPTER} · $ACTIVE_ADAPTER"
[ -n "$TETHER" ] && LINK_HEADER="$TETHER_MARK $TETHER · $ACTIVE_ADAPTER"
[ -n "$CLAT" ] && LINK_HEADER="$LINK_HEADER · IPv6-only"
echo "$LINK_HEADER"
[ -n "$OPEN_WIFI" ] && echo "⚠︎ Open Wi-Fi: unencrypted over the air | color=orange"
if [ -n "$TUNNEL_HEADER" ]; then
    if [ -n "$DIRECT_IP" ]; then copy_item "$DIRECT_IP" "Direct"; else echo "Direct  unavailable"; fi
fi
if [ -n "$CLAT" ] && [ -n "$LOCAL_IP6" ]; then
    copy_item "$LOCAL_IP6" "Local"
elif [ -n "$LOCAL_IP" ]; then
    copy_item "$LOCAL_IP" "Local"
    [[ $LOCAL_IP == 169.254.* ]] && echo "Self-assigned: DHCP failed | color=orange"
fi

# 3. Split-tunnel VPNs (don't change the public IP).
get_vpns | while read -r iface addr nroutes nbad badvia subnetvia; do
    [ "$iface" = "$FULL_VPN" ] && continue
    echo "---"
    echo "$(vpn_name) · split tunnel · $((nroutes + nbad)) routes · $iface"
    copy_item "$addr"
    VIA=$badvia
    [ "$VIA" = "-" ] && VIA=$subnetvia
    if [ -n "$TAILSCALE_IFACE" ] && [ "$subnetvia" = "$TAILSCALE_IFACE" ]; then
        echo "Tailscale exit node is capturing this VPN | color=red"
        echo "Fix: Tailscale ▸ Exit Nodes ▸ Allow Local Network Access, then Repair | color=red"
    elif [ "$nbad" -gt 0 ]; then
        echo "$nbad routes misrouted via $VIA: VPN unreachable | color=red"
    elif [ "$subnetvia" != "-" ]; then
        # Its routes still work (their gateway was resolved when added), but
        # the gateway itself is unreachable and a reconnect will misroute all.
        echo "VPN subnet routed via $subnetvia: a reconnect will break it | color=orange"
    elif [ "$nroutes" -eq 0 ]; then
        echo "No routes: nothing goes through it | color=orange"
    fi
    if [ "$nbad" -gt 0 ] || [ "$subnetvia" != "-" ]; then
        echo "Repair routes (asks for admin password) | bash='$0' param1=repair-vpn param2=$iface terminal=false refresh=true"
    fi
done

# 4. Other connected adapters. Ordinary traffic uses only the primary one
# (top of the service order), so these are standby.
STANDBY=$(with_timeout 2 ifconfig 2> /dev/null | awk -v a="$ACTIVE_ADAPTER" '
    /^[a-z]/ { i = $1; sub(/:$/, "", i) }
    /^\tinet / && i ~ /^en[0-9]+$/ && i != a && $2 !~ /^169\.254\./ { print i, $2 }')
if [ -n "$STANDBY" ]; then
    echo "---"
    echo "Standby (not used for normal traffic)"
    echo "$STANDBY" | while read -r iface addr; do
        copy_item "$addr" "$(get_port "$iface") · $iface"
    done
fi

echo "---"
echo "Click an address to copy"

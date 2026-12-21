#!/bin/bash

# Handle copy/paste if requested
if [ "$1" = "copy" ]; then
    # Copy the requested string to clipboard
    echo -n "$2" | pbcopy
fi

PATH="/usr/bin:/bin:/usr/sbin:/sbin:$PATH"
IPV4_RE='^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$'

# Appended to the menu-bar title when a Tailscale exit node is in use.
# Plain text arrow (U+21E2) -- not an emoji, takes the menu bar's text color.
EXIT_NODE_MARK='⇢'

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
get_public_ip() {
    local ip

    # 1. Direct DNS query to Akamai's authoritative server (~20ms when it works)
    ip=$(with_timeout 3 dig whoami.akamai.net. @ns1-1.akamaitech.net. +time=1 +tries=1 +short 2> /dev/null)
    if [[ $ip =~ $IPV4_RE ]]; then
        echo "$ip"
        return 0
    fi

    # 2. HTTPS fallbacks, in order
    local url
    for url in \
        https://api.ipify.org \
        https://checkip.amazonaws.com \
        https://icanhazip.com \
        https://ifconfig.me/ip
    do
        ip=$(with_timeout 4 curl -4 -fsS --connect-timeout 2 --max-time 3 "$url" 2> /dev/null | tr -d '[:space:]')
        if [[ $ip =~ $IPV4_RE ]]; then
            echo "$ip"
            return 0
        fi
    done

    return 1
}

# Print the HostName of the Tailscale exit node in use (if any, and online).
# Prints nothing -- and so shows no indicator -- if the CLI or jq is missing,
# slow, or Tailscale is not running.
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
            | select($e != null and $e.Online)
            | ([.Peer[]? | select(.ID == $e.ID) | .HostName][0] // "exit node")' 2> /dev/null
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
    echo "no connection"
else
    LOCAL_IP=$(with_timeout 2 ipconfig getifaddr "$ACTIVE_ADAPTER")
    PUBLIC_IP=$(get_public_ip)

    EXIT_NODE=
    [[ $DEFAULT_ADAPTER == utun* ]] && EXIT_NODE=$(get_exit_node)
    TITLE_SUFFIX=
    [ -n "$EXIT_NODE" ] && TITLE_SUFFIX=" $EXIT_NODE_MARK"

    if [ -z "$PUBLIC_IP" ]
    then
        echo "⚡︎ ?.?.?.?$TITLE_SUFFIX"
        echo "---"
        echo "Public IP:"
        echo "unknown"
    else
        echo "$PUBLIC_IP$TITLE_SUFFIX"
        echo "---"
        echo "Public IP:"
        echo "$PUBLIC_IP | color=green terminal=false bash='$0' param1=copy param2='$PUBLIC_IP'"
    fi
    if [ -n "$EXIT_NODE" ]
    then
        echo "$EXIT_NODE_MARK via Tailscale exit node: $EXIT_NODE"
    fi
    echo "Local IP ($ACTIVE_ADAPTER):"
    echo "$LOCAL_IP | terminal=false bash='$0' param1=copy param2='$LOCAL_IP'"
    echo "(click to copy)"
fi

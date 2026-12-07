#!/bin/bash

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

STATE_DIR="$PROJECT_DIR/scheduler/state"
STATE_FILE="$STATE_DIR/active_shift"

mkdir -p "$STATE_DIR"

describe_shift() {
    case "$1" in
        5am)
            DESCRIPTION="5 AM - 2 PM"
            ;;
        1pm)
            DESCRIPTION="1 PM shift"
            ;;
        5pm)
            DESCRIPTION="5 PM - 2 AM"
            ;;
        6pm)
            DESCRIPTION="6 PM - 4 AM"
            ;;
        10pm)
            DESCRIPTION="10 PM - 6 AM"
            ;;
        off)
            DESCRIPTION="OFF"
            ;;
        *)
            return 1
            ;;
    esac
}

print_usage() {
    echo "Usage:"
    echo "  $0 5am"
    echo "  $0 1pm"
    echo "  $0 5pm"
    echo "  $0 6pm"
    echo "  $0 10pm"
    echo "  $0 off"
    echo "  $0 status"
}

set_shift() {

    local SHIFT="$1"

    if ! describe_shift "$SHIFT"; then
        echo
        echo "Invalid shift: $SHIFT"
        echo
        print_usage
        exit 1
    fi

    # Atomic state update.
    echo "$SHIFT" > "${STATE_FILE}.tmp"
    mv "${STATE_FILE}.tmp" "$STATE_FILE"

    echo
    echo "=============================================="
    echo "             AUTO HR SHIFT"
    echo "=============================================="
    echo "Active shift : $DESCRIPTION"
    echo "State        : $SHIFT"
    echo "Time         : $(TZ=Asia/Kolkata date '+%Y-%m-%d %H:%M:%S %Z %z')"
    echo "=============================================="
    echo
}

status() {

    echo
    echo "=============================================="
    echo "             AUTO HR STATUS"
    echo "=============================================="

    if [ ! -f "$STATE_FILE" ]; then
        echo "Status       : OFF"
        echo "Active shift : off"
    else

        ACTIVE_SHIFT="$(cat "$STATE_FILE")"

        if ! describe_shift "$ACTIVE_SHIFT"; then
            DESCRIPTION="UNKNOWN"
        fi

        if [ "$ACTIVE_SHIFT" = "off" ]; then
            STATUS="OFF"
        else
            STATUS="ON"
        fi

        echo "Status       : $STATUS"
        echo "Active shift : $DESCRIPTION"
        echo "State        : $ACTIVE_SHIFT"
    fi

    echo "Time         : $(TZ=Asia/Kolkata date '+%Y-%m-%d %H:%M:%S %Z %z')"
    echo "=============================================="
    echo
}

case "${1:-}" in

    5am|1pm|5pm|6pm|10pm|off)
        set_shift "$1"
        ;;

    status)
        status
        ;;

    *)
        echo
        print_usage
        echo
        exit 1
        ;;
esac
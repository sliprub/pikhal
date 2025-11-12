#!/bin/bash

RADICALE_DIR="$HOME/.local/share/radicale/collections/collection-root/$(whoami)"
KHAL_CONFIG="$HOME/.config/khal/config"

# Get list of existing calendar UUIDs from config
get_existing_uuids() {
    grep "path.*$(whoami)/||' | sort
}

# Get list of calendar directories in Radicale
get_radicale_dirs() {
    ls -1 "$RADICALE_DIR" | grep -v "^\\." | sort
}

# Add a new calendar to khal config
add_calendar() {
    local uuid="$1"
    local name=$(echo "$uuid" | tr '-' '_' | cut -c1-20)
    
    # Insert before [locale] section
    sed -i "/\[locale\]/i\\
\\
[[$name]]\\
path.*$(whoami)/$uuid\\
color = light blue\\
" "$KHAL_CONFIG"
    
    echo "Added calendar: $name ($uuid)"
}

# Main logic
main() {
    cd "$RADICALE_DIR" || exit 1
    
    # Get lists
    existing=$(get_existing_uuids)
    radicale=$(get_radicale_dirs)
    
    # Find new calendars
    for cal in $radicale; do
        if ! echo "$existing" | grep -q "^$cal$"; then
            echo "Found new calendar: $cal"
            add_calendar "$cal"
        fi
    done
}

main "$@"
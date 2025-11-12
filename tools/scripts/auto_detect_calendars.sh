#!/bin/bash

RADICALE_DIR="$HOME/.local/share/radicale/collections/collection-root/$(whoami)"
KHAL_CONFIG="$HOME/.config/khal/config"

# Check if directories exist
if [[ ! -d "$RADICALE_DIR" ]]; then
    echo "Radicale directory not found: $RADICALE_DIR"
    exit 1
fi

if [[ ! -f "$KHAL_CONFIG" ]]; then
    echo "Khal config not found: $KHAL_CONFIG"
    exit 1
fi

# Find UUID calendar directories
for calendar_dir in "$RADICALE_DIR"/*; do
    if [[ -d "$calendar_dir" ]]; then
        calendar_name=$(basename "$calendar_dir")
        
        # Check if it's a UUID (36 chars with dashes)
        if [[ "$calendar_name" =~ ^[0-9a-f-]{36}$ ]]; then
            # Check if this calendar path is already in khal config
            if ! grep -q "$calendar_name" "$KHAL_CONFIG"; then
                echo "Adding new calendar: $calendar_name"
                
                # Get display name if available
                if [[ -f "$calendar_dir/.Radicale.props" ]]; then
                    display_name=$(grep "D:displayname" "$calendar_dir/.Radicale.props" | sed -E 's/.*"D:displayname":\s*"([^"]+)".*/\1/')
                    # Replace spaces with underscores and remove special chars
                    display_name=$(echo "$display_name" | tr ' ' '_' | tr -cd 'a-zA-Z0-9_')
                else
                    display_name="calendar_$calendar_name"
                fi
                
                # Get color if available
                if [[ -f "$calendar_dir/.Radicale.props" ]] && grep -q "ICAL:calendar-color" "$calendar_dir/.Radicale.props"; then
                    color_value=$(grep "ICAL:calendar-color" "$calendar_dir/.Radicale.props" | sed -E 's/.*"ICAL:calendar-color":\s*"#([0-9A-F]{6})[0-9A-F]*.*/\1/')
                    
                    # Convert hex to RGB values
                    r=$((16#${color_value:0:2}))
                    g=$((16#${color_value:2:2}))
                    b=$((16#${color_value:4:2}))
                    
                    # Map based on dominant color channel and brightness
                    max_val=$(( r > g ? (r > b ? r : b) : (g > b ? g : b) ))
                    
                    # Smart color mapping based on RGB analysis
                    # Available khal colors: black, dark red, dark green, brown, dark blue, dark magenta, dark cyan, white, light gray, dark gray, light red, light green, yellow, light blue, light magenta, light cyan
                    
                    # Calculate brightness and determine if it's a dark or light variant
                    brightness=$(( (r + g + b) / 3 ))
                    
                    if [[ $brightness -lt 85 ]]; then
                        # Very dark colors
                        if [[ $r -eq 0 && $g -eq 0 && $b -eq 0 ]]; then
                            color="black"
                        elif [[ $r -gt $((g + b)) ]]; then
                            color="dark red"
                        elif [[ $g -gt $((r + b)) ]]; then
                            color="dark green" 
                        elif [[ $b -gt $((r + g)) ]]; then
                            color="dark blue"
                        elif [[ $r -gt 50 && $g -gt 50 && $b -lt 50 ]]; then
                            color="brown"
                        elif [[ $r -gt 50 && $b -gt 50 && $g -lt 50 ]]; then
                            color="dark magenta"
                        elif [[ $g -gt 50 && $b -gt 50 && $r -lt 50 ]]; then
                            color="dark cyan"
                        else
                            color="dark gray"
                        fi
                    elif [[ $brightness -gt 170 ]]; then
                        # Very bright colors  
                        if [[ $r -gt 240 && $g -gt 240 && $b -gt 240 ]]; then
                            color="white"
                        elif [[ $r -gt $((g + b + 100)) ]]; then
                            color="light red"
                        elif [[ $g -gt $((r + b + 100)) ]]; then
                            color="light green" 
                        elif [[ $b -gt $((r + g + 100)) ]]; then
                            color="light blue"
                        elif [[ $r -gt 200 && $g -gt 200 && $b -lt 150 ]]; then
                            color="yellow"
                        elif [[ $r -gt 200 && $b -gt 200 && $g -lt 150 ]]; then
                            color="light magenta"
                        elif [[ $g -gt 200 && $b -gt 200 && $r -lt 150 ]]; then
                            color="light cyan"
                        else
                            color="light gray"
                        fi
                    else
                        # Medium brightness - choose based on dominant color
                        if [[ $r -gt $((g + 50)) && $r -gt $((b + 50)) ]]; then
                            if [[ $brightness -gt 127 ]]; then
                                color="light red"
                            else
                                color="dark red"
                            fi
                        elif [[ $g -gt $((r + 50)) && $g -gt $((b + 50)) ]]; then
                            if [[ $brightness -gt 127 ]]; then
                                color="light green"
                            else
                                color="dark green"
                            fi
                        elif [[ $b -gt $((r + 50)) && $b -gt $((g + 50)) ]]; then
                            if [[ $brightness -gt 127 ]]; then
                                color="light blue"
                            else
                                color="dark blue"
                            fi
                        elif [[ $r -gt 100 && $g -gt 100 && $b -lt 100 ]]; then
                            color="brown"  # Orange/brown tones
                        else
                            color="auto"
                        fi
                    fi
                else
                    color="auto"
                fi
                
                # Find where to insert the calendar in the [calendars] section
                # Find the last calendar entry line number
                last_calendar=$(grep -n "^\[\[.*\]\]" "$KHAL_CONFIG" | tail -1 | cut -d: -f1)
                
                if [[ -n "$last_calendar" ]]; then
                    # Find the next non-calendar section after the last calendar
                    next_section=$(tail -n +$((last_calendar+1)) "$KHAL_CONFIG" | grep -n "^\[.*\]$" | head -1 | cut -d: -f1)
                    
                    if [[ -n "$next_section" ]]; then
                        insert_line=$((last_calendar + next_section))
                        # Insert before the next section
                        {
                            head -n $((insert_line-1)) "$KHAL_CONFIG"
                            echo ""
                            echo "[[$display_name]]"
                            echo "path = ~/.local/share/radicale/collections/collection-root/$(whoami)/$calendar_name"
                            echo "color = $color"
                            tail -n +$insert_line "$KHAL_CONFIG"
                        } > "${KHAL_CONFIG}.tmp" && mv "${KHAL_CONFIG}.tmp" "$KHAL_CONFIG"
                    else
                        # No next section, append to end of file
                        {
                            cat "$KHAL_CONFIG"
                            echo ""
                            echo "[[$display_name]]"
                            echo "path = ~/.local/share/radicale/collections/collection-root/$(whoami)/$calendar_name"
                            echo "color = $color"
                        } > "${KHAL_CONFIG}.tmp" && mv "${KHAL_CONFIG}.tmp" "$KHAL_CONFIG"
                    fi
                fi
                echo "Added calendar $calendar_name to khal config"
            fi
        fi
    fi
done
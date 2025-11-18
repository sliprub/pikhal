import getpass
#!/usr/bin/env python3
"""
Simple script to add ONE new calendar to khal config safely
"""
import sys
from pathlib import Path

def add_calendar(calendar_uuid, display_name, color='light blue'):
    khal_config_path = Path.home() / '.config/khal/config'
    
    # Read current config
    with open(khal_config_path, 'r') as f:
        config = f.read()
    
    # Check if this UUID already exists
    if calendar_uuid in config:
        print(f"Calendar {calendar_uuid} already exists in config")
        return False
    
    # Create new calendar section
    new_section = f"""
[[{display_name}]]
path = os.path.expanduser(f"~/.local/share/radicale/collections/collection-root/{getpass.getuser()}/{calendar_uuid}")
color = {color}
"""
    
    # Insert before [locale] section
    locale_pos = config.find('[locale]')
    if locale_pos > 0:
        updated_config = config[:locale_pos] + new_section + '\n' + config[locale_pos:]
    else:
        updated_config = config + new_section
    
    # Write back
    with open(khal_config_path, 'w') as f:
        f.write(updated_config)
    
    print(f"Added calendar '{display_name}' with UUID {calendar_uuid}")
    return True

if __name__ == '__main__':
    if len(sys.argv) < 3:
        print("Usage: python3 add_new_calendar.py <UUID> <display_name> [color]")
        sys.exit(1)
    
    uuid = sys.argv[1]
    name = sys.argv[2]
    color = sys.argv[3] if len(sys.argv) > 3 else 'light blue'
    
    add_calendar(uuid, name, color)
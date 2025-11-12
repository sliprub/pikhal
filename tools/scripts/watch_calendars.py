import os
#!/usr/bin/env python3
"""
Watch for new calendar directories and add them safely to khal config
"""
import time
import subprocess
from pathlib import Path

def get_existing_calendars():
    """Get list of calendar UUIDs already in khal config"""
    khal_config_path = Path.home() / '.config/khal/config'
    with open(khal_config_path, 'r') as f:
        config = f.read()
    
    # Extract UUIDs from paths
    import re
    uuids = re.findall(r'/([a-f0-9\-]{36})$', config, re.MULTILINE)
    # Also get simple names
    names = re.findall(r'/([a-zA-Z]+)$', config, re.MULTILINE) 
    return set(uuids + names)

def check_new_calendars():
    """Check for new calendar directories"""
    radicale_path = Path.home() / '.local/share/radicale/collections/collection-root/$(whoami)'
    
    if not radicale_path.exists():
        return
    
    existing = get_existing_calendars()
    print(f"Known calendars: {existing}")
    
    for cal_dir in radicale_path.iterdir():
        if cal_dir.is_dir() and not cal_dir.name.startswith('.'):
            if cal_dir.name not in existing:
                print(f"Found new calendar: {cal_dir.name}")
                
                # Simple name cleanup
                display_name = cal_dir.name.replace('-', '_')
                if len(display_name) > 20:
                    display_name = "new_calendar"
                
                # Add it safely
                try:
                    subprocess.run(['python3', os.path.join(os.path.dirname(__file__), 'add_new_calendar.py'), 
                                  cal_dir.name, display_name, 'light blue'], 
                                  check=True)
                    print(f"Successfully added {display_name}")
                except subprocess.CalledProcessError as e:
                    print(f"Failed to add calendar: {e}")

if __name__ == '__main__':
    print("Watching for new calendars... (Ctrl+C to stop)")
    while True:
        try:
            check_new_calendars()
            time.sleep(30)  # Check every 30 seconds
        except KeyboardInterrupt:
            print("\nStopped watching")
            break
        except Exception as e:
            print(f"Error: {e}")
            time.sleep(30)
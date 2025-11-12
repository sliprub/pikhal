#!/usr/bin/env python3

"""
Demo: Dynamic Storage Backend Detection in Enhanced ikhal

This script demonstrates how the enhanced ikhal automatically detects
whether to use Radicale (CalDAV server) or local filesystem storage.
"""

import os
import tempfile
import shutil

def create_test_config(config_path, calendars):
    """Create a test khal config with specific calendar paths."""
    config_content = """[calendars]

"""
    
    for name, path, color in calendars:
        config_content += f"""[[{name}]]
path = {path}
color = {color}

"""
    
    config_content += """[sqlite]
path = ~/.khal/test.db

[locale]
local_timezone = America/New_York
timeformat = %H:%M
dateformat = %m/%d/%Y

[default]
default_calendar = personal
"""
    
    with open(config_path, 'w') as f:
        f.write(config_content)

def simulate_backend_detection(config_path):
    """Simulate the backend detection logic."""
    # Read the config file
    with open(config_path, 'r') as f:
        content = f.read()
    
    print("🔍 Analyzing config file...")
    print("=" * 50)
    
    # Check calendar paths
    if 'radicale' in content.lower():
        print("✅ Detected: RADICALE backend")
        print("   - Found 'radicale' in calendar paths")
        print("   - Will create .Radicale.props files")
        print("   - Will try to restart radicale service")
        print("   - Will convert colors to hex for CalDAV sync")
        return 'radicale'
    elif '.khal' in content or 'calendars' in content:
        print("✅ Detected: LOCAL filesystem backend")
        print("   - Found local paths (.khal or calendars)")
        print("   - No .Radicale.props files needed")
        print("   - No service restarts needed")
        print("   - Colors stay as ANSI names")
        return 'local'
    else:
        print("✅ Detected: LOCAL filesystem backend (default)")
        print("   - No specific backend detected, using local storage")
        return 'local'

def main():
    print("🎯 Enhanced ikhal: Dynamic Backend Detection Demo")
    print("=" * 60)
    
    # Create temporary directory for demo
    with tempfile.TemporaryDirectory() as temp_dir:
        
        # Demo 1: Radicale backend
        print("\n📊 SCENARIO 1: User with Radicale setup")
        print("-" * 40)
        
        radicale_config = os.path.join(temp_dir, 'radicale_config')
        # Use current user's username for realistic demo
        import getpass
        username = getpass.getuser()
        create_test_config(radicale_config, [
            ('personal', f'~/.local/share/radicale/collections/collection-root/{username}/personal', 'light blue'),
            ('work', f'~/.local/share/radicale/collections/collection-root/{username}/work', 'light green'),
        ])
        
        backend1 = simulate_backend_detection(radicale_config)
        
        # Demo 2: Local backend  
        print("\n📊 SCENARIO 2: User with local filesystem storage")
        print("-" * 50)
        
        local_config = os.path.join(temp_dir, 'local_config')
        create_test_config(local_config, [
            ('personal', '~/.khal/calendars/personal', 'light blue'),
            ('work', '~/Documents/calendars/work', 'light green'),
        ])
        
        backend2 = simulate_backend_detection(local_config)
        
        # Demo 3: Mixed scenario
        print("\n📊 SCENARIO 3: Mixed calendar setup")
        print("-" * 40)
        
        mixed_config = os.path.join(temp_dir, 'mixed_config')  
        create_test_config(mixed_config, [
            ('personal', f'~/.local/share/radicale/collections/collection-root/{username}/personal', 'light blue'),
            ('work', '~/.khal/calendars/work', 'light green'),
        ])
        
        backend3 = simulate_backend_detection(mixed_config)
        
        # Summary
        print("\n🎉 DYNAMIC BEHAVIOR SUMMARY")
        print("=" * 30)
        print("Your enhanced ikhal now:")
        print("✅ Automatically detects Radicale vs local storage")
        print("✅ Auto-detects username from existing calendars")
        print("✅ Creates appropriate file structures")
        print("✅ Only manages CalDAV props when needed")  
        print("✅ Works seamlessly in any environment")
        print(f"\n👤 Demo running as user: {username}")
        print("🚀 No more hardcoded assumptions!")
        print("📱 Perfect for both server-sync and local-only users!")

if __name__ == "__main__":
    main()
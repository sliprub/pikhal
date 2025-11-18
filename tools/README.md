# khal/ikhal Enhancement Tools

This directory contains supplementary tools and documentation for the enhanced khal fork.

## Scripts Directory

### Core Utilities
- `add_new_calendar.py` - Programmatic calendar addition via Python API
- `auto_detect_calendars.sh` - Advanced backend detection with intelligent color mapping
- `auto_add_calendars.sh` - Bulk calendar discovery and configuration tool
- `backend_demo.py` - Demonstration of dynamic backend detection
- `watch_calendars.py` - Monitoring daemon for new calendar directories

## Documentation Directory

- `COMPLETE_SETUP_GUIDE.md` - Full ecosystem setup guide (Radicale, Tailscale, mobile sync)
- `UNIVERSAL_ENHANCEMENTS.md` - Detailed technical feature documentation

## Usage Examples

```bash
# Test backend detection
python tools/scripts/backend_demo.py

# Add a calendar programmatically
python tools/scripts/add_new_calendar.py my-calendar-uuid "My Calendar" "light blue"

# Auto-detect and add existing calendars
./tools/scripts/auto_detect_calendars.sh

# Monitor for new calendars
python tools/scripts/watch_calendars.py
```

These tools demonstrate the enhanced functionality and provide utilities for managing calendars across different backends.

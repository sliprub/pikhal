# Enhanced khal/ikhal Features

This fork adds significant enhancements for calendar management, UI/UX, and backend detection to make ikhal the most versatile terminal calendar application.

## UI/UX Enhancements

### Colorful Dropdowns
- Calendar names displayed in their configured ANSI colors
- Color picker options rendered with actual color swatches
- Visual consistency between UI and calendar colors

### Smart Navigation & Controls
- **Vim-style navigation**: j/k for down/up, h/l for left/right
- **Mouse wheel support**: Full scrolling support in dropdowns
- **Enhanced keyboard shortcuts**: Tab/Shift-Tab traversal
- **Smart scrolling**: Handles unlimited calendars with efficient ListBox implementation
- **Page navigation**: Ctrl-b/Ctrl-f for page up/down in long lists

### Dynamic Sizing
- **Adaptive height**: Automatically adjusts based on content count
- **Full color palette**: Shows all 16 ANSI colors at once
- **Relative sizing**: Uses percentage of available height for large lists

## Calendar Management

### Interactive Calendar Operations
- **T key**: Toggle calendar visibility with checkbox interface
- **C key**: Create new calendars with automatic backend detection
- **D key**: Delete calendars with safety confirmations
- **R key**: Change calendar colors with live preview

### Backend Detection
- **Universal detection**: Automatically identifies Radicale vs local storage
- **Username extraction**: Detects user paths from existing calendars
- **Fallback logic**: Graceful degradation to local storage
- **Service integration**: Automatic Radicale service management

### Color System
- **ANSI to CalDAV mapping**: Automatic color conversion for mobile sync
- **16-color support**: Full terminal color palette implementation
- **Brightness-aware mapping**: Intelligent color selection algorithm
- **Cross-platform consistency**: Perfect color matching across devices

## Recurring Event Management

### Advanced Deletion Options
- **Instance deletion**: Delete only this occurrence
- **Future-only deletion**: Delete this and all future occurrences
- **Complete deletion**: Delete all instances (past and future)
- **Accurate ID tracking**: Proper recurrence ID handling for all event types

### User-Friendly Prompts
- Clear distinction between deletion modes
- Confirmation dialogs prevent accidental deletions
- Enhanced safety for recurring events

## Helper Tools (tools/)

### Calendar Utilities
```bash
# Add calendar programmatically
tools/scripts/add_new_calendar.py UUID "My Calendar" "light blue"

# Detect and import existing calendars
tools/scripts/auto_detect_calendars.sh

# Monitor for new calendars
tools/scripts/watch_calendars.py

# Demonstrate backend detection
tools/scripts/backend_demo.py
```

### Color Mapping
- Intelligent hex-to-ANSI conversion
- Brightness and dominance analysis
- Consistent color experience across platforms

## System Features

### Performance Optimizations
- **Lazy loading**: Efficient dropdown content loading
- **Smart refresh**: Only update affected components
- **Memory efficiency**: Minimal memory footprint for large calendar collections

### Backend Independence
- **Radicale users**: Full CalDAV integration with service management
- **Local users**: Fast filesystem storage without server dependencies
- **Migration support**: Easy transition between backends

## Documentation

- **COMPLETE_SETUP_GUIDE.md**: Complete ecosystem setup guide
- **UNIVERSAL_ENHANCEMENTS.md**: Technical feature documentation
- **README.md**: Quick start guide with usage examples

## Compatibility

- **Linux**: Full functionality with systemd services
- **macOS**: Local storage (service detection gracefully fails)
- **WSL**: Windows Subsystem for Linux support
- **Docker**: Containerized deployment ready

This enhancement makes ikhal the most versatile terminal calendar application with modern UI/UX while maintaining backward compatibility.

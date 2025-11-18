# Enhanced khal/ikhal with Dynamic Backend Detection

## Overview

This fork adds dynamic backend detection and advanced calendar management to khal, making it the first terminal calendar application that seamlessly adapts to any user's setup without manual configuration.

## Key Enhancements

### Calendar Management Features
- **C** - Create new calendar (automatically detects backend)
- **D** - Delete calendar with safety confirmations
- **R** - Recolor existing calendar with dynamic color picker
- **T** - Toggle calendar visibility with checkboxes

### User Interface Improvements
- **Colorful dropdowns**: Calendar names shown in their configured colors
- **Smart scrolling**: Handles unlimited calendars with efficient scrolling
- **Vim navigation**: j/k navigation with arrow and tab support
- **Mouse wheel support**: Full mouse wheel scrolling compatibility
- **Dynamic sizing**: Automatic height adjustment based on item count

### Backend Detection
- **Universal detection**: Automatically identifies Radicale, vdir, or local storage
- **Username extraction**: Parses user paths from existing calendars
- **Service integration**: Automatic service management for CalDAV setups
- **Fallback logic**: Graceful degradation to local storage when needed

### Color System
- **ANSI to CalDAV mapping**: Automatic color conversion for mobile sync
- **16-color terminal support**: Full palette with smart hex conversion
- **Cross-platform consistency**: Perfect color matching across devices
- **Brightness-aware mapping**: Intelligent color selection algorithm

## Tools Directory

The `tools/` directory contains supplementary utilities:

- `tools/scripts/` - Helper scripts for calendar management and backend detection
- `tools/docs/` - Comprehensive setup guides and feature documentation

## Installation

```bash
git clone https://github.com/sliprub/pikhal.git
cd pikhal
pip install --user .
```

## Usage

Run `ikhal` and use the new keyboard shortcuts:
- Press `C` to create calendars
- Press `D` to delete (with confirmation)
- Press `R` to recolor
- Press `T` to toggle visibility

## Compatibility

- **Linux**: Full functionality with systemd services
- **macOS**: Local storage (service detection gracefully fails)
- **WSL**: Windows Subsystem for Linux support
- **Docker**: Containerized deployment

This enhancement makes ikhal the most versatile terminal calendar application available.

## License

Licensed under the MIT License - see the [COPYING](COPYING) file for details.

## Contributing

Contributions are welcome! Please see the [CONTRIBUTING.rst](CONTRIBUTING.rst) file for guidelines.

## Original Project

This is a fork of [pimutils/khal](https://github.com/pimutils/khal), the original Python CLI calendar application.

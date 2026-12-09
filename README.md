# Safe Close Guard

Prevents accidentally clicking the **Close (`X`)** button on a background/maximized window when you miss the corner of a restored (non-maximized) window in front of it.

## How It Works
Every time you left-click:
1. Checks the window directly under your cursor (`winUnderMouse`) and compares it to the active foreground window (`activeWin`).
2. If you clicked a **background** window inside its DPI-scaled top-right `X` button zone (`52 × 42` logical px), the close click is **blocked** and the window is safely brought to focus instead (configurable).
3. Clicking `X` on the **active** window in front, or clicking anywhere else on a background window, works completely normally.

## Requirements
- [AutoHotkey v2.0+](https://www.autohotkey.com/) (`safe-close-guard.ahk`) **or** [AutoHotkey v1.1](https://www.autohotkey.com/) (`safe-close-guard-v1.ahk`)

## Usage
1. Double-click `safe-close-guard.ahk` (for AHK v2) or `safe-close-guard-v1.ahk` (for AHK v1.1) to run it in the system tray.
2. *(Optional)* Run automatically on Windows startup:
   - Press `Win + R`, type `shell:startup`, and press Enter.
   - Place a shortcut to `safe-close-guard.ahk` inside the Startup folder.

## Configuration
Edit the top of `safe-close-guard.ahk`:
- `CloseWidth` / `CloseHeight`: Size of the guarded top-right corner in logical pixels (default `52` × `42`).
- `FocusInsteadOfClose`: Set to `true` to focus the background window without closing it, or `false` to ignore the click completely.

#Requires AutoHotkey v1.1
#SingleInstance, Force

; ============================================================================
; Safe Close Guard (AutoHotkey v1.1)
; Prevents accidentally clicking the Close (X) button of a background window
; when aiming for a restored (non-maximized) window in front of it.
; ============================================================================

; Make the script Per-Monitor v2 DPI aware so coordinates match physical pixels
DllCall("User32\SetThreadDpiAwarenessContext", "Ptr", -3, "Ptr")

global CloseWidth := 60
global CloseHeight := 52
global FocusInsteadOfClose := true
global GuardedWin := 0

CoordMode, Mouse, Screen

IsBackgroundCloseZone() {
    global CloseWidth, CloseHeight, GuardedWin
    if (GetKeyState("Ctrl", "P") || GetKeyState("Alt", "P") || GetKeyState("Shift", "P"))
        return false

    MouseGetPos, mx, my, winUnderMouse
    if (!winUnderMouse)
        return false

    activeWin := WinExist("A")
    if (winUnderMouse = activeWin)
        return false

    WinGetClass, winClass, ahk_id %winUnderMouse%
    if (winClass = "Progman" || winClass = "WorkerW" || winClass = "Shell_TrayWnd" || winClass = "Shell_SecondaryTrayWnd")
        return false

    WinGetPos, wx, wy, ww, wh, ahk_id %winUnderMouse%

    ; Account for Windows 10/11 invisible 8px border on maximized windows
    WinGet, isMax, MinMax, ahk_id %winUnderMouse%
    border := (isMax = 1) ? 8 : 0

    dpi := 96
    try {
        dpi := DllCall("User32\GetDpiForWindow", "Ptr", winUnderMouse, "UInt")
    }
    scale := (dpi > 0) ? (dpi / 96.0) : 1.0

    zoneW := (CloseWidth + border) * scale
    zoneH := (CloseHeight + border) * scale

    if (mx >= (wx + ww - zoneW) && mx <= (wx + ww) && my >= wy && my <= (wy + zoneH)) {
        GuardedWin := winUnderMouse
        return true
    }
    return false
}

#If IsBackgroundCloseZone()
LButton::
    if (FocusInsteadOfClose && GuardedWin)
        WinActivate, ahk_id %GuardedWin%
return
#If

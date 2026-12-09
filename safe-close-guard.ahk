#Requires AutoHotkey v2.0
#SingleInstance Force

; ============================================================================
; Safe Close Guard (AutoHotkey v2)
; Prevents accidentally clicking the Close (X) button of a background window
; when aiming for a restored (non-maximized) window in front of it.
; ============================================================================

; Make the script Per-Monitor v2 DPI aware so coordinates match physical pixels
try DllCall("User32\SetThreadDpiAwarenessContext", "Ptr", -3, "Ptr")

CloseWidth := 60
CloseHeight := 52
FocusInsteadOfClose := true
GuardedWin := 0

CoordMode "Mouse", "Screen"

IsBackgroundCloseZone(*) {
    global CloseWidth, CloseHeight, GuardedWin
    if GetKeyState("Ctrl", "P") || GetKeyState("Alt", "P") || GetKeyState("Shift", "P")
        return false

    MouseGetPos &mx, &my, &winUnderMouse
    if !winUnderMouse
        return false

    activeWin := WinExist("A")
    if (winUnderMouse = activeWin)
        return false

    try {
        winClass := WinGetClass("ahk_id " winUnderMouse)
        if (winClass = "Progman" || winClass = "WorkerW" || winClass = "Shell_TrayWnd" || winClass = "Shell_SecondaryTrayWnd")
            return false

        WinGetPos &wx, &wy, &ww, &wh, "ahk_id " winUnderMouse
        isMax := WinGetMinMax("ahk_id " winUnderMouse)
        border := (isMax = 1) ? 8 : 0

        dpi := 96
        try dpi := DllCall("User32\GetDpiForWindow", "Ptr", winUnderMouse, "UInt")
        scale := (dpi > 0) ? (dpi / 96.0) : 1.0

        zoneW := (CloseWidth + border) * scale
        zoneH := (CloseHeight + border) * scale

        if (mx >= (wx + ww - zoneW) && mx <= (wx + ww) && my >= wy && my <= (wy + zoneH)) {
            GuardedWin := winUnderMouse
            return true
        }
    }
    return false
}

#HotIf IsBackgroundCloseZone()
LButton:: {
    global FocusInsteadOfClose, GuardedWin
    if (FocusInsteadOfClose && GuardedWin)
        WinActivate "ahk_id " GuardedWin
}
#HotIf

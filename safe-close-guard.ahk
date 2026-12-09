#Requires AutoHotkey v2.0
#SingleInstance Force

; ============================================================================
; Safe Close Guard
; Prevents accidentally clicking the Close (X) button of a background window
; when aiming for a restored (non-maximized) window in front of it.
; ============================================================================

; Approximate hit-box of the top-right Close (X) button (in logical pixels,
; scaled automatically by the monitor's DPI).
CloseWidth := 52
CloseHeight := 42

; What to do when an accidental background X click is blocked:
;   true  = bring the background window to focus without closing it
;   false = ignore the click completely
FocusInsteadOfClose := true

; Use screen coordinates for MouseGetPos / WinGetPos
CoordMode "Mouse", "Screen"

LButton:: {
    ; Let modifier-assisted clicks (Ctrl+Click, Shift+Click, Alt+Click) pass through
    if GetKeyState("Ctrl", "P") || GetKeyState("Alt", "P") || GetKeyState("Shift", "P") {
        Send "{Blind}{LButton Down}"
        KeyWait "LButton"
        Send "{Blind}{LButton Up}"
        return
    }

    MouseGetPos &mx, &my, &winUnderMouse
    if !winUnderMouse {
        Send "{Blind}{LButton Down}"
        KeyWait "LButton"
        Send "{Blind}{LButton Up}"
        return
    }

    activeWin := WinExist("A")

    ; Only guard if the window under the cursor is NOT the active foreground window
    if (winUnderMouse != activeWin) {
        try {
            winClass := WinGetClass("ahk_id " winUnderMouse)
            ; Ignore desktop, taskbar, and start menu shells
            if (winClass != "Progman" && winClass != "WorkerW" && winClass != "Shell_TrayWnd" && winClass != "Shell_SecondaryTrayWnd") {
                WinGetPos &wx, &wy, &ww, &wh, "ahk_id " winUnderMouse

                ; Check DPI scale of the window (fallback to 1.0)
                dpi := 96
                try dpi := DllCall("User32\GetDpiForWindow", "Ptr", winUnderMouse, "UInt")
                scale := (dpi > 0) ? (dpi / 96.0) : 1.0

                zoneW := CloseWidth * scale
                zoneH := CloseHeight * scale

                ; If cursor is inside the top-right Close (X) corner of the background window
                if (mx >= (wx + ww - zoneW) && mx <= (wx + ww) && my >= wy && my <= (wy + zoneH)) {
                    if FocusInsteadOfClose
                        WinActivate "ahk_id " winUnderMouse
                    return ; Block the close click!
                }
            }
        }
    }

    ; Otherwise, pass the left click through normally
    Send "{Blind}{LButton Down}"
    KeyWait "LButton"
    Send "{Blind}{LButton Up}"
}

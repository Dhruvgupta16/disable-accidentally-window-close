#Requires AutoHotkey v1.1
#SingleInstance, Force

; ============================================================================
; Safe Close Guard (AutoHotkey v1.1)
; Prevents accidentally clicking the Close (X) button of a background window
; when aiming for a restored (non-maximized) window in front of it.
; ============================================================================

CloseWidth := 52
CloseHeight := 42

; true  = bring the background window to focus without closing it
; false = ignore the click completely
FocusInsteadOfClose := true

CoordMode, Mouse, Screen

LButton::
    if (GetKeyState("Ctrl", "P") || GetKeyState("Alt", "P") || GetKeyState("Shift", "P")) {
        Send, {Blind}{LButton Down}
        KeyWait, LButton
        Send, {Blind}{LButton Up}
        return
    }

    MouseGetPos, mx, my, winUnderMouse
    if (!winUnderMouse) {
        Send, {Blind}{LButton Down}
        KeyWait, LButton
        Send, {Blind}{LButton Up}
        return
    }

    activeWin := WinExist("A")

    if (winUnderMouse != activeWin) {
        WinGetClass, winClass, ahk_id %winUnderMouse%
        if (winClass != "Progman" && winClass != "WorkerW" && winClass != "Shell_TrayWnd" && winClass != "Shell_SecondaryTrayWnd") {
            WinGetPos, wx, wy, ww, wh, ahk_id %winUnderMouse%

            dpi := 96
            try {
                dpi := DllCall("User32\GetDpiForWindow", "Ptr", winUnderMouse, "UInt")
            }
            scale := (dpi > 0) ? (dpi / 96.0) : 1.0

            zoneW := CloseWidth * scale
            zoneH := CloseHeight * scale

            if (mx >= (wx + ww - zoneW) && mx <= (wx + ww) && my >= wy && my <= (wy + zoneH)) {
                if (FocusInsteadOfClose)
                    WinActivate, ahk_id %winUnderMouse%
                return
            }
        }
    }

    Send, {Blind}{LButton Down}
    KeyWait, LButton
    Send, {Blind}{LButton Up}
return

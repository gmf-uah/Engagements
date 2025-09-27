; ============================================
; LaTeX Helper for Word Equation Editor
; AutoHotkey v2
; ============================================

#Requires AutoHotkey v2.0

; ----------------------------
; Engagement stack
; ----------------------------
global EngagementStack := []

CurrentEngagement() {
    return EngagementStack.Length ? EngagementStack[EngagementStack.Length] : ""
}

StartEngagement(type) {
    ; Track system characters and user characters
    sysChars := 0
    switch type {
        case "frac": sysChars := StrLen("\frac{}{}")
        case "mathrm": sysChars := StrLen("\mathrm{}")
        case "partial": sysChars := StrLen("\partial{}")
        case "hvec": sysChars := StrLen("\hvec{}")
        case "hat": sysChars := StrLen("\hat{}")
    }
    EngagementStack.Push({type: type, step: 0, systemChars: sysChars, userChars: 0, cursorOffset: 0})
}

EndEngagement() {
    if EngagementStack.Length
        EngagementStack.Pop()
}

CancelEngagement() {
    if EngagementStack.Length
        EngagementStack.Pop()
    ; Cursor stays where it is
}

; ----------------------------
; Utility functions
; ----------------------------
InsertText(txt) {
    SendText(txt)
}

MoveCursorLeft(n := 1) {
    Loop n
        Send("{Left}")
}

MoveCursorRight(n := 1) {
    Loop n
        Send("{Right}")
}

; ----------------------------
; Handle Enter/Esc
; ----------------------------
#HotIf EngagementStack.Length

Enter:: {
    eng := CurrentEngagement()
    if !eng
        return

    switch eng.type {
        case "frac":
            if (eng.step = 0) {
                ; go from numerator {} to denominator {}
                Send("{Right 2}")      ; go to denominator
                eng.step := 1
            } else {
                ; exit denominator and finish frac
                Send("{Right}")
                EndEngagement()
            }

        case "mathrm":
            ; move cursor past everything inserted by system and user
            totalRight := eng.systemChars + eng.userChars - eng.cursorOffset
            if totalRight > 0
                Send("{Right " totalRight "}")
            EndEngagement()

        case "partial", "hvec", "hat":
            Send("{Right}")
            EndEngagement()
    }
}

Esc:: {
    CancelEngagement()
}
#HotIf

; ----------------------------
; Hotkeys to start engagements
; ----------------------------

#!f:: {
    InsertText("\frac{}{}")
    MoveCursorLeft(3)
    StartEngagement("frac")
}

#!,:: {
    InsertText("\mathrm{}")
    MoveCursorLeft(1)
    StartEngagement("mathrm")
}

#HotIf EngagementStack.Length && CurrentEngagement().type = "mathrm"
#!Left:: {
    eng := CurrentEngagement()
    ; move before \mathrm
    MoveCursorLeft(eng.cursorOffset + eng.systemChars) ; move to start
    InsertText("\,")
    eng.systemChars += StrLen("\,") ; track inserted thin space
    ; return inside {}
    MoveCursorRight(eng.systemChars - eng.cursorOffset)
}
#!Right:: {
    eng := CurrentEngagement()
    ; exit }
    MoveCursorRight(1)
    InsertText("\,")
    eng.systemChars += StrLen("\,")
    ; back inside {}
    MoveCursorLeft(1)
}
#HotIf

#!p:: {
    InsertText("\partial{}")
    MoveCursorLeft(1)
    StartEngagement("partial")
}

#!v:: {
    InsertText("\hvec{}")
    MoveCursorLeft(1)
    StartEngagement("hvec")
}

#!h:: {
    InsertText("\hat{}")
    MoveCursorLeft(1)
    StartEngagement("hat")
}
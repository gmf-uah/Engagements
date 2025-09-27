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
    EngagementStack.Push({type: type, step: 0})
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
; wtf ChatGPT? these two functions are identical lol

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
                ; Send("{Right}")      ; leave numerator
                ; Send("{Right}")      ; move past }
                ; Send("{Left}")       ; inside denominator
                ; lmfao what. ChatGPT you went right right left (wrong), when you could have just gone right 2
                Send("{Right 2}")      ; go to denominator
                eng.step := 1
            } else {
                ; exit denominator and finish frac
                ; Send("{Right 2}")
                ; nope, above is also wrong. Just go right once to exit denominator
                Send("{Right}")
                EndEngagement()
            }

        case "mathrm":
            ; move cursor out of \mathrm{} (and any trailing \,)
            Send("{Right}")
            EndEngagement()

        case "partial", "hvec", "hat":
            ; exit single braces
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
; NOTE: Fn is usually not hookable directly.
; Example below maps Fn to RightAlt (RAlt). Replace if needed.

; Fn+F → \frac{}{}
#!f:: {
    InsertText("\frac{}{}")
    MoveCursorLeft(3) ; inside numerator
    StartEngagement("frac")
}

; Fn+Comma → \mathrm{}
#!,:: {
    InsertText("\mathrm{}")
    MoveCursorLeft(1)
    StartEngagement("mathrm")
}

; Fn+Left / Fn+Right add thin space \, before/after \mathrm
#HotIf EngagementStack.Length && CurrentEngagement().type = "mathrm"
#!Left:: {
    ; before \mathrm
    Send("{Left 8}")       ; move to before "\mathrm"
    ; 9 is too far, ChatGPT. 8 is correct
    InsertText("\,")
    Send("{Right 8}")      ; return to inside {}
}
#!Right:: {
    ; after \mathrm
    Send("{Right}")        ; exit }
    InsertText("\,")
    Send("{Left 3}")         ; back inside {}
}
#HotIf

; Fn+P → \partial{}
#!p:: {
    InsertText("\partial{}")
    MoveCursorLeft(1)
    StartEngagement("partial")
}

; Fn+V → \hvec{}
#!v:: {
    InsertText("\hvec{}")
    MoveCursorLeft(1)
    StartEngagement("hvec")
}

; Fn+H → \hat{}
#!h:: {
    InsertText("\hat{}")
    MoveCursorLeft(1)
    StartEngagement("hat")
}

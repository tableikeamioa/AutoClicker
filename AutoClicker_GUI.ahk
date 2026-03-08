; =============================================
;         AUTO CLICKER - HIGH CPS VERSION
;         AutoHotkey v1.1
;         Touche F = Start / Stop
; =============================================

#NoEnv
#SingleInstance Force
SetWorkingDir %A_ScriptDir%
SetBatchLines -1

; ---- Timer haute precision Windows ----
DllCall("timeBeginPeriod", "UInt", 1)

; ---- Variables ----
running     := false
totalClicks := 0
clickType   := "Left"

; =============================================
;  CREATION DE LA FENETRE
; =============================================

Gui, Color, 0D0D1A
Gui, Font, s11 cC8C8E0 Bold, Courier New
Gui, Add, Text, x20 y15 w260 cFFFFFF, AUTO CLICKER
Gui, Font, s8 c00FFAA, Courier New
Gui, Add, Text, x20 y38 w260, HIGH CPS // SYSTEME ACTIF

Gui, Add, Text, x0 y58 w320 h1 Background1E1E35,

Gui, Font, s9 c555570 Bold, Courier New
Gui, Add, Text, x20 y68 w60, STATUS:
Gui, Font, s9 c00FFAA Bold, Courier New
Gui, Add, Text, x85 y68 w180 vStatusText, INACTIF

Gui, Font, s9 c555570, Courier New
Gui, Add, Text, x20 y88 w80, TOTAL:
Gui, Font, s9 c00FFAA Bold, Courier New
Gui, Add, Text, x85 y88 w180 vClickCount, 0 clics

Gui, Add, Text, x0 y108 w320 h1 Background1E1E35,

Gui, Font, s9 c555570, Courier New
Gui, Add, Text, x20 y118 w260, INTERVALLE (ms):
Gui, Font, s11 c00FFAA, Courier New
Gui, Add, Edit, x20 y136 w160 h28 vIntervalEdit BackgroundFFFFFF c000000, 1
Gui, Font, s9 c555570, Courier New
Gui, Add, Text, x188 y140, ms

Gui, Font, s8 cC8C8E0, Courier New
Gui, Add, Button, x20  y170 w52 h24 gPreset1,    1ms
Gui, Add, Button, x76  y170 w52 h24 gPreset10,   10ms
Gui, Add, Button, x132 y170 w52 h24 gPreset50,   50ms
Gui, Add, Button, x188 y170 w52 h24 gPreset100, 100ms
Gui, Add, Button, x244 y170 w46 h24 gPreset500, 500ms

Gui, Add, Text, x0 y202 w320 h1 Background1E1E35,

Gui, Font, s9 c555570, Courier New
Gui, Add, Text, x20 y212 w260, TYPE DE CLIC:
Gui, Font, s9 cC8C8E0, Courier New
Gui, Add, Radio, x20  y230 w85 vClickLeft Checked gSetLeft,  Gauche
Gui, Add, Radio, x110 y230 w85 vClickMid        gSetMid,   Milieu
Gui, Add, Radio, x200 y230 w80 vClickRight      gSetRight, Droit

Gui, Add, Text, x0 y256 w320 h1 Background1E1E35,

Gui, Font, s9 c555570, Courier New
Gui, Add, Text, x20 y270 w270, RACCOURCI ACTIF: touche F

Gui, Add, Text, x0 y292 w320 h1 Background1E1E35,

Gui, Font, s13 c00FFAA Bold, Courier New
Gui, Add, Button, x20 y302 w270 h40 vMainBtn gToggle, DEMARRER

Gui, Font, s7 c555570, Courier New
Gui, Add, Text, x20 y355 w270, Timer haute precision actif // 1ms = ~1000 CPS

Gui, Show, w310 h378, AutoClicker - High CPS
return

; =============================================
;  RACCOURCI : touche F
; =============================================

F::
    Gosub, Toggle
return

; =============================================
;  PRESETS
; =============================================

Preset1:
    GuiControl,, IntervalEdit, 1
return

Preset10:
    GuiControl,, IntervalEdit, 10
return

Preset50:
    GuiControl,, IntervalEdit, 50
return

Preset100:
    GuiControl,, IntervalEdit, 100
return

Preset500:
    GuiControl,, IntervalEdit, 500
return

; =============================================
;  TYPE DE CLIC
; =============================================

SetLeft:
    clickType := "Left"
return

SetMid:
    clickType := "Middle"
return

SetRight:
    clickType := "Right"
return

; =============================================
;  TOGGLE START / STOP
; =============================================

Toggle:
    Gui, Submit, NoHide
    interval := IntervalEdit + 0
    if (interval < 1)
        interval := 1

    running := !running

    if (running) {
        GuiControl,, StatusText, EN COURS
        GuiControl,, MainBtn, ARRETER
        ; Boucle ultra rapide pour 1ms
        if (interval = 1) {
            SetTimer, DoClickFast, 1
        } else {
            SetTimer, DoClick, %interval%
        }
    } else {
        SetTimer, DoClick, Off
        SetTimer, DoClickFast, Off
        GuiControl,, StatusText, INACTIF
        GuiControl,, MainBtn, DEMARRER
    }
return

; =============================================
;  CLIC NORMAL
; =============================================

DoClick:
    Click, %clickType%
    totalClicks++
    GuiControl,, ClickCount, %totalClicks% clics
return

; =============================================
;  CLIC ULTRA RAPIDE (1ms - boucle DllCall)
; =============================================

DoClickFast:
    Gui, Submit, NoHide
    interval := IntervalEdit + 0
    if (interval < 1)
        interval := 1

    startT := A_TickCount
    Loop {
        if (!running)
            break
        SendInput {Click}
        totalClicks++
        if (Mod(totalClicks, 50) = 0)
            GuiControl,, ClickCount, %totalClicks% clics
        DllCall("Sleep", "UInt", interval)
    }
    GuiControl,, ClickCount, %totalClicks% clics
    SetTimer, DoClickFast, Off
return

; =============================================
;  FERMETURE
; =============================================

GuiClose:
    running := false
    SetTimer, DoClick, Off
    SetTimer, DoClickFast, Off
    DllCall("timeEndPeriod", "UInt", 1)
    ExitApp
return

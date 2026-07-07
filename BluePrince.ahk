#Requires AutoHotkey v2.0

; ==========================
; Configuration
; ==========================

DllCall("SetProcessDPIAware")

SendStreamerBot(Host, Port, ActionName) {
    http := ComObject("WinHttp.WinHttpRequest.5.1")
    http.Open("POST", "http://" Host ":" Port "/DoAction", false)
    http.SetRequestHeader("Content-Type", "application/json")
    http.Send('{"action":{"name":"' ActionName '"}}')
}

; Add as many image paths here as you like - just keep adding lines.
ImageFiles := [
    A_ScriptDir "\Assets\DayEnd.png",
    A_ScriptDir "\Assets\Drafting.png",
    A_ScriptDir "\Assets\Menu.png",
    A_ScriptDir "\Assets\PreviousDays.png"
]

; Search area
SearchLeft   := 0
SearchTop    := 0
SearchRight  := 1920
SearchBottom := 1080

; Title of the game window
GameTitle := "ahk_exe BLUE PRINCE.exe"

; Streamer.bot
StreamerBotHost := "127.0.0.1"
StreamerBotPort := 7474
ActionName := "HideBPOverlay"

; ImageSearch variation (0-255)
Variation := 10

; ==========================
; Internal
; ==========================

MenuVisible := false

CoordMode "Pixel", "Window"

SetTimer(CheckMenu, 500)

CheckMenu() {

    global ImageFiles
    global SearchLeft, SearchTop, SearchRight, SearchBottom
    global Variation
    global MenuVisible
    global GameTitle
    global StreamerBotHost, StreamerBotPort, ActionName

    if !WinExist(GameTitle)
        return

    ; Menu counts as visible if ANY of the images are on screen
    Found := false
    for ImageFile in ImageFiles {
        if ImageSearch(
            &FoundX,
            &FoundY,
            SearchLeft,
            SearchTop,
            SearchRight,
            SearchBottom,
            "*" Variation " " ImageFile
        ) {
            Found := true
            break
        }
    }

    if Found {

        ; Menu just appeared (was hidden, now visible) -> fire once
        if !MenuVisible {
            MenuVisible := true
            SendStreamerBot(StreamerBotHost, StreamerBotPort, ActionName)
        }

    } else {

        ; Menu just disappeared (was visible, now hidden) -> fire once
        if MenuVisible {
            MenuVisible := false
            SendStreamerBot(StreamerBotHost, StreamerBotPort, ActionName)
        }
    }
}

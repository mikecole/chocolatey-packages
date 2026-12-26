; Runs the uninstaller of FindThatFont!, which asks questions even in its silent mode.
; Argument: the uninstaller. Exit codes: 0 it finished, 1 it did not finish in time.
#Requires AutoHotkey v2.0
#NoTrayIcon
#SingleInstance Force

; Without a desktop, such as in a scheduled task or a service, Windows reports the windows as hidden
DetectHiddenWindows true
SetTitleMatchMode 1

uninstaller := A_Args[1]
Run '"' uninstaller '" /S'

; Its questions are "Are you sure?" and "It was removed". The first button is Yes or OK.
Loop 120 {
  Sleep 500
  asking := false
  for window in WinGetList("FindThatFont!") {
    try {
      if WinGetClass(window) != "#32770" || !InStr(WinGetTitle(window), "Uninstall")
        continue
      asking := true
      ControlClick "Button1", window
    }
  }
  if !asking && !FileExist(uninstaller)
    ExitApp 0
}
ExitApp 1

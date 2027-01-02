; Presses "Uninstall" in the window of VCMI's uninstaller, which it shows in silent mode too. Leaves "Delete user data" off.
; Argument: the uninstaller.
; Exit codes: 0 the button is pressed, 1 the window did not appear, 2 it did not react.
#Requires AutoHotkey v2.0
#NoTrayIcon
#SingleInstance Force

; Without a desktop, such as in a scheduled task or a service, Windows reports the window as hidden
DetectHiddenWindows true

Run '"' A_Args[1] '" /VERYSILENT /SUPPRESSMSGBOXES /NORESTART'

; It comes from a copy of the uninstaller in the temp folder, so find it by its title and class
window := WinWait("VCMI ahk_class TUninstallProgressForm", , 60)
if !window
  ExitApp 1

; TButton1 is "Uninstall" in every language. "Cancel" has another class. The button disappears once it is pressed.
Loop 20 {
  Sleep 500
  if !WinExist(window)
    ExitApp 0
  try {
    if !ControlGetVisible("TButton1", window)
      ExitApp 0
    ControlClick "TButton1", window
  }
}
ExitApp WinExist(window) ? 2 : 0

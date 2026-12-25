; Answers "Are you sure you want to uninstall CyberGhost 8?" with Yes, because the uninstaller has no silent mode.
; Argument: the uninstaller.
; Exit codes: 0 the question is answered, 1 it did not appear, 2 it did not close.
#Requires AutoHotkey v2.0
#NoTrayIcon
#SingleInstance Force

; Without a desktop, such as in a scheduled task or a service, Windows reports the window as hidden
DetectHiddenWindows true

Run '"' A_Args[1] '" /uninstall'

; The question comes from a copy of the uninstaller with a random name, so find it by its title and class
question := WinWait("CyberGhost 8 ahk_class #32770", , 90)
if !question
  ExitApp 1

; Button1 is Yes, in every language
Loop 10 {
  Sleep 500
  if !WinExist(question)
    ExitApp 0
  try ControlClick "Button1", question
}
ExitApp WinExist(question) ? 2 : 0

; Answers "Star Trek Fleet Command will uninstall. Continue?" with Yes, because the uninstaller asks it in silent mode too.
; Argument: the uninstaller.
; Exit codes: 0 the question is answered, 1 it did not appear, 2 it did not close.
#Requires AutoHotkey v2.0
#NoTrayIcon
#SingleInstance Force

; Without a desktop, such as in a scheduled task or a service, Windows reports the window as hidden
DetectHiddenWindows true

Run '"' A_Args[1] '" /S'

; The question comes from a copy of the uninstaller in the temp folder, so find it by its title and class
question := WinWait("Star Trek Fleet Command ahk_class #32770", , 60)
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

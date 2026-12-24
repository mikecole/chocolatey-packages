; Answers the questions of the TSE setup, which has no silent mode.
; Arguments: the setup program, the folder to install to.
; Exit codes: 0 the setup closed, 1 its window did not appear, 2 it did not finish in time.
#Requires AutoHotkey v2.0
#NoTrayIcon
#SingleInstance Force

; Without a desktop, such as in a scheduled task or a service, Windows reports the setup window as hidden
DetectHiddenWindows true

setupExe := A_Args[1]
installFolder := A_Args[2]

SplitPath setupExe, , &setupFolder
Run '"' setupExe '"', setupFolder, , &setupPid
setupWindow := WinWait("ahk_class TSE Pro GUI ahk_pid " setupPid, , 60)
if !setupWindow {
  ProcessClose setupPid
  ExitApp 1
}
Sleep 3000

; The keys go straight to the setup window, so it does not need to be the active window.
PressEnter() {
  try ControlSend "{Enter}", , setupWindow
  Sleep 1500
}

; Welcome, about TSE, license
Loop 3
  PressEnter()

; The folder. An Enter sent this way also leaves a character in this field, so clear it first.
; Home and Delete are safe, but Backspace would leave a character too.
ControlSend "{Home}{Delete 4}", , setupWindow
Sleep 500
ControlSendText installFolder, , setupWindow
Sleep 1000

; Enter is the right answer to all other questions: create the folder or continue in the existing one,
; no shortcuts (the package adds its own), Windows-like defaults, do not open the read.me file.
Loop 120 {
  if !WinExist(setupWindow)
    ExitApp 0
  PressEnter()
}
ProcessClose setupPid
ExitApp 2

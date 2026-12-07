Option Explicit

Dim shell, fso, appDir, appScript, logFile, url, cmd, i, ready
Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")

appDir = "C:\PanBank"
appScript = appDir & "\panbank.py"
logFile = appDir & "\panbank-launch.log"
url = "http://127.0.0.1:8765"

If Not fso.FileExists(appScript) Then
    MsgBox "Cannot find: " & appScript, vbCritical, "PanBank launcher"
    WScript.Quit 1
End If

shell.CurrentDirectory = appDir

' A running server is NOT reloaded merely because files were replaced.
' To apply an update, stop the old Python process and run this launcher again.
If Not ServiceReady(url & "/login") Then
    ' Single > truncates previous launch log rather than appending old errors.
    cmd = "cmd.exe /d /c " & Chr(34) & "python " & Chr(34) & appScript & Chr(34) & _
          " > " & Chr(34) & logFile & Chr(34) & " 2>&1" & Chr(34)
    shell.Run cmd, 0, False
End If

ready = False
For i = 1 To 40
    If ServiceReady(url & "/login") Then
        ready = True
        Exit For
    End If
    WScript.Sleep 500
Next

If ready Then
    shell.Run url & "/login", 1, False
Else
    MsgBox "PanBank did not start or port 8765 is unavailable." & vbCrLf & _
           "Check: " & logFile & vbCrLf & vbCrLf & _
           "Also try in PowerShell:" & vbCrLf & _
           "cd C:\PanBank" & vbCrLf & "python panbank.py", vbExclamation, "PanBank launcher"
End If

Function ServiceReady(address)
    Dim req, statusCode
    ServiceReady = False
    On Error Resume Next
    Set req = CreateObject("MSXML2.ServerXMLHTTP.6.0")
    req.setTimeouts 500, 500, 700, 700
    req.Open "GET", address, False
    req.Send
    If Err.Number = 0 Then
        statusCode = req.Status
        If Err.Number = 0 Then
            ServiceReady = (statusCode >= 200 And statusCode < 500)
        End If
    End If
    Err.Clear
    On Error GoTo 0
End Function

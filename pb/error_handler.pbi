;
; ------------------------------------------------------------
;
;   error_handler.pbi
;   For handling unexpected errors and restoring games that crash
;   Recover game is not supported in networked play
;
; ------------------------------------------------------------
;

; ----------------------------------------------------------------
;This is a barebone messaging screen that replaces MessageRequester for a more
;cross-platform solution that also supports feedback from user
Procedure DoErrorScreen( ErrorText$ )
  Protected n.w, i.w, x.w, y.w
  Protected NewList ErrorLines.s()
  
  Static RecursiveErrorScreen.b
  
  ;This is incase an error happens inside the error screen!
  If RecursiveErrorScreen
    LOG_ERROR("FATAL ERROR! (Recursive error inside the error screen)")
    Delay(2000)
    ProcedureReturn
  EndIf
  RecursiveErrorScreen = #True
  
  ;Macro to draw a error button
  Macro DrawErrorButton(xPos, yPos, Text, MouseOver)
    If MouseOver
      MyBox(xPos, yPos, 100, 50, RGB(255,255,0))
      MyDrawText(xPos+35, yPos+20, Text, RGB(55, 55, 55))
    Else
      MyBox(xPos, yPos, 100, 50, RGB(128,128,128))
      MyDrawText(xPos+35, yPos+20, Text, RGB(255, 255, 255))      
    EndIf
  EndMacro
  
  ;Create the list of error lines
  n = CountString(ErrorText$, #CRLF$)
  For i = 0 To n
    AddElement(ErrorLines())
    ErrorLines() = StringField(ErrorText$,i+1,#CRLF$)
  Next  
  
  ;Wait for input from the user
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    If something_changed
      ClearScreen(0)
      MyFrontColor(RGB(255, 255, 255))
      
      ;Draw error message
      x = 20
      y = 20
      ForEach ErrorLines()
        If ListIndex(ErrorLines()) = 0
          MyDrawText(x, y, ErrorLines(), RGB(255, 0, 0))    ;First line is in red
        Else
          MyDrawText(x, y, ErrorLines())                    ;All others are white
        EndIf
        y + 16
      Next
      
      ;Backup savegame?
      If GameState = #GAMESTATE_PLAYING
        Protected MouseOverYes.b = #False
        Protected MouseOverNo.b = #False
        
        MyDrawText(50, 300, "Do you want to try to restore your game?")
        
        ;No button
        If MouseInput\x > 250 And MouseInput\x < 350 And MouseInput\y > 400 And MouseInput\y < 450
          MouseOverNo = #True
        EndIf
        
        DrawErrorButton(250, 400, "(N)o", MouseOverNo)
        
        If (MouseInput\LeftButton And MouseOverNo) Or KeyboardPushed(#PB_Key_Escape) Or KeyboardPushed(#PB_Key_N)
          Break
        EndIf
        
        ;Yes button          
        If MouseInput\x > 50 And MouseInput\x < 150 And MouseInput\y > 400 And MouseInput\y < 450
          MouseOverYes = #True
        EndIf
        
        DrawErrorButton(50, 400, "(Y)es", MouseOverYes)
        
        If (MouseInput\LeftButton And MouseOverYes) Or KeyboardPushed(#PB_Key_Return) Or KeyboardPushed(#PB_Key_Y)
          SaveGame(#BACKUPFILE)
          RunProgram(ProgramFilename()) ;Restart program
          Break
        EndIf
        
      Else          
        Protected MouseOverOK.b = #False
        
        ;Simple OK button
        If MouseInput\x > 50 And MouseInput\x < 150 And MouseInput\y > 400 And MouseInput\y < 450
          MouseOverOK = #True
        EndIf
        
        DrawErrorButton(50, 400, "OK", MouseOverOK)
      
        If (MouseInput\LeftButton And MouseOverOK) Or KeyboardPushed(#PB_Key_Return) Or KeyboardPushed(#PB_Key_Escape) Or KeyboardPushed(#PB_Key_Space)
          Break
        EndIf
        
      EndIf

      ;Draw mouse pointer
      ;StartDrawing(ScreenOutput())
      ;  Box(MouseInput\x, MouseInput\y, 15, 15, RGB(255, 0, 0))
      ;StopDrawing()
      MyBox(MouseInput\x, MouseInput\y, 15, 15, RGB(255,0,0))
        
      FlipBuffers()
    EndIf
     
  ForEver
  
EndProcedure

; ----------------------------------------------------------------
;This function is called whenever a critical error that causes a crash occurs
;First we will print out debug info and secondly we will try to save the game if we are currently ingame
Procedure LabyHandleError()
  Protected ErrorMessage$ = "", MessagePostfix$ = ""
  Protected FileID.i = 3
  Protected FileName$
  Protected server.s
  Protected p.s
    
  ;Error message header
  ErrorMessage$ + "Lost Labyrinth encountered a critical error!" + #CRLF$
  ErrorMessage$ + "Game version: " + #LASTCHANGE + #CRLF$
  CompilerIf  #EXTENDED_VERSION
    ErrorMessage$ + "Extended Version: Yes" + #CRLF$
  CompilerElse
    ErrorMessage$ + "Extended Version: No" + #CRLF$
  CompilerEndIf
  ErrorMessage$ + "Date: " + FormatDate("%yyyy-%mm-%dd  (%hh:%ii:%ss)", Date()) + #CRLF$

  ;Determine OS
  ErrorMessage$ + "OS: "
  Select OSVersion()
    Case #PB_OS_Linux_2_2, #PB_OS_Linux_2_4, #PB_OS_Linux_2_6, #PB_OS_Linux_Future
      ErrorMessage$ + "Linux"
      
    Case #PB_OS_Windows_2000, #PB_OS_Windows_95, #PB_OS_Windows_98, #PB_OS_Windows_95, #PB_OS_Windows_Future
      ErrorMessage$ + "Windows"
      
    Case #PB_OS_Windows_7
      ErrorMessage$ + "Windows 7"
      
    Case #PB_OS_Windows_XP
      ErrorMessage$ + "Windows XP"
      
    Case #PB_OS_Windows_Vista
      ErrorMessage$ + "Windows Vista"
      
    Case #PB_OS_MacOSX_10_0, #PB_OS_MacOSX_10_1, #PB_OS_MacOSX_10_2, #PB_OS_MacOSX_10_3, #PB_OS_MacOSX_10_4, #PB_OS_MacOSX_10_5, #PB_OS_MacOSX_10_6, #PB_OS_MacOSX_Future
      ErrorMessage$ + "Macintosh"
  EndSelect
  
  ;Determine 32 or 64-bit
  CompilerIf #PB_Compiler_Processor = #PB_Processor_x64
    ErrorMessage$ + " (64-bit)"
  CompilerElse
    ErrorMessage$ + " (32-bit)"
  CompilerEndIf   
  ErrorMessage$ + #CRLF$
  
  ;Error description
  ErrorMessage$ + #CRLF$
  ErrorMessage$ + "Error message: " + ErrorMessage() + #CRLF$
  ErrorMessage$ + "Error location: " + GetFilePart(ErrorFile()) + " (line " + Str(ErrorLine()) + ")" + #CRLF$
  
  ;Finalize message
  MessagePostfix$ + #CRLF$
  MessagePostfix$ + "The error is unrecoverable and Lost Labyrinth will now quit."
  
  ;Log the error
  FileName$ = LABY_ENVIRONMENT_PATH$ + "/errorlog"+ FormatDate("%yyyy%mm%dd%hh%ii%ss", Date()) + ".log"
  CreateFile(FileID, FileName$)
  If IsFile(FileID)
    WriteStringN(FileID, ErrorMessage$)
    CloseFile(FileID)
    CopyFile(FileName$, LABY_ENVIRONMENT_PATH$ + "/lasterror.txt")
  EndIf
  
  ;Upload the error
  If Options\UploadErrorReport
    server = "www.lostlabyrinth.com"
    Protected con = OpenNetworkConnection(server, 80)
    If con
      Protected errorstring.s
      errorstring = ReplaceString(ErrorMessage$," ","%20")
      errorstring = ReplaceString(errorstring,#CRLF$,"%20")
      p = "error=" + errorstring
      p = p + "&version=" + #PROGRAMVERSION
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
       p = p + "&os=windows"
      CompilerElse
       p = p + "&os=linux"
      CompilerEndIf
      CompilerIf #PB_Compiler_Processor = #PB_Processor_x86 
       p = p + "&architecture=x86"
      CompilerElse
       p = p + "&architecture=x64"
      CompilerEndIf
      SendNetworkString(con, "GET /newerror.php?" + p + " HTTP/1.1" + Chr(10))
      SendNetworkString(con, "Host: " + server + Chr(10))
      SendNetworkString(con, "User-agent: PureBasicAgent" + Chr(10))
      SendNetworkString(con, "Accept: */*" + Chr(10))
      SendNetworkString(con, Chr(10))
      CloseNetworkConnection(con)
    EndIf
  EndIf
  
  ;Now print what happened
  LOG_ERROR(ErrorMessage$+MessagePostfix$)
  
  ;Do error screen now
  DoErrorScreen( ErrorMessage$+MessagePostfix$ )
  
EndProcedure

; ----------------------------------------------------------------
;Check on game startup if player wants to restore a crashed game
Procedure CheckSaveBackup()
  
  ;Is there a backup file?
  If FileSize(LABY_ENVIRONMENT_PATH$ + "/" + #BACKUPFILE) = -1
    ProcedureReturn  
  EndIf
  
  Protected Result.b, y.w
  Protected ImageID.i, FileID.i = 1
  Protected NewList ErrorLines.s()
  
  ;Initialize recovery screen
  something_changed = #True
  
  ;Load screenshot
  ImageID = LoadImage(#PB_Any, LABY_ENVIRONMENT_PATH$ + "/screenshot_" + #BACKUPFILE + ".png")
  
  ;Load error log
  ReadFile(FileID, LABY_ENVIRONMENT_PATH$ + "/lasterror.txt")
  If IsFile(FileID)
    Repeat
      AddElement(ErrorLines())
      ErrorLines() = ReadString(FileID)
    Until Eof(FileID)
    CloseFile(FileID)
  EndIf
  
  ;Do error recovery screen
  Repeat
    If Not ReadInput() : Continue : EndIf
        
    If something_changed
       ClearScreen(0)
      
       ; Black Background
       MyFrontColor(RGB(255,255,255))
       MyDrawText(20, 20, GetString("MESSAGE_0137"), RGB(255, 0, 0))
       MyDrawText(20, 50, GetString("MESSAGE_0136"), #PB_Default, 250)
       
       ;Error log
       y = 120
       MyDrawText(20, y, GetString("MESSAGE_0138"), RGB(0, 0, 255))
       ForEach ErrorLines()
         y + 20
         MyDrawText(20, y, ErrorLines(), RGB(128, 128, 128))
       Next
       
       ;Draw screenshot
       If IsImage(ImageID)
         StartDrawing(ScreenOutput())
           If MouseInput\x > 350 And MouseInput\y > 20 And MouseInput\y < 170
             DrawImage(ImageID(ImageID), 100, 50, 450, 350)
           Else
             DrawImage(ImageID(ImageID), 350, 20, 200, 150)
           EndIf
         StopDrawing()
       EndIf

       ; Okay Button (#PB_KEY_Y)
       MyDrawText(120, 400, GetString("MESSAGE_0133"))
       If DoButton(#BUTTON_OK, 20, 400, #PB_Key_Y, #True)
         LoadGame(#BACKUPFILE)
         DeleteFile(LABY_ENVIRONMENT_PATH$ + "/" + #BACKUPFILE)
         Break
       EndIf
       
       ; Abort Button (#PB_KEY_N)
       MyDrawText(120, 440, GetString("MESSAGE_0134"))
       If DoButton(#BUTTON_ABORT, 20, 440, #PB_Key_N, #True)
         Break
       EndIf
       
       ;Delete button (#PB_KEY_Z)
       MyDrawText(370, 440, GetString("MESSAGE_0135"))
       If DoButton(#BUTTON_DELETE, 320, 440, #PB_Key_Z, #True)
         DeleteFile(LABY_ENVIRONMENT_PATH$ + "/" + #BACKUPFILE)
         Break
       EndIf
       
       end_screen()
    EndIf

  ForEver
      
  ;Free any resources
  If IsImage(ImageID)
    FreeImage(ImageID)
  EndIf
  FreeList(ErrorLines())
  
EndProcedure
; IDE Options = PureBasic 5.22 LTS (Linux - x64)
; CursorPosition = 116
; FirstLine = 114
; Folding = -
; EnableXP
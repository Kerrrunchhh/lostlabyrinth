;
; ------------------------------------------------------------
;
;   autoupdater.pbi
;   Tests if newer version is available and displays a message if true
;   TODO: Autoupdate files?
;
; ------------------------------------------------------------
;
;Auto-updater stuff
Global NewGameVersionFound.b
Global NewGameVersionDate$
Global NewGameVersionNumber$

Procedure messagebox(text.s, new_versions_date.s, new_version_number.s)
  
  something_changed = #True
  Protected raus.b = 0, over_okaybutton.b, over_backbutton.b
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    Protected x.w = 160
    Protected y.w = 340
    Protected xx.w = 210
    Protected yy.w = 420
    Protected xxx.w = 310
    Protected yyy.w = 420
    
    ; #PB_KEY_Z
    If LabyKeyPressed(#PB_Key_Z)
      raus = 1
    EndIf
    
    If something_changed
      ClearScreen(0)
      ClipSprite(#SPRITE_INTRO, 1, 1, 640, 480)
      DisplayTransparentSprite(#SPRITE_INTRO, 0, 0)
      
      ; Black Background
      MyFrontColor(RGB(10,10,10))
      MyDrawText(x+1,y+1,GetString(text))
      MyDrawText(x+1,y-1,GetString(text))
      MyDrawText(x-1,y+1,GetString(text))
      MyDrawText(x-1,y-1,GetString(text))
      
      MyFrontColor(RGB(255,255,255))
      MyDrawText(x,y,GetString(text))
      
      y = y + 20
      x = x + 60
      Protected version.s = "Version: " + new_version_number
      
      ; Black Background
      MyFrontColor(RGB(10,10,10))
      MyDrawText(x+1,y+1,version)
      MyDrawText(x-1,y-1,version)
      MyDrawText(x-1,y+1,version)
      MyDrawText(x+1,y-1,version)
      
      MyFrontColor(RGB(255,255,255))
      MyDrawText(x, y, version)
      
      y = y + 20
      Protected datum.s = "Date: " + new_versions_date
      
      ; Black Background
      MyFrontColor(RGB(10,10,10))
      MyDrawText(x+1,y+1,datum)
      MyDrawText(x-1,y-1,datum)
      MyDrawText(x-1,y+1,datum)
      MyDrawText(x+1,y-1,datum)
      
      MyFrontColor(RGB(255,255,255))
      MyDrawText(x,y,datum)
      
      ; Okay Button darstellen (#PB_KEY_Y)
      If DoButton(#BUTTON_OK, xx, yy, #PB_Key_Y)
        raus = 1
      EndIf
      
      ; Back Button darstellen (#PB_KEY_N)
      If DoButton(#BUTTON_ABORT, xxx, yyy, #PB_Key_N)
        raus = 2
      EndIf
      
      end_screen()
    EndIf ; something_changed
    
  Until raus > 0
  something_changed = #True
  
  If raus = 1
    ProcedureReturn #True
  Else
    ProcedureReturn #False
  EndIf   
  
EndProcedure


Procedure messagebox2(text1.s, text2.s, text3.s = "")
  
  something_changed = #True
  Protected raus.b = 0, over_okaybutton.b, over_backbutton.b
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    Protected x.w = 160
    Protected y.w = 340
    Protected xx.w = 210
    Protected yy.w = 420
    Protected xxx.w = 310
    Protected yyy.w = 420
    
    ; #PB_KEY_Z
    If LabyKeyPressed(#PB_Key_Z)
      raus = 1
    EndIf
    
    If something_changed
      ClearScreen(0)
      ClipSprite(#SPRITE_INTRO, 1, 1, 640, 480)
      DisplayTransparentSprite(#SPRITE_INTRO, 0, 0)
      
      ; Black Background
      MyFrontColor(RGB(10,10,10))
      MyDrawText(x+1,y+1,GetString(text1))
      MyDrawText(x+1,y-1,GetString(text1))
      MyDrawText(x-1,y+1,GetString(text1))
      MyDrawText(x-1,y-1,GetString(text1))
      
      MyFrontColor(RGB(255,255,255))
      MyDrawText(x,y,GetString(text1))
      
      y = y + 20
      x = x + 60
      
      ; Black Background
      MyFrontColor(RGB(10,10,10))
      MyDrawText(x+1,y+1,GetString(text2))
      MyDrawText(x+1,y-1,GetString(text2))
      MyDrawText(x-1,y+1,GetString(text2))
      MyDrawText(x-1,y-1,GetString(text2))
      
      MyFrontColor(RGB(255,255,255))
      MyDrawText(x,y,GetString(text2))
      
      y = y + 20
      
      ; Black Background
      MyFrontColor(RGB(10,10,10))
      MyDrawText(x+1,y+1,GetString(text3))
      MyDrawText(x+1,y-1,GetString(text3))
      MyDrawText(x-1,y+1,GetString(text3))
      MyDrawText(x-1,y-1,GetString(text3))
      
      MyFrontColor(RGB(255,255,255))
      MyDrawText(x,y,GetString(text3))
      
      ; Okay Button darstellen (#PB_KEY_Y)
      If DoButton(#BUTTON_OK, xx, yy, #PB_Key_Y)
        raus = 1
      EndIf
      
      ; Back Button darstellen (#PB_KEY_N)
      If DoButton(#BUTTON_ABORT, xxx, yyy, #PB_Key_N)
        raus = 2
      EndIf
      
      end_screen()
    EndIf ; something_changed
    
  Until raus > 0
  something_changed = #True
  
  If raus = 1
    ProcedureReturn #True
  Else
    ProcedureReturn #False
  EndIf   
  
EndProcedure

; ------------------------------------------------------------

Procedure CheckForVersionUpdate( *Thread )
  Protected pagecontent.s
  
  ;Initialize networking (Used in the autoupdater)
  ;If Not NetworkInitialized
  ;  NetworkInitialized = InitNetwork()
  ;  If Not NetworkInitialized
  ;    LOG_WARNING("Unable to initialize network")
  ;    ProcedureReturn #False
  ;  EndIf
  ;EndIf
  
  ;No need to check for updates?
  If Not Options\VersionCheck
    ProcedureReturn #False
  EndIf
  
  LoadingScreen("Searching for updates...")

  ;Try to connect to server
  If ReceiveHTTPFile("http://www.lostlabyrinth.com/index.php?p=news", LABY_ENVIRONMENT_PATH$ + "/labypage.txt")
    If ReadFile(0, LABY_ENVIRONMENT_PATH$ + "/labypage.txt")
      While Not Eof(0) 
        pagecontent + ReadString(0)
      Wend
      CloseFile(0)
    Else
      LOG_WARNING("Couldn't open laby page content file!")
      ProcedureReturn #False
    EndIf
  Else
    Log_WARNING("Could not connect to web-server")
    ProcedureReturn #False
  EndIf
  
  ; Get Newest Date
  If CreateRegularExpression(0, "firstdate -->.*?<!-- firstdate")
    Dim Result$(0)
    Protected NbFound = ExtractRegularExpression(0, pagecontent, Result$())
    Protected regex_match.s = (Result$(0))
  Else
    LOG_WARNING("RegEx Error (1)!")
    ProcedureReturn #False
  EndIf
  Protected new_versions_date.s = Mid(regex_match,14,10)
  
  ; Get highest Version Number
  If CreateRegularExpression(0, "Lost Labyrinth Version .{5}")
    NbFound = ExtractRegularExpression(0, pagecontent, Result$())
    regex_match = (Result$(0))
  Else
    LOG_WARNING("RegEx Error (2)!")
    ProcedureReturn #False
  EndIf
  
  Protected CurrentVersionNumber$ = Mid(#LASTCHANGE,7,4) + "-" + Mid(#LASTCHANGE,4,2) + "-" + Mid(#LASTCHANGE,1,2)
  NewGameVersionNumber$ = Mid(regex_match,24,5)   
  NewGameVersionDate$ = Mid(new_versions_date,9,2) + "-" + Mid(new_versions_date,6,2) + "-" + Mid(new_versions_date,1,4)
  
  ;Found a never version?
  If ParseDate("%yyyy-%mm-%dd", CurrentVersionNumber$) < ParseDate("%yyyy-%mm-%dd", NewGameVersionDate$)
    NewGameVersionFound = #True
  EndIf
  
  ProcedureReturn #True
  
EndProcedure
; IDE Options = PureBasic 6.30 (Linux - x64)
; CursorPosition = 197
; FirstLine = 188
; Folding = -
; EnableXP
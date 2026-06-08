;
; ------------------------------------------------------------
;
;   event_screen.pbi
;   For displaying special event screen. This is for example special
;   levels, doom waste grows, level modifiers, etc.
;
; ------------------------------------------------------------
; 

Procedure DisplayEventScreen(SpriteID.i, Message$, SoundID.i = -1, color.l = 66047, txt2$ = "", txt3$= "" )
  
  Protected h1.i, h2.i
  
  If Not IsSprite(SpriteID)
    LOG_WARNING("Trying to display invalid sprite from event screen!")
    ProcedureReturn
  EndIf
  
  ;Play LabyPlaySound effect
  If IsSound(SoundID)
    LabyPlaySound(SoundID)
  EndIf
  something_changed = #True
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ; #PB_Key_Return, #PB_Key_Escape, #PB_Key_Space
    If LabyKeyPressed(#PB_Key_Return) Or LabyKeyPressed(#PB_Key_Escape) Or LabyKeyPressed(#PB_Key_Space)
      Break
    EndIf
    
    If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
      MouseInput\LeftButton_wait_release = 1
      Break
    EndIf
    
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      MouseInput\RightButton_wait_release = 1
      Break
    EndIf
    
    If something_changed
      ClearScreen(0)
      laby_rahmen()
      DrawPlayerStatus()
      show_buttons()
      
      ClipSprite(SpriteID, 1, 1, 335, 335)
      DisplayTransparentSprite(SpriteID, 16, 16)
      
      h1 = MyDrawText(45, 45, Message$, color, 280)
      
      If txt2$
        h2 = MyDrawText(45, 55+h1, txt2$, color, 280)
      EndIf
      If txt3$
        MyDrawText(45, 65+h1+h2, txt3$, color, 280)
      EndIf
      
      end_screen()
    EndIf
    
  ForEver

EndProcedure


; -------------------------------------------------------------------------------

Procedure levelmodtext(levelmods.u)
  Protected Message$ = "",mes2$ = "", mes3$ = ""
  
  While levelmods
    Protected act_mod = levelmods % (#NR_OF_LEVELMODS + 1)
    levelmods = levelmods / (#NR_OF_LEVELMODS + 1)
  
    ;Figure out which message to display         
    Select(act_mod)
      Case #LEVELMOD_MAGICAL_DARKNESS
        Message$ = GetString("MESSAGE_0377") +" "+ GetString("MESSAGE_0378") +" "+ GetString("MESSAGE_0379")
      Case #LEVELMOD_FIERCE_TRAPS
        Message$ = GetString("MESSAGE_0380") +" "+ GetString("MESSAGE_0381") +" "+ GetString("MESSAGE_0382")
      Case #LEVELMOD_MONSTERS
        Message$ = GetString("MESSAGE_0383") +" "+ GetString("MESSAGE_0384") +" "+ GetString("MESSAGE_0385")
      Case #LEVELMOD_BLOCKED_EXIT
        Message$ = GetString("MESSAGE_0386") +" "+ GetString("MESSAGE_0387") +" "+ GetString("MESSAGE_0388")
      Case #LEVELMOD_KEIN_NEXUS
        Message$ = GetString("MESSAGE_0390") +" "+ GetString("MESSAGE_0391")
      Case #LEVELMOD_KEIN_SANKTUM
        Message$ = GetString("MESSAGE_0392") +" "+ GetString("MESSAGE_0393")
      Case #LEVELMOD_HINTERHALTE
        Message$ = GetString("MESSAGE_0394") +" "+ GetString("MESSAGE_0395") +" "+ GetString("MESSAGE_0396")
      Case #LEVELMOD_GIFTIGER_NEBEL
        Message$ = GetString("MESSAGE_0397") +" "+ GetString("MESSAGE_0398") +" "+ GetString("MESSAGE_0399")
      Case #LEVELMOD_EXTREME_HOT
        Message$ = GetString("MESSAGE_0420") +" "+ GetString("MESSAGE_0421") +" "+ GetString("MESSAGE_0422")
      Case #LEVELMOD_EXTREME_COLD
        Message$ = GetString("MESSAGE_0423") +" "+ GetString("MESSAGE_0424") +" "+ GetString("MESSAGE_0425")
      Case #LEVELMOD_ALERTED_MONSTERS:
        Message$ = GetString("MESSAGE_0607") +" "+ GetString("MESSAGE_0608") +" "+ GetString("MESSAGE_0609")
      Case #LEVELMOD_GEHEIMTUEREN
        Message$ = GetString("MESSAGE_0651") +" "+ GetString("MESSAGE_0652") +" "+ GetString("MESSAGE_0653")
      Case #LEVELMOD_MANASCHWUND
        Message$ = GetString("MESSAGE_0809") +" "+ GetString("MESSAGE_0810") +" "+ GetString("MESSAGE_0811")
      Case #LEVELMOD_UNZERSTOERBARE_WAENDE
        Message$ = GetString("MESSAGE_0812") +" "+ GetString("MESSAGE_0813") +" "+ GetString("MESSAGE_0814")
      Case #LEVELMOD_TELEPORTSPERRE
        Message$ = GetString("MESSAGE_0815") +" "+ GetString("MESSAGE_0816") +" "+ GetString("MESSAGE_0817")
    EndSelect
    
    If levelmods
      mes3$ = mes2$
      mes2$ = Message$
    EndIf
  Wend
  
  DisplayEventScreen(#SPRITE_TILESET_FSI1, Message$, #SOUND_HOHOHO, RGB(255,160,160), mes2$, mes3$)
  
EndProcedure

; -------------------------------------------------------------------------------

Procedure DisplaySpecialLevelText(nr.w)
  Protected spriteID.i, Message$
  Protected textcolor.l = 66047
  
  ;Figure out message and background
  Select nr
    Case #LEVELTYPE_ICE_CAVERN
      SpriteID = #SPRITE_TILESET_FSI5
      Message$ = GetString("MESSAGE_0157") +" "+ GetString("MESSAGE_0158") +" "+ GetString("MESSAGE_0159") +" "+ GetString("MESSAGE_0160")
      textcolor = RGB(255,255,255)
      
    Case #LEVELTYPE_LAVA_CAVERN
      SpriteID = #SPRITE_TILESET_FSI6
      Message$ =  GetString("MESSAGE_0161") +" "+ GetString("MESSAGE_0162") +" "+ GetString("MESSAGE_0163") +" "+ GetString("MESSAGE_0164")
      textcolor = RGB(255,255,255)
      
    Case #LEVELTYPE_HALL_OF_THE_DEAD
      SpriteID = #SPRITE_TILESET_FSI4
      Message$ = GetString("MESSAGE_0165") +" "+ GetString("MESSAGE_0166") +" "+ GetString("MESSAGE_0167")
      textcolor = RGB(55,155,255)
      
    Case #LEVELTYPE_GOBLIN_LAIR
      SpriteID = #SPRITE_TILESET_FSI7
      Message$ = GetString("MESSAGE_0168") +" "+ GetString("MESSAGE_0169") +" "+ GetString("MESSAGE_0170") +" "+ GetString("MESSAGE_0171")
      textcolor = RGB(255,255,255)
      
    Case #LEVELTYPE_THIEVES_NEST
      SpriteID = #SPRITE_TILESET_FSI14
      Message$ = GetString("MESSAGE_0172") +" "+ GetString("MESSAGE_0173") +" "+ GetString("MESSAGE_0174")
      textcolor = RGB(255,255,255)
      
    Case #LEVELTYPE_FOREST
      SpriteID = #SPRITE_TILESET_FSI8
      Message$ = GetString("MESSAGE_0201") +" "+ GetString("MESSAGE_0202")
      textcolor = RGB(255,255,255)
      
    Case #LEVELTYPE_HALL_OF_ILLUSIONS
      SpriteID = #SPRITE_TILESET_FSI13
      Message$ = GetString("MESSAGE_0292") +" "+ GetString("MESSAGE_0293") +" "+ GetString("MESSAGE_0294")
      textcolor = RGB(255,255,0)
      
    Case #LEVELTYPE_SPIDERLAIR
      SpriteID = #SPRITE_TILESET_FSI11
      Message$ = GetString("MESSAGE_0295") +" "+ GetString("MESSAGE_0296") +" "+ GetString("MESSAGE_0297")
      textcolor = RGB(255,255,255)
      
    Case #LEVELTYPE_DESERT
      SpriteID = #SPRITE_TILESET_FSI20
      Message$ = GetString("MESSAGE_0488") +" "+ GetString("MESSAGE_0489") +" "+ GetString("MESSAGE_0490")
      textcolor = RGB(255,255,0)
      
    Case #LEVELTYPE_ARCHIPEL
      SpriteID = #SPRITE_TILESET_FSI19
      Message$ = GetString("MESSAGE_0491") +" "+ GetString("MESSAGE_0492") +" "+ GetString("MESSAGE_0493")
      textcolor = RGB(255,255,255)
      
    Case #LEVELTYPE_SWAMP
      SpriteID = #SPRITE_TILESET_FSI18
      Message$ = GetString("MESSAGE_0504") +" "+ GetString("MESSAGE_0505") +" "+ GetString("MESSAGE_0506")
      textcolor = RGB(0,0,1)
      
    Default
      LOG_WARNING("Unhandled special level: " + #PB_Compiler_File + "(" + Str(#PB_Compiler_Line) + ")")
      ProcedureReturn
      
  EndSelect
  
  Message$ = Trim(ReplaceString(Message$, "  ", " "))

  ;Display the screen
  DisplayEventScreen(SpriteID, Message$,-1, textcolor)
  
EndProcedure
; IDE Options = PureBasic 5.22 LTS (Linux - x64)
; CursorPosition = 118
; FirstLine = 70
; Folding = -
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
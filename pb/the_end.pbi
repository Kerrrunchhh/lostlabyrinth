; Player won
Procedure PlayerWinGame(*Player.character_data)
  Protected i.w, j.w, k.w, new_entry.w, y.w

  
  ;Calculate highscore
  Protected Staff.i = count_bits(Game\StaffPiecesFound)
  Protected score.w = PlayerGetHighScore(*Player) - (Staff * 100)
  
  ;Found all staff pieces or reached level 151!
  score + 1000  
  *Player\Status = #PLAYERSTATUS_INACTIVE
  *Player\cause_of_death = #ROD_SURVIVED
  
  ;Victory tune
  LabyPlayMusic(#MUSIC_ARCHONS)
  
  ;Is this a new highscore?
  For i = 1 To 30
    If score > hscores(i,Game\NrOfPlayers)\punkte
      new_entry = i
      Break
    EndIf
  Next
  
  something_changed = #True
  
;   Repeat
;     Protected LastWords$
;     If Not ReadInput() : Continue : EndIf
;     
;     ; #PB_KEY_Return
;     If LabyKeyPressed(#PB_Key_Return)
;       Break
;     EndIf
;     
;     If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
;       MouseInput\LeftButton_wait_release = 1
;       Break
;     EndIf
;     
;     
;     If something_changed
;       ClearScreen(0)
;       laby_rahmen()
;       DrawPlayerStatus()
;       ClipSprite(#SPRITE_TILESET_FSI23, 1, 1, 335, 335)
;       DisplayTransparentSprite(#SPRITE_TILESET_FSI23, 8, 8)
;       
;       ;Write last words
;       y = 64
;       MyDrawText(169,y,GetString("MESSAGE_0693"),RGB(255,255,50), 0, #ALIGN_CENTER)
;       y + 16
;       MyDrawText(160,y, GetString("MESSAGE_0079"), RGB(255,255,255), 0, #ALIGN_CENTER) 
;       y + 16
;       MyDrawText(160,y, GetString("MESSAGE_0080"), RGB(255,255,255), 0, #ALIGN_CENTER) 
;       y + 16
;       
;       ;Input field
;       LastWords$ = DoInputField(90, y, LastWords$, 150, #True)
;       
;       end_screen()
;     EndIf
;     
;   ForEver
  
  
  ;new_highscore(LastWords$)
  
  If new_entry > 0    ; neuer highscore
    highscore_entry(score, *Player)
    ;show_highscore()
  EndIf
  
  Protected alldone.b = #True
  ForEach PlayerList()
    If PlayerList()\creature_typ = 0 And PlayerList()\Status = #PLAYERSTATUS_ALIVE
      alldone = #False
    EndIf
  Next
  ;Display credits screen for the winner!
  If alldone
    GameState = #GAMESTATE_MAIN_MENU
    show_credits()
  EndIf
    
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 71
; FirstLine = 32
; Folding = -
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
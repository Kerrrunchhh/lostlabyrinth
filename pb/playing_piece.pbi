;Selects what our character looks like
;Returns #False if we want to go back to main menu
Procedure SelectApperance(*Player.character_data, all_allowed.b = #False)
  Static ApperancePage.b
  Protected FrameTime.i = ElapsedMilliseconds()
  Protected Dim UsedPieces.b(64)
  Protected ConfirmSelection.b = #False
  Protected SpriteX.w, SpriteY.w

  If all_allowed = #False 
    ;Build a list over all pieces that are in use
    ChangeCurrentElement(PlayerList(), *Player)
    While PreviousElement(PlayerList())
      If PlayerList() <> *Player
        UsedPieces(PlayerList()\Apperance) = #True
      EndIf
    Wend
 EndIf
  
  Protected frame.w = 0
  Protected face.w = 2
  Protected x.w, y.w
  Protected j.w, i.w, k.w
  
  Protected Title$ = GetString("MESSAGE_0644") + Str((*Player\PlayerID)) + ")"
  Repeat
    ReadInput()
    
    ;Animate the characters walking
    If FrameTime < ElapsedMilliseconds()
      FrameTime = ElapsedMilliseconds() + 200
      frame = frame + 1
      If frame > 1
        frame = 0
      EndIf
      something_changed = #True
    EndIf
    
    If something_changed
      ClearScreen(0)
      MyDrawText(319, 25, Title$, RGB(255,255,1), 0, #ALIGN_CENTER)
      draw_plain_frame(0)
      
      ; #PB_Key_Right
      If *Player\Apperance < 27 And LabyKeyPressed(#PB_Key_Right,150)
        *Player\Apperance + 1
      EndIf
      
      ; #PB_Key_Left
      If *Player\Apperance > 0 And LabyKeyPressed(#PB_Key_Left,150)
        *Player\Apperance - 1
      EndIf
      
      ; #PB_Key_Down
      If *Player\Apperance < 21 And LabyKeyPressed(#PB_Key_Down,150)
        *Player\Apperance + 7
      EndIf
      
      ; #PB_Key_Up
      If *Player\Apperance > 6 And LabyKeyPressed(#PB_Key_Up,150)
        *Player\Apperance - 7
      EndIf
      
      ;Do buttons
      If DoButton(#BUTTON_LEFT, 550, 350, #PB_Key_1, ApperancePage ! 0)
        ApperancePage = 0
      EndIf
      
      If DoButton(#BUTTON_RIGHT, 584, 350, #PB_Key_2, ApperancePage ! 1)
        ApperancePage = 1
      EndIf
      
      If DoButton(#BUTTON_OK, 530, 390, #PB_Key_Return, ~UsedPieces(*Player\Apperance))
        ConfirmSelection = #True
      EndIf
      
      ;Rotate apperance
      If DoButton(#BUTTON_ROTATE, 530, 420, #PB_Key_LeftShift, 1 , "", 0, 0, 150) Or LabyKeyPressed(#PB_Key_RightShift, 150)
        face + 1
        If face > 3
          face = 0
        EndIf
      EndIf
      
      ;Draw the grid of playing pieces
      Protected Apperance.w
      For i = 0 To 27
        
        Apperance = ApperancePage*28 + i
        
        If UsedPieces(Apperance)
          Continue
        EndIf
        
        ;Figure out where to draw it
        SpriteX = (Apperance) % 7
        SpriteY = (Apperance) / 7
        
        x = 75+64*(i%7)
        y = 100+64*(i/7)
                
        ;Now draw the apperance!
        ClipSprite(#SPRITE_TILESET_CHARACTER, face*64+frame*32, Apperance * 32, 32, 32)
        DisplayTransparentSprite(#SPRITE_TILESET_CHARACTER, x, y)
        
        ;Mouse over?
        If MouseInput\x > x And MouseInput\x < x + 32 And MouseInput\y > y And MouseInput\y < y + 32
          
          ;Mouse moved since last update?
          If MouseInput\x <> MouseInput\x_old Or MouseInput\y <> MouseInput\y_old 
            *Player\Apperance = Apperance
          EndIf
          
          ;Clicked?
          If MouseInput\LeftButton
            ConfirmSelection = #True  
          EndIf
          
        EndIf
        
        ;Is this the current selection?
        If Apperance = *Player\Apperance
          MyFrameBox(x-16, y-16, 64, 64, RGB(255,255,0))
        EndIf
        
      Next i
      
      end_screen()
    EndIf
    
  Until ConfirmSelection And Not UsedPieces(*Player\Apperance)
  
  ProcedureReturn #True
EndProcedure


; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 4
; Folding = -
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
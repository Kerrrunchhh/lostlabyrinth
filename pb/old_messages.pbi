; --------------------------------------------------------------------------------------
;Clear the message window
Procedure ClearMessageWindow()
  
  ClipSprite(#SPRITE_CLEANER, 0, 0, 350, 80)
  DisplayTransparentSprite(#SPRITE_CLEANER, 0, 367)
  
EndProcedure

; --------------------------------------------------------------------------------------
;Draw the last few messages
Procedure DrawOldMessages(x.w = 3)
  Protected color.l, y.w, spriteID.i
  
  ;Draw last few messages
  If LastElement( Game\OldMessages() )
    
    y = #MESSAGES_POSY

    Repeat

      color = color_table(Game\OldMessages()\color)
      spriteID = TextCache(Game\OldMessages()\message, color, 345, #ALIGN_LEFT)
      y = y - SpriteHeight(spriteID)

      If y < #MESSAGES_POSY - 80 ;no room left
        ;MyDrawText(3,y,Str(#MESSAGES_POSY - y)+" - "+Str(SpriteHeight(spriteID)), RGB(255,255,255))
        Break
      EndIf
      DisplayTransparentSprite(spriteID,x,y) 

      ;Was this the last message?
    Until Not PreviousElement(Game\OldMessages())
    
  EndIf
  
EndProcedure

; --------------------------------------------------------------------------------------
;Display message history
Procedure show_old_messages()
  
  Protected raus.w = 0
  Protected x.w = 0
  Protected y.w = 0
  Protected over_exitbutton.b, over_iconbutton.b, over_timebutton.b
  Protected up_button_enabled.b, page_up_button_enabled.b, down_button_enabled.b, page_down_button_enabled.b
  Protected i.w, Color.l
  Protected MessageOffset.w
  Static SortByPlayer.b
  Static SortByTime.b
    
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ; #PB_Key_Escape
    If LabyKeyPressed(#PB_Key_Escape)
      raus = 1
    EndIf
    
    ; #PB_Key_Q
    If LabyKeyPressed(#PB_Key_Q)
      raus = 1
    EndIf
    
    If MouseInput\x >= #POS_TEMPLATES_EXIT_X And MouseInput\x <= #POS_TEMPLATES_EXIT_X + 32 And MouseInput\y >= #POS_TEMPLATES_EXIT_Y And MouseInput\y <= #POS_TEMPLATES_EXIT_Y + 32
      over_exitbutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        raus = 1
      EndIf
    Else
      over_exitbutton = 0
    EndIf
    
    x = 20
    y = 20
    If MouseInput\x >= x And MouseInput\x <= x + 32 And MouseInput\y >= y And MouseInput\y <= y + 32
      over_iconbutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        SortByPlayer ! 1
      EndIf
    Else
      over_iconbutton = 0
    EndIf
    
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      MouseInput\RightButton_wait_release = 1
      raus = 1
    EndIf
    
    x = 60
    y = 20
    If MouseInput\x >= x And MouseInput\x <= x + 32 And MouseInput\y >= y And MouseInput\y <= y + 32
      over_timebutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        SortByTime ! 1
      EndIf
    Else
      over_timebutton = 0
    EndIf
    
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      MouseInput\RightButton_wait_release = 1
      raus = 1
    EndIf
    
    If something_changed
      ClearScreen(0)
      
      draw_plain_frame(-1)
      
      ;Page up button
      If MessageOffset < ListSize(Game\OldMessages()) - 35
        page_up_button_enabled = #True
      Else
        page_up_button_enabled = #False
      EndIf
      If DoButton(#BUTTON_PAGE_UP, #POS_TEMPLATES_EXIT_X, #POS_TEMPLATES_EXIT_Y+64, #PB_Key_PageUp, page_up_button_enabled, "", 0, 0, 150)
        MessageOffset + 10
      EndIf
      ;Up button
      If MessageOffset < ListSize(Game\OldMessages()) - 25
        up_button_enabled = #True
      Else
        up_button_enabled = #False
      EndIf
      If DoButton(#BUTTON_UP, #POS_TEMPLATES_EXIT_X, #POS_TEMPLATES_EXIT_Y+96, #PB_Key_Up, up_button_enabled, "", 0, 0, 100)
        MessageOffset + 1
      EndIf
      
      ;Down button
      If MessageOffset < 1
        down_button_enabled = #False
      Else
        down_button_enabled = #True
      EndIf
      If DoButton(#BUTTON_DOWN, #POS_TEMPLATES_EXIT_X, #POS_TEMPLATES_EXIT_Y+122, #PB_Key_Down, down_button_enabled, "", 0, 0, 100)
        If MessageOffset > 0
          MessageOffset - 1
        EndIf
      EndIf
      
      ;Page down button
      If MessageOffset < 10
        page_down_button_enabled = #False
      Else
        page_down_button_enabled = #True
      EndIf
      If DoButton(#BUTTON_PAGE_DOWN, #POS_TEMPLATES_EXIT_X, #POS_TEMPLATES_EXIT_Y+154, #PB_Key_PageDown, page_down_button_enabled, "", 0, 0, 150)
        If MessageOffset > 10
          MessageOffset - 10
        EndIf
      EndIf
      
            
      Color = RGB(255,255,255)  ;White
      
      MyDrawText(250, 30, GetString("MESSAGE_0660"), Color)
      
      ;Draw actual messages
      y = 60
      i = 1
      If ListSize(Game\OldMessages()) <= 25
        ResetList( Game\OldMessages() )
      Else
        SelectElement( Game\OldMessages(), ListSize(Game\OldMessages()) - 25 - MessageOffset )
      EndIf
      
      x = 25
      If SortByPlayer
        x = 50
      EndIf
      
      While NextElement( Game\OldMessages() )
        
        ;Draw small player icons
        If SortByPlayer And Game\OldMessages()\sprite < 100
          Protected spriteID.i = GetSmallSprite(#SPRITE_TILESET_CHARACTER)
          If Game\OldMessages()\sprite < 0
            spriteID = GetSmallSprite(#SPRITE_TILESET_MONSTERANIM)
            ClipSprite(spriteID,4*16,(Game\OldMessages()\sprite+100)*16,16,16)
          Else
            ClipSprite(spriteID,4*16,Game\OldMessages()\sprite*16,16,16)
          EndIf
          Protected xpos.i = x - 25 + (i & 1) * 5
          DisplayTransparentSprite(spriteID, xpos, y)
          
          ;DrawPlayer(*CurrentPlayer, 0, 0, 0, x - 25 + (i & 1) * 5, y, 0, #True)
        EndIf
        
        color = color_table(Game\OldMessages()\color)
        
        If SortByTime
          MyDrawText(x, y, Game\OldMessages()\time + " " + Game\OldMessages()\message, Color)
        Else
          MyDrawText(x, y, Game\OldMessages()\message, Color)
        EndIf
        
        ;Draw up to 25 messages
        i + 1
        If i > 25
          Break
        EndIf
        
        y + 15
      Wend
      
      If over_exitbutton
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 3*32, 32, 31, 31)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 2*32, 32, 31, 31)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_TEMPLATES_EXIT_X, #POS_TEMPLATES_EXIT_Y)
      
      ClipSprite(#SPRITE_TILESET_BUTTONS5, 8*32 + 32*over_iconbutton + 64*SortByPlayer, 32, 31, 31)
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, 20, 20)
      ClipSprite(#SPRITE_TILESET_BUTTONS5,10*32 + 32*over_timebutton + 64*SortByTime, 0, 31, 31)
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, 60, 20)
      end_screen()
    EndIf
    
  Until raus = 1
  
EndProcedure
; IDE Options = PureBasic 6.30 (Linux - x64)
; CursorPosition = 187
; FirstLine = 170
; Folding = -
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger

Procedure display(was.s)

   Protected offset.l = 0
   Protected raus.w = 0
   Protected up.w = 0, maxlines.w
   Protected down.w = 0, i.w
   Protected over_exitbutton.b, over_levelup.b, over_leveldown.b, over_pageup.b, over_pagedown.b
  
   Protected NewList text.s()
         
   If ReadFile(0, "./" + was)
      While Eof(0) = 0
         AddElement(text())
         text() = ReadString(0)
      Wend
      CloseFile(0)
   Else
     ;Dont crash if files are missing
     ProcedureReturn    
   EndIf

   maxlines = ListSize(text())

   Repeat
     If Not ReadInput() : Continue : EndIf
     
      ; #PB_KEY_DOWN
      If LabyKeyPressed(#PB_Key_Down, 40)
         down = 1
      EndIf
      
      ; #PB_KEY_UP
      If LabyKeyPressed(#PB_Key_Up, 40)
         up = 1
      EndIf
      
      ; #PB_KEY_PAGEDOWN
      If LabyKeyPressed(#PB_Key_PageDown, 80)
         down = 15
      EndIf
      
      ; #PB_KEY_PAGEUP
      If LabyKeyPressed(#PB_Key_PageUp, 80)
         up = 15
      EndIf
      
      ; #PB_Key_Escape
      If LabyKeyPressed(#PB_Key_Escape)
        raus = 1
      EndIf
      
      If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
         MouseInput\RightButton_wait_release = 1
         raus = 1
      EndIf
     
     ;Mouse wheel scrolling
      If MouseInput\z > 0      
        up = 1
      ElseIf MouseInput\z < 0      
        down = 1
      EndIf
     
     
      If MouseInput\x >= #POS_EXIT_X And MouseInput\x <= #POS_EXIT_X + 32 And MouseInput\y >= #POS_EXIT_Y And MouseInput\y <= #POS_EXIT_Y + 32
         over_exitbutton = 1
         If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
            MouseInput\LeftButton_wait_release = 1
            raus = 1
         EndIf 
      Else
         over_exitbutton = 0
      EndIf
      
      If MouseInput\x >= #POS_LEVEL_UP_X And MouseInput\x <= #POS_LEVEL_UP_X + 32 And MouseInput\y >= #POS_LEVEL_UP_Y-64 And MouseInput\y <= #POS_LEVEL_UP_Y + 32-64
         over_pageup = 1
         If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
            MouseInput\LeftButton_wait_release = 1
            up = 15
         EndIf 
      Else
         over_pageup = 0
      EndIf
      
      If MouseInput\x >= #POS_LEVEL_UP_X And MouseInput\x <= #POS_LEVEL_UP_X + 32 And MouseInput\y >= #POS_LEVEL_UP_Y-32 And MouseInput\y <= #POS_LEVEL_UP_Y + 32-32
         over_levelup = 1
         If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
            MouseInput\LeftButton_wait_release = 1
            up = 1
         EndIf 
      Else
         over_levelup = 0
      EndIf
      
      If MouseInput\x > #POS_LEVEL_UP_X And MouseInput\x < #POS_LEVEL_UP_X + 32 And MouseInput\y > #POS_LEVEL_UP_Y+32-32 And MouseInput\y < #POS_LEVEL_UP_Y + 32 + 32-32
         over_leveldown = 1
         If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
            MouseInput\LeftButton_wait_release = 1
            down = 1
         EndIf
      Else
         over_leveldown = 0
      EndIf
      
      If MouseInput\x > #POS_LEVEL_UP_X And MouseInput\x < #POS_LEVEL_UP_X + 32 And MouseInput\y > #POS_LEVEL_UP_Y+32 And MouseInput\y < #POS_LEVEL_UP_Y + 32 + 32
         over_pagedown = 1
         If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
            MouseInput\LeftButton_wait_release = 1
            down = 15
         EndIf
      Else
         over_pagedown = 0
      EndIf
   
      If something_changed
         ClearScreen(0)
    
         SelectElement(text(), offset)
            
         For i = 1 To 30
            DrawBitmapFont(#SPRITE_FONTS, 20, i*12+5, 6, 11, text())
            If NextElement(text()) = 0
              Break
            EndIf
         Next
         
         ; Up
         If over_pageup
            ClipSprite(#SPRITE_TILESET_BUTTONS5, 12*32, 62, 31, 31)
         Else
            ClipSprite(#SPRITE_TILESET_BUTTONS5, 10*32, 62, 31, 31)
         EndIf
         DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_LEVEL_UP_X, #POS_LEVEL_UP_Y-64)
         
         If over_levelup
            ClipSprite(#SPRITE_TILESET_BUTTONS5, 6*32, 0, 31, 31)
         Else
            ClipSprite(#SPRITE_TILESET_BUTTONS5, 4*32, 0, 31, 31)
         EndIf
         DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_LEVEL_UP_X, #POS_LEVEL_UP_Y-32)

         ; Down
         If over_leveldown
            ClipSprite(#SPRITE_TILESET_BUTTONS5, 7*32, 0, 31, 31)
         Else
            ClipSprite(#SPRITE_TILESET_BUTTONS5, 5*32, 0, 31, 31)
         EndIf
         DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_LEVEL_UP_X, #POS_LEVEL_UP_Y+32-32)
         
         If over_pagedown
            ClipSprite(#SPRITE_TILESET_BUTTONS5, 13*32, 62, 31, 31)
         Else
            ClipSprite(#SPRITE_TILESET_BUTTONS5, 11*32, 62, 31, 31)
         EndIf
         DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_LEVEL_UP_X, #POS_LEVEL_UP_Y+32)
      
         If up
            offset = offset - up
            If offset < 0
               offset = 0
            EndIf
            up = 0
         EndIf

         If down
            offset = offset + down
            If offset > maxlines -30
               offset = maxlines -30
            EndIf
            down = 0
         EndIf

         ; exit button
         If over_exitbutton
            ClipSprite(#SPRITE_TILESET_BUTTONS5, 3*32, 32, 31, 31)
         Else
            ClipSprite(#SPRITE_TILESET_BUTTONS5, 2*32, 32, 31, 31)
         EndIf
         DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_EXIT_X, #POS_EXIT_Y)

         draw_plain_frame(-1)

         end_screen()
     EndIf

  Until raus = 1
  ClearList(text())
      
EndProcedure


Procedure hilfe( gb_CallFromTitleScreen.b )

   Shared yplus

   Protected raus.w = 0
   Protected spelltextdump.w = 0
      
   Repeat
     If Not ReadInput() : Continue : EndIf

      If gb_CallFromTitleScreen
         Protected x.w = 100
         Protected y.w = 90
         Protected pos_x.w = 120
         Protected pos_y.w = 400
         Protected esc_but_x.w = 640 - 31 - 16
         Protected esc_but_y.w = 16
      Else
         x = 100
         y = 70
         pos_x = 20
         pos_y = 385
         esc_but_x = 350 - 31
         esc_but_y = 16
      EndIf
      
      ; #PB_KEY_Escape
      If LabyKeyPressed(#PB_Key_Escape)
         raus = 1
      EndIf 
      
      If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
         MouseInput\RightButton_wait_release = 1
         raus = 1
      EndIf

      If something_changed
         ClearScreen(0)
         
         If gb_CallFromTitleScreen = 1
            ClipSprite(#SPRITE_HELP, 0, 0, 640, 480)
            DisplayTransparentSprite(#SPRITE_HELP, 0, 0)

            ; Rahmen zeichnen
            draw_plain_frame(-1)
         Else
            laby_rahmen()
            DrawPlayerStatus(#True)
            show_buttons()
            ClearMessageWindow()

            ClipSprite(#SPRITE_HELP, 1, 1, 335, 335)
            DisplayTransparentSprite(#SPRITE_HELP, 16, 16)
         EndIf

         ; Show all 'Keyboard Shortcuts'
         MyDrawText(x,y,GetString("MESSAGE_0067"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,GetString("MESSAGE_0074"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,GetString("MESSAGE_0069"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,GetString("MESSAGE_0070"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,"M: " +  GetString("MESSAGE_0518"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,GetString("MESSAGE_0657"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,GetString("MESSAGE_0886"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,GetString("MESSAGE_0068"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,GetString("MESSAGE_0071"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,GetString("MESSAGE_0072"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,GetString("MESSAGE_0808"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,GetString("MESSAGE_0073"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,GetString("MESSAGE_0408"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,GetString("MESSAGE_0806"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,GetString("MESSAGE_0807"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,GetString("MESSAGE_0721"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,GetString("MESSAGE_0698"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,GetString("MESSAGE_0415"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,GetString("MESSAGE_KEY_ALT"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,GetString("MESSAGE_KEY_TAB"),RGB(255,255,1))
         y + yplus
         MyDrawText(x,y,GetString("MESSAGE_KEY_QUICKSAVE"),RGB(255,255,1))
               

         If DoButton(#BUTTON_SMALL_ABORT, esc_but_x, esc_but_y, #PB_Key_Escape, 1)
           raus = 1
         EndIf
      
         If DoTextButton( "1."+ GetString("MESSAGE_0853"), pos_x, pos_y, #PB_Key_F1, #True, #True, #PB_Key_1 )
         ;If DoButton(#BUTTON_BLANK, pos_x, pos_y, #PB_Key_F1, 1)
           tutorial()
         EndIf
      
         pos_x = pos_x + 200
         If DoTextButton( "2."+ GetString("MESSAGE_0852"), pos_x, pos_y, #PB_Key_F3, #True, #True, #PB_Key_2 )
           ShowSpellCompendium()
         EndIf

         end_screen()
      EndIf

   Until raus = 1

EndProcedure
; IDE Options = PureBasic 5.00 (Linux - x86)
; CursorPosition = 294
; FirstLine = 250
; Folding = -
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby_2.8.2.exe
; DisableDebugger
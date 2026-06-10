Procedure show_tutorial( which.w )
      
  Protected raus.b, picture.w = 1, x.w, y.w, pos_x.w, pos_y.w, bubble_offset.w
  Protected over_exitbutton.b, over_leftbutton.b, over_rightbutton.b
  Protected bubble_type.w, help_text.s, max_chapters.w
  
  Select (which)
    Case #TUTORIAL_SECTION_MOVEMENT:
      max_chapters = #NR_OF_MOVEMENT_TUTORIALS
    Case #TUTORIAL_SECTION_GAME:
      max_chapters = #NR_OF_GAME_TUTORIALS
    Case #TUTORIAL_SECTION_INVENTORY:
      max_chapters = #NR_OF_INVENTORY_TUTORIALS
    Case #TUTORIAL_SECTION_SKILLS:
      max_chapters = #NR_OF_SKILLS_TUTORIALS
    Case #TUTORIAL_SECTION_MAGIC:
      max_chapters = #NR_OF_MAGIC_TUTORIALS
  EndSelect
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ; #PB_KEY_Escape
    If LabyKeyPressed(#PB_Key_Escape)
      raus = 1
    EndIf 
    
    ; #PB_Key_Right
    If LabyKeyPressed(#PB_Key_Right, 100)
      If picture < max_chapters-1
        picture = picture + 1
      EndIf
    EndIf
    
    ; #PB_Key_Left
    If LabyKeyPressed(#PB_Key_Left, 100)
      If picture > 1
        picture = picture - 1
      EndIf
    EndIf
      
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      MouseInput\RightButton_wait_release = 1
      raus = 1
    EndIf
    
    If MouseInput\x >= #TUTORIAL_EXIT_BUTTON_X And MouseInput\x <= #TUTORIAL_EXIT_BUTTON_X + 32 And MouseInput\y >= #TUTORIAL_EXIT_BUTTON_Y And MouseInput\y <= #TUTORIAL_EXIT_BUTTON_Y + 32
      over_exitbutton = #True
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        raus = 1
      EndIf 
    Else
      over_exitbutton = #False
    EndIf
    
    If MouseInput\x >= #TUTORIAL_BUTTON_LINKS_X And MouseInput\x <= #TUTORIAL_BUTTON_LINKS_X+32 And MouseInput\y >= #TUTORIAL_BUTTON_LINKS_Y And MouseInput\y <= #TUTORIAL_BUTTON_LINKS_Y + 32
      over_leftbutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        If picture > 1
          picture = picture - 1
        EndIf
      EndIf 
    Else
      over_leftbutton = 0
    EndIf
    
    If MouseInput\x >= #TUTORIAL_BUTTON_RECHTS_X And MouseInput\x <= #TUTORIAL_BUTTON_RECHTS_X + 32 And MouseInput\y >= #TUTORIAL_BUTTON_RECHTS_Y And MouseInput\y <= #TUTORIAL_BUTTON_RECHTS_Y + 32
      over_rightbutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        If picture < max_chapters-1
          picture = picture + 1
        EndIf
      EndIf
    Else
      over_rightbutton = 0
    EndIf
    
    If MouseInput\x >= x And MouseInput\x <= x + 350 And MouseInput\y >= y And MouseInput\y <= y + 121
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        If picture < max_chapters-1
          picture = picture + 1
        Else
          raus = 1
        EndIf
      EndIf
    EndIf
    
    If something_changed
      ClearScreen(0)
      
      Select ( which )
        Case #TUTORIAL_SECTION_MOVEMENT:
        ClipSprite(#IMAGE_TUTORIAL_MOVEMENT, 0, 0, 640, 480)
        DisplayTransparentSprite(#IMAGE_TUTORIAL_MOVEMENT, 0, 0)
        
        Select ( picture )
        
          Case #TUTORIAL_MOVEMENT_1:
            x = 110
            y = 5
            bubble_type = 2
            help_text = "MESSAGE_0855"
            
          Case #TUTORIAL_MOVEMENT_2:
            x = 110
            y = 5
            bubble_type = 2
            help_text = "MESSAGE_0856"
            
          Case #TUTORIAL_MOVEMENT_3:
            x = 270
            y = 180
            bubble_type = 1
            help_text = "MESSAGE_0857"
            
          Case #TUTORIAL_MOVEMENT_4:
            x = 270
            y = 180
            bubble_type = 1
            help_text = "MESSAGE_0858"
            
          Case #TUTORIAL_MOVEMENT_4:
            x = 270
            y = 180
            bubble_type = 1
            help_text = "MESSAGE_0858"
        EndSelect
        
        Case #TUTORIAL_SECTION_GAME:
          
          Select ( picture )
          
            Case #TUTORIAL_GAME_1:
              ClipSprite(#IMAGE_TUTORIAL_GAME3, 0, 0, 640, 480)
              DisplayTransparentSprite(#IMAGE_TUTORIAL_GAME3, 0, 0)
              x = 192
              y = 186
              bubble_type = 1
              help_text = "MESSAGE_1141"
          
            Case #TUTORIAL_GAME_2:
              ClipSprite(#IMAGE_TUTORIAL_GAME, 0, 0, 640, 480)
              DisplayTransparentSprite(#IMAGE_TUTORIAL_GAME, 0, 0)
              x = 156
              y = 154
              bubble_type = 1
              help_text = "MESSAGE_1139"
          
            Case #TUTORIAL_GAME_3:
              ClipSprite(#IMAGE_TUTORIAL_GAME2, 0, 0, 640, 480)
              DisplayTransparentSprite(#IMAGE_TUTORIAL_GAME2, 0, 0)
              x = 220
              y = 154
              bubble_type = 1
              help_text = "MESSAGE_1140"
          EndSelect
        
        Case #TUTORIAL_SECTION_INVENTORY:
          ClipSprite(#IMAGE_TUTORIAL_INVENTORY, 0, 0, 640, 480)
          DisplayTransparentSprite(#IMAGE_TUTORIAL_INVENTORY, 0, 0)
        
          Select ( picture )
          
            Case #TUTORIAL_INVENTORY_1:
              x = 15
              y = 15
              bubble_type = 2
              help_text = "MESSAGE_1119"
          
            Case #TUTORIAL_INVENTORY_2:
              x = 250
              y = 150
              bubble_type = 1
              help_text = "MESSAGE_1120"
          
            Case #TUTORIAL_INVENTORY_3:
              x = 15
              y = 200
              bubble_type = 2
              help_text = "MESSAGE_1121"
              
          EndSelect
        
        Case #TUTORIAL_SECTION_SKILLS:
          ClipSprite(#IMAGE_TUTORIAL_SKILLS, 0, 0, 640, 480)
          DisplayTransparentSprite(#IMAGE_TUTORIAL_SKILLS, 0, 0)
        
          Select ( picture )
          
            Case #TUTORIAL_SKILLS_1:
              x = 180
              y = 170
              bubble_type = 2
              help_text = "MESSAGE_1123"
          
            Case #TUTORIAL_SKILLS_2:
              x = 180
              y = 170
              bubble_type = 2
              help_text = "MESSAGE_1124"
          
            Case #TUTORIAL_SKILLS_3:
              x = 140
              y = 160
              bubble_type = 1
              help_text = "MESSAGE_1125"
          
            Case #TUTORIAL_SKILLS_4:
              x = 210
              y = 270
              bubble_type = 2
              help_text = "MESSAGE_1126"
          
            Case #TUTORIAL_SKILLS_5:
              ClipSprite(#IMAGE_TUTORIAL_SKILLS2, 0, 0, 640, 480)
              DisplayTransparentSprite(#IMAGE_TUTORIAL_SKILLS2, 0, 0)
              x = 50
              y = 370
              bubble_type = 1
              help_text = "MESSAGE_1127"
              
          EndSelect
        
        Case #TUTORIAL_SECTION_MAGIC:
          ClipSprite(#IMAGE_TUTORIAL_MAGIC, 0, 0, 640, 480)
          DisplayTransparentSprite(#IMAGE_TUTORIAL_MAGIC, 0, 0)
        
          Select ( picture )
          
            Case #TUTORIAL_MAGIC_1:
              x = 50
              y = 180
              bubble_type = 2
              help_text = "MESSAGE_1129"
          
            Case #TUTORIAL_MAGIC_2:
              x = 50
              y = 180
              bubble_type = 2
              help_text = "MESSAGE_1130"
          
            Case #TUTORIAL_MAGIC_3:
              x = 50
              y = 180
              bubble_type = 2
              help_text = "MESSAGE_1131"
          
            Case #TUTORIAL_MAGIC_4:
              x = 50
              y = 180
              bubble_type = 2
              help_text = "MESSAGE_1132"
          
            Case #TUTORIAL_MAGIC_5:
              ClipSprite(#IMAGE_TUTORIAL_MAGIC2, 0, 0, 640, 480)
              DisplayTransparentSprite(#IMAGE_TUTORIAL_MAGIC2, 0, 0)
              x = 30
              y = 140
              bubble_type = 2
              help_text = "MESSAGE_1133"
              
          EndSelect
      EndSelect
        
      pos_x = x
      pos_y = y
      If Translations(language)\ID$ <> "chinese" And Translations(language)\ID$ <> "japanese"
        MyFont = TinyFont
      EndIf
      MyFrontColor(RGB(0,0,0))
      Protected txt_Height.w = MyTextHeight(GetString(help_text), 205)
      Protected y_offset.w = 0
      If y+txt_Height > 464
        y_offset = y+txt_Height-464
        pos_y = pos_y - y_offset
      EndIf
      
      Select bubble_type
        Case 1:;arrow points left
          ClipSprite(#SPRITE_BUBBLE1,0,0,131,73) ;arrow
          DisplayTransparentSprite(#SPRITE_BUBBLE1, pos_x, pos_y+y_offset)
          ClipSprite(#SPRITE_BUBBLE1,130,0,350,73) ;upper bubble
          DisplayTransparentSprite(#SPRITE_BUBBLE1, pos_x+130, pos_y)
          pos_y + 73
          ClipSprite(#SPRITE_BUBBLE2, 0, 0, 350, 23);middle bubble
          While txt_Height > pos_y - y + 5
            DisplayTransparentSprite(#SPRITE_BUBBLE2, pos_x, pos_y)
            pos_y + 23
          Wend
          ClipSprite(#SPRITE_BUBBLE3, 0, 0, 350, 25);lower bubble
          DisplayTransparentSprite(#SPRITE_BUBBLE3, pos_x, pos_y)
        Case 2:;arrow points right
          ClipSprite(#SPRITE_BUBBLE4,219,0,350,73) ;arrow
          DisplayTransparentSprite(#SPRITE_BUBBLE4, pos_x+219, pos_y+y_offset)
          ClipSprite(#SPRITE_BUBBLE4,0,0,220,73) ;upper bubble
          DisplayTransparentSprite(#SPRITE_BUBBLE4, pos_x, pos_y)
          pos_y + 73
          ClipSprite(#SPRITE_BUBBLE5, 0, 0, 350, 23);middle bubble
          While txt_Height > pos_y - y + 5
            DisplayTransparentSprite(#SPRITE_BUBBLE5, pos_x, pos_y)
            pos_y + 23
          Wend
          ClipSprite(#SPRITE_BUBBLE6, 0, 0, 350, 25);lower bubble
          DisplayTransparentSprite(#SPRITE_BUBBLE6, pos_x, pos_y)
      EndSelect
      If bubble_type = 1
        bubble_offset = 140
      Else
        bubble_offset = 0
      EndIf
      ;WrapBitmapFont(x+5+bubble_offset, y+15, GetString(help_text), 210)
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
        MyDrawText(x+7+bubble_offset, y+12-y_offset, GetString(help_text), RGB(0,0,0), 205)
      CompilerElse  
        MyDrawText(x+5+bubble_offset, y+15-y_offset, GetString(help_text), RGB(0,0,0), 205)
      CompilerEndIf

      MyFont = SmallFont
      
      ; Button Background
      ClipSprite(#SPRITE_EDIT, 0, 0, 120, 15)
      DisplayTransparentSprite(#SPRITE_EDIT, #TUTORIAL_BUTTON_LINKS_X-5, #TUTORIAL_BUTTON_LINKS_Y-5)
      DisplayTransparentSprite(#SPRITE_EDIT, #TUTORIAL_BUTTON_LINKS_X-5, #TUTORIAL_BUTTON_LINKS_Y-5+15)
      DisplayTransparentSprite(#SPRITE_EDIT, #TUTORIAL_BUTTON_LINKS_X-5, #TUTORIAL_BUTTON_LINKS_Y-5+15+15)
      
      ; Links
      If over_leftbutton
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 3*32, 0, 31, 31)
        DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #TUTORIAL_BUTTON_LINKS_X, #TUTORIAL_BUTTON_LINKS_Y)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 1*32, 0, 31, 31)
        DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #TUTORIAL_BUTTON_LINKS_X, #TUTORIAL_BUTTON_LINKS_Y)
      EndIf
      
      ; Rechts
      If over_rightbutton
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 63, 0, 31, 31)
        DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #TUTORIAL_BUTTON_RECHTS_X, #TUTORIAL_BUTTON_RECHTS_Y)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 0*32, 0, 31, 31)
        DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #TUTORIAL_BUTTON_RECHTS_X, #TUTORIAL_BUTTON_RECHTS_Y)
      EndIf
        
      ; exit button
      If over_exitbutton
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 3*32, 32, 31, 31)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 2*32, 32, 31, 31)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #TUTORIAL_EXIT_BUTTON_X, #TUTORIAL_EXIT_BUTTON_Y)

      end_screen()
    EndIf

  Until raus = 1
    
EndProcedure


Procedure tutorial(at_gamestart.b = #False)

  Protected x.w, y.w, pos_x.w, pos_y.w, raus.b
  Protected over_exitbutton.b 
  Protected esc_but_x.w = 640 - 31 - 16
  Protected esc_but_y.w = 16
      
  Repeat
    If Not ReadInput() : Continue : EndIf
     
    x = 50
    y = 120
    
      
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      MouseInput\RightButton_wait_release = 1
      raus = 1
    EndIf
        
        
      
    If something_changed
      ClearScreen(0)
      ClipSprite(#SPRITE_HELP, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_HELP, 0, 0)

      ; Rahmen zeichnen
      draw_plain_frame(-1)
      
      MyDrawText(40,40,GetString("MESSAGE_1134"))
      If at_gamestart
        MyDrawText(40,60,GetString("MESSAGE_1136"))
        MyDrawText(40,80,GetString("MESSAGE_1137"))
      EndIf
              
      pos_x = x
      pos_y = y

      If DoTextButton( "1."+ GetString("MESSAGE_0854"), pos_x, pos_y, #PB_Key_1, #True, #False, #PB_Key_F1 )
        show_tutorial(0)
      EndIf
      pos_y + 50
      
      If DoTextButton( "2."+ GetString("MESSAGE_1138"), pos_x, pos_y, #PB_Key_2, #True, #False, #PB_Key_F2 )
        show_tutorial(1)
      EndIf
      pos_y + 50

      If DoTextButton( "3."+ GetString("MESSAGE_1122"), pos_x, pos_y, #PB_Key_3, #True, #False, #PB_Key_F3 )
        show_tutorial(2)
      EndIf
      pos_y + 50
              
      If DoTextButton( "4."+ GetString("MESSAGE_1118"), pos_x, pos_y, #PB_Key_4, #True, #False, #PB_Key_F4 )
        show_tutorial(3)
      EndIf
      pos_y + 50
              
      If DoTextButton( "5."+ GetString("MESSAGE_1128"), pos_x, pos_y, #PB_Key_5, #True, #False, #PB_Key_F5 )
        show_tutorial(4)
      EndIf
      pos_y + 50
              
      ; exit button
      If DoButton(#BUTTON_SMALL_ABORT, esc_but_x, esc_but_y, #PB_Key_Escape, 1)
        raus = 1
      EndIf
      
      If at_gamestart
        ;Never show again (hotkey escape)
        MyDrawText(20, 420, GetString("MESSAGE_0848"), RGB(200, 200, 200), 160)
        If DoButton(#BUTTON_DELETE, 180, 410, #PB_Key_Escape)
          Options\show_tutorials = #False
          save_settings()
          Break
        EndIf
      EndIf

      end_screen()
    EndIf

  Until raus = 1
     
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 300
; FirstLine = 268
; Folding = -
; EnableXP
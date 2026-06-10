
; --------------------------------------------------------------------------

Procedure.s SelectPlayerNameScreen(*Player.character_data, SaveTemplate.b = #False )
  
  Protected status.w = 0  ; 0= cont. 1=abort  2=accept
  Protected cursor.w = 0
  Protected tmp_name.s = ""
  Protected tmp_name_old.s = ""
  Protected i.w
  Protected tooltip$ = ""
  Protected title.s
  Protected over_okaybutton.b, over_deletebutton.b
  Protected inputrequester_on.b = #True

  ;CompilerIf #PB_Compiler_OS = #PB_OS_Linux
    If Not IsWindow(MainWindowID) ;requester invisible in full screen :(
      inputrequester_on = #False
    EndIf
  ;CompilerEndIf
  
  If Not SaveTemplate
    title.s = GetString("MESSAGE_0245")+" "+ GetString("MESSAGE_0113") + " " + Str(*Player\PlayerID)
  Else
    title.s = GetString("MESSAGE_0901")
  EndIf
  
  ;initialize list of templates
  If Not SaveTemplate
    ClearList(template_list())
    ;load the variable templates from disc
    load_templates()
    SelectElement(template_list(), *Player\PlayerID-1)
  EndIf
  tmp_name = template_list()\name
  
  ;Inherit name from template?
  If *Player\Name <> ""
    tmp_name = ReplaceString(*Player\Name, "*", "")
  EndIf
  
  Protected skill_count.w = count_skills(*Player)
  ;print("skills:"+str(skill_count))
  #maxlines = 20
  Protected Dim sp.w(3,2)
  If skill_count <= #maxlines ; 1 column
    ;print("1 column")
    sp(0,0) = #maxlines ;rows
    sp(0,1) = 1 ;firstline
    sp(0,2) = 220 ;xpos
    sp(1,0) = 0 ;no more columns
  ElseIf skill_count <= 2*#maxlines ; 2 columns
    ;print("2 columns")
    sp(0,0) = (skill_count+1)/2 ;half the skills round up
    sp(0,1) = 1 ;firstline
    sp(0,2) = 140 ;xpos
    sp(1,0) = #maxlines ;the remaining rows
    sp(1,1) = sp(0,0)+1 ;firstline
    sp(1,2) = 340 ;xpos
    sp(2,0) = 0 ;no more columns
  Else ; 3 columns needed
    ;print("3 columns")
    sp(0,0) = (skill_count+2)/3 ;1/3 the skills round up
    sp(0,1) = 1 ;firstline
    sp(0,2) = 30 ;xpos
    sp(1,0) = (skill_count+1)/3 ;1/3 the skills round up
    sp(1,1) = sp(0,0)+1 ;firstline = one more than rows in first column
    sp(1,2) = 230 ;xpos
    sp(2,0) = #maxlines ;the remaining rows
    sp(2,1) = sp(1,1) + sp(1,0) ;firstline plus number of elements in preceding column
    sp(2,2) = 430 ;xpos
    sp(3,0) = 0 ;no more columns
  EndIf
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    If MouseInput\x >= #POS_NAME_EXIT_BUTTON_X And MouseInput\x <= #POS_NAME_EXIT_BUTTON_X + 88 And MouseInput\y >= #POS_NAME_EXIT_BUTTON_Y And MouseInput\y <= #POS_NAME_EXIT_BUTTON_Y + 33
      over_okaybutton = 1
      tooltip$ = "MESSAGE_0907"
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        status = 2
      EndIf
    Else
      over_okaybutton = 0
      tooltip$ = ""
    EndIf
    
    If MouseInput\x >= #POS_NAME_DELETE_BUTTON_X And MouseInput\x <= #POS_NAME_DELETE_BUTTON_X + 45 And MouseInput\y >= #POS_NAME_DELETE_BUTTON_Y And MouseInput\y <= #POS_NAME_DELETE_BUTTON_Y + 29
      over_deletebutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        tmp_name = ""
      EndIf
    Else
      over_deletebutton = 0
    EndIf
    
    ; #PB_Key_Return
    If LabyKeyPressed(#PB_Key_Return)
      status = 2
    EndIf
    
    ; #PB_Key_Escape
    If LabyKeyPressed(#PB_Key_Escape)
      status = 1
    EndIf

    tmp_name = keyboard_string(tmp_name)
    If tmp_name <> tmp_name_old
      If Right(tmp_name_old, 1) = "*"
        tmp_name = Mid(tmp_name,Len(tmp_name_old)+1,Len(tmp_name))
      EndIf
      tmp_name_old = tmp_name
      something_changed = 1
    EndIf
    cursor = (cursor + 1) % 32
    If cursor % 16 = 0
      something_changed = 1
    EndIf
    
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      MouseInput\RightButton_wait_release = 1
      status = 1
    EndIf
    
    If something_changed = 1
      
      ClearScreen(RGB(0,0,0))
      draw_plain_frame()

      If inputrequester_on
      ; #inputrequester mode to allow writing special characters
        If DoButton( #BUTTON_MAP, 22, #POS_NAME_DELETE_BUTTON_Y, #PB_Key_F1, #True)
          tmp_name = InputRequester(Title, Title, tmp_name)
          status = 2
        EndIf
      EndIf

      ; Maennchen anzeigen damit man weiss wer dran ist
      DrawPlayer(*Player, 220, 385)


      If Len(tmp_name) > 25
        tmp_name = Mid(tmp_name,1,25)
      EndIf

      i = 0
      While sp(i,0)
        Draw_skill_list(*Player,sp(i,2),80,sp(i,0),sp(i,1))
        i+1
      Wend

      ; Okay Button (drawn after skill list so tooltip doesn't cover it)
      If over_okaybutton
        ClipSprite(#SPRITE_TILESET_BUTTONS2, 0, 0, 87, 32)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS2, 0, 31, 87, 32)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS2, #POS_NAME_EXIT_BUTTON_X, #POS_NAME_EXIT_BUTTON_Y)

      ; delete Button (drawn after skill list so tooltip doesn't cover it)
      If over_deletebutton
        ;tooltip = "MESSAGE_0976"
        ClipSprite(#SPRITE_TILESET_BUTTONS4, 1, 1, 45, 29)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS4, 1, 32, 45, 29)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS4, #POS_NAME_DELETE_BUTTON_X, #POS_NAME_DELETE_BUTTON_Y)

      MyFrontColor(RGB(255,255,255))  ; Weiss
      MyDrawText(320,25,title, #PB_Default, 0, #ALIGN_CENTER)
      If tooltip$ <> ""
        MyDrawText(30,430,GetString(tooltip$))
      EndIf
      MyDrawText(#POS_NAME_ENTER_FIELD_X,#POS_NAME_ENTER_FIELD_Y,tmp_name)
      If cursor < 16
        ClipSprite(#SPRITE_GREY_1,0,0,2,15)
        DisplayTransparentSprite(#SPRITE_GREY_1,#POS_NAME_ENTER_FIELD_X+MyTextWidth(tmp_name), #POS_NAME_ENTER_FIELD_Y)
      EndIf
      ;CompilerIf #PB_Compiler_OS = #PB_OS_Linux
      ;  If IsWindow(MainWindowID)
      ;    MyDrawText(20,423,GetString("MESSAGE_0129"),RGB(255,255,0))
      ;    MyDrawText(20,443,GetString("MESSAGE_0149"),RGB(255,255,0))
      ;  EndIf
      ;CompilerEndIf
      
      end_screen()
    EndIf ; something_changed
    
  Until status > 0
  
  If Not SaveTemplate
    If status = 2
      If tmp_name = "" Or Right(tmp_name, 1) = "*"
        tmp_name = "Lazy "+Str((*Player / 2) + 1)
      EndIf
      *Player\Name = tmp_name
      template_list()\name = tmp_name
      template_list()\Description = "Last template used by player: " + template_list()\name + " (" + FormatDate("%yyyy-%mm-%dd", Date()) + ")"
      save_templates() ;write to disc for next time
    EndIf
    ClearList(template_list()) ;no longer needed
  Else
    If tmp_name = ""
      tmp_name = "Unnamed Template"
    EndIf
    ProcedureReturn tmp_name
  EndIf
  
EndProcedure

; -------------------------------------------------------------------------------------

Procedure SelectNumberOfPlayers()
  Protected i.w,j.w,k.w,th.w
  Protected i2.w = 1, k2.w = 0
  Protected chosen.b = #False
  Protected allowed_savegames.i
  Protected seed$ = NumToString(Game\Seed\MasterSeed)


  CompilerIf #EXTENDED_VERSION
    allowed_savegames = #MAX_PD_SAVE_GAMES
  CompilerElse
    allowed_savegames = 1
  CompilerEndIf

  Protected free_pd_slot.i = 0
  Protected maxrow.i = 0
  For i = 1 To allowed_savegames
    If PDSaveGameList(i)\date = "free_slot"
      free_pd_slot = i
      maxrow = 1
      Break
    EndIf
  Next

  Protected PDcolor.l
  ;If free_pd_slot
    PDcolor = RGB(255, 64, 64)
  ;Else
  ;  PDcolor = RGB(128, 128, 128)
  ;EndIf
 
  something_changed = #True  
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ; #PB_Key_1
    If LabyKeyPressed(#PB_Key_1) Or LabyKeyPressed(#PB_Key_F1)
      Game\NrOfPlayers = 1
      chosen = 2
    EndIf
    
    ; #PB_Key_2
    If LabyKeyPressed(#PB_Key_2) Or LabyKeyPressed(#PB_Key_F2)
      Game\NrOfPlayers = 2
      chosen = 2
    EndIf
    
    ; #PB_Key_3
    If LabyKeyPressed(#PB_Key_3) Or LabyKeyPressed(#PB_Key_F3)
      Game\NrOfPlayers = 3
      chosen = 2
    EndIf
    
    ; #PB_Key_4
    If LabyKeyPressed(#PB_Key_4) Or LabyKeyPressed(#PB_Key_F4)
      Game\NrOfPlayers =4
      chosen = 2
    EndIf
    
    ;select row
    If ( LabyKeyPressed(#PB_Key_Up,100) Or LabyKeyPressed(#PB_Key_Down,100) ); And free_pd_slot
      k2 = k2 ! 1
    EndIf

    If LabyKeyPressed(#PB_Key_Right,75)
      i2 = i2 + 1
      If i2 = 5 : i2 = 1 : EndIf
    EndIf
    
    If LabyKeyPressed(#PB_Key_Left,75)
      i2 = i2 - 1
      If i2 = 0 : i2 = 4 : EndIf
    EndIf

    If k2 <= maxrow
      If LabyKeyPressed(#PB_Key_Return) 
        Game\NrOfPlayers = i2
        chosen = 2
      EndIf
    EndIf

    If something_changed
      ClearScreen(0)      
      draw_plain_frame(0)      
      MyDrawText(320, 25, GetString("MESSAGE_0112"), RGB(255, 255, 1), 0, #ALIGN_CENTER)
      
      If chosen
        MyBox(23 + Game\NrOfPlayers*32* 3, k2*150+120, 84, 63+th, RGB(255,255,0))
        chosen = 2
      EndIf
      
      ClipSprite(#SPRITE_ELEMENTS, 32, 0, 32, 32)
      ClipSprite(#SPRITE_TILESET_LABYRINTH, 32*8, 32*9, 32, 32)
      Protected SpriteID.i = #SPRITE_ELEMENTS

      For k = 0 To maxrow
        For i = 1 To 4
          If k
            th = MyDrawText(65+32*i*3, k*150+130, Str(i)+" : "+GetString("MESSAGE_Permadeath"), PDcolor, 32*3-20, #ALIGN_CENTER)
          Else
            th = MyDrawText(65+32*i*3, k*150+130, Str(i)+" : "+GetString("MESSAGE_Normal"), RGB(255, 255, 255), 32*3-20, #ALIGN_CENTER)
          EndIf
          If i > 1
            For j = 2 To i Step 2
              DisplayTransparentSprite(SpriteID, 40+32*i*3, th+k*150+110+j*10)
              DisplayTransparentSprite(SpriteID, 60+32*i*3, th+k*150+110+j*10)
            Next j
          EndIf
          If i & 1
            DisplayTransparentSprite(SpriteID, 50+32*i*3, th+k*150+120+i*10)
          EndIf

          If i = i2 And k = k2
            MyFrameBox(23 + i*32* 3, k*150+120,84,63+th,RGB(0,255,0))
          EndIf        

          If (MouseInput\x > 40 + i * 32 * 3) And (MouseInput\x < 108 + i*32*3) And 
             (MouseInput\y > k*150+130 And MouseInput\y < k*150+210)

            If ( k = 0 ) Or free_pd_slot
              MyFrameBox(23 + i*32* 3, k*150+120,84,63+th,RGB(255,255,0))
          
              If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
                MouseInput\LeftButton_wait_release = #True
                Game\NrOfPlayers = i
                k2 = k
                chosen = 1
              EndIf
            EndIf
          EndIf
        Next i
        SpriteID = #SPRITE_TILESET_LABYRINTH
      Next k
      
      If Not free_pd_slot
        MyDrawText(319, 300, GetString("MESSAGE_no_free_slot"), PDcolor, 500, #ALIGN_CENTER)
        ;MyBox((640-#OPTION_BUTTON_WIDTH)/2, 350,#OPTION_BUTTON_WIDTH,#OPTION_BUTTON_HEIGHT,RGB(255,0,0))
        If DoOptionsButton( (640-#OPTION_BUTTON_WIDTH)/2, 350, GetString("MESSAGE_make_free_slot"), "", k2, 1 )
          DeletePDSlot(1)
          free_pd_slot = 1
          maxrow = 1
        EndIf
      EndIf

      ; Back Button darstellen
      If DoButton(#BUTTON_ABORT, 530, 410, #PB_Key_Escape)
        ProcedureReturn #False
      EndIf      
      
      CompilerIf #DEBUG_SWITCH_DEVELOPER_MODE
        MyFrontColor(RGB(255,255,255))  ; Weiss
        MyDrawText(30,440,"Seed: "+seed$)
      CompilerEndIf
      
      end_screen()
    EndIf
    
  Until chosen = 2

  If k2 ;permadeath row
    Game\permadeath = free_pd_slot
  EndIf
  
  LabyDelay(Options\delay_animation2)
  
  ProcedureReturn #True
EndProcedure

; --------------------------------------------------------------------------
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 131
; FirstLine = 130
; Folding = -
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
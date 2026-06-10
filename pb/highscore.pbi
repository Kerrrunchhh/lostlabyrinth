; Highscores anzeigen

Procedure read_highscores()
  Protected i.w,j.w,k.w
  Protected load.b, version_marker.s, version.w
  
  load=#False 
  If ReadFile(0, LABY_ENVIRONMENT_PATH$ + "/highscores.dat")
    load = #True
  ElseIf ReadFile(0, "./highscores.dat" )
    load = #True
  EndIf
  
  If load
    
    ; check right version of ingame highscore
    version_marker = ReadString(0)
    version = ReadWord(0)
    If version_marker <> "version" Or version < #INGAME_HIGHSCORE
      LOG_WARNING("highscore file marker conflict:"+version_marker+Str(version)+"|"+Str(#INGAME_HIGHSCORE))
      CloseFile(0)
      clear_highscores()
      ProcedureReturn
    EndIf
    
    For j = 1 To 4
      For i = 1 To 30
        hscores(i,j)\version                =  ReadString(0)
        hscores(i,j)\name                   =  ReadString(0)
        hscores(i,j)\level                  =  ReadWord(0)
        If (hscores(i,j)\level > #MAXLEVELS+1) Or (hscores(i,j)\level < 0)
          load = #False ;data corrupted
        EndIf
        hscores(i,j)\gold                   =  ReadQuad(0)
        hscores(i,j)\mks                    =  ReadWord(0)
        hscores(i,j)\punkte                 =  ReadWord(0)
        hscores(i,j)\Apperance              =  ReadByte(0)
        hscores(i,j)\anfangszeit            =  ReadString(0)
        hscores(i,j)\endezeit               =  ReadString(0)
        hscores(i,j)\MaxLifepoints          =  ReadWord(0)
        hscores(i,j)\MaxMana                =  ReadWord(0)
        hscores(i,j)\Attack                 =  ReadWord(0)
        hscores(i,j)\Dexterity              =  ReadWord(0)
        hscores(i,j)\Strength               =  ReadWord(0)
        hscores(i,j)\MaxSpeed               =  ReadWord(0)
        hscores(i,j)\Perception             =  ReadWord(0)
        hscores(i,j)\Luck_score             =  ReadWord(0)
        hscores(i,j)\Power_score            =  ReadWord(0)
        hscores(i,j)\Circle                 =  ReadWord(0)
        hscores(i,j)\stabteile              =  ReadWord(0)
        hscores(i,j)\moves                  =  ReadWord(0)
        hscores(i,j)\cause_of_death         =  ReadWord(0)
        hscores(i,j)\cause_of_death_monster =  ReadWord(0)
        hscores(i,j)\verification$          =  ReadString(0)
        ;PrintN("veri: "+hscores(i,j)\verification$)
        For k = 1 To 30
          hscores(i,j)\skills[k]           =  ReadWord(0)
        Next
      Next
    Next
    CloseFile(0)
    
    If Not load
      LOG_WARNING("highscore file corruped!")
      clear_highscores()
    EndIf
    
  EndIf
  
EndProcedure

Procedure clear_highscores()
  
  LOG_WARNING("clear_highscores called")
  ;Clear highscore
  Dim hscores.hscores_struct(30+1, 4)
  
  ;Delete existing highscore file
  DeleteFile(LABY_ENVIRONMENT_PATH$ + "/" + "highscores.dat" )
  
EndProcedure

Procedure.s generateRODstring(rod.w, SourceID.w, IncludeKilledBy.b = #True)
  Protected ROD$
  
  Select (rod)
    Case #ROD_TRAP
      ROD$ = GetString("MESSAGE_ROD_Trap") + " (" + GetString(fields(SourceID)\hash + "_name") + ")"
    Case #ROD_SPEARTRAP
      ROD$ = GetString("TILE_Speartrap_name")
    Case #ROD_AXETRAP
      ROD$ = GetString("TILE_Axetrap_name")
    Case #ROD_DARTTRAP
      ROD$ = GetString("TILE_Darttrap_name")
    Case #ROD_TRAPDOOR
      ROD$ = GetString("TILE_Trapdoor_name")
    Case #ROD_FIREBALL
      
      ROD$ = GetString("MESSAGE_ROD_Fireball")
    Case #ROD_FROSTBALL
      ROD$ = GetString("MESSAGE_ROD_Frostball")
    Case #ROD_DRAIN_LIFE
      ROD$ = GetString("MESSAGE_ROD_Drain")
    Case #ROD_THIRST
      ROD$ = GetString("MESSAGE_ROD_Thirst")
    Case #ROD_HUNGER
      ROD$ = GetString("MESSAGE_ROD_Hunger")
    Case #ROD_POISON
      ROD$ = GetString("MESSAGE_ROD_Poison")
    Case #ROD_FIRE
      ROD$ = GetString("MESSAGE_ROD_Fire")
    Case #ROD_DROWNING
      ROD$ = GetString("MESSAGE_ROD_Drown")
    Case #ROD_FREEZING
      ROD$ = GetString("MESSAGE_ROD_Freeze")
    Case #ROD_SURVIVED
      ROD$ = GetString("MESSAGE_0693")
    Case #ROD_EXPLOSION
      ROD$ = GetString("MESSAGE_ROD_Explosion")
    Case #ROD_BOTCH
      ROD$ = GetString("MESSAGE_ROD_Botch")
    Case #ROD_NAILPIT
      ROD$ = GetString("TILE_Nailpit_name")
    Case #ROD_VIEW_OF_DEATH
      ROD$ = GetString("MESSAGE_0372")
    Case #ROD_COMBAT
      ROD$ = GetString(monster(SourceID)\hash)
    Case #ROD_PETRIFIED 
      ROD$ = GetString("MESSAGE_0630")
    Case #ROD_DISEASE
      ROD$ = GetString("MESSAGE_ROD_Disease")
    Case #ROD_TIAMAT
      ROD$ = GetString("CURSE_Curse_of_Tiamat_name")
    Case #ROD_FIREBREATHING
      ROD$ = GetString("MESSAGE_ROD_Firebreath")
    Case #ROD_FROSTBREATHING
      ROD$ = GetString("MESSAGE_ROD_Frostbreath")
    Case #ROD_LIGHTNING
      ROD$ = GetString("MESSAGE_ROD_Lightning")
    Case #ROD_FIRELANCE
      ROD$ = GetString("MESSAGE_ROD_Firelance")
    Case #ROD_FUMBLE
      ROD$ = GetString("MESSAGE_ROD_Fumble")
    Case #ROD_MANABURN
      ROD$ = GetString("CURSE_Mana_Burn_name")
    Case #ROD_SUFFOCATION
      ROD$ = GetString("MESSAGE_ROD_Suffocation")
    Default 
      ROD$ = GetString("MESSAGE_0553")  ;Unknown
  EndSelect
  
  If IncludeKilledBy And rod <> #ROD_SURVIVED
    ProcedureReturn GetString("MESSAGE_0626") + ROD$
  Else
    ProcedureReturn ROD$
  EndIf
  
EndProcedure

Procedure show_detail(akt_eintrag,akt_page)
  
  Protected raus.w = 0, over_exitbutton.b, xx.w,yy.w
  Protected reason_string.s, ysave.w, i.w,j.w, temp_color.l
  Protected dummy.character_data
  Protected *char.character_data = @dummy
  dummy\Apperance = hscores(akt_eintrag,akt_page)\Apperance
  dummy\status = #PLAYERSTATUS_ALIVE
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ; #PB_KEY_Escape
    If LabyKeyPressed(#PB_Key_Escape) Or LabyKeyPressed(#PB_Key_Space) Or LabyKeyPressed(#PB_Key_Return)
      raus = 1
    EndIf
    
    If MouseInput\x >= #HIGHSCORE_EXIT_X And MouseInput\x <= #HIGHSCORE_EXIT_X + 32 And MouseInput\y >= #HIGHSCORE_EXIT_Y And MouseInput\y <= #HIGHSCORE_EXIT_Y + 32
      over_exitbutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        raus = 1
      EndIf 
    Else
      over_exitbutton = 0
    EndIf
    
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      MouseInput\RightButton_wait_release = 1
      raus = 1
    EndIf 
    
    If something_changed = 1
      ClearScreen(RGB(0,0,0))
      ; Rahmen zeichnen
      draw_plain_frame(33)
      
      ; Maennchen anzeigen
      DrawPlayer(*char, 50, 100)
      
      xx = 150
      yy = 65
      
      MyDrawText(xx,yy,GetString("MESSAGE_0115"),RGB(255,255,255))
      MyDrawText(xx+200,yy,hscores(akt_eintrag,akt_page)\name,RGB(255,255,255))
      
      yy = yy + 15
      
      MyDrawText(xx,yy,GetString("MESSAGE_0525")+":",RGB(154,251,120))
      MyDrawText(xx+200,yy,Str(hscores(akt_eintrag,akt_page)\level),RGB(154,251,120))
      
      yy = yy + 15
      
      MyDrawText(xx,yy,GetString("MESSAGE_0156")+":",RGB(255,255,1))
      MyDrawText(xx+200,yy,Str(hscores(akt_eintrag,akt_page)\gold),RGB(255,255,1))
      
      yy = yy + 15
      
      MyDrawText(xx,yy,GetString("MESSAGE_0155")+":",RGB(255,255,255))
      MyDrawText(xx+200,yy,Str(hscores(akt_eintrag,akt_page)\mks),RGB(255,255,255))
      
      yy = yy + 15
      
      MyDrawText(xx,yy,GetString("MESSAGE_0093")+":",RGB(255,255,255))
      MyDrawText(xx+200,yy,Str(hscores(akt_eintrag,akt_page)\punkte),RGB(255,255,255))
      
      yy = yy + 15
      MyDrawText(xx,yy,GetString("PLAYER_STAT_1"),RGB(255,255,255))
      MyDrawText(xx+200,yy,Str(hscores(akt_eintrag,akt_page)\attack),RGB(255,255,255))
      
      yy = yy + 15
      
      MyDrawText(xx,yy,GetString("PLAYER_STAT_2"),RGB(255,255,255))
      MyDrawText(xx+200,yy,Str(hscores(akt_eintrag,akt_page)\dexterity),RGB(255,255,255))
      
      yy = yy + 15
      MyDrawText(xx,yy,GetString("PLAYER_STAT_3"),RGB(255,255,255))
      MyDrawText(xx+200,yy,Str(hscores(akt_eintrag,akt_page)\strength),RGB(255,255,255))
      
      yy = yy + 15
      MyDrawText(xx,yy,GetString("PLAYER_STAT_4"),RGB(247,36,61))
      MyDrawText(xx+200,yy,Str(hscores(akt_eintrag,akt_page)\maxlifepoints),RGB(247,36,61))
      
      yy = yy + 15
      MyDrawText(xx,yy,GetString("PLAYER_STAT_5"),RGB(239,131,44))
      MyDrawText(xx+200,yy,Str(hscores(akt_eintrag,akt_page)\maxspeed),RGB(239,131,44))
      
      yy = yy + 15
      MyDrawText(xx,yy,GetString("PLAYER_STAT_6"),RGB(255,255,255))
      MyDrawText(xx+200,yy,Str(hscores(akt_eintrag,akt_page)\perception),RGB(255,255,255))
      
      yy = yy + 15
      MyDrawText(xx,yy,GetString("PLAYER_STAT_7"),RGB(255,255,255))
      MyDrawText(xx+200,yy,Str(hscores(akt_eintrag,akt_page)\luck_score),RGB(255,255,255))
      
      yy = yy + 15
      MyDrawText(xx,yy,GetString("PLAYER_STAT_8"),RGB(130,125,250))
      MyDrawText(xx+200,yy,Str(hscores(akt_eintrag,akt_page)\maxmana),RGB(130,125,250))
      
      yy = yy + 15
      MyDrawText(xx,yy,GetString("PLAYER_STAT_9"),RGB(130,125,250))
      MyDrawText(xx+200,yy,Str(hscores(akt_eintrag,akt_page)\power_score),RGB(130,125,250))
      
      yy = yy + 15
      MyDrawText(xx,yy,GetString("PLAYER_STAT_10"),RGB(130,125,250))
      MyDrawText(xx+200,yy,Str(hscores(akt_eintrag,akt_page)\circle),RGB(130,125,250))
      
      yy = yy + 15
      MyDrawText(xx,yy,GetString("MESSAGE_0239"),RGB(255,255,255))
      MyDrawText(xx+200,yy,Str(hscores(akt_eintrag,akt_page)\stabteile) + "/9",RGB(255,255,255))
      
      yy = yy + 15
      MyDrawText(xx,yy,GetString("MESSAGE_0436"),RGB(255,255,255))
      MyDrawText(xx+200,yy,Str(hscores(akt_eintrag,akt_page)\moves),RGB(255,255,255))
      
      yy = yy + 15
      
      
      ;Describe death reason
      reason_string = generateRODstring(hscores(akt_eintrag,akt_page)\cause_of_death,hscores(akt_eintrag,akt_page)\cause_of_death_monster)
      
      MyDrawText(xx,yy,GetString("MESSAGE_0249"),RGB(255,255,255))
      MyDrawText(xx+200,yy,reason_string,RGB(255,255,255))
      
      yy = yy + 5
      yy = yy + 15
      ysave = yy
      
      ;MyDrawText(xx,yy,GetString("MESSAGE_0250"),RGB(255,255,255))
      
      j.w = 1
      For i = 1 To 30
        If hscores(akt_eintrag,akt_page)\skills[i] > 0
          Select skills(hscores(akt_eintrag,akt_page)\skills[i])\gruppe
            Case 1
              temp_color = RGB(255,1,1)
            Case 2
              temp_color = RGB(138,11,88)
            Case 3
              temp_color = RGB(255,1,255)
            Case 4
              temp_color = RGB(1,1,255)
            Case 5
              temp_color = RGB(1,255,1)
            Case 6
              temp_color = RGB(1,255,255)
            Case 7
              temp_color = RGB(130,115,30)
            Case 8
              temp_color = RGB(150,150,150)
          EndSelect
          MyDrawText(xx+50,yy,GetString(skills(hscores(akt_eintrag,akt_page)\skills[i])\hash + "_name" ),temp_color)
        EndIf
        yy = yy + 15
        j = j + 1
        If j = 9
          xx = xx + 150
          yy = ysave
          j = 1
        EndIf
      Next
      
      If over_exitbutton
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 3*32, 32, 31, 31)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 2*32, 32, 31, 31)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #HIGHSCORE_EXIT_X, #HIGHSCORE_EXIT_Y)
      
      end_screen()
    EndIf ; something_changed
    
  Until raus = 1
  
EndProcedure


Procedure upload_box(last_words.s)
  
  Protected raus.w = 0, over_okaybutton.b, over_backbutton.b
  Protected xx.w,yy.w,xxx.w,yyy.w
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    xx.w = 90
    yy.w = 250
    xxx.w = 190
    yyy.w = 250
    
    ; #PB_KEY_Y
    If LabyKeyPressed(#PB_Key_Y)
      raus = 1
    EndIf
    
    ; #PB_KEY_Z
    If LabyKeyPressed(#PB_Key_Escape) Or LabyKeyPressed(#PB_Key_N)
      raus = 2
    EndIf
    
    
    If MouseInput\x > xx And MouseInput\x < xx+90 And MouseInput\y > yy And MouseInput\y < yy+28
      over_okaybutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        raus = 1
      EndIf
    Else
      over_okaybutton = 0
    EndIf
    
    If MouseInput\x > xxx And MouseInput\x < xxx+90 And MouseInput\y > yyy And MouseInput\y < yyy+28
      over_backbutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        raus = 2
      EndIf
    Else
      over_backbutton = 0
    EndIf
    
    If something_changed
      ClearScreen(0)
      laby_rahmen()
      DrawPlayerStatus()
      show_buttons()
      
      ClipSprite(#SPRITE_TILESET_FSI1, 1, 1, 335, 335)
      DisplayTransparentSprite(#SPRITE_TILESET_FSI1, 16, 16)
      
      MyDrawText(60,300,GetString("MESSAGE_0740"),RGB(255,255,255))
      MyDrawText(60,315,GetString("MESSAGE_0741"),RGB(255,255,255))
      MyDrawText(90,170,GetString("MESSAGE_0748"),RGB(255,255,255))
      
      If over_okaybutton
        ClipSprite(#SPRITE_TILESET_BUTTONS2, 0, 0, 87, 32)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS2, 0, 31, 87, 32)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS2, xx, yy)
      
      If over_backbutton
        ClipSprite(#SPRITE_TILESET_BUTTONS3, 0, 0, 87, 32)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS3, 0, 31, 87, 32)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS3, xxx, yyy)
      
      end_screen()
    EndIf ; something_changed
    
  Until raus > 0
  If raus = 1
    highscore_upload(#False, last_words)
  EndIf
  
EndProcedure



Procedure new_highscore(last_words.s)
  
  Protected i.w,j.w,k.w
  
  If CreateFile(0, LABY_ENVIRONMENT_PATH$ + "/highscores.dat")
    WriteStringN(0,"version")
    WriteWord(0,#INGAME_HIGHSCORE)
    For j = 1 To 4
      For i = 1 To 30
        WriteStringN(0,hscores(i,j)\version)
        WriteStringN(0,hscores(i,j)\name)
        WriteWord(0,hscores(i,j)\level)
        WriteQuad(0,hscores(i,j)\gold)
        WriteWord(0,hscores(i,j)\mks)
        WriteWord(0,hscores(i,j)\punkte)
        WriteByte(0,hscores(i,j)\Apperance)
        WriteStringN(0,hscores(i,j)\anfangszeit)
        WriteStringN(0,hscores(i,j)\endezeit)
        WriteWord(0,hscores(i,j)\MaxLifepoints)
        WriteWord(0,hscores(i,j)\MaxMana)
        WriteWord(0,hscores(i,j)\Attack)
        WriteWord(0,hscores(i,j)\Dexterity)
        WriteWord(0,hscores(i,j)\Strength)
        WriteWord(0,hscores(i,j)\MaxSpeed)
        WriteWord(0,hscores(i,j)\Perception)
        WriteWord(0,hscores(i,j)\Luck_score)
        WriteWord(0,hscores(i,j)\Power_score)
        WriteWord(0,hscores(i,j)\Circle)
        WriteWord(0,hscores(i,j)\stabteile)
        WriteWord(0,hscores(i,j)\moves)
        WriteWord(0,hscores(i,j)\cause_of_death)
        WriteWord(0,hscores(i,j)\cause_of_death_monster)
        WriteStringN(0,hscores(i,j)\verification$)
        For k = 1 To 30
          WriteWord(0,hscores(i,j)\skills[k])
        Next
      Next
    Next
    CloseFile(0)
    LOG_DEBUG("highscore file written!")
  Else
    LOG_WARNING("Error creating Highscore file!")
  EndIf
  
  If *CurrentPlayer\Statistics\LevelsExplored > 3
    upload_box(last_words)
  EndIf
  
EndProcedure



Procedure show_highscore()
  
  Shared letzter_eintrag
  
  Protected akt_pos.w = 1, over_exitbutton.b, over_deletebutton.b
  Protected akt_page.w, temp_color.l
  Protected akt_eintrag.w, raus.b, i.w,yy.w
  Protected over_1_player.b, over_2_player.b, over_3_player.b, over_4_player.b
  
  akt_eintrag = 0
  If Game\NrOfPlayers > 0
    akt_page = Game\NrOfPlayers
  Else
    akt_page = 1
  EndIf
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    akt_eintrag = 0
    
    ; #PB_KEY_Escape
    If LabyKeyPressed(#PB_Key_Escape)
      raus = 1
    EndIf
    
    ; #PB_KEY_Return
    If LabyKeyPressed(#PB_Key_Return)
      show_detail(akt_pos,akt_page)
    EndIf
    
    ; #PB_KEY_Space
    If LabyKeyPressed(#PB_Key_Space)
      show_detail(akt_eintrag,akt_page)
    EndIf
    
    ; #PB_KEY_Down
    If LabyKeyPressed(#PB_Key_Down, 75)
      akt_pos = akt_pos + 1
      If akt_pos > 30
        akt_pos = 30
      EndIf
    EndIf
    
    ; #PB_KEY_Up
    If LabyKeyPressed(#PB_Key_Up, 75)
      akt_pos = akt_pos - 1
      If akt_pos < 1
        akt_pos = 1
      EndIf
    EndIf
    
    ; #PB_KEY_Left
    If LabyKeyPressed(#PB_Key_Left, 150)
      akt_page = akt_page - 1
      If akt_page < 1
        akt_page = 1
      EndIf
    EndIf
    
    ; #PB_KEY_Right
    If LabyKeyPressed(#PB_Key_Right, 150)
      akt_page = akt_page + 1
      If akt_page > 4
        akt_page = 4
      EndIf
    EndIf
    
    ; #PB_KEY_X
    If LabyKeyPressed(#PB_Key_X)
      ;LOG_WARNING("clearscore X-key!")
      clear_highscores()
    EndIf
    
    ; #PB_KEY_1
    If LabyKeyPressed(#PB_Key_1)
      akt_page = 1
    EndIf
    
    ; #PB_KEY_2
    If LabyKeyPressed(#PB_Key_2)
      akt_page = 2
    EndIf
    
    ; #PB_KEY_3
    If LabyKeyPressed(#PB_Key_3)
      akt_page = 3
    EndIf
    
    ; #PB_KEY_4
    If LabyKeyPressed(#PB_Key_4)
      akt_page = 4
    EndIf
    
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      MouseInput\RightButton_wait_release = 1
      raus = 1
    EndIf 
    
    If MouseInput\x >= #HIGHSCORE_EXIT_X And MouseInput\x <= #HIGHSCORE_EXIT_X + 32 And MouseInput\y >= #HIGHSCORE_EXIT_Y And MouseInput\y <= #HIGHSCORE_EXIT_Y + 32
      over_exitbutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        raus = 1
      EndIf 
    Else
      over_exitbutton = 0
    EndIf
    
    If MouseInput\x >= #HIGHSCORE_DELETE_X And MouseInput\x <= #HIGHSCORE_DELETE_X + 16 And MouseInput\y >= #HIGHSCORE_DELETE_Y And MouseInput\y <= #HIGHSCORE_DELETE_Y + 16
      over_deletebutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        ;LOG_WARNING("clearscore clicked mouse!")
        clear_highscores()
      EndIf
    Else
      over_deletebutton = 0
    EndIf
    
    If MouseInput\x >= #HIGHSCORE_1_PLAYER_X And MouseInput\x <= #HIGHSCORE_1_PLAYER_X + 100 And MouseInput\y >= #HIGHSCORE_PLAYERS_Y And MouseInput\y <= #HIGHSCORE_PLAYERS_Y + 16
      over_1_player = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        akt_page = 1
      EndIf
    Else
      over_1_player = 0
    EndIf
    
    If MouseInput\x >= #HIGHSCORE_2_PLAYER_X And MouseInput\x <= #HIGHSCORE_2_PLAYER_X + 100 And MouseInput\y >= #HIGHSCORE_PLAYERS_Y And MouseInput\y <= #HIGHSCORE_PLAYERS_Y + 16
      over_2_player = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        akt_page = 2
      EndIf
    Else
      over_2_player = 0
    EndIf
    
    If MouseInput\x >= #HIGHSCORE_3_PLAYER_X And MouseInput\x <= #HIGHSCORE_3_PLAYER_X + 100 And MouseInput\y >= #HIGHSCORE_PLAYERS_Y And MouseInput\y <= #HIGHSCORE_PLAYERS_Y + 16
      over_3_player = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        akt_page = 3
      EndIf
    Else
      over_3_player = 0
    EndIf
    
    If MouseInput\x >= #HIGHSCORE_4_PLAYER_X And MouseInput\x <= #HIGHSCORE_4_PLAYER_X + 100 And MouseInput\y >= #HIGHSCORE_PLAYERS_Y And MouseInput\y <= #HIGHSCORE_PLAYERS_Y + 16
      over_4_player = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        akt_page = 4
      EndIf
    Else
      over_4_player = 0
    EndIf
    
    For i = 1 To 30
      If MouseInput\y > i*12+85 And MouseInput\y < i*12+98
        If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
          MouseInput\LeftButton_wait_release = 1
          akt_eintrag = i
          show_detail(akt_eintrag,akt_page)
        EndIf
      EndIf
    Next
    
    If something_changed
      ClearScreen(0)
      
      ; Rahmen zeichnen
      draw_plain_frame(33)
      
      MyDrawText(320,18,GetString("MESSAGE_0109"),RGB(1,255,1),640,#PB_Text_Center)
      yy = 75
      MyDrawText(50,yy,"Nr",RGB(1,255,1))
      MyDrawText(100,yy,GetString("MESSAGE_0154"),RGB(1,255,1))
      MyDrawText(400,yy,GetString("MESSAGE_0525"),RGB(1,255,1))
      MyDrawText(450,yy,"MKS",RGB(1,255,1))
      MyDrawText(500,yy,GetString("MESSAGE_0156"),RGB(1,255,1))
      MyDrawText(550,yy,GetString("MESSAGE_0093"),RGB(1,255,1))
      
      yy = 95
      For i = 1 To 30
        temp_color.l = RGB(255,255,255)  ; white
        
        If i = akt_pos 
          temp_color = RGB(1,255,1)
        EndIf
        
        If i = letzter_eintrag
          temp_color = RGB(255,1,1)  ; red
        EndIf
        
        If MouseInput\y > i*12+85 And MouseInput\y < i*12+98
          temp_color = RGB(1,1,255)  ; blue
        EndIf
        MyDrawText(50,yy,Str(i),temp_color)
        MyDrawText(100,yy,hscores(i,akt_page)\name,temp_color)
        MyDrawText(400,yy,Str(hscores(i,akt_page)\level),temp_color)
        MyDrawText(450,yy,Str(hscores(i,akt_page)\mks),temp_color)
        MyDrawText(500,yy,Str(hscores(i,akt_page)\gold),temp_color)
        MyDrawText(550,yy,Str(hscores(i,akt_page)\punkte),temp_color)
        yy = yy + 12
      Next
      
      If over_1_player
        temp_color = RGB(1,1,255)  ; blue
      Else
        temp_color = RGB(255,255,255)  ; white
      EndIf
      If akt_page = 1
        temp_color = RGB(1,255,1)  ; green
      EndIf
      MyDrawText(#HIGHSCORE_1_PLAYER_X,#HIGHSCORE_PLAYERS_Y,"1 " + GetString("MESSAGE_0113"),temp_color)
      
      If over_2_player
        temp_color = RGB(1,1,255)  ; blue
      Else
        temp_color = RGB(255,255,255)  ; white
      EndIf
      If akt_page = 2
        temp_color = RGB(1,255,1)  ; green
      EndIf
      MyDrawText(#HIGHSCORE_2_PLAYER_X,#HIGHSCORE_PLAYERS_Y,"2 " + GetString("MESSAGE_0113"),temp_color)
      
      If over_3_player
        temp_color = RGB(1,1,255)  ; blue
      Else
        temp_color = RGB(255,255,255)  ; white
      EndIf
      If akt_page = 3
        temp_color = RGB(1,255,1)  ; green
      EndIf
      MyDrawText(#HIGHSCORE_3_PLAYER_X,#HIGHSCORE_PLAYERS_Y,"3 " + GetString("MESSAGE_0113"),temp_color)
      
      If over_4_player
        temp_color = RGB(1,1,255)  ; blue
      Else
        temp_color = RGB(255,255,255)  ; white
      EndIf
      If akt_page = 4
        temp_color = RGB(1,255,1)  ; green
      EndIf
      MyDrawText(#HIGHSCORE_4_PLAYER_X,#HIGHSCORE_PLAYERS_Y,"4 " + GetString("MESSAGE_0113"),temp_color)
      
      If over_exitbutton
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 3*32, 32, 31, 31)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 2*32, 32, 31, 31)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #HIGHSCORE_EXIT_X, #HIGHSCORE_EXIT_Y)
      
      If over_deletebutton
        ClipSprite(#SPRITE_TILESET_ENCHANTMENTS, 16*9, 16*3, 14, 14)
        DisplayTransparentSprite(#SPRITE_TILESET_ENCHANTMENTS, #HIGHSCORE_DELETE_X,#HIGHSCORE_DELETE_Y)
      Else
        ClipSprite(#SPRITE_TILESET_ENCHANTMENTS, 32, 32, 14, 14)
        DisplayTransparentSprite(#SPRITE_TILESET_ENCHANTMENTS, #HIGHSCORE_DELETE_X,#HIGHSCORE_DELETE_Y)
      EndIf
      
      end_screen()
    EndIf ; something_changed
    
  Until raus = 1
  
  ;PrintN("highscore view exit")
  
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 30
; FirstLine = 8
; Folding = --
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
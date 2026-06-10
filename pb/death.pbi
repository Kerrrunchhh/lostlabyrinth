Procedure highscore_entry(score.w, *Player.character_data)

   Shared letzter_eintrag, yplus
   Protected i.w,j.w,k.w,xx.w,yy.w
   Protected warten.w, raus.w
   Protected jb1.w
   Protected new_entry.b = 0
   Protected myname.s
   
   Protected survived = #False
   If *Player\cause_of_death = #ROD_SURVIVED
     survived = #True
   EndIf
   
   Protected rod.s = generateRODstring(*Player\cause_of_death,*Player\cause_of_death_monster,Bool(Not survived))

   For i = 1 To 30 ;search for entry of the same game
     If *Player\verifikation+Str(*Player\PlayerID) = hscores(i,Game\NrOfPlayers)\verification$
        If score > hscores(i,Game\NrOfPlayers)\punkte ;we topped our old score
          LOG_VERBOSE("topped old score")
          For j = i To 29 ;delete old entry
            hscores(j,Game\NrOfPlayers) = hscores(j+1,Game\NrOfPlayers)
          Next j
          Break
        Else ;we did not improve our old score, so do nothing
          LOG_VERBOSE("NOT topped old score")
        ProcedureReturn
        EndIf
      EndIf
   Next i
   
   
   For i = 1 To 30
      If score > hscores(i,Game\NrOfPlayers)\punkte
         LOG_VERBOSE("new score entry")
         new_entry = i   ; neuer highscore eintrag!
         Break
      EndIf
   Next

   If new_entry > 0    ; neuer highscore
      warten.w = 0
      xx.w = 100
      yy.w = 330+100
      raus.w = 0
      something_changed = #True
      ClipSprite(#SPRITE_GREY_1, 0, 0, 2, 15)
     
      Repeat
         If Not ReadInput() : Continue : EndIf
           
           ; #PB_Key_Return
           If LabyKeyPressed(#PB_Key_Return)
              raus = 1
           EndIf
           
           warten = warten + 1
           If warten = 1 Or warten = 4
              something_changed = 1
           EndIf
           If warten > 4
              warten = 0
           EndIf
           
           If something_changed

              ClearScreen(0)
              laby_rahmen(0, #True)
              DrawPlayerStatus()
              If survived
                ClipSprite(#SPRITE_TILESET_FSI23, 1, 1, 335, 335)
                DisplayTransparentSprite(#SPRITE_TILESET_FSI23, 16, 16)
              Else
                ClipSprite(#SPRITE_TILESET_END, 1, 1, 335, 335)
                DisplayTransparentSprite(#SPRITE_TILESET_END, 16, 16)
              EndIf
              ClipSprite(#SPRITE_CLEANER, 0, 0, 150, 17)
              DisplayTransparentSprite(#SPRITE_CLEANER, xx, yy)
  
              ; Last words einlesen
              If survived
                MyDrawText(183, 20, rod, RGB(255,255,255) , 300, #ALIGN_CENTER)
              Else
                MyDrawText(183, 00, GetString("MESSAGE_0083"), RGB(255,255,255), 300, #ALIGN_CENTER)
                MyDrawText(183, 20, rod, RGB(255,255,255) , 300, #ALIGN_CENTER)
              EndIf
              MyDrawText(183,yy-45, GetString("MESSAGE_0079"), RGB(0,128,0), 0, #ALIGN_CENTER) 
              MyDrawText(183,yy-25, GetString("MESSAGE_0080"), RGB(0,128,0), 0, #ALIGN_CENTER) 
              MyDrawText(xx,yy,myname,RGB(255,255,255)) 
              
              myname = keyboard_string(myname)
  
              If Len(myname) > 25
                 myname = Mid(myname,1,25)
              EndIf
                       
              ; Cursor darstellen
              warten = warten + 1
              If warten < 3
                 DisplayTransparentSprite(#SPRITE_GREY_1, xx+MyTextWidth(myname), yy)
              EndIf
              If warten > 4
                 warten = 0
              EndIf
              end_screen()
           EndIf
           
        Until raus = 1
        
        ; Alles nach unten schieben
        j = 30
        While j > new_entry
           hscores(j,Game\NrOfPlayers) = hscores(j-1,Game\NrOfPlayers)
           j = j - 1
        Wend
           
        ; Neuen Highscore new_active_spell
        letzter_eintrag = new_entry
        If new_entry > 0
           Protected endezeit.s = FormatDate("%yyyy%mm%dd%hh%ii%ss",Date())
           hscores(new_entry,Game\NrOfPlayers)\version       = #PROGRAMVERSION
           hscores(new_entry,Game\NrOfPlayers)\name          = *Player\Name
           hscores(new_entry,Game\NrOfPlayers)\level         = *Player\Statistics\LevelsExplored
           hscores(new_entry,Game\NrOfPlayers)\gold          = GetPlayerGold(*Player)
           hscores(new_entry,Game\NrOfPlayers)\mks           = *Player\Statistics\MonstersKilled
           hscores(new_entry,Game\NrOfPlayers)\punkte        = score
           hscores(new_entry,Game\NrOfPlayers)\Apperance     = *Player\Apperance
           hscores(new_entry,Game\NrOfPlayers)\anfangszeit   = Game\StartTime
           hscores(new_entry,Game\NrOfPlayers)\endezeit      = endezeit
           hscores(new_entry,Game\NrOfPlayers)\MaxLifepoints = *Player\MaxLifepoints
           hscores(new_entry,Game\NrOfPlayers)\MaxMana       = *Player\MaxMana
           hscores(new_entry,Game\NrOfPlayers)\Attack        = *Player\Attack
           hscores(new_entry,Game\NrOfPlayers)\Dexterity     = *Player\Dexterity
           hscores(new_entry,Game\NrOfPlayers)\Strength      = *Player\Strength
           hscores(new_entry,Game\NrOfPlayers)\MaxSpeed      = *Player\MaxSpeed
           hscores(new_entry,Game\NrOfPlayers)\Perception    = *Player\Perception
           hscores(new_entry,Game\NrOfPlayers)\Luck_score    = *Player\Luck_score
           hscores(new_entry,Game\NrOfPlayers)\Power_score   = *Player\Power_score
           hscores(new_entry,Game\NrOfPlayers)\Circle        = *Player\Circle
           hscores(new_entry,Game\NrOfPlayers)\stabteile     = count_bits(Game\StaffPiecesFound)
           hscores(new_entry,Game\NrOfPlayers)\moves         = *Player\Statistics\Turns
           hscores(new_entry,Game\NrOfPlayers)\cause_of_death = *Player\cause_of_death
           hscores(new_entry,Game\NrOfPlayers)\cause_of_death_monster = *Player\cause_of_death_monster
           hscores(new_entry,Game\NrOfPlayers)\verification$ = *Player\verifikation+Str(*Player\PlayerID)
           
           Global Dim high_skill.w(30)
              
           For i = 1 To 30
              high_skill(i) = 0
           Next
              
           Protected zaehler = 1
           For i = 2 To #NR_OF_SKILLS
              If *Player\SkillsKnown[i]
                 high_skill(zaehler) = skills(i)\nummer
                 zaehler = zaehler + 1 
              EndIf
           Next
              
           For k = 1 To 30
              hscores(new_entry,Game\NrOfPlayers)\skills[k] = high_skill(k)
           Next
           new_highscore(myname)
           show_highscore()
        EndIf
        
   EndIf

EndProcedure

; Spieler stirbt
Procedure KillPlayer(*Player.character_data)

  Shared letzter_eintrag, yplus
  Protected HeartStoneID.w, i.w
  Protected score.w, raus.w
  Protected jb1.w
  Protected all_dead.i

  
  ;Check if we have a Heartstone in our inventory
  For i = 1 To *Player\MaxInventory 
    If Not *Player\Inventory[i]
      Continue
    EndIf
    
     If *Player\Inventory[i]\ItemID = #OBJECT_HERZ1
        HeartStoneID = i
     EndIf
  Next
  
  If Not HeartStoneID And Not spell_active(#SPELL_REINCARNATION)
    
     LabyPlaySound(#SOUND_DEATH)

     *Player\Status = #PLAYERSTATUS_DEAD
     If *Player\cause_of_death = #ROD_PETRIFIED
       *Player\Status = #PLAYERSTATUS_PETRIFIED
     EndIf
     
     If *Player\creature_typ
        *Player\EndTurn = #True
        ProcedureReturn 0 ; nothing more to do if player was actually a creature
      Else
        ; kill player creature if any and check for survivors
       all_dead = #True
        ForEach PlayerList()
          If PlayerList()\PlayerID = *Player\PlayerID And PlayerList()\creature_typ
            PlayerList()\Status = #PLAYERSTATUS_DEAD
          EndIf
          If (Not PlayerList()\creature_typ) And PlayerList()\Status = #PLAYERSTATUS_ALIVE
            all_dead = #False
          EndIf
          If all_dead
            Game\AccummulatedSeconds = Game\AccummulatedSeconds + ( Date() - Game\LoadTime )
            Game\LoadTime = Date()
            If Game\permadeath ;kill permadeath save game
              DeletePDSlot(Game\permadeath)
            EndIf
          EndIf
        Next
     EndIf
  
     ; Testen ob neuer Highscore
     score = PlayerGetHighScore(*Player)
  
     Protected new_entry.b = 0
     For i = 1 To 30
        If score > hscores(i,Game\NrOfPlayers)\punkte
           new_entry = i   ; neuer highscore eintrag!
           Break
        EndIf
     Next

     If new_entry > 0    ; neuer highscore
  
        highscore_entry(score, *Player)
        raus = 1

     Else
        Protected rod.s = generateRODstring(*Player\cause_of_death, *Player\cause_of_death_monster)
        something_changed = #True
        Repeat
           If Not ReadInput() : Continue : EndIf
           
           ; #PB_Key_Return
           If LabyKeyPressed(#PB_Key_Return)
              raus = 1
           EndIf
              
           If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
              MouseInput\LeftButton_wait_release = 1
              raus = 1
           EndIf
           
           If something_changed
              ClearScreen(0)
              laby_rahmen(0, #True)
              DrawPlayerStatus()
              ClipSprite(#SPRITE_TILESET_END, 1, 1, 335, 335)
              DisplayTransparentSprite(#SPRITE_TILESET_END, 16, 16)
              MyDrawText(183, 00, GetString("MESSAGE_0083"), RGB(255,255,255), 300, #ALIGN_CENTER)
              MyDrawText(183, 20, rod, RGB(255,255,255) , 300, #ALIGN_CENTER)
              end_screen()
           EndIf ; something_changed
        Until raus = 1
     EndIf
                   
  ; Saved by Reincarnation or Heartstone!
  Else
     LabyPlaySound(#SOUND_JINGLE)
     Protected reason$
      
     If spell_active(#SPELL_REINCARNATION)
       TerminateEnchantment(#SPELL_REINCARNATION)
       reason$ = GetString("SPELL_Reincarnation_name")
     Else
       RemoveInventoryItem(HeartStoneID)
       reason$ = GetString("ITEM_Heartstone_name")
     EndIf
  

     Repeat
       If Not ReadInput() : Continue : EndIf
      
        ; #PB_Key_Return
          If LabyKeyPressed(#PB_Key_Return) Or LabyKeyPressed(#PB_Key_Escape) Or LabyKeyPressed(#PB_Key_Space)
             raus = 1
          EndIf
           
          If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
             MouseInput\RightButton_wait_release = 1
             raus = 1
          EndIf
           
          If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
             MouseInput\LeftButton_wait_release = 1
             raus = 1
          EndIf

          If something_changed
             ClearScreen(0)
             draw_plain_frame()

             DisplayTransparentSprite(#SPRITE_BG_LORE,16,16)  

             MyDrawText(320, 100, GetString("MESSAGE_0083"), RGB(255,0,0), 0, #ALIGN_CENTER) 
  
             MyDrawText(320, 130, reason$, RGB(0,255,0), 0, #ALIGN_CENTER) 
             MyDrawText(320, 160, GetString("MESSAGE_0176"), RGB(0,255,0), 0, #ALIGN_CENTER) 
              
             end_screen()
          EndIf
     Until raus = 1
        
     message("MESSAGE_0083",#COLOR_RED)
     message("MESSAGE_0176",#COLOR_GREEN)

     ;Regain all lifepoints and end turn
     *Player\Lifepoints = PlayerGetMaxLife(*Player)
     If *Player\Lifepoints < 1
       *Player\Lifepoints = 1
     EndIf
     *Player\EndTurn = #True
  EndIf
  something_changed = #True
      
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 122
; FirstLine = 112
; Folding = -
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
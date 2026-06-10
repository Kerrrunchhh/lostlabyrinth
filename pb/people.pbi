;
; ------------------------------------------------------------
;
;   people.pbi
;   This file contains code for handling NPC interaction
;   throughout the game
;
; ------------------------------------------------------------
;


Procedure lehrer(welcher)
  
  Protected kosten.w, i.w
  Protected sel.w = 1
  Protected raus.w = 0
  Protected lernen.b = 0
  Protected over_yes.b = #False
  Protected over_no.b = #False
  Protected temp_color_1.l , temp_color_2.l
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  Protected *Tile.laby_tile = GetTile(*CurrentPlayer\character_x, *CurrentPlayer\character_y, *Level)
  
  
  something_changed = #True
  
  Protected factor.i = 30
  ;Figure out the price
  Select (welcher)
    Case 1: kosten = *CurrentPlayer\luck_Score
    Case 2: kosten = *CurrentPlayer\attack
    Case 3: kosten = *CurrentPlayer\dexterity
    Case 4: kosten = *CurrentPlayer\strength
    Case 5: kosten = *CurrentPlayer\maxlifepoints / *CurrentPlayer\lifegain
    Case 6: factor = 5 : kosten = *CurrentPlayer\maxspeed
    Case 7: kosten = *CurrentPlayer\perception
    Case 8: kosten = *CurrentPlayer\maxmana / Max(1, *CurrentPlayer\managain)
    Case 9: kosten = *CurrentPlayer\power_score
    Case 10: factor = 50 : kosten = *CurrentPlayer\circle
  EndSelect
  
  If kosten < 1
    kosten = 1
  EndIf
  
  kosten = kosten * factor

  ;Haggle reduces cost by 25%
  If *CurrentPlayer\SkillsKnown[#SKILL_FEILSCHEN]
    kosten = kosten * 0.75
  EndIf
  
  If *Tile\stat2 & (1 << *CurrentPlayer\PlayerID) = #False
    
    Repeat
      If Not ReadInput() : Continue : EndIf
      
      ; #PB_Key_Down
      If LabyKeyPressed(#PB_Key_Down)
        sel = 2
      EndIf
      
      ; #PB_Key_Up
      If LabyKeyPressed(#PB_Key_Up)
        sel = 1
      EndIf
      
      ; #PB_Key_Escape
      If LabyKeyPressed(#PB_Key_Escape)
        raus = 1
      EndIf
      
      ; #PB_Key_Return
      If LabyKeyPressed(#PB_Key_Return)
        raus = 1
        If sel = 1
          lernen = 1
        Else
          lernen = 0
        EndIf
      EndIf
      
      If MouseInput\x > 90 And MouseInput\x < 190 And MouseInput\y > 200 And MouseInput\y < 220
        over_yes = 1
        If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
          MouseInput\LeftButton_wait_release = 1
          raus = 1
          lernen = 1
        EndIf
      Else
        over_yes = 0
      EndIf
      
      If MouseInput\x > 90 And MouseInput\x < 190 And MouseInput\y > 220 And MouseInput\y < 240
        over_no = 1
        If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
          MouseInput\LeftButton_wait_release = 1
          raus = 1
          lernen = 0
        EndIf
      Else
        over_no = 0
      EndIf
      
      If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
        MouseInput\RightButton_wait_release = 1
        raus = 1
      EndIf
      
      If something_changed
        ClearScreen(0)
        
        ; Rahmen zeichnen
        draw_plain_frame(-1)
        MyDrawText(190,25,GetString("TRAINER_"+Str(welcher)),RGB(255,255,255))
        
        
        MyDrawText(100,100,GetString("MESSAGE_0213") + Str(kosten),RGB(255,255,255))
        Select (welcher)
          Case 1: 
            MyDrawText(100,125,GetString("MESSAGE_0216") + "  " + Str(*CurrentPlayer\luck_Score),RGB(255,255,255))
          Case 2: 
            MyDrawText(100,125,GetString("MESSAGE_0216") + "  " + Str(*CurrentPlayer\attack),RGB(255,255,255))
          Case 3: 
            MyDrawText(100,125,GetString("MESSAGE_0216") + "  " + Str(*CurrentPlayer\dexterity),RGB(255,255,255))
          Case 4: 
            MyDrawText(100,125,GetString("MESSAGE_0216") + "  " + Str(*CurrentPlayer\strength),RGB(255,255,255))
          Case 5: 
            MyDrawText(100,125,GetString("MESSAGE_0216") + "  " + Str(*CurrentPlayer\maxlifepoints),RGB(255,255,255))
          Case 6: 
            MyDrawText(100,125,GetString("MESSAGE_0216") + "  " + Str(*CurrentPlayer\maxspeed),RGB(255,255,255))
          Case 7: 
            MyDrawText(100,125,GetString("MESSAGE_0216") + "  " + Str(*CurrentPlayer\perception),RGB(255,255,255))
          Case 8: 
            MyDrawText(100,125,GetString("MESSAGE_0216") + "  " + Str(*CurrentPlayer\maxmana),RGB(255,255,255))
          Case 9: 
            MyDrawText(100,125,GetString("MESSAGE_0216") + "  " + Str(*CurrentPlayer\power_score),RGB(255,255,255))
          Case 10: 
            MyDrawText(100,125,GetString("MESSAGE_0216") + "  " + Str(*CurrentPlayer\circle),RGB(255,255,255))
        EndSelect
        
        ;Gold
        MyDrawText(100,150,GetString("MESSAGE_0883") + Str(GetPlayerGold(*CurrentPlayer)),RGB(255,255,255))
        
        ;Draw selection
        temp_color_1 = RGB(255,255,255)
        temp_color_2 = RGB(255,255,255)
        If sel = 1
          temp_color_1 = RGB(1,255,1)
        Else
          temp_color_2 = RGB(1,255,1)
        EndIf
        If over_yes
          temp_color_1 = RGB(1,1,255)
        EndIf
        If over_no
          temp_color_2 = RGB(1,1,255)
        EndIf
        MyDrawText(100,200,GetString("MESSAGE_0214"),temp_color_1)
        MyDrawText(100,220,GetString("MESSAGE_0416"),temp_color_2)
        
        end_screen()
      EndIf ; something_changed
      
    Until raus = 1
    
    ;Want to learn something?
    If lernen = 1
      If GetPlayerGold(*CurrentPlayer) >= kosten
        
        ;Normally you only get 1 point from trainers
        Protected Points.b = 1
        
        ;But the Fast learner skill gives you twice the benefit from trainers!
        If *CurrentPlayer\SkillsKnown[#SKILL_FAST_LEARNER]
          Points = 2
        EndIf 

        GenerateStatchecksum(*CurrentPlayer, #False) ;check stats against manipulation

        ;Increase stat if possible
        For i = 1 To Points
          Protected success.b = #False
          
          Select (welcher)
              
              ;Luck
            Case 1
              If *CurrentPlayer\luck_score < *CurrentPlayer\LuckLimit
                success = #True
                *CurrentPlayer\luck_score + 1
              EndIf
              
              ;Attack
            Case 2
              *CurrentPlayer\attack + 1
              success = #True
              
              ;Dexterity
            Case 3
              If *CurrentPlayer\Dexterity < *CurrentPlayer\DexterityLimit
                success = #True
                *CurrentPlayer\dexterity + 1
              EndIf
              
              ;Strength
            Case 4
              If *CurrentPlayer\Strength < *CurrentPlayer\StrengthLimit
                success = #True
                *CurrentPlayer\Strength + 1
              EndIf
              
              ;Life
            Case 5
              If *CurrentPlayer\MaxLifepoints < *CurrentPlayer\LifeLimit
                *CurrentPlayer\maxlifepoints = Min(*CurrentPlayer\maxlifepoints + 3, *CurrentPlayer\LifeLimit)
                *CurrentPlayer\Lifepoints = Min(*CurrentPlayer\Lifepoints + 3, *CurrentPlayer\maxlifepoints)
                success = #True
              EndIf
              
              ;Speed
            Case 6 
              If *CurrentPlayer\maxspeed < *CurrentPlayer\SpeedLimit
                ;*CurrentPlayer\speed + 1
                *CurrentPlayer\maxspeed + 1
                success = #True
              EndIf
              
              ;Perception
            Case 7
              If *CurrentPlayer\Perception < *CurrentPlayer\PerceptionLimit
                *CurrentPlayer\perception + 1
                success = #True
              EndIf
              
              ;Mana
            Case 8
              If *CurrentPlayer\MaxMana < *CurrentPlayer\ManaLimit And Not *CurrentPlayer\SkillsKnown[#SKILL_NO_MAGIC]
                *CurrentPlayer\maxMana = Min(*CurrentPlayer\maxMana + 3, *CurrentPlayer\ManaLimit)
                *CurrentPlayer\mana = Min(*CurrentPlayer\mana + 3, *CurrentPlayer\maxMana)
                success = #True
                UpdateQuickbarSpells(*CurrentPlayer) ;grey or not
              EndIf
              
              ;Power
            Case 9
              If *CurrentPlayer\Power_score < *CurrentPlayer\PowerLimit And Not *CurrentPlayer\SkillsKnown[#SKILL_NO_MAGIC]
                *CurrentPlayer\power_score + 1
                success = #True
              EndIf
              
              ;Spell Circle
            Case 10
              If *CurrentPlayer\Circle < 15 And Not *CurrentPlayer\SkillsKnown[#SKILL_NO_MAGIC]
                *CurrentPlayer\circle + 1
                success = #True
              EndIf
              
          EndSelect
          
          ;Was the training successfull? (only if we are allowed to learn more of this)
          If success
            GenerateStatchecksum(*CurrentPlayer, #True) ;set new checksum after legal stat change
            PlayerLoseGold(*CurrentPlayer, kosten)
            *Tile\stat2 | (1 << *CurrentPlayer\PlayerID)
            message("MESSAGE_0217", #COLOR_PURPLE)
            
            ;Play levelup LabyPlaySound
            LabyPlaySound(#SOUND_LEVELUP)
          Else
            message("MESSAGE_1056", #COLOR_RED)
          EndIf
          
          ;Wait a short while
          LabyDelay(750)
        Next
        
      Else
        message("MESSAGE_0215", #COLOR_YELLOW)
        raus = 1
      EndIf
    EndIf
    
  Else ; only_once
    message("MESSAGE_0232",#COLOR_WHITE)
  EndIf
  
  ;End turn
  *CurrentPlayer\EndTurn = #True
  
EndProcedure

; --------------------------------------------------------------------------------------------

Procedure gefaehrte(welcher)
  
  Protected sel.w = 1
  Protected raus.w = 0
  Protected anstellen.w = 0
  Protected over_yes.b, over_no.b
  Protected yy.w, cc.w, kosten.w
  Protected temp_color_1.l, temp_color_2.l
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ; #PB_Key_Down
    If LabyKeyPressed(#PB_Key_Down)
      sel = 2
    EndIf
    
    ; #PB_Key_Up
    If LabyKeyPressed(#PB_Key_Up)
      sel = 1
    EndIf
    
    ; #PB_Key_Return
    If LabyKeyPressed(#PB_Key_Return)
      raus = 1
      If sel = 1
        anstellen = 1
      Else
        anstellen = 0
      EndIf
    EndIf
    
    If MouseInput\x > #POS_TAVERN_YES_X And MouseInput\x < #POS_TAVERN_YES_X + 60 And MouseInput\y > #POS_TAVERN_YES_Y And MouseInput\y < #POS_TAVERN_YES_Y + 20
      over_yes = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        anstellen = 1
        raus = 1
      EndIf
    Else
      over_yes = 0
    EndIf
    
    If MouseInput\x > #POS_TAVERN_YES_X And MouseInput\x < #POS_TAVERN_YES_X + 60 And MouseInput\y > #POS_TAVERN_YES_Y+20 And MouseInput\y < #POS_TAVERN_YES_Y + 40
      over_no = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        anstellen = 0
        raus = 1
      EndIf
    Else
      over_no = 0
    EndIf
    
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      MouseInput\RightButton_wait_release = 1
      raus = 1
    EndIf
    
    If something_changed = 1
      ClearScreen(RGB(0,0,0))
      
      draw_plain_frame(-1)
      
      yy = 65
      
      MyDrawText(190,yy,GetString("MESSAGE_0273"),RGB(255,255,255))
      yy = yy + 15
      MyDrawText(190,yy,GetString("MESSAGE_0274"),RGB(255,255,255))
      
      Select (welcher)
        Case 1:  cc = #CREATURE_COMPANION1 ; warrior 1
          kosten = 200
        Case 2:  cc = #CREATURE_COMPANION2
          kosten = 20
        Case 3:  cc = #CREATURE_COMPANION3 ; thief 1
          kosten = 200
        Case 4:  cc = #CREATURE_COMPANION4 ; warrior 2
          kosten = 300
        Case 5:  cc = #CREATURE_COMPANION5 ; thief 2
          kosten = 300
        Case 6:  cc = #CREATURE_COMPANION6
          kosten = 40
        Case 7:  cc = #CREATURE_COMPANION7
          kosten = 45
        Case 8:  cc = #CREATURE_COMPANION8 ; warrior 3 
          kosten = 400
        Case 9:  cc = #CREATURE_COMPANION9; thief 1
          kosten = 400
        Case 10: cc = #CREATURE_COMPANION10
          kosten = 80
      EndSelect
      
      If *CurrentPlayer\SkillsKnown[#SKILL_FEILSCHEN]
        kosten = kosten * 0.75
      EndIf
      
      yy = yy + 25
      MyDrawText(100,yy,GetString("MESSAGE_0276"),RGB(255,255,255))
      yy = yy + 15
      MyDrawText(100,yy,GetString("PLAYER_STAT_4") + "  " + Str(creature(cc)\LifePoints),RGB(255,255,255))
      yy = yy + 15
      MyDrawText(100,yy,GetString("PLAYER_STAT_1") + "  " + Str(creature(cc)\Attack),RGB(255,255,255))
      yy = yy + 15
      MyDrawText(100,yy,GetString("PLAYER_STAT_5") + "  " + Str(creature(cc)\Speed),RGB(255,255,255))
      yy = yy + 15
      MyDrawText(100,yy,GetString("PLAYER_STAT_3") + "  " + Str(creature(cc)\Strength),RGB(255,255,255))
      yy = yy + 15
      MyDrawText(100,yy,GetString("PLAYER_STAT_2") + "  " + Str(creature(cc)\Dexterity),RGB(255,255,255))
      yy = yy + 15
      MyDrawText(100,yy,GetString("PLAYER_STAT_6") + "  " + Str(creature(cc)\Perception),RGB(255,255,255))
      yy = yy + 15
      MyDrawText(100,yy,GetString("PLAYER_STAT_7") + "  " + Str(creature(cc)\Luck),RGB(255,255,255))
      yy = yy + 15
      MyDrawText(100,yy,GetString("MESSAGE_0101") + "  " + Str(kosten),RGB(255,255,255))
      
      yy = yy + 35
      MyDrawText(100,yy,GetString("MESSAGE_0883") + Str(GetPlayerGold(*CurrentPlayer)),RGB(255,255,255))
      
      temp_color_1 = RGB(255,255,255)
      temp_color_2 = RGB(255,255,255)
      If sel = 1
        temp_color_1 = RGB(1,255,1)
      Else
        temp_color_2 = RGB(1,255,1)
      EndIf
      If over_yes
        temp_color_1 = RGB(1,1,255)
      EndIf
      If over_no
        temp_color_2 = RGB(1,1,255)
      EndIf
      MyDrawText(#POS_TAVERN_YES_X,#POS_TAVERN_YES_Y,GetString("MESSAGE_0277"),temp_color_1)
      MyDrawText(#POS_TAVERN_YES_X,#POS_TAVERN_YES_Y+20,GetString("MESSAGE_0278"),temp_color_2)
      
      
      end_screen()
    EndIf ; something_changed
    
  Until raus = 1
  
  If anstellen = 1
    If GetPlayerGold(*CurrentPlayer) >= kosten
      Protected *Creature.character_data
      
      PlayerLoseGold(*CurrentPlayer, kosten)
      *Creature = SummonCreature(*CurrentPlayer, cc, 0)
      
      ;Remove dummy tile
      ClearTile(*CurrentPlayer\character_x,*CurrentPlayer\character_y, PlayerGetInLevel(*CurrentPlayer)) 
      
      ;Teleport our new creature to our location
      *Creature\character_x = *CurrentPlayer\character_x + 1
      *Creature\character_y = *CurrentPlayer\character_y + 1
      
      message("MESSAGE_0280",#COLOR_WHITE)
    Else
      message("MESSAGE_0215",#COLOR_YELLOW)
    EndIf
  EndIf
  
  *CurrentPlayer\EndTurn = #True
  
EndProcedure

; --------------------------------------------------------------------------------------------

Procedure DoGamblerScreen( NpcGold.l )

  Protected sel.w, ExitScreen.b, GambleDice.b, GambleCards.b
  Protected OverExit.b, OverDiceGamble.b, OverCardGamble.b
  
  LabyPlayMusic(#MUSIC_GAMBLE)
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ; #PB_Key_Down
    If LabyKeyPressed(#PB_Key_Down) Or MouseInput\z < 0
      sel = sel + 1
      If sel > 3
        sel = 3
      EndIf
    EndIf
    
    ; #PB_Key_Up
    If LabyKeyPressed(#PB_Key_Up) Or MouseInput\z > 0
      sel = sel - 1
      If sel < 1
        sel = 1
      EndIf
    EndIf
    
    ; #PB_Key_Escape
    If LabyKeyPressed(#PB_Key_Escape)
      ExitScreen = #True
    EndIf
    
    ; #PB_Key_Return
    If LabyKeyPressed(#PB_Key_Return)
      Select(sel)
        Case 1
          GambleDice = #True
        Case 2
          GambleCards = #True
        Case 3
          ExitScreen = #True
      EndSelect
    EndIf
    
    If MouseInput\x > 40 And MouseInput\x < 600 And MouseInput\y > 120 And MouseInput\y < 140
      OverDiceGamble = #True
      If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
        MouseInput\LeftButton_wait_release = #True
        GambleDice = #True
      EndIf
    Else
      OverDiceGamble = #False
    EndIf
    
    If MouseInput\x > 40 And MouseInput\x < 600 And MouseInput\y > 140 And MouseInput\y < 160
      OverCardGamble = #True
      If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
        MouseInput\LeftButton_wait_release = #True
        GambleCards = #True
      EndIf
    Else
      OverCardGamble = #False
    EndIf
    
    If MouseInput\x > 40 And MouseInput\x < 600 And MouseInput\y > 160 And MouseInput\y < 180
      OverExit = #True
      If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
        MouseInput\LeftButton_wait_release = #True
        ExitScreen = #True
      EndIf
    Else
      OverExit = #False
    EndIf
    
    
    If something_changed  
      Protected temp_color_1 = RGB(255,255,255)
      Protected temp_color_2 = RGB(255,255,255)
      Protected temp_color_3 = RGB(255,255,255)
      Protected temp_color_4 = RGB(255,255,255)
      
      ;Clear screen
      ClearScreen(0)
      draw_plain_frame(-1)
      
      
      MyDrawText(190, 65,GetString("MESSAGE_0338"),RGB(255,255,255))
      MyDrawText(190, 80,GetString("MESSAGE_0139"),RGB(255,255,255))
      
      DrawTile(0, #FIELD_GAMBLER, 0, 0, 50+64, 70+64)
      
      ;Draw some gambling icons
      ClipSprite(#SPRITE_TILESET_FX, 3*32, 15*32, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_FX, 400, 100)
      ClipSprite(#SPRITE_TILESET_FX, 4*32, 15*32, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_FX, 415, 105)
      ClipSprite(#SPRITE_TILESET_FX, 5*32, 16*32, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_FX, 400, 132)
      ClipSprite(#SPRITE_TILESET_FX, 1*32, 16*32, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_FX, 415, 137)
      
      
      Select(sel)
        Case 1: temp_color_1 = RGB(1,255,1)
        Case 2: temp_color_2 = RGB(1,255,1)
        Case 3: temp_color_3 = RGB(1,255,1)
        Case 4: temp_color_4 = RGB(1,255,1)
      EndSelect
      
      ; Dice Gambling
      If OverDiceGamble
        temp_color_1 = RGB(1,1,255)  ; blue
      EndIf
      
      ; Card gambling
      If OverCardGamble
        temp_color_2 = RGB(1,1,255)  ; blue
      EndIf
      
      ; Exit
      If OverExit
        temp_color_3 = RGB(1,1,255) ; blue
      EndIf
      
      MyDrawText(40, 120, GetString("MESSAGE_0140"), temp_color_1)
      MyDrawText(40, 140, GetString("MESSAGE_0141"), temp_color_2)
      MyDrawText(40, 160, GetString("MESSAGE_0142"), temp_color_3)
      
      end_screen()
    EndIf
    
  Until ExitScreen Or GambleCards Or GambleDice
  
  ;Card gambling?
  If GambleCards
    NpcGold = DoCardGamblingScreen(NpcGold)
  EndIf
  
  ;Dice gambling?
  If GambleDice
    NpcGold = DoDiceGamblingScreen(NpcGold)
  EndIf
  
  ;End turn
  *CurrentPlayer\EndTurn = #True
  
  ;Restore dungeon music
  LabyPlayMusic(PlayerGetInLevel(*CurrentPlayer)\Music)
  
  ProcedureReturn NpcGold
  
EndProcedure


Procedure helpful_wizard()
  
  Protected over_killmonsters.b, over_removetraps.b, over_openall.b, over_heal.b
  Protected yy.w, temp_color_1.l, temp_color_2.l, temp_color_3.l, temp_color_4.l
  Protected sel.w = 1
  Protected raus.b = 0
  Protected kill.w = 0
  Protected traps.w = 0
  Protected open.w = 0
  Protected heal.w = 0
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ; #PB_Key_Down
    If LabyKeyPressed(#PB_Key_Down)
      sel = sel + 1
      If sel > 4
        sel = 4
      EndIf
    EndIf
    
    ; #PB_Key_Up
    If LabyKeyPressed(#PB_Key_Up)
      sel = sel - 1
      If sel < 1
        sel = 1
      EndIf
    EndIf
    
    ; #PB_Key_Escape
    If LabyKeyPressed(#PB_Key_Escape)
      raus = 1
    EndIf
    
    ; #PB_Key_Return
    If LabyKeyPressed(#PB_Key_Return)
      raus = 1
      Select(sel)
        Case 1
          kill = 1
        Case 2
          traps = 1
        Case 3
          open = 1
        Case 4
          heal = 1
      EndSelect
    EndIf
    
    If MouseInput\x > 40 And MouseInput\x < 600 And MouseInput\y > 120 And MouseInput\y < 140
      over_killmonsters = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        raus = 1
        kill = 1
      EndIf
    Else
      over_killmonsters = 0
    EndIf
    
    If MouseInput\x > 40 And MouseInput\x < 600 And MouseInput\y > 140 And MouseInput\y < 160
      over_removetraps = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        raus = 1
        traps = 1
      EndIf
    Else
      over_removetraps = 0
    EndIf
    
    If MouseInput\x > 40 And MouseInput\x < 600 And MouseInput\y > 160 And MouseInput\y < 180
      over_openall = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        raus = 1
        open = 1
      EndIf
    Else
      over_openall = 0
    EndIf
    
    If MouseInput\x > 40 And MouseInput\x < 600 And MouseInput\y > 180 And MouseInput\y < 200
      over_heal = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        raus = 1
        heal = 1
      EndIf
    Else
      over_heal = 0
    EndIf
    
    If something_changed = 1
      ClearScreen(RGB(0,0,0))
      
      ; Rahmen zeichnen
      draw_plain_frame(-1)
      
      yy = 65
      
      MyDrawText(190,yy,GetString("MESSAGE_0338"),RGB(255,255,255))
      yy = yy + 15
      MyDrawText(190,yy,GetString("MESSAGE_0339"),RGB(255,255,255))
      
      ClipSprite(#SPRITE_TILESET_LABYRINTH, 9*32, 12*32, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, 50, 70)

      temp_color_1 = RGB(255,255,255)
      temp_color_2 = RGB(255,255,255)
      temp_color_3 = RGB(255,255,255)
      temp_color_4 = RGB(255,255,255)

      Select(sel)
        Case 1: temp_color_1 = RGB(1,255,1)
        Case 2: temp_color_2 = RGB(1,255,1)
        Case 3: temp_color_3 = RGB(1,255,1)
        Case 4: temp_color_4 = RGB(1,255,1)
      EndSelect

      ; Kill Monsters
      If over_killmonsters
        temp_color_1 = RGB(1,1,255)  ; blue
      EndIf
      
      ; Remove traps
      If over_removetraps
        temp_color_2 = RGB(1,1,255)  ; blue
      EndIf
      
      ; Open all
      If over_openall
        temp_color_3 = RGB(1,1,255) ; blue
      EndIf
      
      ; Heal
      If over_heal
        temp_color_4 = RGB(1,1,255)  ; blue
      EndIf
      MyDrawText(40,120,GetString("MESSAGE_0340"),temp_color_1)
      MyDrawText(40,140,GetString("MESSAGE_0341"),temp_color_2)
      MyDrawText(40,160,GetString("MESSAGE_0342"),temp_color_3)
      MyDrawText(40,180,GetString("MESSAGE_0343"),temp_color_4)
      
      end_screen()
    EndIf ; something_changed
    
  Until raus = 1
  
  Protected i.w, j.w, tile.w, x.w, y.w
  If traps = 1
    ClearTile(*CurrentPlayer\character_x,*CurrentPlayer\character_y, *Level) 
    For i = 1 To *Level\Size
      For j = 1 To *Level\Size
        tile = GetTileForeground(i, j, *Level)
        If fields(tile)\IsTrap
          ClearTile(i, j, *Level)
        EndIf
      Next
    Next
    message("MESSAGE_1046",#COLOR_WHITE)
  ElseIf kill = 1
    ClearTile(*CurrentPlayer\character_x,*CurrentPlayer\character_y, *Level) 
    For x = 0 To *Level\Size
      For y = 0 To *Level\Size
        RemoveMonster(x, y, *Level )
      Next
    Next
    message("MESSAGE_1047",#COLOR_WHITE)
  ElseIf open = 1
    ClearTile(*CurrentPlayer\character_x, *CurrentPlayer\character_y, *Level) 
    For i = 1 To *Level\Size
      For j = 1 To *Level\Size
        If GetTileForeground(i,j, *Level) = #FIELD_GREENCHEST1
          SetTile(i,j,*Level, *Level\FloorType, #FIELD_GREENCHEST2)
        EndIf
        If GetTileForeground(i,j, *Level) = #FIELD_DOOR2
          SetTile(i,j,*Level, *Level\FloorType, #FIELD_DOOR1)
        EndIf
      Next
    Next
    message("MESSAGE_1048",#COLOR_WHITE)
  ElseIf heal = 1
    ClearTile(*CurrentPlayer\character_x, *CurrentPlayer\character_y, *Level) 
    *CurrentPlayer\lifepoints = PlayerGetMaxLife(*CurrentPlayer)
    *CurrentPlayer\mana = PlayerGetMaxMana(*CurrentPlayer)
    PlayerRemoveCurse(*CurrentPlayer)
    *CurrentPlayer\poison = 0
    *CurrentPlayer\krankheit = 0
    *CurrentPlayer\krankheitdauer = 0
    UpdateQuickbarSpells(*CurrentPlayer) ;grey or nothing
    GenerateEffectList(*CurrentPlayer)
    message("MESSAGE_0046",#COLOR_WHITE)
  EndIf
  
  message("MESSAGE_0344",#COLOR_WHITE)
  
  ;End turn
  *CurrentPlayer\EndTurn = #True
  
EndProcedure



Procedure magic_lamp()
  
  Protected raus.b, i.w , j.w
  Protected sel.b = 0,msel.b = 0
  Protected GoodResult.b
  Protected wishNumber.w
  Protected temp_color.l
  
  ;Ready wishes
  #NUMBER_OF_WISHES = 7
  Dim selected_wish.b(#NUMBER_OF_WISHES)
  
  ;Determine if this is to be a good effect or not (45% chance +4% per point of luck)
  Protected chance.w = 45 + PlayerGetLuck(*CurrentPlayer)*4
  Protected roll.w = get_chance(#CHANCE_PERCENT)
  If chance > roll
    GoodResult = #True
  Else
    GoodResult = #False
  EndIf
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ; #PB_Key_Down
    If LabyKeyPressed(#PB_Key_Down)
      sel = Limit(sel + 1, 0, #NUMBER_OF_WISHES)
    EndIf
    
    ; #PB_Key_Up
    If LabyKeyPressed(#PB_Key_Up)
      sel = Limit(sel - 1, 0, #NUMBER_OF_WISHES)
    EndIf
    
    ; #PB_Key_Escape
    If LabyKeyPressed(#PB_Key_Escape)
      raus = 1
    EndIf
    
    ; #PB_Key_Return
    If LabyKeyPressed(#PB_Key_Return)
      raus = 1
      selected_wish(sel) = #True
    EndIf
    
    For wishNumber = 0 To #NUMBER_OF_WISHES
      If MouseInput\x > 40 And MouseInput\x < 600 And MouseInput\y > 120+wishNumber*20 And MouseInput\y < 140+wishNumber*20
        msel = wishNumber
        If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
          MouseInput\LeftButton_wait_release = #True
          selected_wish(msel) = #True
          raus = 1
        EndIf
      EndIf
    Next
    
    
    If something_changed
      Protected yy.w = 65
      
      ClearScreen(RGB(0,0,0))
      
      draw_plain_frame(-1)
      
      ;Djinni icon
      ClipSprite(#SPRITE_TILESET_FX, 32*2, 32*14, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_FX, 80, yy)
      
      MyDrawText(120,yy,GetString("MESSAGE_0989"),RGB(255,255,0))
      yy = yy + 15
      MyDrawText(120,yy,GetString("MESSAGE_0990"),RGB(255,255,0))
      yy = yy + 15
      MyDrawText(120,yy,GetString("MESSAGE_1000"),RGB(255,255,0))
      
      ;Display all the wishes
      For wishNumber = 0 To #NUMBER_OF_WISHES
        
        temp_color = RGB(255,255,255)  ;white
        If wishNumber = msel
          temp_color = RGB(1,1,255) ; blue
        EndIf
        
        If wishNumber = sel
          temp_color = RGB(1,255,1)      ;green
        Else
        EndIf
        
        MyDrawText(40,120+wishNumber*20,GetString("WISH_"+Str(wishNumber)),temp_color)
      Next 
      
      end_screen()
    EndIf ; something_changed
    
  Until raus = 1
  
  ;First make the djinni disappear
  LabyPlaySound(#SOUND_GENIE)
  
  ;Display the genie
  laby_screen(#False)
  ClipSprite(#SPRITE_TILESET_FX, 32*2, 32*14, 32, 32)
  DisplayTransparentSprite(#SPRITE_TILESET_FX, 160, 160+32)
  EndScreenDelay(1000)
  
  ;Unsummon the genie
  For j = 0 To 4
    For i = 1 To 4
      RenderScene()
      ClipSprite(#SPRITE_TILESET_FX, 32*2, 32*14, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_FX, 160, 160+32)
      ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40-40, 120, 39, 39)
      DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 160, 160+32)
      EndScreenDelay()
    Next
  Next
  
  ;These variables are used in some of the wishes
  Protected x.w = *CurrentPlayer\character_x
  Protected y.w = *CurrentPlayer\character_y
  Protected monsterID.w
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  
  ;Wish genie to be free!
  If selected_wish(6)
    
    ;Spawn magic lamp item
    If GoodResult
      TileSetItem( x, y, PlayerGetInLevel(*CurrentPlayer), SpawnItem(#OBJECT_WUNDERLAMPE) )
      
      ;Attack!
    Else
      ;Place walls!
      For i = 1 To 5
        SetTile(x+i-3,y-1,*Level,#FIELD_WALL3,1)
        RemoveMonster(x+i-3,y-1, *Level)
        SetTile(x-2,y+i-2,*Level,#FIELD_WALL3,1)
        RemoveMonster(x-2,y+i-2, *Level)
        SetTile(x+2,y+i-2,*Level,#FIELD_WALL3,1)
        RemoveMonster(x+2,y+i-2, *Level)
        SetTile(x+i-3,y+4,*Level,#FIELD_WALL3,1)
        RemoveMonster(x+i-3,y+4, *Level)
      Next
      los_matrix(-1,-1);reset los after placing walls
      ;Spawn djinni
      monsterID = GetMonsterIDByName("monsters/djinn/")
      Protected roomindex = GetTileStat1(x, y, *Level)
      SpawnMonster(x, y+2, *Level, monsterID, Max(monster(monsterID)\life, *Level\DungeonLevel*4), #MONSTERSTATUS_ALERT, 0, roomindex,#True)
    EndIf
  EndIf
  
  ;Full mana and life
  If selected_wish(0)
    
    ;Refill mana and life (and remove curses, poison and disease!)
    If GoodResult
      PlayerRemoveCurse(*CurrentPlayer)
      *CurrentPlayer\krankheit = 0
      *CurrentPlayer\krankheitdauer = 0
      *CurrentPlayer\poison = 0
      *CurrentPlayer\Durst = 0
      *CurrentPlayer\Hunger = 0
      *CurrentPlayer\Lifepoints = PlayerGetMaxLife(*CurrentPlayer)
      *CurrentPlayer\Mana = PlayerGetMaxMana(*CurrentPlayer)
      UpdateQuickbarSpells(*CurrentPlayer) ;grey or not
      ;Bad curse
    Else
      PlayerAddCurse(*CurrentPlayer, #CURSE_VEXX, Max(40, *Level\DungeonLevel))
    EndIf
  EndIf
  
  ;Wish for gold and valuables!
  If selected_wish(1)
    
    ;Fill room with gold
    If GoodResult
      For i = -2 To 3
        For j = -1 To 4
          If TileIsEmpty(i+x,j+y+1, *Level)
            SetTile(i+x,j+y+1,*Level, 0, #FIELD_GOLD)
          EndIf
        Next
      Next
      
      ;Spawn "valuable" monsters!
    Else
      ;First remove the statues
      ClearTile(x+1,y,*Level,#True)
      ClearTile(x-1,y,*Level,#True)
      ClearTile(x+1,y+1,*Level,#True)
      ClearTile(x-1,y+1,*Level,#True)
      
      ;Surround player with the monsters
      For i = -2 To 3
        For j = -1 To 4
          If i = 0 And j = 0: Continue : EndIf
          Select MyRand(#CHANCE_MONSTERSPAWN,5)
            Case 0
              monsterID = GetMonsterIDByName("monsters/goldendragon/")
              If Not FindMapElement(Game\ExtinctMonsters(), "monsters/goldendragon/")
                SpawnMonster(i+x, j+y, *Level, monsterID, monster(monsterID)\life, 0,0,0,#False)
              EndIf
            Case 1
              monsterID = GetMonsterIDByName("monsters/crystalgolem/")
              SpawnMonster(i+x, j+y, *Level, monsterID, monster(monsterID)\life, 0,0,0,#False)
            Case 2
              If Not FindMapElement(Game\ExtinctMonsters(), "monsters/mimic/")
                SetTile(i+x, j+y,*Level,*Level\FloorType, #FIELD_MIMIC)
              EndIf
            Case 3
              SetTile(i+x, j+y,*Level,*Level\FloorType, #FIELD_GOLD)
            Case 4
              monsterID = GetMonsterIDByName("monsters/ambergolem/")
              SpawnMonster(i+x, j+y, *Level, monsterID, monster(monsterID)\life, 0,0,0,#False)
          EndSelect
        Next
      Next
    EndIf
    
  EndIf
  
  ;Wish more Experience
  If selected_wish(2)
    
    ;Gain 1 level!
    If GoodResult
      GivePlayerLevelUp(*CurrentPlayer)
      
      ;Fill room with random monsters!
    Else
      For i = -2 To 3
        For j = -1 To 4
          If i = 0 And j = 0 : Continue : EndIf
          monsterID = GenerateRandomMonster( *Level\DungeonLevel, #RANDOM_LAND_MONSTER )
          SpawnMonster(i+x, j+y, *Level, monsterID, monster(monsterID)\life, #MONSTERSTATUS_NORMAL,0,0,#False)
        Next
      Next
    EndIf
    
  EndIf
  
  ;I wish to be teleported to the next level
  If selected_wish(3)
    
    ;Send player to next level
    If GoodResult
      *CurrentPlayer\character_x = *Level\Exit\x
      *CurrentPlayer\character_y = *Level\Exit\y
      *CurrentPlayer\OldPosition\x = *Level\Exit\x
      *CurrentPlayer\OldPosition\y = *Level\Exit\y
      
    ;Fill room with pit traps!
    Else
      For i = -2 To 3
        For j = -1 To 4
          If i = 0 And j = 0 : Continue : EndIf
          SetTile(i+x, j+y,*Level, *Level\FloorType, #FIELD_TRAPDOOR2, MyRand(#RNG_MONSTER_DAMAGE,99), #False)
        Next
      Next
    EndIf
  EndIf
  
  ;Wish for all enemies are dead
  If selected_wish(4)
    
    ;Remove all existing monsters from the game (but only on this level)
    If GoodResult
      
      For x = 0 To *Level\Size
        For y = 0 To *Level\Size
          RemoveMonster(x, y, *Level )
        Next
      Next
      
      ;Replace all monsters with undead!
    Else
      
      ;Replace monsters with undead
      For x = 0 To *Level\Size
        For y = 0 To *Level\Size
          Protected *Monster.monster_type = GetTileMonster(x, y, *Level)
          
          ;Is there a monster here?
          If Not *Monster
            Continue
          EndIf
          
          ;Skip already undead
          If MonsterHasType( *Monster\number, #TYPE_UNDEAD )
            Continue
          EndIf
          
          ;Replace monster with random undead
          monsterID = GenerateRandomMonster( *Level\DungeonLevel, #RANDOM_UNDEAD_MONSTER )
          SpawnMonster(*Monster\x, *Monster\y, *Level, monsterID, monster(monsterID)\life)
          
        Next
      Next
      
    EndIf
    
  EndIf
  
  ;Wish for immortality (30 turns)
  If selected_wish(5)
    
    ;Magic immune and invincible in 40 rounds!
    If GoodResult
      new_active_spell(#SPELL_INVULNERABILITY, 1, 40, -1)  ;100% physical resistance
      new_active_spell(#SPELL_WARD_AGAINST_MAGIC, 20, 40, -1)      ;100% magic resistance
      
      ;Petrify!
    Else
      laby_screen()
      PetrifyPlayer(*CurrentPlayer)
    EndIf
    
  EndIf
  
  ;Wish number 7 = I wish nothing, so then we do nothing....
  If Not selected_wish(7)
    *CurrentPlayer\Statistics\WishesUsed + 1
  EndIf
  
  ;Free resources
  FreeArray(selected_wish())
  
EndProcedure



Procedure wounded_hero()

  Protected over_healingpotion.b, over_healothers.b, over_canthelp.b, over_herbs.b
  Protected yy.w, temp_color_1.l, temp_color_2.l, temp_color_3.l, temp_color_4.l
  Protected i.w
  Protected Success.b = #False
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  Protected OptionSelected.b
  Protected *Item.item_type
  
  Enumeration
    #WOUNDED_HERO_OPTION_HEALING_POTION
    #WOUNDED_HERO_OPTION_HEAL_OTHERS
    #WOUNDED_HERO_OPTION_HERBS
    #WOUNDED_HERO_OPTION_NONE
    #WOUNDED_HERO_MAX_OPTIONS = #PB_Compiler_EnumerationValue-1
  EndEnumeration
  
  LOG_DEBUG("max options: " + Str(#PB_Compiler_EnumerationValue-1))
  LOG_DEBUG("max options: " + Str(#WOUNDED_HERO_MAX_OPTIONS))
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ; #PB_Key_Down
    If LabyKeyPressed(#PB_Key_Down)
      If OptionSelected < #WOUNDED_HERO_MAX_OPTIONS
	OptionSelected + 1
      EndIf
    EndIf
    
    ; #PB_Key_Up
    If LabyKeyPressed(#PB_Key_Up)
      If OptionSelected > 0
	OptionSelected - 1
      EndIf
    EndIf
    
    ; #PB_Key_Escape
    If LabyKeyPressed(#PB_Key_Escape)
      OptionSelected = #WOUNDED_HERO_OPTION_NONE
      Break
    EndIf
    
    ; #PB_Key_Return
    If LabyKeyPressed(#PB_Key_Return)
      Break
    EndIf
    
    If MouseInput\x > 40 And MouseInput\x < 600 And MouseInput\y > 120 And MouseInput\y < 140
      over_healingpotion = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = #True
        OptionSelected = #WOUNDED_HERO_OPTION_HEALING_POTION
        Break
      EndIf
    Else
      over_healingpotion = 0
    EndIf
    
    If MouseInput\x > 40 And MouseInput\x < 600 And MouseInput\y > 140 And MouseInput\y < 160
      over_healothers = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = #True
        OptionSelected = #WOUNDED_HERO_OPTION_HEAL_OTHERS
        Break
      EndIf
    Else
      over_healothers = 0
    EndIf
    
    If MouseInput\x > 40 And MouseInput\x < 600 And MouseInput\y > 160 And MouseInput\y < 180
      over_herbs = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = #True
        OptionSelected = #WOUNDED_HERO_OPTION_HERBS
        Break
      EndIf
    Else
      over_herbs = 0
    EndIf
    
    If MouseInput\x > 40 And MouseInput\x < 600 And MouseInput\y > 180 And MouseInput\y < 200
      over_canthelp = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = #True
        OptionSelected = #WOUNDED_HERO_OPTION_NONE
        Break
      EndIf
    Else
      over_canthelp = 0
    EndIf
    
    If something_changed
      ClearScreen(0)
      
      draw_plain_frame(-1)
      
      yy = 65
      
      MyDrawText(190,yy,GetString("MESSAGE_0508"),RGB(255,255,255))
      yy = yy + 15
      MyDrawText(190,yy,GetString("MESSAGE_0509"),RGB(255,255,255))
      
      ;Draw the wounded hero icon
      ClipSprite(#SPRITE_TILESET_LABYRINTH, 2*32, 20*32, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, 50, 70)
      
      temp_color_1 = RGB(255,255,255)
      temp_color_2 = RGB(255,255,255)
      temp_color_3 = RGB(255,255,255)
      temp_color_4 = RGB(255,255,255)
      
      Select(OptionSelected)
        Case #WOUNDED_HERO_OPTION_HEALING_POTION
          temp_color_1 = RGB(1,255,1)
        Case #WOUNDED_HERO_OPTION_HEAL_OTHERS
          temp_color_2 = RGB(1,255,1)
        Case #WOUNDED_HERO_OPTION_HERBS
          temp_color_3 = RGB(1,255,1)
        Case #WOUNDED_HERO_OPTION_NONE
          temp_color_4 = RGB(1,255,1)
      EndSelect
      
      ; Healing Potion
      If over_healingpotion
        temp_color_1 = RGB(1,1,255)  ; blue
      EndIf
      
      ;use spell "Heal Others"
      If over_healothers
        temp_color_2 = RGB(1,1,255)  ; blue
      EndIf
      
      ;Healing Herbs
      If over_herbs
        temp_color_3 = RGB(1,1,255)  ; blue
      EndIf
      
      ;Cannot help you
      If over_canthelp
        temp_color_4 = RGB(1,1,255)  ; blue
      EndIf
      
      ;Draw each option
      MyDrawText(40, 120, GetString("MESSAGE_0510"), temp_color_1)
      MyDrawText(40, 140, GetString("MESSAGE_0511"), temp_color_2)
      MyDrawText(40, 160, GetString("MESSAGE_0507"), temp_color_3)
      MyDrawText(40, 180, GetString("MESSAGE_0512"), temp_color_4)
      
      end_screen()
    EndIf
    
  ForEver
  
  Select OptionSelected
      
      ;Cast heal others
    Case #WOUNDED_HERO_OPTION_HEAL_OTHERS
      If PlayerCanCastSpell(*CurrentPlayer, #SPELL_HEAL_OTHERS)
        If *CurrentPlayer\mana >= 2
          *CurrentPlayer\mana - 2
          LabyPlaySound(#SOUND_HOLY)
          Success = #True
        Else
          message("MESSAGE_0194",#COLOR_WHITE)   ;not enough mana!
        EndIf
      Else
        message("MESSAGE_0516",#COLOR_WHITE) ;cannot cast spell!
      EndIf
      
      ;Give any healing potion
    Case #WOUNDED_HERO_OPTION_HEALING_POTION    
      For i = 1 To *CurrentPlayer\MaxInventory 
        *Item = *CurrentPlayer\Inventory[i]
        
        ;Empty slot?
        If Not *Item
          Continue
        EndIf
        
        ;OK, there is an item here. But is it a healing potion?
        If item(*Item\ItemID)\type = #ITEMTYPE_POTION
          If item(*Item\ItemID)\attri1 = #SPELL_HEAL Or item(*Item\ItemID)\attri1 = #SPELL_TRUE_HEALING
            Success = #True
            RemoveInventoryItem(i)
            Break
          EndIf
        EndIf
        
      Next i
      
      ;Use the item?
      If Not Success
        message("MESSAGE_0517",#COLOR_WHITE)
      EndIf
      
      ;Give 5 herbs
    Case #WOUNDED_HERO_OPTION_HERBS
      For i = 1 To *CurrentPlayer\MaxInventory 
        *Item = *CurrentPlayer\Inventory[i]
        
        ;Empty slot?
        If Not *Item
          Continue
        EndIf
        
        ;OK, there is an item here. But is it a healing potion?
        If *Item\ItemID = #OBJECT_KRAEUTER And *Item\Amount >= 5
          Success = #True
          RemoveInventoryItem(i)
          RemoveInventoryItem(i)
          RemoveInventoryItem(i)
          RemoveInventoryItem(i)
          RemoveInventoryItem(i)
          Break
        EndIf
        
      Next i
      
      ;Use the item?
      If Not Success
        message("MESSAGE_0502", #COLOR_RED)
      EndIf
      
  EndSelect
  
  ;Did we succeed?
  If Success
    
    ;Tell them what happened
    message("MESSAGE_0514", #COLOR_WHITE)
    message("MESSAGE_0515", #COLOR_WHITE)
    GetTile(*CurrentPlayer\character_x, *CurrentPlayer\character_y, *Level)\Foreground = #FIELD_WOUNDED_HERO2
    
    ;End turn
    *CurrentPlayer\EndTurn = #True
    
    ;Give a random reward
    If Getbackpackspace()
      *Item = SpawnItem( GenerateUncommonTreasure(*Level\DungeonLevel + 5) )
      ;AddMessage(GetItemName(*Item, #True), #COLOR_GREEN)
      AddBackpackItem(*CurrentPlayer, *Item,#ITEM_GET_LOOT)
      LabyPlaySound(#SOUND_SUCCESS)
    EndIf
    
  EndIf
  
  
EndProcedure


; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 607
; FirstLine = 556
; Folding = --
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
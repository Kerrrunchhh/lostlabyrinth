Procedure vor_bewegung()
  
  Shared aktion,schutz_min,frame
  Protected MonsterID.w
  
  ;get pointer
  *Level.DungeonLevel = *Player\InLevel
  
  ;Drunk?
  If spieler(akt_spieler)\betrunken > 0
    zaehler.w = 1
    Repeat
      richtung.w = MyRand(#CHANCE_PERCENT,3)+1
      Select(richtung)
          Case 1: If GetTileType(spieler(akt_spieler)\character_x+1, spieler(akt_spieler)\character_y, *Level) = *Level\FloorType
            xmod = 1
            ymod = 0
            Break
          EndIf
          Case 2: If GetTileType(spieler(akt_spieler)\character_x-1, spieler(akt_spieler)\character_y, *Level) = *Level\FloorType
            xmod = -1
            ymod = 0
            Break
          EndIf
          Case 3: If GetTileType(spieler(akt_spieler)\character_x, spieler(akt_spieler)\character_y+1, *Level) = *Level\FloorType
            xmod = 0
            ymod = 1
            Break
          EndIf
          Case 4: If GetTileType(spieler(akt_spieler)\character_x, spieler(akt_spieler)\character_y-1, *Level)  = *Level\FloorType
            xmod = 0
            ymod = -1
            Break
          EndIf
      EndSelect
      zaehler + 1
    Until zaehler > 40
  EndIf
  
  ; Fallgitter ?
  If GetTileType(spieler(akt_spieler)\character_x+xmod, spieler(akt_spieler)\character_y+ymod, *Level) = #FELD_GITTER2 And habich(#SPELL_FLEDERMAUSGESTALT) = 0
    If skills(#CE_PAWS,akt_spieler)\gewaehlt = 1
      Sound(#SOUND_HUH)
      message("MESSAGE_0799",#COLOR_WEISS)
    Else
      If get_chance(100) < PlayerGetStrength() * 3
        message("MESSAGE_0829",#COLOR_WEISS)
        SetTile(spieler(akt_spieler)\character_x+xmod,spieler(akt_spieler)\character_y+ymod,*Level,#FELD_GITTER1)
      Else
        Sound(#SOUND_OW)
        message("MESSAGE_0827",#COLOR_WEISS)
      EndIf
    EndIf
    xmod = 0
    ymod = 0
    spieler(akt_spieler)\Speed = 0
    aktion = #True
  EndIf
 
  
  ; Monster ?
  Protected *Monster.monster_type = GetTileMonster(spieler(akt_spieler)\character_x+xmod, spieler(akt_spieler)\character_y+ymod, spieler(akt_spieler)\InLevel)
  
  If *Monster
    ; Friendly?
    If *Monster\status <> #MONSTERSTATUS_FREUND
      If (spieler(akt_spieler)\schleichen  > 0 Or habich(#SPELL_UNSICHTBARKEIT) > 0) And Not MonsterHasTrait(*Monster\Number,#ME_BOSSMONSTER)
        If PlayerDoSneak(akt_spieler, *Monster)
          message("MESSAGE_0001",#COLOR_BLAU)
        Else
          message("MESSAGE_0002",#COLOR_ROT)
          ; Status aendern
          If *Monster\status = #MONSTERSTATUS_NORMAL
            *Monster\status = #MONSTERSTATUS_ALERT
          ElseIf *Monster\status = #MONSTERSTATUS_SCHLAEFT
            *Monster\status = #MONSTERSTATUS_NORMAL
          EndIf
          xmod = 0
          ymod = 0
          laby_screen()
          spieler(akt_spieler)\Speed = 0
          aktion = 1
          ; Unsichtbarkeit weg!
          For i = 1 To #ACTIVE_SLOTS
            If aktive(i,akt_spieler)\nr = #SPELL_UNSICHTBARKEIT
              aktive(i,akt_spieler)\nr = 0
              aktive(i,akt_spieler)\staerke = 0
              aktive(i,akt_spieler)\dauer = 0
            EndIf
          Next
        EndIf
      Else
      
        If (spieler(akt_spieler)\schleichen > 0 Or habich(#SPELL_UNSICHTBARKEIT) > 0) And MonsterHasTrait(*Monster\Number,#ME_BOSSMONSTER)
          message("MESSAGE_1055",#COLOR_BLAU)
        EndIf
        
        Protected invisible.b = #False
        ; Unsichtbares Monster ?
        If MonsterHasTrait(*Monster\Number,#ME_UNSICHTBAR) = 1 And habich(#SPELL_UNSICHTBARES_SEHEN) = 0 And habich(#SPELL_GEISTERTANZ) = 0
          invisible = #True
        EndIf
        
        ;Only 20% chance to attack an invisible monster!
        If Not invisible Or get_chance(100) <= 20
          
          ;Fight!!!
          If (skills(#CE_RUNDSCHLAG,akt_spieler)\gewaehlt Or spieler(akt_spieler)\style = #FIGHTSTYLE_SWEEPING_ATTACK)
            xmod_save = xmod
            ymod_save = ymod
            nr_of_monsters.w = 0
            Dim mon_here.w(4)
            For i = 1 To 4
              *OtherMonster.monster_type = GetTileMonster( spieler(akt_spieler)\character_x+neighbour(i)\x, spieler(akt_spieler)\character_y+neighbour(i)\y, spieler(akt_spieler)\InLevel )
              If *OtherMonster
                nr_of_monsters = nr_of_monsters + 1
                mon_here(i) = 1
              Else
                mon_here(i) = 0
              EndIf
            Next
            
            ;Whirlwind attack animation
            If nr_of_monsters > 1
              For i = 1 To 12
                laby_screen(#False)
                ClipSprite(#SPRITE_SWING, -32+32*i, 0, 32, 32)
                DisplayTransparentSprite(#SPRITE_SWING, 156, 156)
                FlipBuffers()
                LabyDelay(delay_animation2)
              Next
            EndIf
            
            For i = 4 To 1 Step -1
              xmod = neighbour(i)\x
              ymod = neighbour(i)\y
              If mon_here(i)
                PlayerDoMeleeAttack()
              EndIf
            Next
            xmod = xmod_save
            ymod = ymod_save
          Else
            ;No whirlwind attack, single target only
            PlayerDoMeleeAttack()
          EndIf
          
          ;Doublestrike?
          *Monster = GetTileMonster(spieler(akt_spieler)\character_x+xmod, spieler(akt_spieler)\character_y+ymod, spieler(akt_spieler)\InLevel)
          If (skills(#CE_FLINKE_ATTACKE,akt_spieler)\gewaehlt Or spieler(akt_spieler)\style = #FIGHTSTYLE_WHIRLING_BLADE) And *Monster
            PlayerDoMeleeAttack()
          EndIf
          
          ;If the monster survived, check for reinforcements
          *Monster = GetTileMonster(spieler(akt_spieler)\character_x+xmod, spieler(akt_spieler)\character_y+ymod, spieler(akt_spieler)\InLevel)
          If *Monster And Not habich(#SPELL_TIMESTOP, akt_spieler)
            ; Verstaerkung ?
            If MonsterHasTrait(*Monster\number,#ME_VERSTAERKUNG) And get_chance(100) < 60
              If Ambush(*Monster\number)
                message("MESSAGE_0036",#COLOR_ROT)
                laby_screen(#False)
              EndIf
            EndIf
          EndIf
          
          ;Charge attack?
          If skills(#CE_STURMANGRIFF,akt_spieler)\gewaehlt = 1 And Not *Monster
            spieler(akt_spieler)\Speed = spieler(akt_spieler)\Speed - 1
            spieler(akt_spieler)\charge = spieler(akt_spieler)\face + 1
            spieler(akt_spieler)\Statistics\TotalSteps + 1
          Else
            aktion = #True
          EndIf
        Else 
          message("MESSAGE_0441",#COLOR_BLAU)
          aktion = #True
        EndIf
        xmod = 0
        ymod = 0
      EndIf
    Else
      message("MESSAGE_0457",#COLOR_GELB)
    EndIf ; befreundet!
  EndIf
  
  act_tile = GetTileType(spieler(akt_spieler)\character_x+xmod, spieler(akt_spieler)\character_y+ymod, *Level)
  Select act_tile
      
      ;Mimic ?
    Case #FELD_MIMIC
      MonsterID = GetMonsterIDByName("monsters/mimic/")
      ClearTile(spieler(akt_spieler)\character_x+xmod, spieler(akt_spieler)\character_y+ymod, *Level, #True)
      SpawnMonster(spieler(akt_spieler)\character_x+xmod, spieler(akt_spieler)\character_y+ymod,*Level, MonsterID, #PB_Default, #MONSTERSTATUS_NORMAL, 0, #False, #True)
      spieler(akt_spieler)\Speed = 0
      aktion = 1
      xmod = 0
      ymod = 0
      
      
      ;Ice Block?
    Case #FELD_EIS
      If get_chance(103) < PlayerGetMeleeAttack(akt_spieler)/2
        Sound(#SOUND_GLASS)
        cleartile(spieler(akt_spieler)\character_x+xmod,spieler(akt_spieler)\character_y+ymod, *Level)
        los_matrix(0,0) ;clear los chache
        LabyDelay(delay_animation)
        laby_screen()
      Else
        message("MESSAGE_0003",#COLOR_BLAU)
        Sound(#SOUND_OW)
        DamagePlayer( akt_spieler, 1, #DAMAGE_TYPE_ICE, #ROD_FREEZING )
        LabyDelay(delay_animation)
      EndIf
      spieler(akt_spieler)\Speed = 0
      aktion = 1
      xmod = 0
      ymod = 0
      
      
      ; Verborgener Schatz ?
    Case #FELD_VERBORGENER_SCHATZ
      If Not skills(#CE_UNAUFMERKSAM,akt_spieler)\gewaehlt
        If skills(#CE_SCHATZJAEGER,akt_spieler)\gewaehlt Or get_chance(100) < find_treasure()
          SetTile(spieler(akt_spieler)\character_x+xmod,spieler(akt_spieler)\character_y+ymod,*Level,#FELD_VERBORGENER_SCHATZ2)
          xmod = 0
          ymod = 0
          Sound(#SOUND_EVASION)
          laby_screen()
          LabyDelay(delay_animation)
          main_wait_release = 1
        EndIf
      EndIf
      
    Case #FELD_FRAGEZEICHEN
      If spieler(akt_spieler)\creature_typ > 0
        xmod = 0
        ymod = 0
        message("MESSAGE_0783",#COLOR_WEISS)
      Else
          ;Find out which room this is!
          ForEach *Level\RoomList()
            If spieler(akt_spieler)\character_x+xmod >= *Level\RoomList()\x And spieler(akt_spieler)\character_x+xmod <= *Level\RoomList()\x + 8
              If spieler(akt_spieler)\character_y+ymod >= *Level\RoomList()\y And spieler(akt_spieler)\character_y+ymod <= *Level\RoomList()\y + 8
                ;Found you!
                Break
              EndIf  
            EndIf  
          Next
          
          If *Level\RoomList()\visions And skills(#CE_VISIONEN,akt_spieler)\gewaehlt
            *Level\RoomList()\visions = #False
            DescribeRoomContent( *Level\RoomList()\type )
            xmod = 0
            ymod = 0
          Else
            If *Level\RoomList()\type = #RAUM_STABTEIL
               *Level\RoomList()\type = staffpieces(*Level\RoomList()\stat1)
               ExploreRoom( *Level\RoomList(), #True )
            Else
               ExploreRoom( *Level\RoomList() )
            EndIf
          EndIf
          
      EndIf
      
    Case #FELD_RUNE3
      If spieler(akt_spieler)\creature_typ <> 0 And spieler(akt_spieler)\creature_typ <> #CREATURE_COMPANION
        message("MESSAGE_0648",#COLOR_GRAU)
        main_wait_release = 1
        xmod = 0
        ymod = 0
      EndIf
      
      ;Closed door
    Case #FELD_TUER2
      If skills(#CE_PAWS,akt_spieler)\gewaehlt = 1
        Sound(#SOUND_OW)
        message("MESSAGE_0800",#COLOR_WEISS)
        ; Picklocks
      ElseIf habich(#SPELL_DOOR_SMASH)
        Sound(#SOUND_EARTH)
        Sound(#SOUND_CRACK)
        Sound(Random(12)+1)
        cleartile(spieler(akt_spieler)\character_x+xmod, spieler(akt_spieler)\character_y+ymod, *Level)
        los_matrix(0,0) ;clear los chache
        laby_screen()
        LabyDelay(delay_animation)
      ElseIf skills(#CE_SCHLOESSER_OEFFNEN,akt_spieler)\gewaehlt = 1 Or GetTileStat1(spieler(akt_spieler)\character_x+xmod, spieler(akt_spieler)\character_y+ymod, *Level) = 2 ; unlocked?
        If GetTileStat1(spieler(akt_spieler)\character_x+xmod, spieler(akt_spieler)\character_y+ymod, *Level) = 1 ; Reinforced?
          message("MESSAGE_0524",#COLOR_WEISS)
        Else
          Sound(#SOUND_OPEN_DOOR)
          SetTile(spieler(akt_spieler)\character_x+xmod, spieler(akt_spieler)\character_y+ymod,*Level,#FELD_OFFENE_TUER,0,0)
          los_matrix(0,0) ;clear los chache
          laby_screen()
          LabyDelay(delay_animation)
        EndIf
      Else
        Sound(#SOUND_OW)
        message("MESSAGE_0185",#COLOR_WEISS)
        main_wait_release = 1
      EndIf
      xmod = 0
      ymod = 0
      
    Case #FELD_WASSERMONSTER
      monsterID = GetTileStat1(spieler(akt_spieler)\character_x+xmod, spieler(akt_spieler)\character_y+ymod, *Level)
      Protected monsterStatus.w = GetTileStat2(spieler(akt_spieler)\character_x+xmod, spieler(akt_spieler)\character_y+ymod, *Level)
      
      ;Fix invalid monsters
      If Not IsMonster(monsterID)
        monsterID = GenerateRandomMonster(*Level\Level, #RANDOM_WATER_MONSTER)
      EndIf
      
      DoRiseAnimationWater(*Player, monster(monsterID)\sprite)
      SetTile*Player\character_x+xmod, *Player\character_y+ymod, *Player\InLevel, #FELD_WASSER)
      SpawnMonster(*Player\character_x+xmod, *Player\character_y+ymod,*Level, monsterID, monster(monsterID)\life, monsterStatus,0,0,#True)
      xmod = 0
      ymod = 0
      laby_screen()
      main_wait_release = 1
      Sound(#SOUND_SPLASH)
      
      ;Trap
    Case #FELD_SPEERFALLE1 To #FELD_SPEERFALLE1 + 8
      If skills(#CE_UNAUFMERKSAM,akt_spieler)\gewaehlt = 0
        If GetTileStat1(spieler(akt_spieler)\character_x+xmod, spieler(akt_spieler)\character_y+ymod, *Level) < find_trap()
          SetTile(spieler(akt_spieler)\character_x+xmod,spieler(akt_spieler)\character_y+ymod,*Level,GetTileType(spieler(akt_spieler)\character_x+xmod,spieler(akt_spieler)\character_y+ymod, *Level) + 9)
          xmod = 0
          ymod = 0
          Sound(#SOUND_EVASION)
          laby_screen()
          FlipBuffers()
          LabyDelay(delay_animation)
          main_wait_release = 1
        EndIf
      EndIf
      
  EndSelect
  
  If fields(act_tile)\block_walk
    If Not TileIsWall(act_tile) Or habich(#SPELL_WALL_WALK) = 0 Or IsWall(spieler(akt_spieler)\character_x, spieler(akt_spieler)\character_y, *Level)
      xmod = 0
      ymod = 0
    EndIf
  EndIf
  
  
  ;Undead that rise from bones
  If istknolchen(act_tile)
    If Not habich(#SPELL_LIED_DES_TODES) And Not *Monster
      monsterID = GetTileStat1(spieler(akt_spieler)\character_x+xmod, spieler(akt_spieler)\character_y+ymod,*Level)
      
      ;Generate random monster?
      If Not IsMonster(monsterID) And spieler(akt_spieler)\fluch = #FLUCH_DES_HADES
        monsterID = GenerateRandomMonster(*Level\Level, #RANDOM_BONE_LURKER_MONSTER)
      EndIf
      
      ;Spawn the monster?
      If IsMonster(monsterID)
        Sound(#SOUND_MOAN)
        DoRiseAnimation(0, monster(monsterID)\sprite)
        cleartile(spieler(akt_spieler)\character_x+xmod,spieler(akt_spieler)\character_y+ymod, *Level,#True)
        SpawnMonster(spieler(akt_spieler)\character_x+xmod,spieler(akt_spieler)\character_y+ymod,*Level,monsterID,monster(monsterID)\life,0,0,0,#True)
        xmod = 0
        ymod = 0
        spieler(akt_spieler)\Speed = 0
        main_wait_release = 1
        aktion = 1
        laby_screen()
      EndIf
    EndIf
  EndIf
  
  ;test for laby borders
  If spieler(akt_spieler)\character_x+xmod < 1 Or spieler(akt_spieler)\character_y+ymod < 1 Or spieler(akt_spieler)\character_x+xmod > *Level\Size Or spieler(akt_spieler)\character_y+ymod > *Level\Size
    xmod = 0
    ymod = 0
  EndIf
  
EndProcedure
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
; IDE Options = PureBasic 5.10 Beta 1 (Windows - x64)
; CursorPosition = 338
; FirstLine = 293
; Folding = -
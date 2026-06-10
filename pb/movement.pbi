; --------------------------------------------------------------------------------------

Procedure show_movement(force.b)
  Static mouse_matrix_x_old.w
  Static mouse_matrix_y_old.w
  
  Protected speed.w
  Protected mouse_matrix_x.w
  Protected mouse_matrix_y.w
  Protected matrix_pos_x.w, matrix_pos_y.w
  
  Protected stepnum.w
  Protected akt_number.w = 1
  
  ; if mouse is over playing field calculate on which field
  If MouseInput\x  < 350 And MouseInput\y < 350
    matrix_pos_x = 1 + (MouseInput\x / 32)
    matrix_pos_y = 1 + (MouseInput\y / 32)
    mouse_tile_x = matrix_pos_x
    mouse_tile_y = matrix_pos_y
  Else
    mouse_tile_x = 0
    mouse_tile_y = 0
    ClearList(MovementList())
    ProcedureReturn
  EndIf
  
  ;Use A* to find a path
  If (mouse_matrix_x_old <> matrix_pos_x Or mouse_matrix_y_old <> matrix_pos_y) Or force
    Protected TargetX.w = *CurrentPlayer\character_x - #HALF_MATRIX_SIZE + matrix_pos_x+1
    Protected TargetY.w = *CurrentPlayer\character_y - #HALF_MATRIX_SIZE + matrix_pos_y+1
    
    ;No need to recalculate this every frame
    mouse_matrix_x_old = matrix_pos_x
    mouse_matrix_y_old = matrix_pos_y
            
    ;Start the algorithm
    If Not AStar(*CurrentPlayer\character_x, *CurrentPlayer\character_y, TargetX, TargetY, PlayerGetInLevel(*CurrentPlayer), MovementList(), *CurrentPlayer)
      ClearList(MovementList())
    EndIf
  EndIf
  
  ;A* failed to find a path? then simply move 1 tile in the mouse direction
  If Not ListSize( MovementList() )
    
    ;Right
    If MouseInput\x > 6*32
      AddElement( MovementList() )
      MovementList()\x = *CurrentPlayer\character_x + 1
      MovementList()\y = *CurrentPlayer\character_y
      
    ;Left
    ElseIf MouseInput\x < 5*32
      AddElement( MovementList() )
      MovementList()\x = *CurrentPlayer\character_x - 1
      MovementList()\y = *CurrentPlayer\character_y
      
    ;up
    ElseIf MouseInput\y < 5*32
      AddElement( MovementList() )
      MovementList()\x = *CurrentPlayer\character_x
      MovementList()\y = *CurrentPlayer\character_y - 1

    ;down
    ElseIf MouseInput\y > 6*32
      AddElement( MovementList() )
      MovementList()\x = *CurrentPlayer\character_x
      MovementList()\y = *CurrentPlayer\character_y + 1
    EndIf
  EndIf
  
  ;Draw the stepcounters
  speed = *CurrentPlayer\Speed
  ForEach MovementList()
    matrix_pos_x = #HALF_MATRIX_SIZE + movementlist()\x - *CurrentPlayer\character_x
    matrix_pos_y = #HALF_MATRIX_SIZE + movementlist()\y - *CurrentPlayer\character_y
    
    If ListIndex(MovementList()) >= speed
      stepnum =  ListIndex(MovementList())+1 - speed
      If stepnum < 10
        ClipSprite(#SPRITE_NUMBERS,  (stepnum)*4, 0, 5, 7)
        DisplayTransparentSprite(#SPRITE_NUMBERS, matrix_pos_x*32-64+#NUMBER_POS_X, matrix_pos_y*32-64+#NUMBER_POS_Y)
      Else
        ClipSprite(#SPRITE_NUMBERS,  (stepnum/10)*4, 0, 4, 7)
        DisplayTransparentSprite(#SPRITE_NUMBERS, matrix_pos_x*32-66+#NUMBER_POS_X, matrix_pos_y*32-64+#NUMBER_POS_Y)
        ClipSprite(#SPRITE_NUMBERS,  (stepnum % 10)*4, 0, 5, 7)
        DisplayTransparentSprite(#SPRITE_NUMBERS, matrix_pos_x*32-62+#NUMBER_POS_X, matrix_pos_y*32-64+#NUMBER_POS_Y)
      EndIf
    Else
      stepnum = speed - ListIndex(MovementList()) - 1
      If stepnum < 10
        ClipSprite(#SPRITE_NUMBERS,  (stepnum)*4, 7, 5, 7)
        DisplayTransparentSprite(#SPRITE_NUMBERS, matrix_pos_x*32-64+#NUMBER_POS_X, matrix_pos_y*32-64+#NUMBER_POS_Y)
      Else
        ClipSprite(#SPRITE_NUMBERS,  (stepnum/10)*4, 7, 4, 7)
        DisplayTransparentSprite(#SPRITE_NUMBERS, matrix_pos_x*32-66+#NUMBER_POS_X, matrix_pos_y*32-64+#NUMBER_POS_Y)
        ClipSprite(#SPRITE_NUMBERS,  (stepnum % 10)*4, 7, 5, 7)
        DisplayTransparentSprite(#SPRITE_NUMBERS, matrix_pos_x*32-62+#NUMBER_POS_X, matrix_pos_y*32-64+#NUMBER_POS_Y)
      EndIf
    EndIf
  Next

EndProcedure

; --------------------------------------------------------------------------------------

Procedure CheckMovement()
  
  Shared frame
  Protected MonsterID.w
  Protected i.w
  
  Protected *Monster.monster_type
  Protected *Level.World
  Protected *Tile.laby_tile
  Protected TileX.w, TileY.w
  Protected IgnoreMonster.b
  Protected invisible.b = 0
  
  ;Dont check movement if we are not moving!
  If xmod = 0 And ymod = 0
    ProcedureReturn #False
  EndIf
  
  ;get pointer
  *Level = PlayerGetInLevel(*CurrentPlayer)
  TileX = *CurrentPlayer\character_x + xmod
  TileY = *CurrentPlayer\character_y + ymod
  
  ;test for laby borders
  If Not ValidLevelBounds(TileX, TileY, *Level)
    ProcedureReturn #False
  EndIf
  
  ;Get pointer to the tile we are moving to
  *Tile = GetTile(TileX, TileY, *Level)

  Protected etheral.b = #False
  If PlayerHasEnchantment(*CurrentPlayer, #SPELL_ETHERALNESS)
    etheral = #True
  EndIf  

  ; Monster ?
  If *Tile\Monster
    *Monster = *Tile\Monster
    MonsterID = *Monster\number
    
    ; Friendly?
    If *Monster\status <> #MONSTERSTATUS_FREUND
      
      ;bumbling into an invisible monster?  
      If MonsterHasTrait(MonsterID, #MONSTERABILITY_UNSICHTBAR)
        invisible = 1 ; true invisibility
        If PlayerHasEnchantment(*CurrentPlayer, #SPELL_VIEW_INVISIBLE) Or
           PlayerHasEnchantment(*CurrentPlayer, #SPELL_GHOSTDANCE) Or 
           *CurrentPlayer\SkillsKnown[#SKILL_MONSTER_SPUEREN]
          invisible = 0 ;no invisibility -> countered by ability
        ElseIf *Monster\flags & #MONSTERFLAG_DETECTED
          invisible = 2 ; invisible, but we already know it's there
        EndIf
      EndIf
      
      ;If PlayerHasEnchantment(*CurrentPlayer,#SPELL_WOLFSHAPE)
      ;  AddMessage(*CurrentPlayer,"you are a wolf",#COLOR_CYAN)
      ;EndIf
      ;If MonsterHasType(MonsterID,#TYPE_WOLF)
      ;  AddMessage(*CurrentPlayer,"monster is a wolf",#COLOR_CYAN)
      ;EndIf
      
      ;bumbling into an undetected invisible monster?  
      If invisible = 1
        *Monster\flags = *Monster\flags | #MONSTERFLAG_DETECTED
        message("MESSAGE_bump_invis", #COLOR_RED)
        ; Status aendern
        *Monster\status = #MONSTERSTATUS_ALERT
        xmod = 0
        ymod = 0
        ;End turn
        *CurrentPlayer\EndTurn = #True
        Disrupt_Invisibility(*CurrentPlayer)
        laby_screen()
        
      ;Wolf form and Wolf subtype?;Batpolymorphed and Bat subtype?;Catpolymorphed and feline subtype?
      ElseIf (MonsterHasType(MonsterID,#TYPE_WOLF) And PlayerHasEnchantment(*CurrentPlayer,#SPELL_WOLFSHAPE)) Or
       (MonsterHasType(MonsterID,#TYPE_BAT) And PlayerHasEnchantment(*CurrentPlayer,#SPELL_BATSHAPE)) Or
       (MonsterHasType(MonsterID, #TYPE_FELINE) And PlayerHasEnchantment(*CurrentPlayer,#SPELL_CATSHAPE))
      
        *Monster\status = #MONSTERSTATUS_FREUND
        *Monster\duration = 0 ;permanent
        ScoreEvent(*CurrentPlayer, #SCORE_MONSTER_CHARM)
        
      ;Are we sneaking?
      ElseIf (*CurrentPlayer\schleichen > 0 ) And Not MonsterHasTrait(*Monster\Number,#MONSTERABILITY_BOSSMONSTER)
        
        If PlayerDoSneak(*CurrentPlayer, *Monster, #True)
          message("MESSAGE_0001", #COLOR_BLUE)
          ScoreEvent(*CurrentPlayer, #SCORE_MONSTER_SNEAK)
          IgnoreMonster = #True
        Else
          message("MESSAGE_0002", #COLOR_RED)
          ; Status aendern
          If *Monster\status = #MONSTERSTATUS_NORMAL
            *Monster\status = #MONSTERSTATUS_ALERT
          ElseIf *Monster\status = #MONSTERSTATUS_SCHLAEFT
            *Monster\status = #MONSTERSTATUS_NORMAL
          EndIf
          xmod = 0
          ymod = 0
          
          ;End turn
          *CurrentPlayer\EndTurn = #True
          
          ;Remove invisibility!
          Disrupt_Invisibility(*CurrentPlayer)
          
          laby_screen()
        EndIf
        
      ;Pacifist that tries to attack?
      ElseIf *CurrentPlayer\SkillsKnown[#SKILL_KEIN_ANGRIFF] Or etheral
        message("MESSAGE_0708",#COLOR_RED)
        LabyPlaySound(#SOUND_HUH)
        laby_screen(#False, #False)
        EndScreenDelay(500)
        ProcedureReturn #False
        
      ;Attack if we do not fumble
      ElseIf Not CheckFumble(*CurrentPlayer)
      
        If (*CurrentPlayer\schleichen > 0 ) And MonsterHasTrait(*Monster\Number,#MONSTERABILITY_BOSSMONSTER)
          message("MESSAGE_1055",#COLOR_BLUE)
        EndIf
        
        ;Only 35% chance to attack an invisible monster!
        If (Not invisible) Or get_chance(#CHANCE_PERCENT) <= 35
          
          ;Fight!!!
          If (*CurrentPlayer\SkillsKnown[#SKILL_RUNDSCHLAG] Or *CurrentPlayer\style = #FIGHTSTYLE_SWEEPING_ATTACK)
            Protected xmod_save = xmod
            Protected ymod_save = ymod
            Protected nr_of_monsters.w = 0
            Protected Dim mon_here.b(8)
            
            ;Check where there are monsters around us
            For i = 1 To 8
              If GetTileMonster( *CurrentPlayer\character_x+neighbour(i)\x, *CurrentPlayer\character_y+neighbour(i)\y, *Level )
                nr_of_monsters + 1
                mon_here(i) = #True
              Else
                mon_here(i) = #False
              EndIf
            Next
            
            ;Whirlwind attack animation
            If nr_of_monsters > 1
              For i = 1 To 12
                RenderScene()
                ClipSprite(#SPRITE_SWING, -32+32*i, 0, 32, 32)
                DisplayTransparentSprite(#SPRITE_SWING, 156, 156)
                EndScreenDelay()
              Next
            EndIf
            
            ;Attack each monster
            Protected j.i
            For i = 4 To 1 Step -1
              For j = 4 To 0 Step -4
                If mon_here(i+j)
                  xmod = neighbour(i+j)\x
                  ymod = neighbour(i+j)\y
                  PlayerDoMeleeAttack()
                EndIf
              Next j
            Next i
            
            xmod = xmod_save
            ymod = ymod_save
          Else
            ;No whirlwind attack, single target only
            PlayerDoMeleeAttack()
          EndIf
          
          ;swiftblade style
          *Monster = GetTileMonster(*CurrentPlayer\character_x+xmod, *CurrentPlayer\character_y+ymod,*Level)
          If *Monster And (*CurrentPlayer\style = #FIGHTSTYLE_SWIFTBLADE) And (*CurrentPlayer\ConsecutiveMisses = 0)
            PlayerDoMeleeAttack()
            *Monster = GetTileMonster(*CurrentPlayer\character_x+xmod, *CurrentPlayer\character_y+ymod,*Level)
          EndIf
          
          ;Doublestrike?
          If *Monster And *CurrentPlayer\SkillsKnown[#SKILL_FLINKE_ATTACKE] 
            PlayerDoMeleeAttack()
            *Monster = GetTileMonster(*CurrentPlayer\character_x+xmod, *CurrentPlayer\character_y+ymod,*Level)
          EndIf
          
          ;Haste allows for an additional attack!
          If *Monster And PlayerHasEnchantment(*CurrentPlayer, #SPELL_HASTE)
            PlayerDoMeleeAttack()
            *Monster = GetTileMonster(*CurrentPlayer\character_x+xmod, *CurrentPlayer\character_y+ymod,*Level)
          EndIf
          
          ;If the monster survived, check for reinforcements
          If *Monster And Not PlayerHasEnchantment(*CurrentPlayer, #SPELL_TIMESTOP)
            ; Verstaerkung ?
            If MonsterHasTrait(*Monster\number,#MONSTERABILITY_VERSTAERKUNG) And *Monster\skilldrop < 1000 And get_chance(#CHANCE_MONSTERSPAWN) < 60
              If AmbushPlayer(*CurrentPlayer, *Monster\number)
                message("MESSAGE_0036", #COLOR_RED)
                laby_screen(#True)
              EndIf
            EndIf
          EndIf
          
          ;Charge attack?
          If *CurrentPlayer\SkillsKnown[#SKILL_STURMANGRIFF] And Not *Monster
            *CurrentPlayer\Statistics\TotalSteps + 1
            If *CurrentPlayer\charge < 1
              *CurrentPlayer\charge = *CurrentPlayer\face + 1
              GenerateEffectList(*CurrentPlayer)
            EndIf
            ;*CurrentPlayer\Speed = *CurrentPlayer\Speed - 1
          Else
            *CurrentPlayer\EndTurn = #True
          EndIf
        Else 
          message("MESSAGE_0441", #COLOR_BLUE)
          *CurrentPlayer\EndTurn = #True
        EndIf
        xmod = 0
        ymod = 0
      EndIf
    Else
      IgnoreMonster = #True
      message("MESSAGE_0457", #COLOR_YELLOW)
    EndIf
  EndIf
  
  ;Is monster still alive? Then we havent moved this turn
  If Not IgnoreMonster And (*Tile\Monster Or *CurrentPlayer\EndTurn)
    ProcedureReturn #False
  EndIf
  
  ;Player stuck in a Spider Web?
  If GetTileForeground(*CurrentPlayer\character_x, *CurrentPlayer\character_y, *Level) = #FIELD_NET
    
    ;look for items usable to burn the webs
    Protected BurnCause$ = "", torch.w = 0
    For i = 1 To *CurrentPlayer\MaxInventory 
      If Not *CurrentPlayer\inventory[i]
        Continue
      EndIf
      If *CurrentPlayer\inventory[i]\Equipped
        Protected ItemID.w = *CurrentPlayer\inventory[i]\ItemID
        Select ItemID
          Case #OBJECT_FACKEL1,#OBJECT_FACKEL2,#OBJECT_CANDLE
            BurnCause$ = GetString(Item(ItemID)\hash+"_name")
            torch = i
          Default
            If Item(ItemID)\type = #ITEMTYPE_WEAPON And
               (*CurrentPlayer\inventory[i]\Enchantments & #ENCHANT_FIRE)
              BurnCause$ = GetString(Item(ItemID)\hash+"_name")
              torch = 0
              Break
            EndIf
        EndSelect
      EndIf
    Next
    ;aura of fire works too
    If PlayerHasEnchantment(*CurrentPlayer, #SPELL_FIREAURA)
      BurnCause$ = GetString("SPELL_Aura_of_Fire_name")
      torch = 0
    EndIf
    
    If BurnCause$ <> ""
      ClearTile(*CurrentPlayer\character_x, *CurrentPlayer\character_y, *Level)
      nachricht7(ReplaceString(GetString("MESSAGE_burn_web"), "#x", BurnCause$), #COLOR_WHITE)
    ElseIf get_chance(#CHANCE_PERCENT) < 10 + PlayerGetDexterity(*CurrentPlayer) * 5    ;10% + 5% per Dexterity
      message("MESSAGE_0860", #COLOR_WHITE)   ;broke free!
    Else
      LabyPlaySound(#SOUND_OW)
      message("MESSAGE_0861", #COLOR_WHITE)   ;stuck!
      *CurrentPlayer\EndTurn = #True
      ProcedureReturn #False
    EndIf
  EndIf
  
  ;Does the tile block movement?
  If (TileIsImpassable(TileX, TileY, *Level) = #True) And (Not etheral) And (Not #DEBUG_SWITCH_EASYCLIMB)
    If TileIsImpassable(*CurrentPlayer\character_x, *CurrentPlayer\character_y, *Level) Or
       (Not PlayerHasEnchantment(*CurrentPlayer, #SPELL_WALL_WALK) )
      ProcedureReturn #False
    EndIf
  EndIf
  
  Select *Tile\Foreground
      
    ;Porticulis?
    Case #FIELD_PORTCULIS2
      If Not PlayerHasEnchantment(*CurrentPlayer, #SPELL_BATSHAPE) And
          (Not PlayerHasEnchantment(*CurrentPlayer, #SPELL_BIRDSHAPE) ) And Not etheral
        If *CurrentPlayer\SkillsKnown[#SKILL_PAWS]
          LabyPlaySound(#SOUND_HUH)
          message("MESSAGE_0799",#COLOR_WHITE)
        Else
          If get_chance(#CHANCE_PERCENT) < PlayerGetStrength(*CurrentPlayer) * 4 Or
             *CurrentPlayer\SkillsKnown[#SKILL_SCHLOESSER_OEFFNEN]
            LabyPlaySound(#SOUND_CHAIN)
            message("MESSAGE_0829",#COLOR_WHITE)
            *Tile\Foreground = #FIELD_PORTCULIS1
          Else
            LabyPlaySound(#SOUND_OW)
            message("MESSAGE_0827",#COLOR_WHITE)
          EndIf
        EndIf
        *CurrentPlayer\EndTurn = #True
        ProcedureReturn #False
      EndIf
  
    ;silver chest?
    Case #FIELD_BLUECHEST1 ;auto open for lock picking players
      If *CurrentPlayer\SkillsKnown[#SKILL_SCHLOESSER_OEFFNEN]
        LabyPlaySound(#SOUND_KEY)
        *Tile\Foreground = #FIELD_BLUECHEST2
      EndIf
    
      ;Mimic ?
    Case #FIELD_MIMIC
      MonsterID = GetMonsterIDByName("monsters/mimic/")
      ClearTile(TileX, TileY, *Level, #True)
      SpawnMonster(TileX, TileY,*Level, MonsterID, #PB_Default, #MONSTERSTATUS_NORMAL, 0, 0, #True)
      *CurrentPlayer\EndTurn = #True
      ProcedureReturn #False
      
      ;Mimic ?
    Case #FIELD_MIMIC_BLUE
      MonsterID = GetMonsterIDByName("monsters/mimic_blue/")
      ClearTile(TileX, TileY, *Level, #True)
      SpawnMonster(TileX, TileY,*Level, MonsterID, #PB_Default, #MONSTERSTATUS_NORMAL, 0, 0, #True)
      *CurrentPlayer\EndTurn = #True
      ProcedureReturn #False
      
      ;Mimic ?
    Case #FIELD_MIMIC_GREEN
      MonsterID = GetMonsterIDByName("monsters/mimic_green/")
      ClearTile(TileX, TileY, *Level, #True)
      SpawnMonster(TileX, TileY,*Level, MonsterID, #PB_Default, #MONSTERSTATUS_NORMAL, 0, 0, #True)
      *CurrentPlayer\EndTurn = #True
      ProcedureReturn #False
      
      ;Ice Block?
    Case #FIELD_ICE
      If Not etheral
        If ( get_chance(#CHANCE_ATTACK) < PlayerGetMeleeAttack(*CurrentPlayer) - *Level\DungeonLevel / 2) Or
           PlayerHasEnchantment(*CurrentPlayer, #SPELL_FIREAURA)
          LabyPlaySound(#SOUND_GLASS)
          ClearTile(TileX, TileY, *Level)
          los_matrix(-1,-1)
          LabyDelay(Options\delay_animation)
          laby_screen()
        Else
          message("MESSAGE_0003",#COLOR_BLUE)
          LabyPlaySound(#SOUND_OW)
          DamagePlayer( *CurrentPlayer, 1, #DAMAGE_TYPE_ICE, #ROD_FREEZING )
          LabyDelay(Options\delay_animation)
        EndIf
        *CurrentPlayer\EndTurn = #True
        ProcedureReturn #False
      EndIf
            
    ;Spot hidden treasure?
    Case #FIELD_HIDDEN_TREASURE
      If Not *CurrentPlayer\SkillsKnown[#SKILL_UNAUFMERKSAM]
        If *CurrentPlayer\SkillsKnown[#SKILL_SCHATZJAEGER] Or get_chance(#CHANCE_TREASURE) < PlayerGetFindTreasureSkill(*CurrentPlayer)
          *Tile\Foreground = #FIELD_HIDDEN_TREASURE2
          LabyPlaySound(#SOUND_EVASION)
          laby_screen()
          ScoreEvent(*CurrentPlayer, #SCORE_FOUND_HIDDEN_TREASURE)
          LabyDelay(Options\delay_animation)
          main_wait_release = #True
          ProcedureReturn #False
        EndIf
      EndIf
      
    ;Unexplored room
    Case #FIELD_QUESTIONMARK
      If *CurrentPlayer\creature_typ
        message("MESSAGE_0783",#COLOR_WHITE)
        ProcedureReturn #False
      Else        
        
        ;Find out which room this is!
        ForEach *Level\RoomList()
          If *Tile\stat2 = *Level\RoomList()\nr_in_level
            ;Found you!
            Break
          EndIf  
        Next
        
        ;Player has Visions?
        If *Level\RoomList()\visions And *CurrentPlayer\SkillsKnown[#SKILL_VISIONEN]
          *Level\RoomList()\visions = #False
          DescribeRoomContent( *Level\RoomList()\Type$ )
        Else
          ExploreRoom( *Level\RoomList() )
        EndIf
        ProcedureReturn #False
          
      EndIf
      
    Case #FIELD_RUNE3
      If *CurrentPlayer\creature_typ <> 0 And *CurrentPlayer\creature_typ <> #CREATURE_COMPANION
        message("MESSAGE_0648",#COLOR_GREY)
        main_wait_release = #True
        ProcedureReturn #False
      EndIf
      
      ;Closed door
    Case #FIELD_DOOR2
      If Not etheral
        If spell_active(#SPELL_DOOR_SMASH)
          LabyPlaySound(#SOUND_EARTH)
          LabyPlaySound(#SOUND_CRACK)
          LabyPlaySound(Random(12)+1)
          ScoreEvent(*CurrentPlayer, #SCORE_OPEN_DOOR)
          cleartile(TileX, TileY, *Level)
          los_matrix(-1,-1) ;clear los chache
          laby_screen()
          LabyDelay(Options\delay_animation)
        ElseIf *CurrentPlayer\SkillsKnown[#SKILL_PAWS]
          LabyPlaySound(#SOUND_OW)
          message("MESSAGE_0800",#COLOR_WHITE)
          ; Picklocks
        ElseIf *CurrentPlayer\SkillsKnown[#SKILL_SCHLOESSER_OEFFNEN] Or *Tile\stat1 = 2 ; unlocked?
          If *Tile\stat1 = 1 ; Reinforced?
            message("MESSAGE_0524",#COLOR_WHITE)
          Else
            LabyPlaySound(#SOUND_OPEN_DOOR)
            GetTile(TileX, TileY, *Level)\Foreground = #FIELD_OPEN_DOOR
            los_matrix(-1,-1) ;clear los chache
            laby_screen()
            ScoreEvent(*CurrentPlayer, #SCORE_OPEN_DOOR)
            LabyDelay(Options\delay_animation)
          EndIf
        Else
          LabyPlaySound(#SOUND_OW)
          message("MESSAGE_0185",#COLOR_WHITE)
          main_wait_release = #True
        EndIf
        ProcedureReturn #False
      EndIf
      
    Case #FIELD_WATERMONSTER
      monsterID = *Tile\stat1
      Protected monsterStatus.w = *Tile\stat2
      If HasLevelMod(*Level,#LEVELMOD_ALERTED_MONSTERS)
        monsterStatus = #MONSTERSTATUS_ALERT
      EndIf

      
      ;Fix invalid monsters
      If Not IsMonster(monsterID)
        monsterID = GenerateRandomMonster(*Level\DungeonLevel, #RANDOM_WATER_MONSTER)
      EndIf
      
      DoRiseAnimationWater(*CurrentPlayer, monster(monsterID)\sprite)
    
      SetTile(TileX, TileY, *Level, #FIELD_WATER)
      SpawnMonster(TileX, TileY, *Level, monsterID, monster(monsterID)\life, monsterStatus,0,0,#True)
      laby_screen()
      main_wait_release = #True
      LabyPlaySound(#SOUND_SPLASH)
      ProcedureReturn #False
            
  EndSelect
  
  ;Undetected Trap
  If fields(*Tile\Foreground)\IsTrap And *Tile\stat2 > -1
    If *Tile\stat2 < PlayerGetFindTrapSkill(*CurrentPlayer)
      *Tile\stat2 = -1             ;Revealed
      LabyPlaySound(#SOUND_EVASION)
      RenderScene()
      EndScreenDelay(Options\delay_animation)
      ScoreEvent(*CurrentPlayer, #SCORE_TRAP_DETECT)
      main_wait_release = #True ;stop keyboard movement (for now)
      ClearList(MovementList()) ;stop mouse movement (for now)
      ProcedureReturn #False
    EndIf
  EndIf
  
  ;Undead that rise from bones
  If fields(*Tile\Foreground)\HasBones
    If Not spell_active(#SPELL_SONG_OF_DEATH) And Not *Monster
      Protected itemDrop = #True
      monsterID = *Tile\stat1
      
      ;hades' curse  makes them all rise ->Generate random monster
      If Not IsMonster(monsterID) And PlayerHasCurse(*CurrentPlayer, #CURSE_DES_HADES)
        monsterID = GenerateRandomMonster(*Level\DungeonLevel, #RANDOM_BONE_LURKER_MONSTER)
        itemDrop = #False ;no drops from extra monsters generated by curse
      EndIf
      
      ;Restore xmod and ymod
      xmod = TileX - *CurrentPlayer\character_x
      ymod = TileY - *CurrentPlayer\character_y
      
      Protected status.u = #MONSTERSTATUS_NORMAL
      If HasLevelMod(*Level,#LEVELMOD_ALERTED_MONSTERS)
        status = #MONSTERSTATUS_ALERT
      EndIf

      
      ;Spawn the monster?
      If IsMonster(monsterID)
        LabyPlaySound(#SOUND_MOAN)
        DoRiseAnimation(0, monster(monsterID)\sprite)
        cleartile(TileX, TileY, *Level,#True)
        SpawnMonster(TileX, TileY, *Level,monsterID,#PB_Default,status,0,0,itemDrop)
        *CurrentPlayer\Speed = 0
        main_wait_release = #True
        *CurrentPlayer\EndTurn = #True
        ProcedureReturn #False
      EndIf
    EndIf
  EndIf

  ;All OK!
  ProcedureReturn #True
EndProcedure

; --------------------------------------------------------------------------------------

Procedure PlayerDoMove(*Player.character_data, Direction.b)
  
  Shared frame, framestep
  Shared spell_x, spell_y
  Protected i.w
  
  ;Reset movement
  xmod = 0
  ymod = 0
  
  ;Check if we do not abort a charge
  If *Player\charge > 0
    If *Player\charge <> Direction
      *Player\EndTurn = #True
      ProcedureReturn
    EndIf
  EndIf

  ;Drunk?
  Protected stagger.w = 30
  If *Player\SkillsKnown[#SKILL_DRUNKEN_MASTER]
    stagger = 5
  EndIf
  If *Player\betrunken > 0 And MyRand(#CHANCE_COINTOSS,99) < stagger
    Repeat
      i = Random(4)
      xmod = neighbour(i)\x
      ymod = neighbour(i)\y
    Until Not TileIsImpassable(*Player\character_x+xmod, *Player\character_y+ymod, PlayerGetInLevel(*Player))
    
    ;We face the direction we intended to move
    Select Direction        
      Case #MOVE_LEFT
        *Player\face = 3
        
      Case #MOVE_DOWN
        *Player\face = 2
        
      Case #MOVE_RIGHT
        *Player\face = 1
        
      Case #MOVE_UP
        *Player\face = 0
    EndSelect    
  Else
    
    ;Determine the direction we are moving
    Select Direction
        
      Case #MOVE_LEFT
        *Player\face = 3
        xmod = -1
        ymod = 0
        
      Case #MOVE_DOWN
        *Player\face = 2
        xmod = 0
        ymod = 1
        
      Case #MOVE_RIGHT
        *Player\face = 1
        xmod = 1
        ymod = 0
        
      Case #MOVE_UP
        *Player\face = 0
        xmod = 0
        ymod = -1
        
    EndSelect
    
  EndIf
  
  ; Do we move ?
  If CheckMovement()

    ;bewegt = 1

    If *Player\SkillsKnown[#SKILL_STURMANGRIFF] And *Player\charge
      *Player\charge = *Player\face + 1
      *Player\charge_counter = *Player\charge_counter + 1
      GenerateEffectList(*Player)
    Else ;charging 
      *Player\Speed = *Player\Speed - 1
    EndIf

    *Player\Statistics\TotalSteps + 1
    
    ;Reset the miss counter
    *Player\ConsecutiveMisses = 0
    
    Protected time.i, starttime.i = ElapsedMilliseconds()

    ;Animate movement
    For i = 4 To 32 Step 4

      ;Frame steps
      framestep + 1
      If framestep > 3
        framestep = 0
        frame ! 1
      EndIf
      
      ;First clear sceen
      ClearScreen(0)
      
      ;Draw labyrinth
      RenderScene(xmod*i*(-1) , ymod*i*(-1))
      
      If xmod < 0
        ClipSprite(#SPRITE_CLEANER, 0, 0, 32, 11*32)
        DisplayTransparentSprite(#SPRITE_CLEANER, 11*32 , 0)
      EndIf
      If ymod < 0
        ClipSprite(#SPRITE_CLEANER, 0, 0, 11*32, 32)
        DisplayTransparentSprite(#SPRITE_CLEANER, 0 , 11*32 )
      EndIf

      ;Draw the mainscreen GUI
      RenderGUI(#False, #False)
      
      ;Finish frame
      read_mouse()                        ;read input to allow mouse movement while moving

      time = ElapsedMilliseconds() - starttime
      time = (Options\delay_animation2 * i) / 2 - time
      If time < 0
        EndScreenDelay(0)
      Else
        EndScreenDelay(time)
     EndIf
      

    Next
    
    ;Save old position
    *Player\OldPosition\x = *Player\character_x
    *Player\OldPosition\y = *Player\character_y
    
    ;New position
    *Player\character_x + xmod
    *Player\character_y + ymod
    
    ;Reset targeting
    spell_x = 0
    spell_y = 0
    
    ;Is there a trap here?
    If fields(GetTileForeground(*Player\character_x, *Player\character_y, PlayerGetInLevel(*Player)))\IsTrap
      PlayerTriggerTrap(*Player)
    EndIf
    
    sonderfeld()
  EndIf
  
EndProcedure

; --------------------------------------------------------------------------------------
Procedure ReadPlayerMovement(*Player.character_data)
  
  If Not main_wait_release
    
    ;#PB_KEY_Right
    If LabyKeyPressed(#PB_Key_Right, -150)
      PlayerDoMove(*CurrentPlayer, #MOVE_RIGHT)
      
    ;#PB_KEY_Left
    ElseIf LabyKeyPressed(#PB_Key_Left, -150)
      PlayerDoMove(*CurrentPlayer, #MOVE_LEFT)
      
    ;#PB_KEY_Up
    ElseIf LabyKeyPressed(#PB_Key_Up, -150)
      PlayerDoMove(*CurrentPlayer, #MOVE_UP)
      
    ;#PB_KEY_Down
    ElseIf LabyKeyPressed(#PB_Key_Down, -150)
      PlayerDoMove(*CurrentPlayer, #MOVE_DOWN)
    EndIf
  EndIf

  ;Mouse movement?
  If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
    Protected MoveDirection.b
    
    ;Is the mouse over the player? (activate tile)
    If MouseInput\x > 160 And MouseInput\x < 192 And MouseInput\y >= 160 And MouseInput\y <= 192
      MouseInput\LeftButton_wait_release = #True
      PlayerActivateTile(*CurrentPlayer)
      
      ; Right
    ElseIf MouseInput\x > 192 And MouseInput\x < 224 And MouseInput\y >= 160 And MouseInput\y <= 192
      MouseInput\LeftButton_wait_release = #True
      MoveDirection = #MOVE_RIGHT
      
      ; Left
    ElseIf MouseInput\x > 128 And MouseInput\x < 160 And MouseInput\y >= 160 And MouseInput\y <= 192
      MouseInput\LeftButton_wait_release = #True
      MoveDirection = #MOVE_LEFT
      
      ; Down 
    ElseIf MouseInput\x > 160 And MouseInput\x < 192 And MouseInput\y >= 192 And MouseInput\y <= 224
      MouseInput\LeftButton_wait_release = #True
      MoveDirection = #MOVE_DOWN
      
      ; Up
    ElseIf MouseInput\x > 160 And MouseInput\x < 192 And MouseInput\y >= 128 And MouseInput\y <= 160
      MouseInput\LeftButton_wait_release = #True
      MoveDirection = #MOVE_UP
    EndIf
    
    If MouseInput\x < 370 And MouseInput\y <= 370
      MouseInput\LeftButton_wait_release = #True
      
      ForEach MovementList()
        If movementlist()\x > *Player\character_x
          MoveDirection = #MOVE_RIGHT
        ElseIf movementlist()\x < *Player\character_x
          MoveDirection = #MOVE_LEFT
        ElseIf movementlist()\y > *Player\character_y
          MoveDirection = #MOVE_DOWN
        ElseIf movementlist()\y < *Player\character_y
          MoveDirection = #MOVE_UP
        Else
          Continue
        EndIf
        
        PlayerDoMove(*Player, MoveDirection)
        
        ;Turn has ended?
        If *Player\Speed < 1  Or *Player\EndTurn
          Break
        EndIf        
      Next
      
    EndIf

  EndIf

  ;skill mouse activation in main screen
  If MouseInput\RightButton And Not MouseInput\RightButton_wait_release And mouse_tile_x
    MouseInput\RightButton_wait_release = #True
    Protected *Slot.QuickbarSlot = *Player\Quickbar[*Player\right_mouse_modus] 
    If *Slot\Type <> #QUICKBAR_EMPTY
      mouse_tile_clicked = #True
      UseQuickbarSlot(*Player, *Player\right_mouse_modus - *Player\QuickbarRow, #False)
      mouse_tile_clicked - #False
    EndIf
  EndIf

EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 445
; FirstLine = 420
; Folding = -
; EnableXP
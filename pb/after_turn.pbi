
Procedure AmbushPlayer(*Player.character_data, MonsterID.w = -1)
  Protected water.w
  
  Shared xmod, ymod
  
  Protected x.w = *Player\character_x
  Protected y.w = *Player\character_y
  Protected landmode.w = 0
  Protected landcount.w = 0
  Protected watermode.w = 0
  Protected watercount.w = 0
  Protected mode.w = 0
  Protected bit.w = 1
  Protected k.w
  Protected *Level.World = PlayerGetInLevel(*Player)
  
  For k = 1 To 4
    xmod = neighbour(k)\x
    ymod = neighbour(k)\y
    If TileIsFreeForMonster(x+xmod, y+ymod, *Level, #False )
      landmode = landmode | bit
      landcount + 1
    EndIf
    If TileIsFreeForMonster(x+xmod, y+ymod, *Level, #True )
      watermode = watermode | bit
      watercount + 1
    EndIf
    bit = bit * 2
  Next
  
  If watercount > landcount
    mode = watermode
    water = #True
  ElseIf landcount > 0
    mode = landmode
    water = #False
  Else
    ProcedureReturn 0 ;no free room for any monster
  EndIf
  
  ; Generate random monster?
  If MonsterID = -1 
    If water
      MonsterID = GenerateRandomMonster( max(*Level\DungeonLevel,*Player\Statistics\LevelsExplored), #RANDOM_AMBUSH_WATER_MONSTER )
    Else
      MonsterID = GenerateRandomMonster( max(*Level\DungeonLevel,*Player\Statistics\LevelsExplored), #RANDOM_AMBUSH_LAND_MONSTER )
    EndIf
    If MonsterID < 0 ;no random monster of this level exists!
      ProcedureReturn 0 ;ambsh failed
    EndIf      
    ;monster IS specified
  Else 
    If MonsterHasType(MonsterID, #TYPE_WATER)
      mode = watermode
      If watercount = 0
        ProcedureReturn 0 ;no free room for specified monster
      EndIf
    Else
      mode = landmode
      If landcount = 0
        ProcedureReturn 0 ;no free room for specified monster
      EndIf
    EndIf
  EndIf
  
  If MonsterHasTrait(MonsterID, #MONSTERABILITY_FLIEGT) ;flyers can spawn over land and water
    mode = landmode | watermode
  EndIf
  
  If mode = watermode
    DoRiseAnimationWater(*Player, monster(MonsterID)\sprite, watermode)
  Else
    DoRiseAnimation(0, monster(MonsterID)\sprite, mode)
  EndIf
  
  LOG_VERBOSE("ambush: "+monster(MonsterID)\hash)
  
  Protected status.u = #MONSTERSTATUS_NORMAL
  If HasLevelMod(*Level,#LEVELMOD_ALERTED_MONSTERS)
    status = #MONSTERSTATUS_ALERT
  EndIf
  
  bit = 1
  For k.w = 1 To 4
    xmod = neighbour(k)\x
    ymod = neighbour(k)\y
    If mode & bit
      SpawnMonster(x+xmod,y+ymod,*Level,MonsterID,#PB_Default,status)
    EndIf
    bit = bit * 2
  Next
  laby_screen()
  
  ProcedureReturn mode
  
EndProcedure

; --------------------------------------------------------------------------------
; counts down timers on duration spells
Procedure ReduceDuration(*Player.character_data)
  ForEach *Player\Enchantments()
    With *Player\Enchantments()
      If \SpellID = #SPELL_INVISIBILITY And \Power > 1
        \Power = \Power - 1  ;re-stabilize invisibility if needed
      EndIf
      If \Duration > 1
        \Duration - 1
      ElseIf \Duration <> #ENDLESS 
        DeleteEnchantment( *Player )
      EndIf
    EndWith
  Next
EndProcedure
; --------------------------------------------------------------------------------
;This procedure ends a player turn. Monsters can attack, thirst and hunger kick in, 
;new monsters can spawn, spells duration wear out, etc.
Procedure PlayerEndTurn(*Player.character_data)
  
  Shared xmod, ymod
  
  ;Get pointer to current level
  Protected *Level.World = PlayerGetInLevel(*Player)
  Protected *Monster.monster_type = #Null
  Protected x.w , y.w, sttX.w, sttY.w, endX.w, endY.w
  Protected i.w , j.w, k.w
  
  ;Dead players always end their turn instantly
  If *CurrentPlayer\Status <> #PLAYERSTATUS_ALIVE
    ProcedureReturn #True
  EndIf
  
  ;Redraw screen so any remainder of last turn is gone (spell effects, dead monsters, etc.)
  laby_screen()
  
  ;One more turn spent
  *Player\Statistics\Turns + 1
  
  ;Remove metamagic
  terminate_meta_magic()
  
  If *Player\weaving_reset_mode = #WEAVING_RESET_END_TURN
    *Player\spellweaving = 1
    UpdateQuickbarSpells(*Player) ;grey or not
  EndIf
  
  ;Optimization, we dont need to loop through the entire level. We only care for tiles that are close to the player
  If *Level\Size > 60
    sttX = Max(0, *Player\character_x - 20)
    sttY = Max(0, *Player\character_y - 20)
    endX = Min(*Level\Size, *Player\character_x + 20)
    endY = Min(*Level\Size, *Player\character_y + 20)
  Else
    sttX = 0
    sttY = 0
    endX = *Level\Size
    endY = *Level\Size
  EndIf
  
  
  ;Remove AlreadyDamaged flag on every monster
  For x = sttX To endX
    For y = sttY To endY
      *Monster.monster_type = GetTileMonster(x, y, *Level)
      If *Monster
        *Monster\AlreadyDamaged = #False
      EndIf
    Next
  Next
  
  ;Players who end turn inside walls take damage
  If fields(GetTileBackground(*Player\character_x, *Player\character_y, *Level))\block_walk And Not PlayerHasEnchantment(*Player, #SPELL_WALL_WALK)
    DamagePlayer(*Player, 10, #DAMAGE_TYPE_TRUE, #ROD_SUFFOCATION)
  EndIf
  
  ; Do thirst
  Protected turn.l = *Player\Statistics\TotalSteps
  Protected AddVal.w = 0
  
  If *Player\creature_typ = 0
    If *Player\SkillsKnown[#SKILL_VAMPIRISM]
      *Player\DurstFraction = *Player\DurstFraction + Options\ThirstScale *0.34
    Else
      *Player\DurstFraction = *Player\DurstFraction + Options\ThirstScale
      If PlayerHasItem(*Player, #OBJECT_KETTE1) Or PlayerHasEnchantment(*Player, #SPELL_SELF_HYPNOSIS)
        *Player\DurstFraction = *Player\DurstFraction - Options\ThirstScale / 2
      EndIf
      If *Level\LevelType = #LEVELTYPE_DESERT
        *Player\DurstFraction = *Player\DurstFraction + Options\ThirstScale * 2
      EndIf
    EndIf
    If PlayerHasCurse(*Player, #CURSE_DER_NAIADEN)
      *Player\DurstFraction = *Player\DurstFraction + Options\ThirstScale
    EndIf
    AddVal = *Player\DurstFraction / 100
    *Player\Durst = *Player\Durst +  AddVal
    *Player\DurstFraction = *Player\DurstFraction - 100*AddVal
    
    If *Player\Durst < #DEHYDRATION_1
      *Player\verdursten = 0
    EndIf
    If *Player\Durst >= #DEHYDRATION_1 And *Player\Durst < #DEHYDRATION_2
      *Player\verdursten = 1
    EndIf
    If *Player\Durst >= #DEHYDRATION_2 And *Player\Durst < #DEHYDRATION_3
      *Player\verdursten = 2
    EndIf
    If *Player\Durst >= #DEHYDRATION_3 And *Player\Durst < #DEHYDRATION_4
      *Player\verdursten = 3
      DamagePlayer( *Player, 1, #DAMAGE_TYPE_TRUE, #ROD_THIRST )
    EndIf
    If *Player\Durst >= #DEHYDRATION_4
      *Player\verdursten = 4
      DamagePlayer( *Player, 2 + ( *Player\Durst - #DEHYDRATION_4 ) / 50, #DAMAGE_TYPE_TRUE, #ROD_THIRST )
    EndIf
  EndIf
  
  ;Hunger!
  If Not *Player\SkillsKnown[#SKILL_VAMPIRISM] And *Player\creature_typ = 0
    *Player\HungerFraction = *Player\HungerFraction + Options\HungerScale
    If PlayerHasItem(*Player, #OBJECT_KETTE2) Or PlayerHasEnchantment(*Player, #SPELL_SELF_HYPNOSIS)
      *Player\HungerFraction = *Player\HungerFraction - Options\HungerScale / 2
    EndIf
    If PlayerHasCurse(*Player, #CURSE_DES_DAGDA)
      *Player\HungerFraction = *Player\HungerFraction + Options\HungerScale
    EndIf
    If *Player\SkillsKnown[#SKILL_GLUTTONY]
      *Player\HungerFraction = *Player\HungerFraction + Options\HungerScale
    EndIf
    AddVal = *Player\HungerFraction / 100
    *Player\Hunger = *Player\Hunger +  AddVal
    *Player\HungerFraction = *Player\HungerFraction - 100*AddVal
    
    ;determine effects of hunger level
    Select *Player\hunger
      Case 0 To #STARVING_1-1
        *Player\verhungern = 0
        
      Case #STARVING_1 To #STARVING_2-1
        *Player\verhungern = 1
        
      Case #STARVING_2 To #STARVING_3-1
        *Player\verhungern = 2
        
      Case #STARVING_3 To #STARVING_4-1
        *Player\verhungern = 3
        
      Case #STARVING_4 To #STARVING_5-1
        *Player\verhungern = 4
        DamagePlayer( *Player, 1, #DAMAGE_TYPE_TRUE, #ROD_HUNGER )
        
      Default
        *Player\verhungern = 5
        DamagePlayer( *Player, 2 + ( *Player\hunger - #STARVING_5 ) / 50, #DAMAGE_TYPE_TRUE, #ROD_HUNGER )
        
    EndSelect
    
  EndIf
  
  ; Manaschwund?
  If HasLevelMod(*Level, #LEVELMOD_MANASCHWUND)
    If *Player\mana > 0
      *Player\mana = *Player\mana - 1
    EndIf
  EndIf
  
  ;Burn out candles, torches and oil lamps
  For i = 1 To *Player\MaxInventory 
    If Not *Player\Inventory[i]
      Continue
    EndIf
    
    If *Player\Inventory[i]\Equipped And item(*Player\Inventory[i]\ItemID)\type = #ITEMTYPE_LIGHT
      *Player\Inventory[i]\status = *Player\Inventory[i]\status - 1
      If *Player\Inventory[i]\status < 1
        PlayerUnEquipItem(*Player, i)
        
        ;Candles and torches burn completely out!
        If *Player\Inventory[i]\ItemID = #OBJECT_CANDLE Or *Player\Inventory[i]\ItemID = #OBJECT_FACKEL1
          RemoveInventoryItem(i)
        EndIf
        
      EndIf
    EndIf
  Next
  
  ;Curses
  If PlayerHasCurse(*Player, #CURSE_DER_TIAMAT)
    DamagePlayer( *Player, 1, #DAMAGE_TYPE_TRUE, #ROD_TIAMAT )
  EndIf
  
  If PlayerHasCurse(*Player, #CURSE_MANABURN)
    If *Player\Mana > 0
      Protected burn_dam.u = (*Player\Mana / #POISON_DAMAGE_FACTOR ) +1
      *Player\Mana = *Player\Mana - burn_dam
      DamagePlayer( *Player, burn_dam, #DAMAGE_TYPE_MAGIC, #ROD_MANABURN )
    Else ;generously end the mana burn if player runs out of mana
      ForEach *Player\CurseList()
        If *Player\CurseList()\CurseID = #CURSE_MANABURN
          DeleteElement( *Player\CurseList() )
          Break
        EndIf
      Next
    EndIf
  EndIf
  
  ForEach *Player\CurseList()
    *Player\CurseList()\Duration = *Player\CurseList()\Duration - 1
    If *Player\CurseList()\Duration < 1
      DeleteElement( *Player\CurseList() )
    EndIf
  Next
  
  ;Reduce drunkedness
  If *Player\betrunken > 0
    *Player\betrunken - 1
  EndIf
  
  ;Disease
  If *Player\krankheit > 0
    
    ;20% chance to take damage from disease
    If get_chance(#CHANCE_PLAYER_RESIST) <= 20
      DamagePlayer( *Player, myRand(#RNG_MONSTER_DAMAGE,*Player\krankheit) + 1, #DAMAGE_TYPE_INNER_POISON, #ROD_DISEASE )
    EndIf
    
    ;5% disease becomes worse
    If get_chance(#CHANCE_PLAYER_RESIST) <= 5
      *Player\krankheit + 1
    EndIf
    
    ;Reduce duration of disease
    *Player\krankheitdauer - 1
    If *Player\krankheitdauer = 0
      *Player\krankheit = 0
    EndIf
  EndIf
  
  ;Poison
  If *Player\poison = 1   ; Gift ausgestanden ?
    DamagePlayer( *Player, 1, #DAMAGE_TYPE_INNER_POISON, #ROD_POISON )
    *Player\poison = 0
    ; Giftlehre
    Protected learnfactor.i = 1
    
    ;Fast learner skill doubles the chance of learning something
    If *Player\SkillsKnown[#SKILL_FAST_LEARNER]
      learnfactor = 2
    EndIf
    
    If get_chance(#CHANCE_LORE) < 10*learnfactor
      message2("MESSAGE_0625","MESSAGE_0623",#COLOR_GREEN)
      GenerateStatchecksum(*Player,#False)
      *Player\giftlehre + 1
      GenerateStatchecksum(*Player,#True)
    EndIf
  EndIf
  If *Player\poison > 1
    Protected poison_dam.w = (*Player\poison / #POISON_DAMAGE_FACTOR ) +1
    
    ;Reduce poison duration
    If Not PlayerHasCurse(*Player, #CURSE_DES_APOPHIS)
      *Player\poison = *Player\poison - poison_dam
      ; Giftlehre?
      If *Player\poison > 1
        If get_chance(#CHANCE_PERCENT) < *Player\giftlehre * 2
          *Player\poison = *Player\poison - 1
        EndIf
      EndIf
    Else
      message("MESSAGE_0256",#COLOR_GREY)
    EndIf
    
    ;Poison damage
    DamagePlayer( *Player, poison_dam, #DAMAGE_TYPE_INNER_POISON, #ROD_POISON )
  EndIf
  
  ;Stop here if player died already
  If *Player\Status <> #PLAYERSTATUS_ALIVE
    ProcedureReturn #True
  EndIf
  
  ;players standing on a tile get hurt if it is harmful (poison/fire etc.)
  ;moving players get hurt when stepping onto tile already so we skip them
  With *Player
    If LastElement( \OldTurns() )
      If (\OldTurns()\Pos\x = \character_x) And (\OldTurns()\Pos\y = \character_y)
        harmful_tile(*Player)
        ;Stop here if player died already
        If \Status <> #PLAYERSTATUS_ALIVE
          ProcedureReturn #True
        EndIf
      EndIf
    EndIf
  EndWith
  
  ;Regeneration spell?
  If PlayerHasEnchantment(*Player, #SPELL_REGENERATION) And Not *Player\SkillsKnown[#SKILL_VAMPIRISM]
    HealPlayer(*Player, 1)
  EndIf
  
  ; Song of Wealth ?
  If PlayerHasEnchantment(*Player, #SPELL_SONG_OF_WEALTH)
    PlayerGiveGold(*Player, 1)
  EndIf
  
  ; Song of Life ?
  If PlayerHasEnchantment(*Player, #SPELL_SONG_OF_LIFE) > 0 And Not *Player\SkillsKnown[#SKILL_VAMPIRISM] And (turn % 3) = 0
    HealPlayer(*Player, 1)
  EndIf
  
  ;Lower duration of summoned items
  For i = 1 To *Player\MaxInventory 
    If *Player\Inventory[i] And *Player\Inventory[i]\ItemID
      If *Player\Inventory[i]\Duration > 0
        If *Player\Inventory[i]\Duration = 1
          LabyPlaySound(#SOUND_POP)
          RemoveInventoryItem(i)
          Continue
        Else
          *Player\Inventory[i]\Duration - 1
        EndIf
      EndIf
      ;also lower duration time of duration effect items
      Protected ItemID.w = *Player\Inventory[i]\ItemID
      If *Player\Inventory[i]\Equipped And item(ItemID)\qualitaet = #QUALITY_DURATION And item(ItemID)\attri1 > 0
        *Player\Inventory[i]\status = *Player\Inventory[i]\status - 1
        If *Player\Inventory[i]\status = 0
          TerminateEnchantment(item(ItemID)\attri2, ItemID)
          RemoveInventoryItem(i)
          AddMessage(*Player,GetString(item(ItemID)\hash+"_name")+" "+GetString("MESSAGE_0257"),#COLOR_WHITE)
        EndIf
      EndIf
    EndIf
  Next
  
  ;time stop prevents all actions below this
  If PlayerHasEnchantment(*Player, #SPELL_TIMESTOP)
    ReduceDuration(*Player) ;enchantments for caster still go down as he would not stop time for himself
    *Player\EndTurn = #False
    main_wait_release = #True
    *Player\Speed = PlayerGetMaxSpeed(*Player)
    GenerateEffectList(*Player)
    UpdateQuickbarSpells(*Player)
    
    ProcedureReturn #False
  EndIf
  
  ;Save old turn data for time travel
  LastElement( *Player\OldTurns() )
  If ListSize(*Player\OldTurns()) = 0 Or *Player\OldTurns()\Pos\x <> *Player\character_x Or *Player\OldTurns()\Pos\y <> *Player\character_y Or *Player\Lifepoints <> *Player\OldTurns()\Life
    AddElement( *Player\OldTurns() )
    With *Player\OldTurns()
      \Pos\x = *Player\character_x
      \Pos\y = *Player\character_y
      \LevelID = *Player\Level
      \DungeonID = *Player\Dungeon
      \Facing = *Player\Face
      
      \Life = *Player\Lifepoints
      \MaxLife = *Player\MaxLifepoints
      \Mana = *Player\Mana
      \MaxMana = *Player\MaxMana
      
      \Hunger = *Player\Hunger
      \Thirst = *Player\Durst
      \Poison = *Player\Poison
      \Disease = *Player\krankheit
      \DiseaseDuration = *Player\krankheitdauer
      \Drunk = *Player\betrunken
    EndWith
  EndIf
  
  ;Keep up to 10 turns of history, but no more
  While ListSize( *Player\OldTurns() ) > 10
    FirstElement( *Player\OldTurns() )
    DeleteElement( *Player\OldTurns() )
  Wend
  
  ;Lullaby of Sleep
  If PlayerHasEnchantment(*Player, #SPELL_LULLABY_OF_SLEEP)
    
    ;Check surrounding tiles
    For x = -6 To 6
      For y = -6 To 6
        ;Outside the map?
        If *Player\character_x+x < 0 Or *Player\character_y+y < 0 Or *Player\character_x+x > *Level\Size Or *Player\character_y+y > *Level\Size
          Continue
        EndIf
        
        ;Is there  a monster there?
        *Monster.monster_type = GetTileMonster(*Player\character_x+x, *Player\character_y+y, *Level)
        If *Monster
          If (Not MonsterHasTrait(*Monster\number,#MONSTERABILITY_SLEEPIMMUNE)) And 
             *Monster\status <> #MONSTERSTATUS_SCHLAEFT And
             *Monster\status <> #MONSTERSTATUS_FREUND And
             (Not MonsterHasTrait(*Monster\number,#MONSTERABILITY_DEAF) )
            If get_chance(#CHANCE_MONSTER_RESIST) <= 50
              Protected spell_x.w = *Monster\x - *Player\character_x
              Protected spell_y.w = *Monster\y - *Player\character_y
              LabyPlaySound(#SOUND_SLEEP)
              
              For j = 1 To 2
                For i = 1 To 8
                  ClipSprite(#SPRITE_TILESET_FX, i*31-31, 12*31+11, 31, 31)
                  DisplayTransparentSprite(#SPRITE_TILESET_FX, 160+spell_x*32, 160+spell_y*32)
                  EndScreenDelay()
                Next
              Next
              
              *Monster\status = #MONSTERSTATUS_SCHLAEFT
            EndIf
          EndIf
        EndIf
      Next
    Next
    
  EndIf
  
  
  ;Hymn of death
  If PlayerHasEnchantment(*Player, #SPELL_HYMN_OF_DEATH)
    ;Check surrounding tiles
    For x = -6 To 6
      For y = -6 To 6
        ;Outside the map?
        If *Player\character_x+x < 0 Or *Player\character_y+y < 0 Or *Player\character_x+x > *Level\Size Or *Player\character_y+y > *Level\Size
          Continue
        EndIf
        
        ;Is there  a monster there?
        *Monster.monster_type = GetTileMonster(*Player\character_x+x, *Player\character_y+y, *Level)
        If *Monster
          If ( MonsterHasType( *Monster\number, #TYPE_ANIMAL ) Or MonsterHasType( *Monster\number, #TYPE_HUMAN ) ) And
             Not MonsterHasTrait(*Monster\number,#MONSTERABILITY_DEAF)
            If get_chance(#CHANCE_MONSTER_RESIST) <= 20 And Not resists_banish(*Monster\number)
              spell_x = *Monster\x - *Player\character_x
              spell_y = *Monster\y - *Player\character_y
              LabyPlaySound(#SOUND_OW)
              For j = 1 To 2
                For i = 1 To 8
                  ClipSprite(#SPRITE_TILESET_FX, i*31-31, 12*31+11, 31, 31)
                  DisplayTransparentSprite(#SPRITE_TILESET_FX, 160+spell_x*32, 160+spell_y*32)
                  EndScreenDelay()
                Next
              Next
              
              KillMonster(*Monster)
            EndIf
          EndIf
        EndIf
      Next
    Next
    
  EndIf
  
  Protected akt_hinterhalt.w = 0
  ;Ambush?
  If Not PlayerHasEnchantment(*Player, #SPELL_SONG_OF_LONELINESS)
    *Player\hinterhalt + Options\AmbushRateScale
    If PlayerHasCurse(*Player, #CURSE_DES_MARDUK)
      *Player\hinterhalt + Options\AmbushRateScale
    EndIf
    akt_hinterhalt = *Player\hinterhalt - 30*100
    If HasLevelMod(*Level, #LEVELMOD_HINTERHALTE)
      ;*Player\hinterhalt + 2
      akt_hinterhalt = akt_hinterhalt * 2
    EndIf
  EndIf
  
  
  If Not skip_monster_turn
    
    If akt_hinterhalt > 0 Or #DEBUG_SWITCH_AMBUSHES
      If MyRand(#CHANCE_MONSTERSPAWN,100*100) < akt_hinterhalt Or
         (#DEBUG_SWITCH_AMBUSHES And Random(100) > 66)
        
        If *Player\SkillsKnown[#SKILL_GEFAHREN_SPUEREN]
          If get_chance(#CHANCE_MONSTERSPAWN) < 50
            ;skip ambush with 50%
            *Player\hinterhalt = 0
          EndIf
        EndIf
        
        If *Player\hinterhalt 
          Protected mode.w = AmbushPlayer(*Player)
          If mode > 0 ;there was room for at least 1 monster
            message("MESSAGE_0004",#COLOR_RED)
            *Player\hinterhalt = 0
            xmod = 0
            ymod = 0
          EndIf
          
        EndIf
      EndIf
    EndIf
    
    ;Loop through every monster and make it attack the player
    DoAllMonsterAttacks()
    
  EndIf
  skip_monster_turn = #False
  
  ;Let monsters regenerate and take poison damage (but only if all players have ended their turn)
  Protected AllPlayersAreFinished.b = #True
  ForEach PlayerList()
    
    ;Only count players that are on the same level
    If Not PlayersOnSameLevel(*Player, PlayerList())
      ;PrintN("levelskipped!")
      Continue  
    EndIf
    
    ;Are they finished?
    If Not PlayerList()\EndTurn
      AllPlayersAreFinished = #False
      Break
    EndIf
    
  Next
  
  ;This is only done once per all player turns
  If AllPlayersAreFinished
    
    ;For handling fear
    #MAX_FEARSTEPS = 8
    Structure FearData
      *Monster.monster_type
      Steps.w
    EndStructure    
    
    Protected NewList FearList.FearData()
    Protected NewList RegenerationList.Position()
    
    ;Loop through all monsters in the level
    For x = sttX To endX
      For y = sttY To endY
        *Monster.monster_type = GetTileMonster(x, y, *Level)
        
        ;Is there a monster here?
        If Not *Monster
          Continue
        EndIf
        
        ;Calculate position on screen
        Protected posx.w = *Monster\x - *Player\character_x
        Protected posy.w = *Monster\y - *Player\character_y
        
        ;Poisoned?
        If *Monster\poison
          
          ;Deal poison damage (piercing so it ignores resistance)
          DamageMonster(*Player, *Monster, 1 + (*Monster\poison / 10), #DAMAGE_TYPE_INNER_POISON)
          
          ;Stop here if it died
          If Not GetTileMonster(x, y, *Level)
            Continue
          EndIf
          
          ;Reduce poison duration
          *Monster\poison - ( 1 + (*Monster\poison / 10) )
        EndIf
        
        ;Blind or Charmed?
        If *Monster\status = #MONSTERSTATUS_BLIND Or *Monster\status = #MONSTERSTATUS_FREUND
          If *Monster\duration > 0
            *Monster\duration - 1
            If *Monster\duration = 0
              *Monster\status = #MONSTERSTATUS_NORMAL
            EndIf
          EndIf
        EndIf
        
        Protected iii.w, jjj.w
        ;Swarmed?
        If *Monster\status = #MONSTERSTATUS_SCHWARM
          *Monster\duration - 1
          If *Monster\duration = 0
            *Monster\status = #MONSTERSTATUS_NORMAL
          EndIf
          
          ; on screen?
          If IsOnScreen(*Monster\x, *Monster\y, *Player)
            LabyPlaySound(#SOUND_INSEKT)
            For jjj = 1 To 5
              For iii = 1 To 2
                RenderScene()
                ClipSprite(#SPRITE_TILESET_FX, iii*32-32, 14*32, 32, 32)
                DisplayTransparentSprite(#SPRITE_TILESET_FX, 160+posx*32,160+posy*32)
                EndScreenDelay()
              Next
            Next
          EndIf
          
          DamageMonster(*Player, *Monster, MyRand(#RNG_PLAYER_DAMAGE,5)+1, #DAMAGE_TYPE_NORMAL, #ENCHANT_PIERCING)
          ;Stop here if it died
          If Not GetTileMonster(x, y, *Level)
            Continue
          EndIf
        EndIf
        
        ; Regeneration ?
        If MonsterHasTrait(*Monster\number, #MONSTERABILITY_REGENERATION) And *Monster\hp < monster(*Monster\number)\life And Not *Monster\Poison
          If IsOnScreen(*Monster\x, *Monster\y, *Player)
            AddElement(RegenerationList())
            RegenerationList()\x = posx
            RegenerationList()\y = posy
          EndIf
          
          ;Heal some life
          *Monster\hp = Min( *Monster\hp + myRand(#RNG_MONSTER_DAMAGE,5)+1, monster(*Monster\number)\life )
        EndIf
        
        ;Feared?
        If *Monster\Fear
          Protected direction.w, steps.w
          Protected tryX.w, tryY.w
          Protected bestDistance.w, distance.w
          Protected AlreadyHandled.b
          
          ;Have we handled this one before?
          AlreadyHandled = #False
          ForEach FearList()
            If FearList()\Monster = *Monster
              If FearList()\Steps >= #MAX_FEARSTEPS
                AlreadyHandled = #PB_Default          ;we have run as far as we can for now
              Else
                AlreadyHandled = #True                ;we are running around a corner
              EndIf
              Break
            EndIf
          Next
          
          ;Can we run further?
          If AlreadyHandled = #PB_Default
            Continue
          EndIf
          
          ;Our current position and distance from player
          direction = 0
          steps = 0
          bestDistance = iAbs(*Player\character_x - *Monster\x) + iAbs(*Player\character_y - *Monster\y)
          
          ;Find out where we can run
          For i = 1 To 4                            ;direction (neighbour)
            For j = 1 To #MAX_FEARSTEPS             ;number of steps to run in that direction
              Protected *TryTile.laby_tile
              tryX = *Monster\x+neighbour(i)\x*j
              tryY = *Monster\y+neighbour(i)\y*j
              
              ;Outside map?
              If Not ValidLevelBounds(tryX, tryY, *Level)
                Break
              EndIf
              
              ;get new tile pointer
              *TryTile = GetTile(tryX, tryY, *Level)
              
              ;Invalid tile
              If *TryTile\Monster
                Continue
              EndIf
              
              ;Stop when we encounter a tile we cant walk through
              If TileIsImpassable(tryX, tryY, *Level) Or (fields(*TryTile\Background)\Water <> MonsterHasType(*Monster\number, #TYPE_WATER))
                Break
              EndIf
              
              ;Doors and unexplored rooms are not impassable, but we dont want monsters running through them
              If *TryTile\Foreground = #FIELD_QUESTIONMARK Or *TryTile\Foreground = #FIELD_DOOR2 Or *TryTile\Foreground = #FIELD_PORTCULIS2
                Break  
              EndIf
              
              ;This is a valid tile to run to, check if it is better to run here
              distance = iAbs(*Player\character_x - tryX) + iAbs(*Player\character_y - tryY)
              If distance > bestDistance
                bestDistance = distance
                steps = j
                direction = i
              EndIf
            Next
          Next
          
          ;Visual effects?
          GetTile(*Monster\x, *Monster\y, *Level)\Monster = #Null         ;remove pointer from old tile
          If IsOnScreen(*Monster\x, *Monster\y, *Player)
            If Not AlreadyHandled
              LabyPlaySound(#SOUND_SCREAMING_WOMAN)
              AddMessage(*Player, GetString(monster(*Monster\number)\hash) + GetString("MESSAGE_0147"), #COLOR_BLUE)
            EndIf
            
            For i = 1 To Min(4, steps)*32 Step 8
              RenderScene()
              
              ;Figure out our position on screen
              Protected dx.w = #HALF_MATRIX_SIZE + *Monster\x - *Player\character_x 
              Protected dy.w = #HALF_MATRIX_SIZE + *Monster\y - *Player\character_y
              tryX = *Monster\x+neighbour(direction)\x*i
              tryY = *Monster\y+neighbour(direction)\y*i
              
              ;Draw where the monster is running
              DrawMonster(dx, dy, tryX, tryY, *Monster)
              
              ;Redo darkness
              RenderDarkness()
              EndScreenDelay()
            Next
          EndIf
          
          ;Apply fear effects
          *Monster\x + neighbour(direction)\x*steps
          *Monster\y + neighbour(direction)\y*steps
          GetTile(*Monster\x, *Monster\y, *Level)\Monster = *Monster      ;set pointer on new tile
          
          If Not AlreadyHandled
            *Monster\Fear - 1                                               ;Reduce fear duration by 1
            AddElement(FearList())
            FearList()\Monster = *Monster
            FearList()\Steps = steps
          EndIf
          
          ;continue, dont make clones while panicked
          Continue
        EndIf
        
        ;Clones? (5% chance per turn)
        If MonsterHasTrait(*Monster\number, #MONSTERABILITY_VERMEHREND) And get_chance(#CHANCE_MONSTERSPAWN) < 5
          
          For k = 1 To 4
            If TileIsFreeForMonster(*Monster\x+neighbour(k)\x,*Monster\y+neighbour(k)\y, *Level, MonsterHasType(*Monster\number, #TYPE_WATER) )
              SpawnMonster(*Monster\x+neighbour(k)\x,*Monster\y+neighbour(k)\y,*Level, *Monster\number)
              Break
            EndIf
          Next k
        EndIf
        
        ;Charmed monsters attack nearby non-charmed mosnters
        If *Monster\status = #MONSTERSTATUS_FREUND
          Protected MonsterHasAttacked.b = #False
          
          ;Look around us for potentional targets
          For k = 1 To 4
            Protected targetX.w = *Monster\x + neighbour(k)\x
            Protected targetY.w  = *Monster\y + neighbour(k)\y
            Protected *OtherMonster.monster_type = GetTileMonster(targetX, targetY, *Level)
            
            ;Is there a uncharmed monster here?
            If *OtherMonster
              If *OtherMonster\status <> #MONSTERSTATUS_FREUND
                CharmedMonsterDoAttack(*Monster, *OtherMonster, *Player)
                MonsterHasAttacked = #True
                Break 2
              EndIf
            EndIf
          Next k
          
        EndIf
        
      Next y
    Next x
    
    ;Display regeneration for every onscreen monster at the same time
    If ListSize(RegenerationList()) > 0
      LabyPlaySound(#SOUND_HOLY, 0.5)
      For jjj = 1 To 5
        For iii = 0 To 3
          RenderScene()
          ForEach RegenerationList()
            ClipSprite(#SPRITE_TILESET_ANIMATIONEN, iii*40, 1, 39, 39)
            DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156+RegenerationList()\x*32,156+RegenerationList()\y*32)
          Next
          EndScreenDelay()
        Next
      Next
    EndIf
    FreeList(RegenerationList())
    FreeList(FearList())
    
    ;Duration for enchantments go down
    LOG_VERBOSE("reduce durations")
    ForEach PlayerList()
      ;Only count players that are on the same level
      If Not PlayersOnSameLevel(*Player, PlayerList())
        Continue  
      EndIf
      ReduceDuration(PlayerList())
    Next
    
  EndIf ;AllPlayersAreFinished
  
  ;1% chance for new monster to spawn after each turn (+1% for every 7 levels)
  Protected spawnRate.w = 1 + *Level\DungeonLevel / 7
  
  ;+10% chance for level modifier: Monsters!
  If HasLevelMod(*Level, #LEVELMOD_MONSTERS)
    spawnRate + 10
  EndIf
  
  If spawnRate >= get_chance(#CHANCE_MONSTERSPAWN)
    
    If *Level\LevelType = #LEVELTYPE_WORLD_MAP
      SpawnRandomWorldmapMonster(*Level)   
    Else
      SpawnRandomMonster( *Level, GenerateSpecialMonster(*Level\DungeonLevel, *Level\LevelType), #False )
    EndIf
    
  EndIf
  
  ;Leaders spawn followers every now and then
  If *Level\MonsterLeaders[#TYPE_SPIDER] And get_chance(#CHANCE_COINTOSS)
    SpawnRandomMonster( *Level, GenerateSpecialMonster(*Level, #LEVELTYPE_SPIDERLAIR), #False )
  EndIf
  If *Level\MonsterLeaders[#TYPE_GOBLINOID] And  get_chance(#CHANCE_COINTOSS)
    SpawnRandomMonster( *Level, GenerateSpecialMonster(*Level, #LEVELTYPE_GOBLIN_LAIR), #False )
  EndIf
  If *Level\MonsterLeaders[#TYPE_UNDEAD] And get_chance(#CHANCE_COINTOSS)
    SpawnRandomMonster( *Level, GenerateSpecialMonster(*Level, #LEVELTYPE_HALL_OF_THE_DEAD), #False )
  EndIf
  
  ;check for monsters re-appearing from the temporal rift
  TemporalRiftSpawns()      
  
  ;Now check Chrono Shield, do last
  LastElement( *Player\OldTurns() )
  If *Player\Lifepoints < *Player\OldTurns()\Life And spell_active(#SPELL_CHRONOSHIELD) > get_chance(#CHANCE_PERCENT)
    LabyPlaySound(#SOUND_EERIE)
    
    ;Animate spell effect (fade away cloud)
    For i = 0 To 3
      RenderScene()
      ClipSprite(#SPRITE_TILESET_ANIMATIONEN, 120 - i*40, 4*40, 40, 40)
      DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156+spell_x*32, 156+spell_y*32)
      EndScreenDelay()
    Next
    
    ;Restore life!
    *Player\Lifepoints = *Player\OldTurns()\Life
    AddMessage(*Player, GetString(spells(#SPELL_CHRONOSHIELD)\hash + "_name" ) + "!", #COLOR_ORANGE)                     
  EndIf
  
  ProcedureReturn #True
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 574
; FirstLine = 542
; Folding = -
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
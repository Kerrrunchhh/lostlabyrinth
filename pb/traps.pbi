; Fallen

Procedure PlayerGetTrapDodgeChance(*Player.character_data)
  
  ;Trap dodge skill (-1% per every 2 dungeon levels)
  Protected dodge.w = PlayerGetDodge(*Player) -  (PlayerGetInLevel(*Player)\DungeonLevel-1) / 2
  
  ;Bonus from Trap Lore
  dodge = dodge + *Player\fallenlehre * 2
  
  ProcedureReturn dodge
  
EndProcedure


Procedure PlayerAddPoison(*Player.character_data, amount.w)
  Protected damage.f = amount
  
  damage = (damage * (100 - poison_resistance(*Player) ) ) / 100
  If damage > 0
    *Player\poison + damage ;cast to int -> rounded down
  EndIf
  
  Protected fraction.w = Round((damage - Int(damage)) * 100 , #PB_Round_Nearest) 
  
  ;fractional part e.g.: 5.317 -> 0.317 * 100 = 32 
  ;so if damage should be 5.317, we do 5+1 = 6 damage in 32 % of cases, 5 else
  ;resulting in a rounded average of 5.32
  If 100-get_chance(#CHANCE_PLAYER_RESIST) < fraction 
    *Player\poison + 1
  EndIf
EndProcedure


Procedure Traplore()
  Protected chance.i = 5 - *CurrentPlayer\fallenlehre
  Protected learnfactor.i = 1
  
  ScoreEvent(*CurrentPlayer, #SCORE_TRAP_DODGED)
  
  If chance > 0
    ;Fast learner skill doubles the chance of learning something
    If *CurrentPlayer\SkillsKnown[#SKILL_FAST_LEARNER]
      learnfactor = 2
    EndIf
    If get_chance(#CHANCE_LORE) < chance * learnfactor
      GenerateStatchecksum(*CurrentPlayer,#False)
      *CurrentPlayer\fallenlehre = *CurrentPlayer\fallenlehre + 1
      GenerateStatchecksum(*CurrentPlayer,#True)
      message2("MESSAGE_0625","MESSAGE_0622",#COLOR_BLUE)
    EndIf
  EndIf
EndProcedure


;This makes a player fall through a pit trap. Instantly kills creatures
Procedure PlayerDoPitTrap(EntranceX.w, EntranceY.w, *Player.character_data)
  ;Shared bewegt
  Protected i.w
  Protected *Level.World = PlayerGetInLevel(*Player)
  
  If *Player\creature_typ > 0
    DamagePlayer(*Player, 0, #DAMAGE_TYPE_CRITICAL, #ROD_TRAPDOOR )
  Else
    LabyPlaySound(#SOUND_FALL)
    ;damage scales quadratic with level because deep levels one ususally
    ;no longer cares about missing stat upgrades
    Protected damage.l = (*Level\DungeonLevel * *Level\DungeonLevel) / 120
    damage = damage + myRand(#RNG_MONSTER_DAMAGE,5)+1
    If HasLevelMod(*Level, #LEVELMOD_FIERCE_TRAPS)
      damage = damage * 2
    EndIf
    
    damage = (damage * Options\TrapDamageScale) / 100
    
    ; Unverwundbar?
    If spell_active(#SPELL_INVULNERABILITY) > 0
      message("MESSAGE_0431",#COLOR_BLUE)
    Else
      DamagePlayer(*Player, damage, #DAMAGE_TYPE_TRUE, #ROD_TRAPDOOR)
      message("MESSAGE_0022",#COLOR_RED)
    EndIf
    
    ;Make some items break
    Protected potionlist.s = ""
    Protected breakchance.w,sound.w,Item.w,j.w,count.w
    
    For i = 1 To *Player\MaxInventory
      
      If Not *Player\Inventory[i]
        Continue
      EndIf
      
      breakchance = 0
      Item = *Player\Inventory[i]\ItemID
      
      Select item(Item)\type
        Case #ITEMTYPE_POTION,#ITEMTYPE_ALCOHOLIC
          sound = 1
          breakchance = 20 + (*Level\DungeonLevel*2)/3
        Case #ITEMTYPE_BASTON
          If *Level\DungeonLevel > 50 
            breakchance = (*Level\DungeonLevel*2)/3 - 30
            sound = 2
          EndIf
        Case #ITEMTYPE_OTHER,#ITEMTYPE_LIGHT,#ITEMTYPE_TOOL
          If *Level\DungeonLevel > 50 And item(Item)\klasse > 0 
            breakchance = (*Level\DungeonLevel*2)/3 - 30
            sound = item(Item)\klasse
          EndIf
      EndSelect
      
      If breakchance > 0
        count = 0
        For j = 1 To *Player\Inventory[i]\Amount
          ;break each item in a stack individually
          If get_chance(#CHANCE_BREAKITEM) <= breakchance
            count = count + 1
          EndIf
        Next j
        If count > 0
          Delay(Random(1,10)) ;small delay to produce proper noise mix
          If sound = 2
            LabyPlaySound(#SOUND_CRACK)
          Else
            LabyPlaySound(#SOUND_GLASS)
          EndIf
          If potionlist = ""
            potionlist = GetItemName(*Player\Inventory[i])
          Else
            potionlist + "," + GetItemName(*Player\Inventory[i])
          EndIf
          *Player\Inventory[i]\Amount = 1 + *Player\Inventory[i]\Amount - count
          RemoveInventoryItem(i)
        EndIf
      EndIf
    Next i
    
    If potionlist <> ""
      nachricht7(nachricht6("MESSAGE_0348",potionlist),#COLOR_WHITE)
    EndIf
    
    LabyDelay(Options\delay_animation)
    ;bewegt = 0
    
    Protected hash$ = Str(*Player\Level)+","+Str(*Player\Dungeon)+","
    hash$ = hash$ + Str(*Player\character_x)+","+Str(*Player\character_y)
    Protected hash.l = HashRand(hash$,99)
    If hash < (*Level\DungeonLevel-99)*3 Or HasLevelMod(*Level, #LEVELMOD_GEHEIMTUEREN)
      ;from 100 onward inreasing chance to tele back to entrance instead of deeper level
      ;getting deeper this way may be considered a shortcut to reach 150 and win the game
      message("MESSAGE_0521",#COLOR_BLUE)
      *Player\character_x = *Level\Entrance\X
      *Player\character_y = *Level\Entrance\Y
      *Player\OldPosition\x = *Level\Entrance\X
      *Player\OldPosition\y = *Level\Entrance\Y
    Else
      ;New level without XP gain!
      PlayerEnterLevel(*Player, EntranceX, EntranceY, #False)
    EndIf
    *Player\EndTurn = #True
    laby_screen()
  EndIf ; creature
EndProcedure


Procedure test_for_wall()
  
  Shared spell_x, spell_y
  Protected i.w
  For i = 1 To 4
    spell_x = neighbour(i)\x
    spell_y = neighbour(i)\y
    If IsWall(*CurrentPlayer\character_x+spell_x, *CurrentPlayer\character_y+spell_y, PlayerGetInLevel(*CurrentPlayer))
      Break
    EndIf
  Next
  LabyPlaySound(#SOUND_BOW)
  
EndProcedure


Procedure PlayerTriggerTrap(*Player.character_data)
  
  Shared spell_x, spell_y
  Protected *Level.World = PlayerGetInLevel(*Player)
  Protected *OnTile.laby_tile = GetTile(*Player\character_x, *Player\character_y, *Level)
  
  Protected tile.w = *OnTile\Foreground
  Protected dodge_diff.w = *OnTile\stat1
  
  Protected dodge.w = PlayerGetTrapDodgeChance(*Player)
  Protected damage.l
  Protected i.w,x.w,y.w
  
  ;Already detected trap?
  If *OnTile\stat2 < 0
    
    ;+30% chance to dodge traps that we have already detected
    dodge = dodge + 30
    
    ;Disarm trap?
    If *Player\SkillsKnown[#SKILL_FALLENKUNDE]
      cleartile(*Player\character_x, *Player\character_y, *Level)
      ScoreEvent(*Player, #SCORE_TRAP_DISARMED)
      LabyPlaySound(#SOUND_MECHANIC)
      message("MESSAGE_0953",#COLOR_BLUE)
      laby_screen()
      ProcedureReturn
    EndIf
  EndIf
  
  If (fields(tile)\IsTrap & #TILE_IS_RUNETRAP) And spell_active(#SPELL_SONG_OF_MAGIC)
    ;song of magic makes player waltz over rune traps without triggering
    ;but also without removing or detecting them
    ProcedureReturn
  EndIf
  
  ;traps avoidable via flying
  If fields(tile)\IsTrap & #TILE_FLYOVER And
     ( spell_active(#SPELL_FLY) Or spell_active(#SPELL_BATSHAPE) Or spell_active(#SPELL_BIRDSHAPE) )
    ;no triggering , but also not detection/removing
    ProcedureReturn
  EndIf
  
  ScoreEvent(*Player, #SCORE_TRAP_TRIGGERED)
  *Player\EndTurn = #True ;end turn
  
  If fields(tile)\IsTrap & #TILE_PERSISTS
    If *OnTile\stat2 > 0
      *OnTile\stat2 = -1 ;mark triggered traps as detected
    EndIf
  Else
    cleartile(*Player\character_x,*Player\character_y, *Level)
  EndIf
  
  If (fields(tile)\IsTrap & #TILE_IS_DODGABLE) And (dodge_diff < dodge)
    LabyPlaySound(#SOUND_EVASION)
    nachricht7(GetString("MESSAGE_0180") + "(" + GetString(fields(tile)\hash + "_name") + ")",#COLOR_WHITE)
    If (fields(tile)\IsTrap & #TILE_PERSISTS)
      ;no "training" by endless dodging persistant traps
      If *OnTile\stat2 <> -2
        *OnTile\stat2 = -2
        TrapLore() ;first time we may get lore
      EndIf
    Else
      TrapLore() 
    EndIf
    ProcedureReturn
  EndIf
  
  Protected damageFactor.l = 1
  If HasLevelMod(*Level, #LEVELMOD_FIERCE_TRAPS)
    damageFactor = 2
  EndIf
  
  ;Determine trap effect
  Select tile
    Case #FIELD_SPEARTRAP2,#FIELD_AXETRAP2,#FIELD_DARTTRAP2,#FIELD_SPEARTRAP_PERMA,#FIELD_AXETRAP_PERMA,#FIELD_DARTTRAP_PERMA
      test_for_wall()
      Protected rod.w ;reason of death
      Protected hitmess$
      Select tile
        Case #FIELD_SPEARTRAP2,#FIELD_SPEARTRAP_PERMA
          animate_projectile(9,-1)
          damage = myRand(#RNG_MONSTER_DAMAGE, (*Level\DungeonLevel*4) /7 ) + 3
          rod = #ROD_SPEARTRAP
          hitmess$ = "MESSAGE_0017"
        Case #FIELD_AXETRAP2,#FIELD_AXETRAP_PERMA
          animate_projectile(8,-1)
          damage = myRand(#RNG_MONSTER_DAMAGE,(*Level\DungeonLevel*2) /3 ) + Max(6, (*Level\DungeonLevel-75)*2)
          rod = #ROD_AXETRAP
          hitmess$ = "MESSAGE_0018"
        Case #FIELD_DARTTRAP2,#FIELD_DARTTRAP_PERMA
          animate_projectile(12,-1)           
          damage = 2 + myRand(#RNG_MONSTER_DAMAGE, 1 + *Level\DungeonLevel/10)
          rod = #ROD_DARTTRAP
          hitmess$ = "MESSAGE_0019"
      EndSelect
      PlayerGetArmor(*Player)
      
      damage = (damage * damageFactor *Options\TrapDamageScale) / 100
      
      If spell_active(#SPELL_WARD_AGAINST_MISSILES) > 0
        message("MESSAGE_0025",#COLOR_BLUE)
      ElseIf *Player\SkillsKnown[#SKILL_DODGE] And get_chance(#CHANCE_COINTOSS)
        message("MESSAGE_0178",#COLOR_RED)
      Else
        message(hitmess$,#COLOR_RED)
        damage = DamagePlayer( *Player, damage, #DAMAGE_TYPE_NORMAL, rod )
        If rod = #ROD_DARTTRAP And (damage > 0) ;dart did hurt player?
          damage = 7 + *Level\DungeonLevel / 3
          damage = (damage * damageFactor *Options\TrapDamageScale) / 100
          PlayerAddPoison(*Player, damage)
        EndIf
      EndIf
      
      
    Case #FIELD_TRAPDOOR2
      PlayerDoPitTrap(*Level\Exit\x, *Level\Exit\y, *Player)
      
    Case #FIELD_NET_TRAP
      AddMessage(*Player, GetString("MESSAGE_ACTIVATE_TRAP") + "(" + GetString(fields(#FIELD_NET_TRAP)\hash + "_name") + ")", #COLOR_RED)
      LabyPlaySound(#SOUND_DARKNESS)
      DrawTile(0, #FIELD_NET_TRAP, #HALF_MATRIX_SIZE, #HALF_MATRIX_SIZE, 0, 0)
      EndScreenDelay(Options\delay_animation)
      
      ;Fill the surroundings with spiderweb
      For i = 0 To 4
        x = *Player\character_x + neighbour(i)\x
        y = *Player\character_y + neighbour(i)\y
        If TileIsEmpty(x, y, *Level)
          SetTile(x, y, *Level, GetTileBackground(x, y, *Level), #FIELD_NET)
        EndIf
      Next i
      
    Case #FIELD_ALARM_TRAP,#FIELD_ALARM_TRAP_PERMA
      AddMessage(*Player, GetString("MESSAGE_ACTIVATE_TRAP") + "(" + GetString(fields(#FIELD_ALARM_TRAP)\hash + "_name") + ")", #COLOR_RED)
      LabyPlaySound(#SOUND_ALARM)
      DrawTile(0, #FIELD_ALARM_TRAP, #HALF_MATRIX_SIZE, #HALF_MATRIX_SIZE, 0, 0)
      EndScreenDelay(Options\delay_animation)
      
      ;Effect 1: Spawn an ambush
      AmbushPlayer(*Player,GenerateRandomMonster( *Level\DungeonLevel*1.1, #RANDOM_LAND_MONSTER ))
      
      ;Effect 2: Alert all monsters
      Protected minx.w = Max(*Player\character_x-5,0)
      Protected maxx.w = Min(*Player\character_x+5,*Level\Size)
      Protected miny.w = Max(*Player\character_y-5,0)
      Protected maxy.w = Min(*Player\character_y+5,*Level\Size)
      
      For x = minx To maxx
        For y = miny To maxy
          Protected *Monster.monster_type = GetTileMonster(x, y, *Level)
          If *Monster
            *Monster\status = #MONSTERSTATUS_ALERT
          EndIf
        Next y
      Next x
      
      ;Rune trap
    Case #FIELD_RUNETRAP_CURSE2
      Protected Success.b
      
      sternchen(156,156,6)
      
      If *Player\creature_typ = 0 And get_chance(#CHANCE_PERCENT) > 85 And *Level\LevelID >= 3
        ; Back to old level
        Protected *new_level.World               
        LabyPlaySound(#SOUND_DARKNESS)
        
        ;Go 1-2 levels back
        For i = 1 To 1+get_chance(#CHANCE_COINTOSS)
          *new_level = PlayerGetInLevel(*Player)
          PlayerEnterLevel(*Player, *new_Level\Entrance\x, *new_Level\Entrance\y, #False)
        Next
        *new_level = PlayerGetInLevel(*Player)
        
        ;Find free spot in the old dungeon
        Protected counter.w = 1
        Repeat
          x = Random(*new_level\Size-3)+2
          y = Random(*new_level\Size-3)+2
          counter = counter + 1
        Until TileIsEmpty(x, y, *new_level) Or counter > 500
        
        If counter <= 500              
          message("MESSAGE_0663",#COLOR_WHITE)
          *Level = *new_level
          *Player\character_x = x
          *Player\character_y = y
          *Player\OldPosition\x = x
          *Player\OldPosition\y = y
          
          ;creatures too,if any
          ForEach PlayerList()
            
            If Not PlayerList()\creature_typ
              Continue
            EndIf
            
            If PlayerList()\PlayerID = *Player\PlayerID
              PlayerList()\Dungeon = *Player\Dungeon
              PlayerList()\Level = *Player\Level
              PlayerList()\character_x = x 
              PlayerList()\character_y = y
            EndIf
            
          Next
          
          ;Redraw screen
          laby_screen()
          Success = #True
        EndIf
      EndIf
      
      ;Hit them with a normal curse
      If Not Success
        message("MESSAGE_0020", #COLOR_GREY)
        PlayerAddCurse(*Player, #PB_Any, damageFactor*Options\TrapDamageScale*(myRand(#RNG_MONSTER_DAMAGE,*Level\DungeonLevel)/100 + 4))
        laby_screen()
      EndIf
      
      
      
    Case #FIELD_RUNETRAP_POISON2
      message("MESSAGE_0020",#COLOR_GREEN)
      LabyPlaySound(#SOUND_DARKNESS)
      Sternchen(156,156,6)
      Protected Pos.i = 0
      damage = 1 + (*Level\DungeonLevel * damageFactor * Options\TrapDamageScale) / 500 
      i = (*Level\DungeonLevel * damageFactor * 3 ) / 4
      While i
        Repeat
          Pos = Pos + 1
          x = *Player\character_x + neighbour(Pos)\x
          y = *Player\character_y + neighbour(Pos)\y
        Until ValidLevelBounds(x,y,*Level) And
              (Not TileIsWater(x,y,*Level))
        If TileIsEmpty(x, y, *Level)
          ;We skip 30% of legal tiles too, to not reveal hidden stuff
          If myRand(#RNG_MONSTER_DAMAGE,99) < 70
            SetTile(x, y, *Level, 0, #FIELD_POISONEOUS, damage)
            i = i - 1
          EndIf
        ElseIf GetTileForeground(x, y, *Level) = #FIELD_POISONEOUS
          ;tile is poison already, so we add the damage
          GetTile(x, y, *Level)\stat1 + damage
          i = i - 1
        EndIf  
      Wend
      
      SetTile(*Player\character_x, *Player\character_y, *Level, 0, #FIELD_POISONEOUS, damage)
      laby_screen()
      
    Case #FIELD_RUNETRAP_FIRE2, #FIELD_RUNETRAP_ICE2
      message("MESSAGE_0020",#COLOR_RED)
      LabyPlaySound(#SOUND_DARKNESS)
      Sternchen(156,156,6)
      Protected newTile.w = #FIELD_FIRE2
      damage = 1 + (*Level\DungeonLevel * damageFactor * Options\TrapDamageScale) / 600 
      If tile = #FIELD_RUNETRAP_ICE2
        newTile = #FIELD_ICE
        damage = 0
      EndIf
      Pos.i = 0
      i = (*Level\DungeonLevel * damageFactor * 3) / 4
      While i
        Repeat
          Pos = Pos + 1
          x = *Player\character_x + neighbour(Pos)\x
          y = *Player\character_y + neighbour(Pos)\y
        Until ValidLevelBounds(x,y,*Level) And
              (Not TileIsWater(x,y,*Level))
        If TileIsEmpty(x, y, *Level)
          ;We skip 30% of legal tiles too, to not reveal hidden stuff
          If myRand(#RNG_MONSTER_DAMAGE,99) < 70
            SetTile(x, y, *Level, 0, newTile)
            i = i - 1
          EndIf
        EndIf
      Wend
      SetTile(*Player\character_x,*Player\character_y,*Level, 0, newTile,damage)
      laby_screen()
      
      
    Case #FIELD_MANALOSS2,#FIELD_MANALOSS_PERMA
      LabyPlaySound(#SOUND_DARKNESS)
      message("MESSAGE_0023",#COLOR_BLUE)
      sternchen(156,156,4)
      *Player\Mana = 0
      ;Remove all active enchants
      TerminateEnchantment(#PB_Any,#PB_Any,*Player)
      
    Case #FIELD_NAILPIT
      Protected boots.w = PlayerHasItemType(*CurrentPlayer, #ITEMTYPE_BOOTS)
      If Not boots
        ; invulnerable?
        If spell_active(#SPELL_INVULNERABILITY) > 0
          message("MESSAGE_0431",#COLOR_BLUE)
        Else
          damage = DamagePlayer(*Player, 1+*Level\DungeonLevel*Options\TrapDamageScale/3500, #DAMAGE_TYPE_NORMAL, #ROD_NAILPIT,0, #True )
          message("MESSAGE_0831",#COLOR_RED)
          If (*Level\DungeonLevel > 49) And (damage > 0)
            Protected hash$ = Str(*Player\Level)+","+Str(*Player\Dungeon)+","
            hash$ = hash$ + Str(*Player\character_x)+","+Str(*Player\character_y)
            If HashRand(hash$,199) < *Level\DungeonLevel - 49 And 
               get_chance(#CHANCE_PLAYER_RESIST) >= poison_resistance(*Player)
              *Player\krankheit + 1
              *Player\krankheitdauer + myRand(#RNG_MONSTER_DAMAGE,*Level\DungeonLevel/3) + 1
              GenerateEffectList(*Player)
            EndIf
          EndIf
          laby_screen()
        EndIf
      Else
        message("MESSAGE_0832",#COLOR_WHITE)
        Protected break_chance.w = Max( 5, 25 - PlayerGetLuck(*CurrentPlayer) )
        ;Curse of Gaia doubles the break chance
        If PlayerHasCurse(*CurrentPlayer, #CURSE_GAIA)
          break_chance * 2
        EndIf
        If get_chance(#CHANCE_BREAKITEM) < break_chance
          DamagePlayerItem(*CurrentPlayer, *CurrentPlayer\Inventory[boots], 1+myRand(#RNG_MONSTER_DAMAGE,9) )
        EndIf
      EndIf
      
  EndSelect
  
EndProcedure

; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 293
; FirstLine = 246
; Folding = --
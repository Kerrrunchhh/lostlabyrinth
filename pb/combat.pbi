;
; ------------------------------------------------------------
;
;   combat.pbi
;   This file handles various combat routines for both monsters
;   and players.
;
; ------------------------------------------------------------
;

;Only used locally (private functions)
Declare DamagePlayerArmor(*Player.character_data, monsterID.w)

; ---------------------------------------------------------------------------------------

Procedure GivePlayerCombatExperience(*Player.character_data, monsterID.w )
  
  Protected LearnChance.w = get_chance(#CHANCE_LORE)
  Protected learnfactor.i = 1
  
  ;Fast learner skill doubles the chance of learning something
  If *Player\SkillsKnown[#SKILL_FAST_LEARNER]
    learnfactor = 2
  EndIf
  
  If MonsterHasType(monsterID, #TYPE_SPIDER)
    If LearnChance < (5 - *Player\spinnenlehre) * learnfactor
      GenerateStatchecksum(*Player,#False)
      *Player\spinnenlehre = *Player\spinnenlehre + 1
      GenerateStatchecksum(*Player,#True)
      message2("MESSAGE_0625","MESSAGE_0619",#COLOR_PURPLE)
    EndIf
  EndIf
  
  If MonsterHasType(monsterID, #TYPE_UNDEAD)
    If LearnChance < (5 - *Player\untotenlehre) * learnfactor
      GenerateStatchecksum(*Player,#False)
      *Player\untotenlehre = *Player\untotenlehre + 1
      GenerateStatchecksum(*Player,#True)
      message2("MESSAGE_0625","MESSAGE_0620",#COLOR_PURPLE)
    EndIf
  EndIf
  
  If MonsterHasType(monsterID, #TYPE_GOBLINOID)
    If LearnChance < (5 - *Player\goblinlehre) * learnfactor
      GenerateStatchecksum(*Player,#False)
      *Player\goblinlehre = *Player\goblinlehre + 1
      GenerateStatchecksum(*Player,#True)
      message2("MESSAGE_0625","MESSAGE_0618",#COLOR_PURPLE)
    EndIf
  EndIf
  
  If MonsterHasType(monsterID, #TYPE_ANIMAL)
    If LearnChance < (5 - *Player\tierkunde) * learnfactor
      GenerateStatchecksum(*Player,#False)
      *Player\tierkunde = *Player\tierkunde + 1
      GenerateStatchecksum(*Player,#True)
      message2("MESSAGE_0625","MESSAGE_0621",#COLOR_PURPLE)
    EndIf
  EndIf
  
  If MonsterHasType(monsterID, #TYPE_PLANT)
    If LearnChance < (5 - *Player\pflanzenlehre) * learnfactor
      GenerateStatchecksum(*Player,#False)
      *Player\pflanzenlehre = *Player\pflanzenlehre + 1
      GenerateStatchecksum(*Player,#True)
      message2("MESSAGE_0625","MESSAGE_0628",#COLOR_PURPLE)
    EndIf
  EndIf
  
  If MonsterHasType(monsterID, #TYPE_DEMON)
    If LearnChance < (5 - *Player\demonlore) * learnfactor
      GenerateStatchecksum(*Player,#False)
      *Player\demonlore + 1
      GenerateStatchecksum(*Player,#True)
      message2("MESSAGE_0625","MESSAGE_0618",#COLOR_PURPLE)
    EndIf
  EndIf
  
EndProcedure

; ---------------------------------------------------------------------------------------
;Petrifies and kills a player
Procedure PetrifyPlayer(*Player.character_data)
  
  Protected i.w
  
  If PlayerHasEnchantment(*Player, #SPELL_PROTECTION_PETRIFY) Or *Player\SkillsKnown[#SKILL_ERDE_SPUEREN]
    message("MESSAGE_0266", #COLOR_GREY)
  ;ElseIf get_chance(#CHANCE_RESIST) < PlayerGetMagicResistance(*Player)
  ;  message("MESSAGE_0187", #COLOR_GREY)
  Else  
      
    ;Favoured of the Gods gives 50% chance to avoid these attacks
    If *Player\SkillsKnown[#SKILL_FAVOURED_OF_THE_GODS] And get_chance(#CHANCE_COINTOSS)
      AddMessage(*Player, GetString("MESSAGE_0429") + " (" + GetString(skills(#SKILL_FAVOURED_OF_THE_GODS)\hash + "_name" ) + ")", #COLOR_YELLOW)
      LabyPlaySound(#SOUND_SUCCESS)
      ProcedureReturn
    EndIf
  
    If get_chance(#CHANCE_PLAYER_RESIST) <= Min( PlayerGetLuck(*Player) * 10, 90 )
      ;lucky bastard!
      message("MESSAGE_0429", #COLOR_RED)
    Else
      LabyPlaySound(#SOUND_EARTH)

      ;Petrify effect
      Protected face.w = *Player\face
      Protected Frame.b = 0
      PlayerSpriteMacro()
      SpriteID = GetGrayscaleSprite(SpriteID)

      For i = 1 To ysize
        ClipSprite(SpriteID, ClipX, ClipY+ysize-i, 32, i )
        DisplayTransparentSprite(SpriteID, 160, 160 + (ysize-i) + yoff)
        EndScreenDelay(Options\delay_animation2)
      Next
      
      ;Kill the player!
      message("MESSAGE_0318", #COLOR_RED)
      *Player\cause_of_death = #ROD_PETRIFIED
      KillPlayer(*Player)
    EndIf
  EndIf
EndProcedure

; ---------------------------------------------------------------------------------------
Procedure DeathGazePlayer(*Player.character_data)

  Protected i.w
  LabyPlaySound(#SOUND_DARKNESS)
  sternchen(156,156,2)
  
  If *Player\SkillsKnown[#SKILL_MONSTER_SPUEREN]
    AddMessage(*Player, GetString("MESSAGE_0430") + " (" + GetString(skills(#SKILL_MONSTER_SPUEREN)\hash + "_name" ) + ")", #COLOR_YELLOW)
    LabyPlaySound(#SOUND_SUCCESS)
    ProcedureReturn
  EndIf
    
  ;5% per Luck point to survive the attack
  Protected killhim.w = Min( PlayerGetLuck(*Player) * 5, 90 )
  
  ;Favoured of the Gods gives 50% chance to avoid these attacks
  If *Player\SkillsKnown[#SKILL_FAVOURED_OF_THE_GODS] And get_chance(#CHANCE_COINTOSS)
    AddMessage(*Player, GetString("MESSAGE_0430") + " (" + GetString(skills(#SKILL_FAVOURED_OF_THE_GODS)\hash + "_name" ) + ")", #COLOR_YELLOW)
    LabyPlaySound(#SOUND_SUCCESS)
    ProcedureReturn
  EndIf
  
  If get_chance(#CHANCE_PLAYER_RESIST) <= killhim
    ;very lucky! living on the edge here!
    message("MESSAGE_0430",#COLOR_RED)
  Else
    LabyPlaySound(#SOUND_DEATHMAGIC)
    
    ;Death gaze effect!
    For i = 0 To 255 Step 2
      laby_screen(#False)
      DisplayTransparentSprite(GetTransculentSprite(#SPRITE_DEATHGAZE, i), 320 - SpriteWidth(#SPRITE_DEATHGAZE)/2, 240 - SpriteHeight(#SPRITE_DEATHGAZE)/2)
      DisplayRGBFilter(0, 0, 640, 480, i, 0, 0)
      EndScreenDelay(Options\delay_animation/4)
    Next
    
    message("MESSAGE_0319",#COLOR_RED)
    *Player\cause_of_death = #ROD_VIEW_OF_DEATH
    KillPlayer(*Player)
  EndIf
EndProcedure


; ---------------------------------------------------------------------------------------

Procedure MonsterDropTreasure( *monster.monster_type )
  
  Protected monsterID.w = *monster\number
  Protected x.w = *monster\x
  Protected y.w = *monster\y
  Protected freeitem.b = #True, freetile.b
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  Protected tile.w = GetTileBackground(x, y, *Level)
  Protected container.w = *monster\container
  Protected item.w = *monster\item
  Protected skilldrop.w = *monster\skilldrop
  Protected *Summoner.character_data = CreatureGetSummoner(*CurrentPlayer)

  ;Don't drop treasure in water
  If MonsterHasType( monsterID, #TYPE_WATER )
    ProcedureReturn
  EndIf
  
  ; Mercenary skill ?
  If *Summoner\SkillsKnown[#SKILL_SOELDNER]
    PlayerGiveGold(*Summoner, Min(5, *Level\DungeonLevel))
  EndIf
  
  
  ;Is there place for a new item?
  freetile = TileIsEmpty(x, y, *Level)
  
  If GetTileItem(x, y, *Level)
    freeitem = #False
  EndIf
  
  
  ;Does monster have predetermined loot?
  If item
    If container = 0 And freeitem
      TileSetItem(x, y, *Level, SpawnItem(item))
      freeitem = #False
    Else
      If freetile
        SetTile(x, y, *Level, GetTile(x,y,*Level)\Background, container, item, tile)
        freetile = #False
      EndIf
    EndIf
  EndIf
  
  ; Hunter?
  If MonsterHasType(monsterID, #TYPE_ANIMAL) And *Summoner\SkillsKnown[#SKILL_HUNTER] And skilldrop < 500
    
    If skilldrop < 250 And freeitem      
      If skilldrop < 125
        TileSetItem(x, y, *Level, SpawnItem(#OBJECT_SCHINKEN) )
      Else
        TileSetItem(x, y, *Level, SpawnItem(#OBJECT_HUEHNCHEN) )
      EndIf
    ElseIf freetile
      SetTile(x,y,*Level,tile, #FIELD_GOLD)         
    EndIf
    
    freetile = #False
  EndIf
  
  ;Humanoid monster?
  If MonsterHasType(monsterID, #TYPE_HUMAN) And skilldrop < 1000 ;1000 are ambush and similar late spawns
    
    ; Headhunter?
    If *Summoner\SkillsKnown[#SKILL_KOPFGELDJAEGER] And (skilldrop < 600) And freetile
      SetTile(x,y,*Level, tile, #FIELD_GOLD)    
      freetile = #False
    EndIf
    
    ;Bounty hunter?
    If ( *Summoner\SkillsKnown[#SKILL_BOUNTY_HUNTER] ) And freetile And
      MonsterHasTrait(*Monster\number, #MONSTERABILITY_DIEBSTAHL) And (skilldrop < 600)
      SetTile(x,y,*Level, tile, #FIELD_GOLD)
      freetile = #False
    EndIf
    
    ; Cannibal?
    If *Summoner\SkillsKnown[#SKILL_CANNIBAL] And (skilldrop % 100) < 30 And freeitem
      If skilldrop % 2
        TileSetItem(x, y, *Level, SpawnItem(#OBJECT_HUMAN_MEAT) )
      Else
        TileSetItem(x, y, *Level, SpawnItem(#OBJECT_BLOOD) )
      EndIf
      freeitem = #False
    EndIf
    
    ;Vampirism?
    If *Summoner\SkillsKnown[#SKILL_VAMPIRISM] And (skilldrop % 100) < 30 And freeitem
      TileSetItem(x, y, *Level, SpawnItem(#OBJECT_BLOOD) )
      freeitem = #False
    EndIf
  EndIf
  
  ; Survivalist?
  If MonsterHasType(monsterID, #TYPE_ANIMAL) And (*Summoner\SkillsKnown[#SKILL_UEBERLEBEN] ) And 
     freeitem And (skilldrop >= 500) And (skilldrop < 600)
    If skilldrop % 2
      TileSetItem(x, y, *Level, SpawnItem(#OBJECT_SCHINKEN) )
    Else
      TileSetItem(x, y, *Level, SpawnItem(#OBJECT_HUEHNCHEN) )
    EndIf
    freeitem = #False
  EndIf
  
EndProcedure

; ---------------------------------------------------------------------------------------

Procedure KillMonster( *monster.monster_type, no_explo.b = #False )
  
  Shared spell_x, spell_y
  
  Protected mon_no.w = *monster\number
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  Protected *Summoner.character_data
  
  ;Are we part of a bigger monster? then kill the host and we get automatically removed as well
  If *Monster\mainmonster
    KillMonster(*Monster\mainmonster, no_explo)
    ProcedureReturn
  EndIf
  
  ;Dont kill that what is already dead!
  If *monster\status = #MONSTERSTATUS_TOT
    ProcedureReturn
  EndIf
  
  *Summoner.character_data = CreatureGetSummoner(*CurrentPlayer)
  
  ;count kill of creature for player
  ScoreEvent(*Summoner, #SCORE_MONSTER_KILL)
  
  ;Unlucky kill? (broke a mirror for example)
  If MonsterHasTrait(mon_no, #MONSTERABILITY_BAD_LUCK_KILL)
    PlayerAddCurse(*CurrentPlayer, #CURSE_FORTUNA, myRand(#RNG_MONSTER_DAMAGE,monster(mon_no)\minlevel) + monster(mon_no)\minlevel)
  EndIf
  
  ;Vampiric Aura?
  If PlayerHasEnchantment(*CurrentPlayer, #SPELL_VAMPIRIC_AURA)
    ;Close enough for Aura to have effect?
    If iAbs(*Monster\x - *CurrentPlayer\character_x) + iAbs(*Monster\y - *CurrentPlayer\character_y) <= spell_active(#SPELL_VAMPIRIC_AURA)
      *CurrentPlayer\Lifepoints = Min(*CurrentPlayer\Lifepoints + 1, PlayerGetMaxLife(*CurrentPlayer))
    EndIf
  EndIf
  
  ;Paladin killing an undead? (refill 1 mana and life)
  If MonsterHasType(*Monster\number, #TYPE_UNDEAD)
    If *CurrentPlayer\SkillsKnown[#SKILL_PALADIN]
      *CurrentPlayer\Lifepoints = Min(PlayerGetMaxLife(*CurrentPlayer), *CurrentPlayer\Lifepoints + 1)
      *CurrentPlayer\Mana = Min(PlayerGetMaxMana(*CurrentPlayer), *CurrentPlayer\Mana + 1)
    EndIf
    If *Summoner\SkillsKnown[#SKILL_PALADIN] And *Summoner <> *CurrentPlayer
      *Summoner\Lifepoints = Min(PlayerGetMaxLife(*Summoner), *Summoner\Lifepoints + 1)
      *Summoner\Mana = Min(PlayerGetMaxMana(*Summoner), *Summoner\Mana + 1)
    EndIf
  EndIf
  
  If IsOnScreen(*monster\x, *monster\y, *CurrentPlayer)
    ;Do the death message
    Protected deathMessage$ = GetString(monster(mon_no)\hash) + GetString("MESSAGE_0627")
    AddMessage(*CurrentPlayer, deathMessage$, #COLOR_BLUE)
  EndIf
  
  If *monster\skilldrop < 1000 ; 1000 is valus of ambush and similar late spawns
                               ; we don't want players to gain from those
   ;Learn something
    GivePlayerCombatExperience(*Summoner, mon_no)
  
    ;Drop treasure
    MonsterDropTreasure(*monster)
    
    ;See if the gods are pleased
    If *Summoner\SkillsKnown[#SKILL_GOTT_DES_KRIEGES] And *Summoner\maxlifepoints < *Summoner\LifeLimit
      If get_chance(#CHANCE_GODS) < (200 / *Summoner\maxlifepoints)
        GenerateStatchecksum(*Summoner, #False) ;check stats against manipulation
        *Summoner\maxlifepoints + 1
        GenerateStatchecksum(*Summoner, #True) ;set new checksum after legal stat change
        message("MESSAGE_0321",#COLOR_YELLOW)
      EndIf
    EndIf
    If *Summoner\SkillsKnown[#SKILL_GOTT_DES_TODES] And *Summoner\maxMana < *Summoner\ManaLimit
      If get_chance(#CHANCE_GODS) < (200 / *Summoner\maxmana)
        GenerateStatchecksum(*Summoner, #False) ;check stats against manipulation
        *Summoner\maxmana + 1
        GenerateStatchecksum(*Summoner, #True) ;set new checksum after legal stat change
        message("MESSAGE_0322",#COLOR_YELLOW)
      EndIf
    EndIf

  EndIf
  
  ;Does death of monster trigger something?
  ResolveTrigger(*Level, #TRIGGER_SIGNAL_MONSTER_DIES, *monster\x, *monster\y)
  
  ;Was it a leader?
  If MonsterHasTrait(*Monster\number, #MONSTERABILITY_LEADER)
    *Level\MonsterLeaders[monster(*Monster\number)\type] - 1
    *Level\MonsterLeaders[monster(*Monster\number)\subtype] - 1
  EndIf
  
  spell_x = *monster\x - *CurrentPlayer\character_x
  spell_y = *monster\y - *CurrentPlayer\character_y

  *monster\status = #MONSTERSTATUS_TOT
  
  ;does the monster explode on death?
  If MonsterHasTrait(mon_no, #MONSTERABILITY_EXPLODIERT) And Not no_explo
    SpawnExplosion(#Null, *monster\x, *monster\y, monster(*Monster\number)\staerke )
  EndIf
  
  ;Remove monster from game
  RemoveMonster(*Monster\x, *Monster\y, *Level)
  
EndProcedure

; ---------------------------------------------------------------------------------------
;Player attacks a monster
Procedure PlayerDoMeleeAttack()
  
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  Protected *Monster.monster_type = GetTileMonster(*CurrentPlayer\character_x+xmod,*CurrentPlayer\character_y+ymod, *Level)
  If Not *Monster
    ProcedureReturn
  EndIf
  Protected mon_no.w = *Monster\number
  Protected Enchantments.q = PlayerGetWeaponEnchants(*CurrentPlayer)
  Protected i.w
  Protected *Tile.laby_tile = GetTile(*CurrentPlayer\character_x, *CurrentPlayer\character_y, *Level)
  
  ;If *CurrentPlayer\charge < 0
  ;  message("MESSAGE_0708",#COLOR_RED)
  ;If Enchantments
  ;  PrintN("weapon ench.: "+Bin(Enchantments))
  ;EndIf

  If (MonsterHasTrait(mon_no, #MONSTERABILITY_UNVERWUNDBAR)) And (Not (Enchantments & #ENCHANT_MAGIC)) And
     (Not *CurrentPlayer\SkillsKnown[#SKILL_GEISTERJAEGER])
    message("MESSAGE_0736",#COLOR_RED)
  Else
    
    ; Draw attack animation

    DrawLevelTile(*Tile, #HALF_MATRIX_SIZE ,#HALF_MATRIX_SIZE , 0, 0)
    ;we stand ON a monster (possible with sneaking)
    If GetTileMonster(*CurrentPlayer\character_x,*CurrentPlayer\character_y, *Level)
      DrawMonster(#HALF_MATRIX_SIZE, #HALF_MATRIX_SIZE, 0, 0, *Monster)
    EndIf
    
    ;Draw player attack animation
    Protected *Item.item_type = GetTileItem(*CurrentPlayer\character_x, *CurrentPlayer\character_y, *Level)
    If *Item
      draw_item(*Item\ItemID, #HALF_MATRIX_SIZE, #HALF_MATRIX_SIZE,0 ,0, *CurrentPlayer\SkillsKnown[#SKILL_UNAUFMERKSAM])
    EndIf
    DrawPlayer(*CurrentPlayer, 5*32, 5*32, *CurrentPlayer\face, 0, -3)
    
    EndScreenDelay()
    
    ;Calculate damage
    Protected mini.w = PlayerGetMinDamage(*CurrentPlayer)
    Protected maxi.w = PlayerGetMaxDamage(*CurrentPlayer)

    ;Calculate Attack
    Protected attack.w = PlayerGetMeleeAttack(*CurrentPlayer)
    If *CurrentPlayer\SkillsKnown[#SKILL_STURMANGRIFF]
       Protected bonusfactor.f = (1.0 + *CurrentPlayer\charge_counter * 0.1 )
       attack = attack * bonusfactor
       mini = mini * bonusfactor
       maxi = maxi * bonusfactor
    EndIf

    Protected MonStatus.l = *monster\status
  
    If PlayerHasEnchantment(*CurrentPlayer, #SPELL_INVISIBILITY) = 1 And
       (Not MonsterHasTrait(*Monster\number, #MONSTERABILITY_CAN_SEE_INVISIBILE) )
      ;if player is invisible, it's the same as blind monster
      MonStatus = #MONSTERSTATUS_BLIND
    EndIf
  
    ;calculate in monster defense
    Select MonStatus
      Case  #MONSTERSTATUS_SCHLAEFT,#MONSTERSTATUS_BLIND,#MONSTERSTATUS_AURORA
        ;do nothing, those monsters can't dodge attacks 
      Case  #MONSTERSTATUS_SCHWARM
        ;swarmend monsters get their dodge halved
        attack - (monster(mon_no)\abwehr*5)
      Default
        attack - (monster(mon_no)\abwehr*10)
    EndSelect
    
    ;disrupt invisibility on players!
    Disrupt_Invisibility(*CurrentPlayer)
    
    ;Are they friendly? If so no need to continue the attack
    If *Monster\status = #MONSTERSTATUS_FREUND
      ProcedureReturn
    EndIf
    
    ;Combat Training gives +1 Attack for each conecutive miss
    If *CurrentPlayer\SkillsKnown[#SKILL_COMBAT_TRAINING]
      attack = attack + *CurrentPlayer\ConsecutiveMisses*10
    EndIf

    ; Hunter? (bonus vs animals)
    If MonsterHasType(mon_no, #TYPE_ANIMAL) And *CurrentPlayer\SkillsKnown[#SKILL_HUNTER]
      attack = attack + 30
      mini = mini + 3
      maxi = maxi + 3
    EndIf
    
    ; Headhunter (bonus vs humanoids)
    If MonsterHasType(mon_no, #TYPE_HUMAN) And *CurrentPlayer\SkillsKnown[#SKILL_KOPFGELDJAEGER]
      attack = attack + 30
      mini = mini + 3
      maxi = maxi + 3
    EndIf
    
    ; Ghost hunter (bonus vs ghosts)
    If MonsterHasType(mon_no, #TYPE_GHOST) And *CurrentPlayer\SkillsKnown[#SKILL_GEISTERJAEGER]
      attack = attack + 50
      mini = mini + 5
      maxi = maxi + 5
    EndIf
    
    ; Goblin Lore (bonus vs goblins)
    If MonsterHasType(mon_no, #TYPE_GOBLINOID)
      attack = attack + *CurrentPlayer\goblinlehre * 20
      mini = mini + *CurrentPlayer\goblinlehre * 2 
      maxi = maxi + *CurrentPlayer\goblinlehre * 2
    EndIf
    
    ; Spider lore bonus
    If MonsterHasType(mon_no, #TYPE_SPIDER)
      attack = attack + *CurrentPlayer\spinnenlehre * 20
      mini = mini + *CurrentPlayer\spinnenlehre * 2
      maxi = maxi + *CurrentPlayer\spinnenlehre * 2
    EndIf
    
    ; Undead lore bonus
    If MonsterHasType(mon_no, #TYPE_UNDEAD)
      attack = attack + *CurrentPlayer\untotenlehre * 20
      mini = mini + *CurrentPlayer\untotenlehre * 2
      maxi = maxi + *CurrentPlayer\untotenlehre * 2
      
      ; Paladin? (bonus vs undead)
      If *CurrentPlayer\SkillsKnown[#SKILL_PALADIN]
        attack = attack + 30
        mini = mini + 3
        maxi = maxi + 3
      EndIf
    EndIf
    
    ; Animal lore bonus
    If MonsterHasType(mon_no, #TYPE_ANIMAL)
      attack = attack + *CurrentPlayer\tierkunde * 20
      mini = mini + *CurrentPlayer\tierkunde * 2
      maxi = maxi + *CurrentPlayer\tierkunde * 2
    EndIf
    
    ; Plant lore bonus
    If MonsterHasType(mon_no, #TYPE_PLANT)
      attack = attack + *CurrentPlayer\pflanzenlehre * 20
      mini = mini + *CurrentPlayer\pflanzenlehre * 2
      maxi = maxi + *CurrentPlayer\pflanzenlehre * 2
    EndIf
    
    ; Demon lore bonus
    If MonsterHasType(mon_no, #TYPE_DEMON)
      attack = attack + *CurrentPlayer\demonlore * 20
      mini = mini + *CurrentPlayer\demonlore * 2
    EndIf
    
    ; Dragonlsayer sword bonus?
    If MonsterHasType(mon_no, #TYPE_DRAGON) And (Enchantments & #ENCHANT_DRAGONSLAYER)
      attack = attack + 70
      mini = mini + 7
      maxi = maxi + 7
    EndIf
    
    ; Demonslayer Sword bonus?
    If MonsterHasType(mon_no, #TYPE_DEMON) And (Enchantments & #ENCHANT_DEMONSLAYER)
      attack = attack + 70
      mini = mini + 7
      maxi = maxi + 7
    EndIf
    
    ; Cat-form bonus vs rats?
    If MonsterHasType(mon_no, #TYPE_RAT) And spell_active(#SPELL_CATSHAPE) > 0
      attack = attack + 30
      mini = mini + 3
      maxi = maxi + 3
    EndIf
    
    ;Reckless Attack fight style doubles chance to hit
    If *CurrentPlayer\style = #FIGHTSTYLE_RECKLESS_ATTACK
      attack = attack * 2
    EndIf

    ;Limit attack value
    attack = Limit( attack, 1, 99 )

    ;Whirling Blades fight style halves chance to miss
    If *CurrentPlayer\style = #FIGHTSTYLE_WHIRLING_BLADE
      attack = attack +  (100 - attack) / 2
    EndIf
    
    ;Truestrike always hits
    If (Enchantments & #ENCHANT_TRUESTRIKE) Or spell_active(#SPELL_TRUE_STRIKE)
      attack = 100
    EndIf
    
    ;Now see if we can hit them
    Protected treffer.w = get_chance(#CHANCE_ATTACK)
    
    
    If treffer < attack
      
      ;Reset the miss counter
      *CurrentPlayer\ConsecutiveMisses = 0
      
      ;Attack LabyPlaySound 
      ;Select *CurrentPlayer\creature_typ
      ;  Case #CREATURE_STARFEARIE
      ;    LabyPlaySound(#SOUND_JAWA_F)
      ;  Case #CREATURE_TIGRE
      ;    LabyPlaySound(#SOUND_BLACKCAT)
      ;  Case #CREATURE_MUMMY
      ;    LabyPlaySound(#SOUND_BOAR)
      ;  Case #CREATURE_DEMON
      ;    LabyPlaySound(#SOUND_ROAR)
      ;  Case #CREATURE_ANGEL
      ;    LabyPlaySound(#SOUND_METAL)
      ;  Case #CREATURE_DRAGON
      ;    LabyPlaySound(#SOUND_ROAR)
      ;EndSelect
      ;deactivated for being annoying
      
      ;Reduce charges on poisoned weapons
      If (Enchantments & #ENCHANT_POISON)
        For i = 1 To *CurrentPlayer\MaxInventory 
          If Not *CurrentPlayer\Inventory[i]
            Continue
          EndIf
          
          If item(*CurrentPlayer\Inventory[i]\ItemID)\type = #ITEMTYPE_WEAPON And *CurrentPlayer\Inventory[i]\Equipped
            If *CurrentPlayer\Inventory[i]\Status = #ENCHANT_POISON
              
              If *CurrentPlayer\Inventory[i]\PowerLevel ;non permanent poison
                *CurrentPlayer\Inventory[i]\PowerLevel - 1
                ;Remove poison when all charges are gone
                If *CurrentPlayer\Inventory[i]\PowerLevel = 0
                  *CurrentPlayer\Inventory[i]\Status = 0
                  *CurrentPlayer\Inventory[i]\Enchantments - #ENCHANT_POISON
                EndIf
              EndIf
            EndIf
          EndIf          
        Next
      EndIf
      
      ;Damage those weapons
      DamagePlayerWeapons(*CurrentPlayer, mon_no)
      
      ;Explosive attack?
      If (Enchantments & #ENCHANT_EXPLODING)
        ;Explosion deals up to (min damage divided by 3) fire damage
        SpawnExplosion(*CurrentPlayer, *Monster\x, *Monster\y, mini/3, #FIELD_FIRE3, 1)
      EndIf
      
      If (Enchantments & #ENCHANT_ICERAY) And (xmod = 0 Or ymod = 0) ;no ray for diagonal attacks
        For i = 1 To 5
         If TileIsImpassable(*CurrentPlayer\character_x+i*xmod,*CurrentPlayer\character_y+i*ymod, *Level)
           i = i - 1
           Break
         EndIf
        Next i
        SpawnRay(*CurrentPlayer, *CurrentPlayer\character_x+i*xmod,*CurrentPlayer\character_y+i*ymod, xmod, ymod, mini/3, #FIELD_SNOW)
      EndIf

      ;Monster died in explosion or ice ray already?
      If Not GetTileMonster(*CurrentPlayer\character_x+xmod,*CurrentPlayer\character_y+ymod, *Level)
        ProcedureReturn
      EndIf

      ;Critical hit?
      If Not MonsterHasTrait(mon_no, #MONSTERABILITY_RES_CRITICAL)
        Protected critical_chance = PlayerGetCriticalChance(*CurrentPlayer)
        
        If get_chance(#CHANCE_CRITICAL) < critical_chance
          ;Instant kill!
          DamageMonster(*CurrentPlayer, *Monster, 0, #DAMAGE_TYPE_CRITICAL, Enchantments)
          ProcedureReturn
        EndIf
        
      EndIf
      
      ;Base damage
      Protected damage.w = mini + myRand(#RNG_PLAYER_DAMAGE,maxi-mini)      
      
      ; Fighting style bonus
      Select *CurrentPlayer\style 
        Case #FIGHTSTYLE_HIDDEN_BLADE
          ;If Not MonsterHasTrait(*Monster\number, #MONSTERABILITY_RES_CRITICAL)
            
            If *Monster\status <> #MONSTERSTATUS_ALERT
              AddMessage(*CurrentPlayer, GetString("SKILL_Fightstyle_Hidden_Blade_name")+"!", #COLOR_RED)
              damage = damage * 2       ;double damage
            EndIf
            
            If *Monster\status = #MONSTERSTATUS_SCHLAEFT
              DamageMonster( *CurrentPlayer, *Monster, 0, #DAMAGE_TYPE_CRITICAL, Enchantments) ;instant kill
              ProcedureReturn
            EndIf
  
            
          ;EndIf
          
        Case #FIGHTSTYLE_SUNDER_HAMMER
          Enchantments = Enchantments | #ENCHANT_PIERCING ;armor piercing attack
      EndSelect
      
      If spell_active(#SPELL_BREAKER)
        Enchantments = Enchantments | #ENCHANT_PIERCING ;armor piercing attack
      EndIf        
      
      ;Deal the actual damage now
      DamageMonster( *CurrentPlayer, *Monster, damage, #DAMAGE_TYPE_NORMAL, Enchantments )
      
    Else
      ;Attack missed
      LabyPlaySound(#SOUND_MISSED)
      AddMessage(*CurrentPlayer, GetString("MESSAGE_0016") + " (" + GetString("MESSAGE_0615") + Str(attack) + "%)", #COLOR_RED)
      
      ;Increment the miss counter
      *CurrentPlayer\ConsecutiveMisses + 1
    EndIf
    
  EndIf
  
  
EndProcedure

; ---------------------------------------------------------------------------------------

Procedure StealFromPlayer(*Player.character_data)
  LabyPlaySound(#SOUND_DARKNESS)
  
  ;Base percent chance to prevent robbery (3% per perception)
  Protected preventSteal.w = PlayerGetPerception(*Player) * 3
  Protected i.w
  
  ;Awareness skill reduces chance of getting robbed by 50%
  If *Player\SkillsKnown[#SKILL_BOUNTY_HUNTER]
    preventSteal + 50
  EndIf
  
  ;Do we get to steal?
  If get_chance(#CHANCE_PERCENT) < Min(preventSteal, 90)
    message("MESSAGE_0880",#COLOR_BLUE)
  Else
    
    ;Make a list of all stealable items in the inventory
    Protected Dim steal_list.w(*CurrentPlayer\MaxInventory)
    Protected stealable_items.b = 0
    
    For i = 1 To *CurrentPlayer\MaxInventory
      If *Player\Inventory[i] And Not *Player\Inventory[i]\Equipped
        steal_list(stealable_items) = i
        stealable_items + 1
      EndIf
    Next
    
    ;Found something to steal?
    If stealable_items > 0
      
      ;Pick a random item from the list of avalible items
      Protected whichItem.w = steal_list( MyRand(#CHANCE_PERCENT,stealable_items-1) )
      
      ;Tell them what happened
      Protected temp_text.s = GetString("MESSAGE_0871") + GetItemName(*Player\Inventory[whichItem])
      nachricht7(temp_text,#COLOR_BLUE)
      
      ;Waterskins only lose 1-2 sips
      If *Player\Inventory[whichItem]\ItemID = #OBJECT_WASSERSCHLAUCH And *Player\Inventory[whichItem]\status > 0
        *Player\Inventory[whichItem]\status - Min( *Player\Inventory[whichItem]\status, (Random(1) + 1) )
      Else
        ;Remove it from their inventory
        RemoveInventoryItem(whichItem)
      EndIf
      
    Else
      message("MESSAGE_0037",#COLOR_BLUE)
    EndIf
  EndIf
EndProcedure

; ---------------------------------------------------------------------------------------
;This makes a charmed mosnter attack another monster. Ideally we would like to use the same logic for both players and monsters fighting each other
;without the need of this special code (that way charmed monsters can use ranged attacks and spells as well versus other monsters)
Procedure CharmedMonsterDoAttack(*Monster.monster_type, *Target.monster_type, *Player.character_data)
  Protected x.w, y.w
  
  Protected ChanceToHit.w = monster(*Monster\number)\angriff - monster(*Target\number)\abwehr
  
  Protected VisibleMonster.b = IsOnScreen(*Monster\x, *Monster\y, *Player)
  Protected *Level.world = PlayerGetInLevel(*Player)
  
  ;Limit between 10% and 90%
  ChanceToHit = Limit(ChanceToHit, 10, 90)
  
  ;Monster attack animation
  If VisibleMonster
    x = #HALF_MATRIX_SIZE + *Monster\x - *Player\character_x 
    y = #HALF_MATRIX_SIZE + *Monster\y - *Player\character_y
    ;Draw tile we are standing on
    DrawLevelTile(GetTile(*Monster\x, *Monster\y, *Level), x ,y , 0, 0)
      
    ;Draw item we are standing on (if any)
    Protected *Item.item_type = GetTileItem(*Monster\x, *Monster\y, *Level)
    If *Item
      draw_item(*Item\ItemID, x, y, 0, 0, *Player\SkillsKnown[#SKILL_UNAUFMERKSAM])
    EndIf
    
    ;Now draw the monster attacking
    DrawMonster(x, y, 0, -5, *Monster)
  EndIf

  
  ;Do we hit?
  If get_chance(#CHANCE_ATTACK) < ChanceToHit
    
    ;Figure out how much damage we deal
    Protected damage.w = myRand(#RNG_MONSTER_DAMAGE, monster(*Monster\number)\staerke) + 1 - myRand(#RNG_MONSTER_DAMAGE, monster(*Monster\number)\ruestung)
    
    ;Damage can be reduced to 0, but not below
    If damage < 0
      damage = 0
    EndIf  
    
    ;Apply poison?
    If damage > 0 And MonsterHasTrait(*Monster\number, #MONSTERABILITY_GIFT) And get_chance(#CHANCE_MONSTER_RESIST) > monster(*Target\number)\poisonResistance
      *Target\Poison + myRand(#RNG_MONSTER_DAMAGE,monster(*Monster\number)\staerke + 1) + 2
    EndIf
    
    ;Play attack sound
    If VisibleMonster
      If monster(*Monster\number)\Sound
        LabyPlaySound(monster(*Monster\number)\Sound)
      Else
        LabyPlaySound(Random(12)+1)
      EndIf
    EndIf
    
    x = *Target\x - *Player\character_x
    y = *Target\y - *Player\character_y
    
    ;Show damage amount
    DisplayDamage(x, y, damage, #DAMAGE_TYPE_NORMAL)
    
    ;Actually deal the damage!
    *Target\hp - damage
    If *Target\hp < 1
      KillMonster(*Target)
    EndIf
    
  Else
    show_invisible(*Player, *monster)
      
    ;Miss sound
    If VisibleMonster
      LabyPlaySound(#SOUND_MISSED)
    EndIf
      
    message("MESSAGE_0291", #COLOR_RED)
  EndIf  
  
EndProcedure

; ---------------------------------------------------------------------------------------

Procedure MonsterDoAttack( *monster.monster_type, rangedAttack.b )
  
  Shared sprite_x, sprite_y, frame
  
  Protected mon_no.w = *monster\number
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  Protected i.w, x.w, y.w
  Protected BigMonster.b = #False
  
  ;ZF> it is interesting to note that in the current implementation Dodge gives 50% chance to avoid instant
  ;    kill attacks such as petrify
  
  ;Skip sleeping and friendly monsters
  If *Monster\status = #MONSTERSTATUS_SCHLAEFT Or *Monster\status = #MONSTERSTATUS_FREUND Or *Monster\Fear
    ProcedureReturn
  EndIf 
  
  ;Check if this is a bigmonster
  If monster(*Monster\number)\MonsterSize\x + monster(*Monster\number)\MonsterSize\x > 2
    BigMonster = #True
  EndIf
  
  ; Monster attack animation
  If Not BigMonster
    x = #HALF_MATRIX_SIZE + *Monster\x - *CurrentPlayer\character_x 
    y = #HALF_MATRIX_SIZE + *Monster\y - *CurrentPlayer\character_y
    
    ClearScreen(0)
    RenderScene()
    DrawLevelTile(GetTile(*Monster\x, *Monster\y, *Level), x, y)

    ;Draw item we are standing on (if any)
    Protected *Item.item_type = GetTileItem(*Monster\x, *Monster\y, *Level)
    If *Item
      draw_item(*Item\ItemID, x, y, 0, 0, *CurrentPlayer\SkillsKnown[#SKILL_UNAUFMERKSAM])
    EndIf

    ;Now draw the monster attacking
    DrawMonster(x, y, 0, -5, *Monster)
    EndScreenDelay(Options\delay_animation)
    
    ;mark monster as detected - only relevant for invisible ones
    *Monster\flags = *Monster\flags | #MONSTERFLAG_DETECTED
  EndIf
  
  ;Protection from arrows?
  If rangedAttack And PlayerHasEnchantment(*CurrentPlayer, #SPELL_WARD_AGAINST_MISSILES)
    message("MESSAGE_0025",#COLOR_BLUE)
    ProcedureReturn
  EndIf
  
  ; Dodge skill ?
  If (*CurrentPlayer\SkillsKnown[#SKILL_DODGE] Or
     (*CurrentPlayer\style = #FIGHTSTYLE_STAFF_DEFENSE And (Not rangedAttack) ) ) And
     ( get_chance(#CHANCE_DODGE) < 50 )
    LabyPlaySound(#SOUND_MISSED)
    message("MESSAGE_0178",#COLOR_RED)
    ProcedureReturn
  EndIf
  
  ;Base Hit chance
  Protected attack.w = 30
  
  ;Add in the monsters attack skill
  If rangedAttack And PlayerHasCurse( *CurrentPlayer, #CURSE_DER_MORRIGU )
    ;Curses of the Morrigu increases monster hit chance by a factor of x1.5
    attack + monster(mon_no)\angriff * 15
  Else
    attack + monster(mon_no)\angriff * 10
  EndIf
  
  ;Gain attack bonus from leaders
  If( *Level\MonsterLeaders[monster(mon_no)\type] Or *Level\MonsterLeaders[monster(mon_no)\subtype] )
    attack = attack + 20
  EndIf
  
  ;Spell that reduces monster hit chance
  If spell_active(#SPELL_ILLUSION)
    attack = attack / 2
  EndIf
  
  ; Player dexterity decreases monster chance to hit
  attack = attack - PlayerGetDodge(*CurrentPlayer, Bool(rangedAttack <> #True))

  ;Reckless Attack doubles monster chance to hit
  If (Not rangedAttack) And *CurrentPlayer\style = #FIGHTSTYLE_RECKLESS_ATTACK
    attack = attack * 2
  EndIf

  ;Limit total attack chance between 10% and 90%
  attack = Limit( attack, 10, 90 )
  
  ;Nasty curse gives automatic 90% hit chance
  If PlayerHasCurse(*CurrentPlayer, #CURSE_DER_ATHENE)
    attack = 90
  EndIf
  
  ;Blind monsters have always bad attack chance (add last for range between 5% and 45%)
  If *Monster\status = #MONSTERSTATUS_BLIND
    attack / 2
  EndIf
  
  Protected HitRoll.w = get_chance(#CHANCE_ATTACK)
  
  ;See if we hit
  If HitRoll < attack
    
    ; Steal? (50% chance)
    If (Not rangedAttack) And MonsterHasTrait(mon_no,#MONSTERABILITY_DIEBSTAHL) And get_chance(#CHANCE_COINTOSS)
      StealFromPlayer(*CurrentPlayer)
      
      ;No stealing
    Else  
      ;Show invisible attackers for a short while
      show_invisible(*CurrentPlayer, *monster)
      
      ;Play attack sound
      If IsSound( monster(mon_no)\Sound )
        ;Unique LabyPlaySound
        LabyPlaySound(monster(mon_no)\Sound)
      EndIf
      
      ;Figure out how much damage we deal
      Protected damage.w = myRand(#RNG_MONSTER_DAMAGE,monster(mon_no)\staerke) + 1
      
      ;Gain bonus damage from leaders (if any)
      If( *Level\MonsterLeaders[monster(mon_no)\type] Or *Level\MonsterLeaders[monster(mon_no)\subtype] )
        damage = damage + 2
      EndIf
      
      ;Remember their hp to see if we managed to damage them after the attack
      Protected beforeAttack.w = *CurrentPlayer\Lifepoints
      
      ;Now deal damage!
      DamagePlayer(*CurrentPlayer, damage, #DAMAGE_TYPE_NORMAL, #ROD_COMBAT, *monster\number )
      DamagePlayerArmor(*CurrentPlayer, *monster\number )
      
      damage = beforeAttack - *CurrentPlayer\Lifepoints
      
      ;Some monsters apply nasty modifiers on their attacks (but only if they deal damage)
      If damage > 0
        
        ;Poisonus attack?
        If MonsterHasTrait(*monster\number, #MONSTERABILITY_GIFT)
          PlayerAddPoison(*CurrentPlayer, myRand(#RNG_MONSTER_DAMAGE,monster(mon_no)\staerke + 1) + 2)
        EndIf
        
        ; Contagious? (20 + monsterlevel % chance)
        If MonsterHasTrait(*monster\number, #MONSTERABILITY_ANSTECKEND) And 
           get_chance(#CHANCE_PLAYER_RESIST) >= poison_resistance(*CurrentPlayer) And
           (101-get_chance(#CHANCE_PLAYER_RESIST)) <= 20 + monster(mon_no)\minlevel
          *CurrentPlayer\krankheit + 1
          *CurrentPlayer\krankheitdauer + myRand(#RNG_MONSTER_DAMAGE,30) + 1
        EndIf
        
        ;Paralysis
        If MonsterHasTrait(*monster\number, #MONSTERABILITY_PARALYSIS) And
           get_chance(#CHANCE_PLAYER_RESIST) >= PlayerGetMagicResistance(*CurrentPlayer) And
           (101-get_chance(#CHANCE_PLAYER_RESIST)) <= 20 + monster(mon_no)\minlevel
          PlayerAddCurse(*CurrentPlayer, #CURSE_PARALYSE, myRand(#RNG_MONSTER_DAMAGE,monster(mon_no)\staerke + 1) + 2)
        EndIf
      EndIf
      
    EndIf
    
    ;Attack simply missed
  Else
    show_invisible(*CurrentPlayer, *monster)
    LabyPlaySound(#SOUND_MISSED)
    If *CurrentPlayer\SkillsKnown[#SKILL_MONSTERKUNDE]
      AddMessage(*CurrentPlayer, GetString("MESSAGE_0291") + " (" + GetString("MESSAGE_0615") + Str(attack) + "%)", #COLOR_RED)
    Else
      AddMessage(*CurrentPlayer, GetString("MESSAGE_0291"), #COLOR_RED)
    EndIf
  EndIf
  
  ;Do special retaliation attacks, but only if not ranged
  If Not rangedAttack
    Protected monster_alive = #True
    
    ; Flame aura or cold aura
    If spell_active(#SPELL_FIREAURA)
      monster_alive = DamageMonster(*CurrentPlayer, *monster, spell_active(#SPELL_FIREAURA), #DAMAGE_TYPE_FIRE, #ENCHANT_MAGIC )
    EndIf
    
    ;Frost aura
    If spell_active(#SPELL_BREATH_OF_WINTER) And monster_alive          
      monster_alive = DamageMonster(*CurrentPlayer, *monster, spell_active(#SPELL_BREATH_OF_WINTER), #DAMAGE_TYPE_ICE, #ENCHANT_MAGIC )                              
    EndIf
   
  EndIf
  
  ;Life Bond spell: damage we take from monsters is also dealt to them!
  If spell_active(#SPELL_LIFEBOND) And monster_alive And damage
    monster_alive = DamageMonster(*CurrentPlayer, *monster, damage, #DAMAGE_TYPE_TRUE )
  EndIf
  
EndProcedure

; ---------------------------------------------------------------------------------------
Procedure DamagePlayerItem( *Player, *Item.item_type, damage.w )

   Protected MaxDurability.w = item(*Item\ItemID)\MaxDurability
   Protected BeforeDamage.w = *Item\Durability
   Protected itemtype.w = item( *Item\ItemID )\Type
   Protected itemname.s = " (" + GetString( item( *Item\ItemID )\hash + "_name" ) + ")"
  
    ;Curse of Gaia doubles the damage
    If PlayerHasCurse(*Player, #CURSE_GAIA)
      damage * 2
    EndIf
  
    ;Lose  durability 
    *Item\Durability - damage
    
    ;0 is the lowest value
    If *Item\Durability < 0
      *Item\Durability = 0
    EndIf
    
    ;It got destroyed!
    If *Item\Durability = 0
      Protected Itemslot.w
      For Itemslot = 1 To *CurrentPlayer\MaxInventory 
         If *CurrentPlayer\Inventory[Itemslot] = *Item
            Break
         EndIf
      Next
       PlayerUnEquipItem(*CurrentPlayer, Itemslot)
      If itemtype = #ITEMTYPE_WEAPON
         nachricht7(nachricht6( "MESSAGE_0449", itemname),#COLOR_RED) 
      ElseIf itemtype = #ITEMTYPE_ARMOR
         nachricht7(nachricht6( "MESSAGE_0451", itemname),#COLOR_RED) 
       Else
         AddMessage(*CurrentPlayer, itemname + GetString("MESSAGE_0254"), #COLOR_RED )
      EndIf
      
      ;Display message if it gets damaged below 50%
    ElseIf BeforeDamage >= MaxDurability/2 And *Item\Durability < MaxDurability/2
      If itemtype = #ITEMTYPE_WEAPON
         nachricht7(nachricht6( "MESSAGE_0448", itemname),#COLOR_RED) 
      ElseIf itemtype = #ITEMTYPE_ARMOR
         nachricht7(nachricht6( "MESSAGE_0450", itemname),#COLOR_RED) 
      EndIf
    EndIf

EndProcedure

; ---------------------------------------------------------------------------------------
Procedure DamagePlayerWeapons(*Player.character_data, monsterID.w, weaponRight.w = 0)
  
  Protected break_chance.w
  Protected ItemID.w, i.w
  
  ;Base break chance is 25%
  break_chance = 25
  
  ;Luck decreases break chance, minimum 5% chance
  break_chance = Max( 5, break_chance - PlayerGetLuck(*Player) )
  
  ;Monster has sunder weapon? (x5 chance)
  If MonsterHasTrait(monsterID, #MONSTERABILITY_WAFFEN_ZERSTOEREN)
    break_chance = break_chance * 5
  EndIf
  
  ;Curse of Gaia doubles the break chance
  If PlayerHasCurse(*Player, #CURSE_GAIA)
    break_chance * 2
  EndIf
  
  ;Find out which weapon(s) we are using
  i = 1
  
  ;Check for right weapon
  If weaponRight = 0
    Repeat
      If *Player\Inventory[i]
        ItemID = *Player\Inventory[i]\ItemID
        If item(ItemID)\type = #ITEMTYPE_WEAPON And *Player\Inventory[i]\Equipped
          weaponRight = i
        EndIf
      EndIf
      i = i + 1
    Until weaponRight > 0 Or i > *CurrentPlayer\MaxInventory 
  
    ;Check for left weapon
    Protected weaponLeft = #False
    For i = weaponRight + 1 To *CurrentPlayer\MaxInventory 
      If *Player\Inventory[i]
        ItemID = *Player\Inventory[i]\ItemID
        If item(ItemID)\type = #ITEMTYPE_WEAPON And *Player\Inventory[i]\Equipped
          weaponLeft = i
        EndIf
      EndIf
    Next
  EndIf
  
  ;Damage right hand weapon?
  If weaponRight And get_chance(#CHANCE_BREAKITEM) < break_chance
    ;Lose 1-3 durability 
    ;Sunder weapon deals extra damage
    If MonsterHasTrait(monsterID, #MONSTERABILITY_WAFFEN_ZERSTOEREN)
       DamagePlayerItem(*Player, *Player\Inventory[weaponRight], 2 + myRand(#RNG_MONSTER_DAMAGE,4) )
    Else
       DamagePlayerItem(*Player, *Player\Inventory[weaponRight], 1 + myRand(#RNG_MONSTER_DAMAGE,2) )
    EndIf
  EndIf
  
  ;Damage left hand weapon?
  If weaponLeft And get_chance(#CHANCE_BREAKITEM) < break_chance
    ;Lose 1-3 durability 
    ;Sunder weapon deals extra damage
    If MonsterHasTrait(monsterID, #MONSTERABILITY_WAFFEN_ZERSTOEREN)
       DamagePlayerItem(*Player, *Player\Inventory[weaponLeft], 2 + myRand(#RNG_MONSTER_DAMAGE,4) )
    Else
       DamagePlayerItem(*Player, *Player\Inventory[weaponLeft], 1 + myRand(#RNG_MONSTER_DAMAGE,2) )
    EndIf
  EndIf
  
EndProcedure

; ---------------------------------------------------------------------------------------
; Check if a monster damages the armor of a player
Procedure DamagePlayerArmor(*Player.character_data, monsterID.w)
  
  ;Base chance to break
  Protected break_chance = 25, i.w
  
  ;Luck decreases break chance, minimum 5% chance
  break_chance = Max( 5, break_chance - PlayerGetLuck(*Player) )
  
  ;Five times the chance if monster has sunder armor trait
  If MonsterHasTrait(monsterID, #MONSTERABILITY_RUESTUNG_ZERSTOEREN)
    break_chance = break_chance * 5
  EndIf
  
  ;Double the chance if curse of Gaia is active
  If PlayerHasCurse(*Player, #CURSE_GAIA)
    break_chance = break_chance * 2
  EndIf
  
  ;Does it break? if not then we are done here
  If get_chance(#CHANCE_BREAKITEM) > break_chance
    ProcedureReturn
  EndIf
  
  ;Allright, we get to destroy something!
  NewList ItemList.w()
  
  ;Find out which armour pieces we can damage
  For i = 1 To *CurrentPlayer\MaxInventory 
    
    ;cant damage that which isnt equipped
    If Not *CurrentPlayer\Inventory[i] Or Not *CurrentPlayer\Inventory[i]\Equipped
      Continue
    EndIf
    
    ;is it an armour piece?
    Protected type.w = item(*Player\Inventory[i]\ItemID)\type
    If type = #ITEMTYPE_HELMET Or type = #ITEMTYPE_GLOVE Or type = #ITEMTYPE_BOOTS Or type = #ITEMTYPE_ARMOR Or type = #ITEMTYPE_SHIELD
      AddElement(ItemList())
      ItemList() = i
    EndIf
  Next
  
  ;Pick a valid armor piece at random
  If ListSize( ItemList() ) > 0
    
    SelectElement( ItemList(), myRand(#CHANCE_BREAKITEM,ListSize(ItemList())-1) )
    ;Lose 1-3 durability 
    ;Sunder armor deals extra damage
    If MonsterHasTrait(monsterID, #MONSTERABILITY_RUESTUNG_ZERSTOEREN)
       DamagePlayerItem(*Player, *Player\Inventory[ItemList()], 5 + myRand(#RNG_MONSTER_DAMAGE,10) )
    Else
       DamagePlayerItem(*Player, *Player\Inventory[ItemList()], 1 + myRand(#RNG_MONSTER_DAMAGE,2) )
    EndIf

  EndIf
  
  ;All done!
  FreeList( ItemList() )
  
EndProcedure

; ---------------------------------------------------------------------------------------
Procedure MonsterAddPoison(*monster.monster_type, amount.w)
  Protected MonsterID.w = *monster\number
  Protected resistance.w = monster(monsterID)\poisonResistance

   If resistance >= 100
      message("MESSAGE_0456", #COLOR_GREEN)
      ProcedureReturn
   EndIf

   ;Reduce the damage
   Protected damage.f = amount
   damage = (damage * (100 - resistance ) ) / 100
   
   Protected fraction.w = Round((damage - Int(damage)) * 100 , #PB_Round_Nearest) 
   ;fractional part e.g.: 5.317 -> 0.317 * 100 = 32 
   ;so if damage should be 5.317, we do 5+1 = 6 damage in 32 % of cases, 5 else
   ;resulting in a rounded average of 5.32
   If get_chance(#CHANCE_MONSTER_RESIST) < fraction 
     damage + 1
   EndIf
  
   *monster\Poison + damage
 EndProcedure
 
 ; ---------------------------------------------------------------------------------------
Procedure HealPlayer(*Player.character_data, amount.w)
  Protected MaxLife.w
  
  ;See if healing is valid first
  If amount < 1 Or *Player\Status <> #PLAYERSTATUS_ALIVE
    ProcedureReturn
  EndIf
  
  ;Get actual max life of player
  MaxLife = PlayerGetMaxLife(*Player)
  
  ;Already at full HP?
  If *Player\Lifepoints >= MaxLife
    ProcedureReturn
  EndIf
  
  ;Do the actual healing!
  *Player\Lifepoints = Min(*Player\Lifepoints + amount, MaxLife)
  
EndProcedure

; ---------------------------------------------------------------------------------------
;Player damages a monster. Returns #True if it survives the attack or #False otherwise
; *Player.w = who is attacking?
; monsterID.w = who is getting hurt?
; amount.w = how much damage
; type.w = the damage type (fire, ice, normal, etc.)
; magic.b = is the damage magical? (for monsters immue to normal attacks) 
; canBeDispelled.b = dispel ability works here
; Enchantments.q = special attack modifiers (poisoning, armor piercing etc.)
Procedure DamageMonster(*Player.character_data, *monster.monster_type, amount.w, type.w, Enchantments.q = 0)
  Protected *DamageTarget.monster_type
  Protected MonsterID.w = *monster\number
  Protected DamageDivisor.b = 1
  Protected i.w, x.w ,y.w
  
   ;Dont damage that what is already dead!
  If *monster\status = #MONSTERSTATUS_TOT
    ProcedureReturn #False
  EndIf

        
  ;targets only flying monsters
  If type = #DAMAGE_TYPE_GROUND Or type = #DAMAGE_TYPE_WATER
    If MonsterHasTrait(MonsterID, #MONSTERABILITY_FLIEGT)
      ProcedureReturn #True
    Else
      type = #DAMAGE_TYPE_NORMAL
    EndIf
  EndIf
 
  ;targets only flying monsters
  If type = #DAMAGE_TYPE_FLY
    If MonsterHasTrait(MonsterID, #MONSTERABILITY_FLIEGT)
      type = #DAMAGE_TYPE_AIR
    Else
      ProcedureReturn #True
    EndIf
  EndIf

  ;Air damage?
  If type = #DAMAGE_TYPE_AIR 
    If MonsterHasTrait(MonsterID, #MONSTERABILITY_WINDFEST)
      message("MESSAGE_0834", #COLOR_BLUE)
      ProcedureReturn #True
    Else
      type = #DAMAGE_TYPE_NORMAL    ;Air damage is actually normal damage
    EndIf
  EndIf
  
  ;Apply damage divisors for big monsters (used for AoE spells)
  If *Monster\mainmonster    
    Amount = Amount / (1 + *Monster\mainmonster\AlreadyDamaged)
    If Amount <= 0
      ProcedureReturn
    EndIf
  EndIf
  
  ;LOG_DEBUG("Damage Monster ench: "+Bin(Enchantments))
  ;Monster can only be hurt by magical attacks?
  If (type <> #DAMAGE_TYPE_TRUE) And
     (Not (Enchantments & #ENCHANT_MAGIC)) And
     (MonsterHasTrait(monsterID, #MONSTERABILITY_UNVERWUNDBAR)) And
     (Not *Player\SkillsKnown[#SKILL_GEISTERJAEGER])
    message("MESSAGE_0736", #COLOR_RED)
    ;LOG_DEBUG("Damage blocked: "+Bin(Enchantments))
    ProcedureReturn #True
  EndIf
  
  ;Damage resistance
  If type <> #DAMAGE_TYPE_TRUE
    
    ;Elemental resistance
    Protected resistance.w = 0, damtype$ = GetString("MESSAGE_DAMAGE_TYPE_PHYSICAL")
    Protected mess$ = "", color.l = #COLOR_WHITE
    Protected OnScreen.b = IsOnScreen(*monster\x, *monster\y, *Player)
    
    
    ;Figure out resistance type
    Select type
      Case #DAMAGE_TYPE_LIGHTNING
        resistance = monster(monsterID)\lightningResistance
        mess$ ="MESSAGE_0329"
        color =  #COLOR_BLUE
        damtype$ = GetString("MESSAGE_DAMAGE_TYPE_LIGHTNING")
      Case #DAMAGE_TYPE_FIRE
        mess$ ="MESSAGE_0265"
        color =  #COLOR_RED
        resistance = monster(monsterID)\fireResistance
        damtype$ = GetString("MESSAGE_DAMAGE_TYPE_FIRE")
      Case #DAMAGE_TYPE_ICE
        mess$ ="MESSAGE_0267"
        color =  #COLOR_WHITE
        resistance = monster(monsterID)\coldResistance
        damtype$ = GetString("MESSAGE_DAMAGE_TYPE_COLD")
      Case #DAMAGE_TYPE_POISON
        mess$ ="MESSAGE_0456"
        color =  #COLOR_GREEN
        resistance = monster(monsterID)\poisonResistance
        damtype$ = GetString("MESSAGE_DAMAGE_TYPE_POISON")
      Case #DAMAGE_TYPE_MAGIC
        If (Not spell_active(#SPELL_PENETRATION)) Or (monster(monsterID)\magicResistance < 0)
           resistance = monster(monsterID)\magicResistance
           mess$ ="MESSAGE_0312"
           color =  #COLOR_PURPLE
           damtype$ = GetString("MESSAGE_DAMAGE_TYPE_ARCANE")
        EndIf
      Case #DAMAGE_TYPE_BANISH
        resistance = monster(monsterID)\banishResistance
        If resistance >= 100 And OnScreen
          nachricht7( ReplaceString(GetString("MESSAGE_banish_resisted"), "#m", GetString(monster(*monster\number)\hash)), #COLOR_RED)
        EndIf
        damtype$ = GetString("MESSAGE_DAMAGE_TYPE_ARCANE")
    EndSelect
    
    ;"immune to" message
    If resistance >= 100 And OnScreen And mess$
      message(mess$,color)
    EndIf
      
    ;Reduce the damage
    resistance = 100 - resistance
    amount = (amount * resistance + 50 ) / 100 ;normal rounding e.g. 1.5 = 2 , 1.4 = 1
  
    ;Reduce physical damage from monster armor
    If type = #DAMAGE_TYPE_NORMAL And Not Enchantments & #ENCHANT_PIERCING
      amount = Max( 0, amount - myRand(#RNG_MONSTER_DAMAGE,monster(monsterID)\ruestung) )
    EndIf
  EndIf
  
  ;Check for mixed elemental damage
  ;If Enchantments & #ENCHANT_FIRE
  ;  DamageDivisor + 1
  ;EndIf
  ;If Enchantments & #ENCHANT_COLD
  ;  DamageDivisor + 1
  ;EndIf
  ;If Enchantments & #ENCHANT_LIGHTNING
  ;  DamageDivisor + 1
  ;EndIf
  ;amount = Max(1, amount / DamageDivisor)
  
  
  ; Apply damage and effects to the main monster if we are part of a big monster
  If *monster\mainmonster
    *DamageTarget = *monster\mainmonster
  Else
    *DamageTarget = *Monster
  EndIf
  
  ;Poison the monster?
  If Enchantments & #ENCHANT_POISON
    MonsterAddPoison(*DamageTarget, myRand(#RNG_PLAYER_DAMAGE,20)+5)
  EndIf
  
  ;Now actually deal the damage
  *DamageTarget\hp = *DamageTarget\hp - amount

  ;Do some visual effects
  If OnScreen
    x = *monster\x  - *Player\character_x
    y = *monster\y  - *Player\character_y
    
    ;hit LabyPlaySound
    LabyPlaySound(Random(12)+1)
    
    ;Show damage amount
    DisplayDamage( x, y, amount, type )
    
    Protected hitmess$ = ReplaceString(GetString("MESSAGE_hit"), "#b", GetString(monster(*monster\number)\hash))
    hitmess$ = ReplaceString(hitmess$, "#a", *Player\name)
    If type = #DAMAGE_TYPE_CRITICAL
      hitmess$ = ReplaceString(hitmess$, "#d", GetString("MESSAGE_Critical"))
    Else
      hitmess$ = ReplaceString(hitmess$, "#d", GetString("MESSAGE_damage_type"))
      hitmess$ = ReplaceString(hitmess$, "#x", Str(amount))
      hitmess$ = ReplaceString(hitmess$, "#t", damtype$)
    EndIf
    nachricht7(hitmess$ , #COLOR_WHITE)

  EndIf

  ; killed ?
  If *DamageTarget\hp < 1 Or type = #DAMAGE_TYPE_CRITICAL
    
    ; Paladin vs Undead?
    If *Player\SkillsKnown[#SKILL_PALADIN] And MonsterHasType(*DamageTarget\number, #TYPE_UNDEAD)
      HealPlayer(*Player, 1)
      If *Player\Mana < PlayerGetMaxMana(*Player)
        *Player\Mana + 1
      EndIf          
    EndIf
      
    KillMonster(*DamageTarget)
    ProcedureReturn #False
  EndIf

  ;If monster survived, deal extra elemental damage (if any). 
  ;NOTE: *DamageTarget is intentionally not used here
  amount = amount - (amount / 2) ;extra elemental damage is half of normal
  If (Enchantments & #ENCHANT_FIRE)
    If Not DamageMonster(*Player, *Monster, amount, #DAMAGE_TYPE_FIRE)
      ProcedureReturn #False  ;didnt survive this attack
    EndIf
  EndIf
  If (Enchantments & #ENCHANT_COLD)
    If Not DamageMonster(*Player, *Monster, amount, #DAMAGE_TYPE_ICE)
      ProcedureReturn #False  ;didnt survive this attack
    EndIf
  EndIf  
  If (Enchantments & #ENCHANT_LIGHTNING)
    If Not DamageMonster(*Player, *Monster, amount, #DAMAGE_TYPE_LIGHTNING)
      ProcedureReturn #False  ;didnt survive this attack
    EndIf
  EndIf
  
  ; Become more alert!
  If *DamageTarget\status = #MONSTERSTATUS_NORMAL
    *DamageTarget\status = #MONSTERSTATUS_ALERT
  EndIf
  If *DamageTarget\status = #MONSTERSTATUS_SCHLAEFT
    *DamageTarget\status = #MONSTERSTATUS_NORMAL
  EndIf
  
  ;Increment damage counter for this monster
  If *Monster\mainmonster
    *DamageTarget\AlreadyDamaged + 1
  EndIf
    
  ;Is that all you got!?
  ProcedureReturn #True
EndProcedure

; ---------------------------------------------------------------------------------------
;Monster damages a player
; *Player = which player to hurt
; amount = how much damage
; type = the type of damage (fire, normal, poison, etc.)
; reasonOfDeath = source of the damage (monster, explosion, axetrap, etc.)
; attackerID = the monster that caused the damage (optional, only use with #ROD_COMBAT)
Procedure DamagePlayer(*Player.character_data, amount.w, type.w, reasonOfDeath.w = #ROD_OTHER, attackerID.w = 0, ArmorPiercing.b = #False )

  Protected i.w
  
  ;Dont hurt dead players
  If *Player\Status <> #PLAYERSTATUS_ALIVE
    ProcedureReturn 0
  EndIf
  
  ;Physical damage
  If type = #DAMAGE_TYPE_NORMAL And Not ArmorPiercing
    
    ;Shield spell?
    ForEach *Player\Enchantments()
      With *Player\Enchantments()
        If \SpellID = #SPELL_SHIELD

          If \Power > amount
            \Power = \Power - amount
            amount = 0
          Else
            amount = amount - \Power
            DeleteElement( *Player\Enchantments() )
          EndIf
          
          Break
        EndIf
      EndWith
    Next
    
    ;Reduce damage from armor
    Protected armor.w = 0
    If Not PlayerHasCurse(*Player, #CURSE_DES_HEPHAISTOS)
      PlayerGetArmor(*Player)
      armor = myRand(#RNG_PLAYER_DAMAGE,*Player\armor_max-*Player\armor_min) + *Player\armor_min
      amount = Max( 0, amount - armor ) 
    EndIf
    
  EndIf
  
  ;Is the player invulnerable?
  If spell_active(#SPELL_INVULNERABILITY) And type = #DAMAGE_TYPE_NORMAL
    ;display 0 damage blob
    DisplayDamage( 0, 0, 0, type )
    message("MESSAGE_0431",#COLOR_BLUE)
    ProcedureReturn 0
  EndIf
  
  ;Reduce damage from resistance  
  Protected resistance.w
  Select type
    Case #DAMAGE_TYPE_FIRE  
      resistance = fire_resistance(*Player)
    Case #DAMAGE_TYPE_ICE
      resistance = cold_resistance(*Player)
    Case #DAMAGE_TYPE_LIGHTNING    
      resistance = lightning_resistance(*Player)
    Case #DAMAGE_TYPE_POISON    
      resistance = poison_resistance(*Player)
    Case #DAMAGE_TYPE_MAGIC
      resistance = PlayerGetMagicResistance(*Player)
    Case #DAMAGE_TYPE_DRAIN
      If *CurrentPlayer\SkillsKnown[#SKILL_VAMPIRISM]
        resistance = 100
      Else
        resistance = PlayerGetMagicResistance(*Player)
      EndIf
      type = #DAMAGE_TYPE_MAGIC
    Default
      resistance = 0
  EndSelect  
  resistance = 100 - resistance
  amount = (amount * resistance + 50) / 100 ;standard rounding 0.4 = 0  , 0.5 = 1
  
  
  ; Toughness skill reduces all damage by 33% (except poison and true damage), always reduce at least 1 damage
  If *Player\SkillsKnown[#SKILL_TOUGHNESS] And (type <> #DAMAGE_TYPE_INNER_POISON And type <> #DAMAGE_TYPE_TRUE)
    amount = (amount * 2) / 3
  EndIf
  
  
  ;Player protected by a magic song? (reduce all damage by 3)
  If spell_active(#SPELL_SONG_OF_PROTECTION)
    ;PrintN("song of protection")
    amount = Max(0, amount - 3)
  EndIf
  
  ;White Protection spell?
  If (type <> #DAMAGE_TYPE_INNER_POISON) And (type <> #DAMAGE_TYPE_TRUE) And 
     PlayerHasEnchantment(*Player, #SPELL_WHITE_PROTECTION)
    Protected R_FACTOR.w = 2
    If PlayerHasSpellSchool(*Player, #SCHOOL_WHITE)
      R_FACTOR = 5
    EndIf
    Protected reduction.w = Min(amount, *Player\Mana*R_FACTOR)
    
    ;Reduce damage and mana
    amount - reduction
    *Player\Mana = *Player\Mana - (reduction / R_FACTOR)   
    With *Player\Enchantments() ;keep track of rounding
      \power = \power + (reduction % R_FACTOR)
      If \power >= R_FACTOR ;leftover damage cumulated to 1 extra mana cost
        \power = \power - R_FACTOR
        *Player\Mana = *Player\Mana - 1   
      EndIf
    EndWith

    ;Visual effect
    ClipSprite(#SPRITE_TILESET_SPELLS, (spells(#SPELL_WHITE_PROTECTION)\Icon % 16)*34, (spells(#SPELL_WHITE_PROTECTION)\Icon / 16)*34, 32, 32)
    DisplayTransparentSprite(#SPRITE_TILESET_SPELLS, 175-16, 168-16, 128)
    LabyPlaySound(#SOUND_METAL)
    EndScreenDelay(Options\delay_animation)
  EndIf
  
  ;Achilles curse = double damage
  If PlayerHasCurse(*Player, #CURSE_DES_ACHILLES)
    amount * 2
  EndIf
  
  ; Deal at least 1 damage 50% of the time
  If Not *Player\SkillsKnown[#SKILL_TOUGHNESS] And amount <= 0 And get_chance(#CHANCE_COINTOSS)
    amount = 1
  EndIf
  
  ;Show the players how much damage they took
  DisplayDamage( 0, 0, amount, type )
  
  ;Display message for the source of the damage
  Protected Color.b
  Protected DamageType$
  
  Select type
    Case #DAMAGE_TYPE_FIRE  
      Color = #COLOR_RED
      DamageType$ = "MESSAGE_DAMAGE_TYPE_FIRE"
    Case #DAMAGE_TYPE_ICE
      Color = #COLOR_WHITE
      DamageType$ = "MESSAGE_DAMAGE_TYPE_COLD"
    Case #DAMAGE_TYPE_LIGHTNING    
      Color = #COLOR_BLUE
      DamageType$ = "MESSAGE_DAMAGE_TYPE_LIGHTNING"
    Case #DAMAGE_TYPE_POISON,#DAMAGE_TYPE_INNER_POISON    
      Color = #COLOR_GREEN
      DamageType$ = "MESSAGE_DAMAGE_TYPE_POISON"
    Case #DAMAGE_TYPE_MAGIC
      Color = #COLOR_PURPLE
      DamageType$ = "MESSAGE_DAMAGE_TYPE_ARCANE"
    Case #DAMAGE_TYPE_TRUE
      Color = #COLOR_CYAN
      DamageType$ = "MESSAGE_DAMAGE_TYPE_TRUE"
    Default
      Color = #COLOR_GREY
      DamageType$ = "MESSAGE_DAMAGE_TYPE_PHYSICAL"
  EndSelect  
  
  Protected DamageString$ = ReplaceString(GetString("MESSAGE_DAMAGE_TAKEN"), "#d", Str(amount), #PB_String_CaseSensitive, 0, 1)
  DamageString$ = ReplaceString(DamageString$, "#p", *Player\Name, #PB_String_CaseSensitive, 0, 1)
  DamageString$ = ReplaceString(DamageString$, "#m", generateRODstring(reasonOfDeath, attackerID, #False), #PB_String_CaseSensitive, 0, 1)
  AddMessage(*Player, DamageString$ + " (" + GetString(DamageType$) + ")", Color)

  ;Flash red screen
  If Options\FlashScreenOnDamage <> 2
    If Options\FlashScreenOnDamage = 0 Or *Player\Lifepoints-amount < *Player\MaxLifepoints/5 ;always or on 20% or less life
      If amount > 0
        laby_screen(#False)
        DisplayRGBFilter( 0,0, 640, 480, 90, 0, 0 )
        EndScreenDelay(Options\delay_animation*2)
        laby_screen()
      EndIf
    EndIf
  EndIf
  
  ;Now actually deal the damage
  *Player\Lifepoints = *Player\Lifepoints - amount
  
  ;Trap doors are non-lethal
  If reasonOfDeath = #ROD_TRAPDOOR And *Player\LifePoints < 1
    *Player\Lifepoints = 1
  EndIf
  
  ; Did the player die?
  If *Player\LifePoints < 1 Or type = #DAMAGE_TYPE_CRITICAL
    
    *Player\cause_of_death = reasonOfDeath
    *Player\cause_of_death_monster = attackerID
    
    KillPlayer(*Player)
  EndIf
  
  ProcedureReturn amount
  
EndProcedure

; -------------------------------------------------------------------------------
Procedure DoAllMonsterAttacks()
  
  Shared spell_x, spell_y
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  Protected *Monster.monster_type = #Null
  Protected *BigMonster.monster_type = #Null
  Protected NewList RangedAttackQueue.Position()
  Protected NewMap BigMonsterList.b()
  Protected i.w, j.w, x.w, y.w
  Protected Invisible.b
  
  ;Check for any melee attackers
  For i = 1 To 4
    x = *CurrentPlayer\character_x + neighbour(i)\x
    y = *CurrentPlayer\character_y + neighbour(i)\y
    *Monster = GetTileMonster(x, y, *Level)
    
    ;Is there a monster here?
    If Not *Monster
      Continue
    EndIf
        
    ;If we are a spellcaster, there is a 50% chance we will cast spells instead
    If monster( *Monster\number )\number_of_spells > 0 And get_chance(#CHANCE_COINTOSS) And *Monster\status <> #MONSTERSTATUS_BLIND And *Monster\status <> #MONSTERSTATUS_SCHLAEFT And *Monster\status <> #MONSTERSTATUS_FREUND And Not *Monster\Fear
      AddElement( RangedAttackQueue() )
      RangedAttackQueue()\x = *Monster\x
      RangedAttackQueue()\y = *Monster\y
      Continue
    EndIf
    
    ;Is player invisible?
    If ( spell_active(#SPELL_INVISIBILITY) = 1 ) And 
       (Not MonsterHasTrait(*Monster\number, #MONSTERABILITY_CAN_SEE_INVISIBILE) ) And 
       get_chance(#CHANCE_SNEAK) <= 80
      message("MESSAGE_0444",#COLOR_BLUE)
      Continue
    EndIf
    ; Sneaking ?
    If PlayerDoSneak( *CurrentPlayer, *monster )
      message("MESSAGE_0701",#COLOR_BLUE)
      Continue
    EndIf

    ;add bigmonster to list to prevent double attacks
    If monster(*Monster\number)\MonsterSize\x + monster(*Monster\number)\MonsterSize\x > 2
      If *Monster\mainmonster
        BigMonsterList(Str(*Monster\mainmonster)) = #True
      Else
        BigMonsterList(Str(*Monster)) = #True
      EndIf
    EndIf
    
    ;Do the actual melee attack
    MonsterDoAttack( *Monster, #False )
    
    ;Stop here if player died
    If *CurrentPlayer\Status <> #PLAYERSTATUS_ALIVE
      ProcedureReturn
    EndIf
  Next
  
  ;check for any ranged attackers (Check up to half of the dungeon size in all 4 directions)
  ;start with 2 as monsters in melee range have been checked already
  For j = 1 To 4
    For i = 2 To *Level\Size / 2
      x = *CurrentPlayer\character_x + i * neighbour(j)\x
      y = *CurrentPlayer\character_y + i * neighbour(j)\y
      
      ;Hit something we can't see through? Stop looking further
      ;If TileBlocksSight(x-neighbour(j)\x, y-neighbour(j)\y, *Level)
      If TileIsImpassable(x-neighbour(j)\x, y-neighbour(j)\y, *Level)
        Break
      EndIf

      
      ;Monster here?
      *Monster = GetTileMonster(x, y, *Level)
      If *Monster
    
        ;Don't do big monsters more than once
        *BigMonster = #Null
        If monster(*Monster\number)\MonsterSize\x + monster(*Monster\number)\MonsterSize\x > 2
          If *Monster\mainmonster ;body
            *BigMonster = *Monster\mainmonster
          Else ;head tile itself
            *BigMonster = *Monster
          EndIf
          If FindMapElement(BigMonsterList(), Str(*BigMonster))
            Continue
          EndIf
        EndIf
        
        ;Check if monster can attack
        If monster(*Monster\number)\reichweite >= i And 
           *Monster\status <> #MONSTERSTATUS_BLIND And 
           *Monster\status <> #MONSTERSTATUS_SCHLAEFT And 
           *Monster\status <> #MONSTERSTATUS_FREUND And ( Not *Monster\Fear )
          AddElement( RangedAttackQueue() )
          RangedAttackQueue()\x = *Monster\x
          RangedAttackQueue()\y = *Monster\y
          
          ;If it is a big monster, add it to the done list
          If *BigMonster
            BigMonsterList(Str(*BigMonster)) = #True
          EndIf
        EndIf
      EndIf
    Next
  Next
  
  ;Now do all the ranged attacks that have been queued
  ForEach RangedAttackQueue()
    *Monster = GetTileMonster(RangedAttackQueue()\x, RangedAttackQueue()\y, *Level)
    
    ;Are they within range?
    If monster(*Monster\number)\reichweite < iAbs(*CurrentPlayer\character_x - *Monster\x) + iAbs(*CurrentPlayer\character_y - *Monster\y)
      Continue
    EndIf
    
    ;Set spell_x and spell_y so that projectile is spawned from correct direction. TODO: this could be handled in a better way
    spell_x = *Monster\x - *CurrentPlayer\character_x
    spell_y = *Monster\y - *CurrentPlayer\character_y
    
    ;Do actual ranged attack
    MonsterDoRangedAttack( *Monster )
    
    ;Stop here if player died
    If *CurrentPlayer\Status <> #PLAYERSTATUS_ALIVE
      ProcedureReturn
    EndIf
  Next
  
  ;Free any allocated resources
  FreeList( RangedAttackQueue() )
  
EndProcedure

; ---------------------------------------------------------------------------------------
Procedure.b HasMastery(*Player.character_data,ItemID.w)
  Select item(ItemID)\klasse
    Case #CLASS_AXE
      If *Player\SkillsKnown[#SKILL_AXTKAMPF]
        ProcedureReturn #True
      EndIf  
    Case #CLASS_LONGBLADE
      If *Player\SkillsKnown[#SKILL_SCHWERTKAMPF]
        ProcedureReturn #True
      EndIf  
    Case #CLASS_POLEARM
      If *Player\SkillsKnown[#SKILL_SPEERKAMPF]
        ProcedureReturn #True
      EndIf  
    Case #CLASS_HAMMER
      If *Player\SkillsKnown[#SKILL_HAMMERKAMPF]
        ProcedureReturn #True
      EndIf  
  EndSelect
  ProcedureReturn #False
EndProcedure
  
; ---------------------------------------------------------------------------------------
Procedure.b CheckFumble(*Player.character_data)
  Protected FumbleChance.w
  Protected i.w, j.w, Slot.w, Slot2.w
  Protected *Item.item_type
  Protected WeaponFound.b
  Protected *TestItem.item_type
  Protected *Hand2.item_type
  
  Shared xmod, ymod
  
  ;Weapon Grandmasters are immune to all fumbling
  If *Player\SkillsKnown[#SKILL_WEAPONS_GRANDMASTERY]
    ProcedureReturn #False
  EndIf
  
  ;Find weapon to fumble with
  For i = 1 To *Player\MaxInventory 
    *TestItem = *Player\Inventory[i]
    If *TestItem And *TestItem\Equipped And (item(*TestItem\ItemID)\type = #ITEMTYPE_WEAPON Or item(*TestItem\ItemID)\type = #ITEMTYPE_SHIELD)
      
      ;Dont fumble with shield and Armor Mastery in 50%
      If item(*TestItem\ItemID)\type = #ITEMTYPE_SHIELD
        If *Player\SkillsKnown[#SKILL_KAMPF_IN_RUESTUNG] And get_chance(#CHANCE_COINTOSS)
          ProcedureReturn #False
        EndIf
        Continue
      Else ;Weapon found
        WeaponFound = #True
        If Not *Item
          *Item = *TestItem
          Slot = i
          If *Player\SkillsKnown[#SKILL_TWOHANDED_FIGHTING]
            Continue
          Else
            Break
          EndIf
        Else
          *Hand2 = *TestItem
          Slot2 = i
          Break
        EndIf
      EndIf
    EndIf
  Next i
      
  If WeaponFound
    
    FumbleChance = 0
    If HasMastery(*Player,*Item\ItemID)
      FumbleChance = 100
    EndIf
    ;dual wielding - select other hand with 50%
    If *Hand2 And get_chance(#CHANCE_COINTOSS)
      FumbleChance = 0
      Slot = Slot2
      *Item = *Hand2
      If HasMastery(*Player,*Hand2\ItemID)
        FumbleChance = 100
      EndIf
    EndIf
    If FumbleChance ;weapon mastery prevents fumbling
      ProcedureReturn #False
    EndIf
    
  ElseIf *Player\SkillsKnown[#SKILL_WAFFENLOSER_KAMPF]
    ;Cannot fumble unarmed if Unarmed Combat is selected
    ProcedureReturn #False
    
  EndIf
      
  
  ;Base chance (5%)
  FumbleChance = 500
  
  ;Attack reduces chance to fumble by -0.25% per point and Luck -0.1%
  FumbleChance - PlayerGetAttack(*Player)*25 - PlayerGetLuck(*Player)*10
  
  ;Check if we fumble!
  If myRand(#CHANCE_ATTACK, 10000) <= FumbleChance
    Protected Success.b = #False
    Protected FumbleNumber.b
    
    ;LabyPlaySound effect
    LabyPlaySound(#SOUND_OOPS)
    laby_screen()
    
    ;Fumble animation
    For j = 0 To 1
      For i = 0 To 7
        RenderScene()
        ClipSprite(#SPRITE_TILESET_FX, i*31, 385 + j*31, 31, 31)
        DisplayTransparentSprite(#SPRITE_TILESET_FX, 160, 160)
        EndScreenDelay()
      Next i
    Next j
    laby_screen()
    
    ;wait for end of sound
    While GetSoundPosition(#SOUND_OOPS) > 0
      EndScreenDelay()
    Wend
      
    Repeat
      
      ;Determine fumble type (depending on unarmed or not)
      If *Item
        FumbleNumber = myRand(#RNG_MONSTER_DAMAGE, 4)
      Else
        FumbleNumber = 2 + myRand(#RNG_MONSTER_DAMAGE, 2)
      EndIf
      
      ;Apply fumble effect
      Select FumbleNumber
          
        ;Weapon gets damaged (10 to 20 durability)
        Case 0
          DamagePlayerItem(*Player, *Item, myRand(#RNG_MONSTER_DAMAGE, 10) + 10)
          Success = #True
          message("MESSAGE_0841", #COLOR_RED)
          
        ;Weapon is dropped
        Case 1
          Protected xPos.w, yPos.w
          
          LabyPlaySound(#SOUND_WEAPONDROP)
          
          ;Find suitable square
          For i = 0 To 4
            xPos = *Player\character_x + neighbour(i)\x
            yPos = *Player\character_y + neighbour(i)\y
            If TileIsFreeForItem(xPos, yPos, PlayerGetInLevel(*Player))
              PlayerUnEquipItem(*Player, Slot)
              *Player\Inventory[Slot] = #Null
              TileSetItem(xPos, yPos, PlayerGetInLevel(*Player), *Item)
              Success = #True
              message("MESSAGE_0842", #COLOR_RED)
              Break
            EndIf
          Next
    
        ;Player gets hurt
        Case 2
          If *Item
            DamagePlayer(*Player, 1 + item(*Item\ItemID)\attri2, #DAMAGE_TYPE_NORMAL, #ROD_FUMBLE)
          Else
            DamagePlayer(*Player, 1, #DAMAGE_TYPE_NORMAL, #ROD_FUMBLE)
          EndIf
          Success = #True
          message("MESSAGE_0843", #COLOR_RED)
                
       ;Player cannot dodge attacks this turn! (only armor helps)
       Case 3
          PlayerAddCurse(*Player, #CURSE_DER_ATHENE, 1)
          Success = #True
          message("MESSAGE_0844", #COLOR_RED)
                
        ;Monsters get additional attack!
        Case 4
          DoAllMonsterAttacks()
          Success = #True
          message("MESSAGE_0845", #COLOR_RED)
          
      EndSelect
      
    Until Success
    
    ;Add small delay
    LabyDelay(Options\delay_animation)
    
    ;End turn
    *Player\EndTurn = #True
    xmod = 0
    ymod = 0
    
    ProcedureReturn #True
  EndIf
  
  ;No fumble
  ProcedureReturn #False
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 12
; Folding = ----
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
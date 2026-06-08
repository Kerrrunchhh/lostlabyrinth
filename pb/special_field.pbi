Procedure on_waterfield(*Player.character_data)
  
  Protected i.w
  ;Quench thirst
  If Not *Player\SkillsKnown[#SKILL_VAMPIRISM]
    *Player\Durst = 0
    *Player\verdursten = 0
  EndIf
  
  ;Refill waterskins
  For i = 1 To *Player\MaxInventory
    If *Player\Inventory[i]
      If *Player\Inventory[i]\ItemID = #OBJECT_WASSERSCHLAUCH
        *Player\Inventory[i]\status = item(#OBJECT_WASSERSCHLAUCH)\attri1
      EndIf
    EndIf
  Next
  
  ; Fliegen ?
  If spell_active(#SPELL_FLY) Or spell_active(#SPELL_BATSHAPE) Or spell_active(#SPELL_BIRDSHAPE)
    *Player\in_water = #False
  Else
    ; Wassergehen ?
    If spell_active(#SPELL_WALK_ON_WATER)
      *Player\in_water = #False
    Else
      If *Player\in_water
        LabyPlaySound(#SOUND_SPLISH)
      Else
        LabyPlaySound(#SOUND_SPLASH)
        *Player\in_water = #True
      EndIf
      
      ;Can the player swim?
      If Not *Player\SkillsKnown[#SKILL_SCHWIMMEN]
        *Player\EndTurn = #True
        
        ;Base drowning damage
        Protected drowning_damage.w = 1
        
        ;double damage if the curse of poseidon is active
        If PlayerHasCurse(*Player, #CURSE_DES_POSEIDON)
          drowning_damage = drowning_damage * 2
        EndIf
        
        DamagePlayer( *Player, drowning_damage, #DAMAGE_TYPE_TRUE, #ROD_DROWNING )
      EndIf
      
    EndIf
  EndIf
  
  If Not *Player\EndTurn
    GenerateEffectList(*Player)
  EndIf
  
EndProcedure

; -------------------------------------------------------------------------

Procedure teacher(which.w)

  If *CurrentPlayer\SkillsKnown[#SKILL_AUSGESTOSSEN] Or PlayerHasCurse(*CurrentPlayer, #CURSE_NOSFERATU)
    message("MESSAGE_0327",#COLOR_GREY)
  Else
    If GetTileStat1(*CurrentPlayer\character_x, *CurrentPlayer\character_y, PlayerGetInLevel(*CurrentPlayer)) = -1
      gefaehrte(which)
    Else
      lehrer(which)
    EndIf
  EndIf
  laby_screen()
  *CurrentPlayer\EndTurn = #True
  
EndProcedure

; -------------------------------------------------------------------------

Procedure PlayerActivateTile(*Player.character_data)
  
  
  Protected i.w, j.w, floor.w, removed_something.b
  Protected *Level.World = PlayerGetInLevel(*Player)
  Protected *OnTile.laby_tile = GetTile(*Player\character_x, *Player\character_y, *Level)
  Protected *AnchorSummoner.character_data
  
  ;Abort charge?
  If *Player\charge > 0 And Not *Player\SkillsKnown[#SKILL_SWIFT]
    ProcedureReturn #False
  EndIf
  If PlayerHasEnchantment(*Player, #SPELL_ETHERALNESS)
    ProcedureReturn #False
  EndIf  
  
  ;Pick up item?
  Protected *Item.item_type = GetTileItem(*Player\character_x, *Player\character_y, *Level)
  If *Item
    If (Not *Player\SkillsKnown[#SKILL_UNAUFMERKSAM]) Or 
      item(*Item\ItemID)\type <> #ITEMTYPE_MUSHROOM
      objekt(*Player\character_x, *Player\character_y)
      ProcedureReturn #True
    EndIf
  EndIf
  
  ;Activate Background
  Select *OnTile\Background
      ;Loot treasure chest!
    Case #FIELD_WATER_CHEST, #FIELD_WATER_CHEST, #FIELD_WATER_GREEN_CHEST
      chest(*Player\character_x, *Player\character_y)
      If Not *Player\SkillsKnown[#SKILL_SWIFT]
        *Player\EndTurn = #True
      EndIf
      
      ;Gold
    Case #FIELD_WATER_GOLD
      gold(*Player\character_x,*Player\character_y)
      If Not *Player\SkillsKnown[#SKILL_SWIFT]
        *Player\EndTurn = #True
      EndIf 
      
  EndSelect
  
  ;Activate Foreground
  Select *OnTile\Foreground
      
      ;Fruit tree
    Case #FIELD_TREE3 To #FIELD_TREE6
      If *OnTile\stat1 <> 1
        *OnTile\stat1 = 1
        If get_chance(#CHANCE_TREASURE) < 20 + PlayerGetLuck(*Player) * 5 
          If AddBackpackItem(*Player, SpawnItem(#OBJECT_APFEL),#ITEM_GET_SILENT )
            LabyPlaySound(#SOUND_SUCCESS)
            message("MESSAGE_0311", #COLOR_YELLOW)
          EndIf
        EndIf
        *Player\EndTurn = #True
      EndIf
      
      ;Loot treasure chest!
    Case #FIELD_CHEST, #FIELD_MEADOW_CHEST, #FIELD_BLUECHEST2, #FIELD_GREENCHEST2, #FIELD_MEADOW_GREENCHEST2
      chest(*Player\character_x, *Player\character_y)
      If Not *Player\SkillsKnown[#SKILL_SWIFT]
        *Player\EndTurn = #True
      EndIf
      
      ;Locked! Need gold key
    Case #FIELD_GREENCHEST1, #FIELD_MEADOW_GREENCHEST1
      message("MESSAGE_0978",#COLOR_BLUE)
      
      ;Locked! need silver key
    Case #FIELD_BLUECHEST1
      message("MESSAGE_0977",#COLOR_BLUE)
      
      ;Gold
    Case #FIELD_GOLD
      gold(*Player\character_x,*Player\character_y)
      If Not *Player\SkillsKnown[#SKILL_SWIFT]
        *Player\EndTurn = #True
      EndIf 
      
      ;piece of the staff
    Case #FIELD_STAFFPIECE
      LabyPlaySound(#SOUND_LEVELUP)
      ForEach PlayerList()
        GenerateStatchecksum(PlayerList(), #False) ;check stats against manipulation
      Next
      If Game\StaffPiecesFound & (1<<*OnTile\stat1)
        Game\AllowHighscoreUpload = #False
        file_integrity = #False
      Else
        Game\StaffPiecesFound | (1<<*OnTile\stat1)
      EndIf
        
      If count_bits(Game\StaffPiecesFound) > Game\StaffPieceNumber
        Game\AllowHighscoreUpload = #False
        file_integrity = #False
      EndIf
      ForEach PlayerList()
        GenerateStatchecksum(PlayerList(), #True) ;set new checksum after legal stat change
      Next
      ClearTile(*Player\character_x, *Player\character_y, *Level)
      laby_screen()
      message("MESSAGE_0238", #COLOR_YELLOW)
            
      If Not *Player\SkillsKnown[#SKILL_SWIFT]
        *Player\EndTurn = #True
      EndIf
      
      ;Grave Stone (TODO, read dead people from highscore)
    Case #FIELD_HEADSTONE
      ;        If skills(#SKILL_ILLITERATE, *Player)\gewaehlt
      ;          message("MESSAGE_0015", #COLOR_RED)
      ;        Else
      ;          old_message(message_text(1053,1+language) + hscores(1, 1)\name + " " + message_text(626,1+language) + monster(hscores(1, 1)\cause_of_death_monster)\name[1+language], #COLOR_BLUE)
      ;        EndIf
      ;        
      ;       If Not *Player\SkillsKnown[#SKILL_FINGERFERTIGKEIT]
      ;         *Player\EndTurn = #True
      ;       EndIf
      
  EndSelect
  
  ;here are non item specials which can't be used in charge mode even with swift fingers
  If *Player\charge > 0
    ProcedureReturn 0
  EndIf
  
  Select *OnTile\Foreground
      
    Case #FIELD_SANKTUM  
      If *Player\Lifepoints < PlayerGetMaxLife(*Player) Or *Player\SkillsKnown[#SKILL_AKOLYTH] Or *Player\SkillsKnown[#SKILL_GOETTIN_DER_HEILUNG] Or *Player\SkillsKnown[#SKILL_GOETTIN_DER_WEISHEIT]
        Protected animation.b = #False
        ; Gottlos oder Verflucht?
        If Not *Player\SkillsKnown[#SKILL_GOTTLOS] And Not PlayerHasCurse(*Player, #CURSE_DES_OSIRIS)
          
          If *Player\SkillsKnown[#SKILL_GOETTIN_DER_HEILUNG]
            If *OnTile\Stat1 & ((1 << *Player\PlayerID)*16) = 0
              GetTile(*Player\character_x, *Player\character_y, *Level)\stat1 + ((1 << *Player\PlayerID)*16)
              GenerateStatchecksum(*CurrentPlayer, #False) ;check stats against manipulation
              *Player\maxlifepoints = Min(*Player\maxlifepoints + 2, *Player\LifeLimit)
              GenerateStatchecksum(*CurrentPlayer, #True) ;set new checksum after legal stat change
              *Player\Lifepoints = Min(*Player\Lifepoints + 2, *Player\maxlifepoints)
              message("MESSAGE_0323",#COLOR_YELLOW)
            EndIf
          EndIf
          
          If *Player\SkillsKnown[#SKILL_GOETTIN_DER_WEISHEIT]
            If *OnTile\Stat1 & ((1 << *Player\PlayerID)*16) = 0
              GetTile(*Player\character_x, *Player\character_y, *Level)\stat1 + ((1 << *Player\PlayerID)*16)
              GenerateStatchecksum(*CurrentPlayer, #False) ;check stats against manipulation
              *Player\maxmana = Min(*Player\maxmana + 2, *Player\ManaLimit)
              GenerateStatchecksum(*CurrentPlayer, #True) ;set new checksum after legal stat change
              *Player\mana = Min(*Player\mana + 2, *Player\MaxMana)
              message("MESSAGE_0324",#COLOR_YELLOW)
            EndIf
          EndIf
          
          If *Player\Lifepoints < PlayerGetMaxLife(*Player) Or *Player\SkillsKnown[#SKILL_GOETTIN_DER_WEISHEIT]
            animation = #True
            *Player\Lifepoints = PlayerGetMaxLife(*Player)
          EndIf
          
          ; Akolyth ?
          If *Player\SkillsKnown[#SKILL_AKOLYTH]
            animation = #True
            TerminateEnchantment(#PB_Any)
            *Player\poison = 0
            PlayerRemoveCurse(*Player)
            *Player\krankheit = 0
            *Player\krankheitdauer = 0
            *Player\Mana = PlayerGetMaxMana(*Player)
          EndIf
        Else
          message("MESSAGE_0143", #COLOR_WHITE)
        EndIf
        
        If animation
          *Player\Statistics\SanctumsUsed + 1
          *Player\EndTurn = #True
          LabyPlaySound(#SOUND_HOLY)
          For j = 1 To 5
            For i = 1 To 4
              RenderScene()
              ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40-40, 1, 39, 39)
              DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156, 156)
              EndScreenDelay()
            Next
          Next
          
          ; Sanktum leer?
          *OnTile\stat1 - 1
          If *OnTile\stat1 & 15 = 0
            LabyPlaySound(#SOUND_WIND)
            message("MESSAGE_0259",#COLOR_BLUE)
            ClearTile(*Player\character_x,*Player\character_y, *Level)
          EndIf
        EndIf
        laby_screen()
      EndIf
      
    Case #FIELD_FOUNTAIN_BLUE, #FIELD_FOUNTAIN_RED
      Protected effect.w
      
      ;Hydrate a little (red = blood)
      DoPlayerDrink(*Player, 80, Bool(*OnTile\Foreground = #FIELD_FOUNTAIN_RED))
      
      ;Drinking sound
      LabyPlaySound(#SOUND_GULP)
      
      ;Determine fountain effect (luck increases chance of good stuff happening)
      effect = *OnTile\stat1
      effect + PlayerGetLuck(*Player)
      
      Select Limit(effect, 0, 100)
          
        ;Permanent loss
        Case 0 To 7
          Select myRand(#CHANCE_PERCENT, 3)
              Case 0
                PlayerCastSpell(*Player, #SPELL_LOSE_MAGIC_RESIST, #True, #True)
              Case 1
                PlayerCastSpell(*Player, #SPELL_LOSE_MANA, #True, #True)
              Case 2
                PlayerCastSpell(*Player, #SPELL_LOSE_POISON_RESIST, #True, #True)
              Case 3
                PlayerCastSpell(*Player, #SPELL_LOSE_LIFE, #True, #True)
            EndSelect
            
        ;Foul fountain! (vomit unless they have Poison resistance or Toughness
        Case 8 To 25
          If Not *Player\SkillsKnown[#SKILL_GIFTRESISTENZ] And Not *Player\SkillsKnown[#SKILL_TOUGHNESS]
            *Player\Hunger + 100
            *Player\Durst + 100
            LabyPlaySound(#SOUND_DEATH)
            AddMessage(*Player, GetString("MESSAGE_0038"), #COLOR_RED)
          ElseIf *Player\SkillsKnown[#SKILL_TOUGHNESS]
            AddMessage(*Player, GetString("MESSAGE_0038") + " (" + GetString(skills(#SKILL_TOUGHNESS)\hash + "_name") + ")", #COLOR_YELLOW)            
          Else
            AddMessage(*Player, GetString("MESSAGE_0038") + " (" + GetString(skills(#SKILL_GIFTRESISTENZ)\hash + "_name") + ")", #COLOR_YELLOW)
          EndIf
          
        ;Water demon!
        Case 26 To 30
          AmbushPlayer(*Player, GetMonsterIDByName("monsters/waterdemon/"))
          
        ;Poisonous!
        Case 31 To 40
          PlayerAddPoison(*Player, *Level\DungeonLevel)
          message("MESSAGE_0040",#COLOR_GREEN)  
                    
        ;Cursed!
        Case 41 To 50
          PlayerAddCurse(*Player, #PB_Any, *Level\DungeonLevel)
          
        ;Gold
        Case 51 To 60
          message("MESSAGE_FOUNTAIN_GOLD", #COLOR_YELLOW)
          PlayerFindGold(*Player, #True)
          
        ;Invisibility
        Case 61 To 64
          message("MESSAGE_0444", #COLOR_PURPLE)
          PlayerCastSpell(*Player, #SPELL_INVISIBILITY, 15, #True)
          
        ;Mana
        Case 65 To 74
          PlayerCastSpell(*Player, #SPELL_MANA, #True, #True)
          
        ;Healing
        Case 75 To 94
          PlayerCastSpell(*Player, #SPELL_HEAL, 10, #True)
          
        ;Permanent bonus
        Case 95 To 100
          Select myRand(#CHANCE_PERCENT, 3)
              Case 0
                PlayerCastSpell(*Player, #SPELL_GAIN_LIFE, #True, #True)
              Case 1
                PlayerCastSpell(*Player, #SPELL_GAIN_MAGIC_RESIST, #True, #True)
              Case 2
                PlayerCastSpell(*Player, #SPELL_GAIN_POISON_RESIST, #True, #True)
              Case 3
                PlayerCastSpell(*Player, #SPELL_GAIN_LIFE, #True, #True)
          EndSelect
          
      EndSelect
      
      ;Empty the fountain!
      *OnTile\Foreground = #FIELD_FOUNTAIN_EMPTY
      
    Case #FIELD_TRADER1, #FIELD_TRADER2, #FIELD_TRADER10, #FIELD_TRADER2_2, #FIELD_TRADER6, #FIELD_TRADER3, #FIELD_TRADER9, #FIELD_TRADER4, #FIELD_TRADER4_4, #FIELD_TRADER5
      
      If *Player\SkillsKnown[#SKILL_AUSGESTOSSEN] Or PlayerHasCurse(*Player, #CURSE_NOSFERATU)
        message("MESSAGE_0327",#COLOR_GREY)
      Else
        DisplayMerchantScreen(*OnTile\Stat1)
      EndIf
      laby_screen()
      *Player\EndTurn = #True
      
    Case #FIELD_ALTAR
      ;Player is pious?
      If *Player\SkillsKnown[#SKILL_AKOLYTH] Or *Player\SkillsKnown[#SKILL_GOETTIN_DER_HEILUNG] Or *Player\SkillsKnown[#SKILL_GOETTIN_DER_WEISHEIT] Or *Player\SkillsKnown[#SKILL_GOTT_DER_GEHEIMNISSE] Or *Player\SkillsKnown[#SKILL_GOTT_DES_KRIEGES] Or *Player\SkillsKnown[#SKILL_GOTT_DES_REICHTUMS]  Or *Player\SkillsKnown[#SKILL_GOTT_DES_TODES]
        Protected Power.w, SpellID.w
        GetTile(*Player\character_x, *Player\character_y, *Level)\Foreground = 0
        LabyPlaySound(#SOUND_HOLY)
        
        ;Animate spell effect (fade away cloud)
        For i = 0 To 3
          RenderScene()
          ClipSprite(#SPRITE_TILESET_ANIMATIONEN, 120 - i*40, 4*40, 40, 40)
          DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156, 156)
          EndScreenDelay(Options\delay_animation2*2)
        Next
        
        ;Determine strength of the bonus
        Power = 15
        
        If *Player\SkillsKnown[#SKILL_AKOLYTH]
          Power * 2
        EndIf
        
        If *Player\SkillsKnown[#SKILL_FAVOURED_OF_THE_GODS]
          Power * 2
        EndIf
        
        ;Bonus depends on god
        If *Player\SkillsKnown[#SKILL_GOETTIN_DER_HEILUNG]          ;Heal life
          *Player\Lifepoints + Power
          If *Player\Lifepoints > PlayerGetMaxLife(*Player)
            *Player\Lifepoints = PlayerGetMaxLife(*Player)
          EndIf
          SpellID = #SPELL_EASE_PAIN
          
        ElseIf *Player\SkillsKnown[#SKILL_GOETTIN_DER_WEISHEIT]     ;Magic protection
          new_active_spell(#SPELL_WARD_AGAINST_MAGIC, Power, Power, -1)  
          SpellID = #SPELL_WARD_AGAINST_MAGIC
          
        ElseIf *Player\SkillsKnown[#SKILL_GOTT_DES_KRIEGES]         ;Power Strike enchant
          new_active_spell(#SPELL_POWER_STRIKE, Power, Power, -1)            
          SpellID = #SPELL_POWER_STRIKE
          
        ElseIf *Player\SkillsKnown[#SKILL_GOTT_DER_GEHEIMNISSE]     ;Witch Sight (perception)
          new_active_spell(#SPELL_WITCH_SIGHT, Power, Power, -1)                 
          SpellID = #SPELL_WITCH_SIGHT 
          
        ElseIf *Player\SkillsKnown[#SKILL_GOTT_DES_REICHTUMS]       ;Gold
          PlayerGiveGold(*Player, Power*10)
          SpellID = #SPELL_MIDAS_TOUCH
          
        ElseIf *Player\SkillsKnown[#SKILL_GOTT_DES_TODES]           ;Vampyric Aura enchant
          new_active_spell(#SPELL_VAMPIRIC_AURA, Power, Power, -1) 
          SpellID = #SPELL_VAMPIRIC_AURA
          
        ElseIf *Player\SkillsKnown[#SKILL_AKOLYTH]                  ;Akolyth only (Special case!)
          new_active_spell(#SPELL_LUCK_SPELL, Power, Power, -1) 
          SpellID = #SPELL_LUCK_SPELL
        EndIf
        
        ;Message
        AddMessage(*Player, GetString("MESSAGE_0145") + " (" + GetString( spells(SpellID)\hash + "_name" ) + ")", #COLOR_TEAL) 
        laby_screen()
        
        ;Ignore the player
      Else
        message("MESSAGE_0143", #COLOR_BLUE)
      EndIf
      
    Case #FIELD_TRAINER1
      teacher(1)
      
    Case #FIELD_TRAINER2
      teacher(2)
      
    Case #FIELD_TRAINER3
      teacher(3)
      
    Case #FIELD_TRAINER4
      teacher(4)
      
    Case #FIELD_TRAINER5
      teacher(5)
      
    Case #FIELD_TRAINER6
      teacher(6)
      
    Case #FIELD_TRAINER7
      teacher(7)
      
    Case #FIELD_TRAINER8
      If *Player\SkillsKnown[#SKILL_AUSGESTOSSEN] Or PlayerHasCurse(*Player, #CURSE_NOSFERATU)
        message("MESSAGE_0327",#COLOR_GREY)
      Else
        If *OnTile\Stat1 = 2
          helpful_wizard()
        Else
          teacher(8)
        EndIf
      EndIf
      
    Case #FIELD_TRAINER9
      teacher(9)
      
    Case #FIELD_TRAINER10
      teacher(10)
      
    Case #FIELD_WOUNDED_HERO1
      wounded_hero()
      laby_screen()
      *Player\EndTurn = #True
      
    Case #FIELD_PEDESTAL_MAGIC_LAMP
      ;LabyPlaySound effect
      LabyPlaySound(#SOUND_GENIE)
      
      ;Summon the genie
      For j = 0 To 4
        For i = 1 To 4
          RenderScene()
          ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40-40, 120, 39, 39)
          DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 160, 160+32)
          EndScreenDelay()
        Next
      Next 
      
      ;Draw the genie
      RenderScene()
      ClipSprite(#SPRITE_TILESET_FX, 32*2, 32*14, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_FX, 160, 160+32)
      EndScreenDelay(Options\delay_animation*3)
      
      ;Remove the lamp
      floor = GetTile(*Player\character_x, *Player\character_y, *Level)\Background
      SetTile(*Player\character_x, *Player\character_y, *Level, Floor, #FIELD_PEDESTAL_EMPTY, *OnTile\Stat1)
      
      ;Do the wish
      magic_lamp()
      
      ;Finished!
      laby_screen()
      *Player\EndTurn = #True
      
    Case #FIELD_WOUNDED_HERO2
      message("MESSAGE_0513",#COLOR_YELLOW)
      
    Case #FIELD_NEXUS
      If *Player\Mana < PlayerGetMaxMana(*Player) And Not *Player\SkillsKnown[#SKILL_DISJUNCT]
        If Not PlayerHasCurse(*Player, #CURSE_DES_SETH)
          
          ;Refill mana
          *Player\Mana = PlayerGetMaxMana(*Player)
          
          ;Remove all active enchants
          TerminateEnchantment(#PB_Any)
          
          ;Remove all summoned items (disabled as it weakens warlock too much)
          ;removed_something = #False
          ;For i = 1 To *Player\MaxInventory
          ;  If *Player\Inventory[i] And *Player\Inventory[i]\Duration <> 0
          ;    RemoveItem( *Player\Inventory[i] )
          ;    removed_something = #True
          ;    *Player\Inventory[i] = #Null
          ;  EndIf
          ;Next
          ;If removed_something = #True
          ;  message("MESSAGE_1100",#COLOR_WHITE)
          ;EndIf
          
          LabyPlaySound(#SOUND_HARP)
          sternchen(160,160,3)
          laby_screen()
          
          ; Is the nexus empty?
          GetTile(*Player\character_x, *Player\character_y, *Level)\stat1 - 1
          If *OnTile\Stat1 = 0
            LabyPlaySound(#SOUND_WIND)
            message("MESSAGE_0258",#COLOR_BLUE)
            cleartile(*Player\character_x,*Player\character_y, *Level)
            laby_screen()
          EndIf
          
        Else
          message("MESSAGE_0009",#COLOR_GREY)
        EndIf
        *Player\EndTurn = #True
      EndIf
      
    Case #FIELD_SWITCH1
      LabyPlaySound(#SOUND_EARTH)
      message("MESSAGE_0389",#COLOR_WHITE)
      *OnTile\Foreground = #FIELD_SWITCH2
      For i = 1 To *Level\Size
        For j = 1 To *Level\Size
          If fields(GetTileForeground(i,j, *Level))\LevelLink
            Protected exit_x = i
            Protected exit_y = j
          EndIf
        Next
      Next
      If GetTileForeground(exit_x-1,exit_y, *Level) = #FIELD_DOOR2
        GetTile(exit_x-1, exit_y, *Level)\Foreground = #FIELD_OPEN_DOOR
      EndIf
      If GetTileForeground(exit_x+1,exit_y, *Level) = #FIELD_DOOR2
        GetTile(exit_x+1, exit_y, *Level)\Foreground = #FIELD_OPEN_DOOR
      EndIf
      If GetTileForeground(exit_x,exit_y-1, *Level) = #FIELD_DOOR2
        GetTile(exit_x, exit_y-1, *Level)\Foreground = #FIELD_OPEN_DOOR
      EndIf
      If GetTileForeground(exit_x,exit_y+1, *Level)= #FIELD_DOOR2
        GetTile(exit_x, exit_y+1, *Level)\Foreground = #FIELD_OPEN_DOOR
      EndIf
      
    Case #FIELD_POND
      If Not *Player\SkillsKnown[#SKILL_VAMPIRISM]
        LabyPlaySound(#SOUND_FILLUP)
        message("MESSAGE_0011",#COLOR_BLUE)
        *Player\Durst = 0
        *Player\verdursten = 0
      EndIf
      *Player\EndTurn = #True
      For i = 1 To *Player\MaxInventory
        If *Player\Inventory[i]
          If *Player\Inventory[i]\ItemID = #OBJECT_WASSERSCHLAUCH
            *Player\Inventory[i]\status = item(#OBJECT_WASSERSCHLAUCH)\attri1
          EndIf
        EndIf
      Next
      
    Case #FIELD_AMBOSS
      LabyPlaySound(#SOUND_METAL)
      message("MESSAGE_0412",#COLOR_GREY)
      
      ;Repair all items
      For i = 1 To *Player\MaxInventory
        If *Player\Inventory[i]
          *Player\Inventory[i]\Durability = item(*Player\Inventory[i]\ItemID)\MaxDurability
        EndIf
      Next
      
      ;20% chance anvil breaks
      If get_chance(#CHANCE_BREAKITEM) < 20
        LabyPlaySound(#SOUND_EARTH)
        message("MESSAGE_0413",#COLOR_GREY)
        ClearTile(*Player\character_x,*Player\character_y, *Level)
      EndIf
      *Player\EndTurn = #True
      
    Case #FIELD_TRICKLE
      If Not *Player\SkillsKnown[#SKILL_VAMPIRISM]
        LabyPlaySound(#SOUND_GULP)
        message("MESSAGE_0700",#COLOR_YELLOW)
        DoPlayerDrink( *Player, 10 )
        cleartile(*Player\character_x, *Player\character_y, *Level)
        *Player\EndTurn = #True
      EndIf
      
    Case #FIELD_GAMBLER
      If *Player\SkillsKnown[#SKILL_AUSGESTOSSEN] Or PlayerHasCurse(*Player, #CURSE_NOSFERATU)
        message("MESSAGE_0327",#COLOR_GREY)
      Else
        ;Has player any gold left?
        If GetPlayerGold(*Player) <= 0
          message("MESSAGE_0215", #COLOR_BLUE)
          
          ;Let's play!
        Else
          *OnTile\stat1 = DoGamblerScreen( *OnTile\stat1 )
          
          ;Gambler bankrupt?
          If *OnTile\stat1 <= 0
            AddMessage(*Player, GetString(fields(#FIELD_GAMBLER)\hash + "_name" ) + GetString("MESSAGE_0257"), #COLOR_BLUE)
            ClearTile(*Player\character_x, *Player\character_y, *Level)
          EndIf
        EndIf
      EndIf
      *Player\EndTurn = #True
      
    Case #FIELD_ALE_KEG
      LabyPlaySound(#SOUND_GULP)
      DoPlayerDrink( *Player, item(#OBJECT_BIER)\attri1 )
      
      ; Drunk?
      If 100-get_chance(#CHANCE_PLAYER_RESIST) < Limit(item(#OBJECT_BIER)\attri2 * 2 - PlayerGetStrength(*Player)*5, 10, 90 )
        *Player\betrunken + myRand(#RNG_MONSTER_DAMAGE,item(#OBJECT_BIER)\attri2) + 1
      EndIf
      
      ;Reduce amount of ale that is left
      *OnTile\stat1 - 1
      If *OnTile\stat1 <= 0
        ClearTile(*Player\character_x, *Player\character_y, *Level)
      EndIf
      
      *Player\EndTurn = #True
      
              
    Case #FIELD_ANCHOR_ENTRANCE
      
      ;Get pointer to the anchor summoner
      ForEach PlayerList()
        ;Does this player have an anchor?
        If Not PlayerList()\AnchorExit\Valid
          Continue
        EndIf
        
        ;Is this the player that owns this anchor?
        If PlayerList()\PlayerID = *OnTile\stat2 And PlayerList()\creature_typ = 0
          *AnchorSummoner = PlayerList()
          Break
        EndIf
      Next
      
      ;stat2 contains the *Player who created this teleporter
      If *AnchorSummoner
        With *AnchorSummoner\AnchorExit
          ;Make sure the teleporter hasn't been destroyed (disintergrate for example)
          If GetTile(\pos\x, \pos\y, Game\DungeonList(\DungeonID)\LevelList(Str(\LevelID)))\Foreground = #FIELD_ANCHOR_EXIT
            TeleportPlayer(*Player, \pos\x, \pos\y, \LevelID, \DungeonID)
            *Player\EndTurn = #True
          Else
            \Valid = #False
            message("MESSAGE_0633",#COLOR_BLUE)
          EndIf
        EndWith
      Else
        message("MESSAGE_0633",#COLOR_BLUE)
      EndIf

    Case #FIELD_ANCHOR_EXIT
      
      ;Get pointer to the anchor summoner
      ForEach PlayerList()
        ;Does this player have an anchor?
        If Not PlayerList()\AnchorEntrance\Valid
          Continue
        EndIf
        
        ;Is this the player that owns this anchor?
        If PlayerList()\PlayerID = *OnTile\stat2 And PlayerList()\creature_typ = 0
          *AnchorSummoner = PlayerList()
          Break
        EndIf
      Next
      
      ;stat2 contains the *Player who created this teleporter
      If *AnchorSummoner
        With *AnchorSummoner\AnchorEntrance
          ;Make sure the teleporter hasn't been destroyed (disintergrate for example)
          If GetTile(\pos\x, \pos\y, Game\DungeonList(\DungeonID)\LevelList(Str(\LevelID)))\Foreground = #FIELD_ANCHOR_ENTRANCE
            TeleportPlayer(*Player, \pos\x, \pos\y, \LevelID, \DungeonID)
            *Player\EndTurn = #True
          Else
            \Valid = #False
            message("MESSAGE_0633",#COLOR_BLUE)
          EndIf
        EndWith
      Else
        message("MESSAGE_0633",#COLOR_BLUE)
      EndIf

      Case #FIELD_TELEPORTER ;players with telport shield can activate teleporters at will
        If spell_active(#SPELL_TELEPORT_SHIELD)
          Protected xsave.w = *CurrentPlayer\character_x
          Protected ysave.w = *CurrentPlayer\character_y
          
          TeleportPlayer(*CurrentPlayer, GetTileStat1(xsave, ysave, *Level), GetTileStat2(xsave, ysave, *Level), *Level\LevelID, *Level\DungeonID)
          
          ;we did move, so mark tiles for automap (could be we never have been here before)
          ClearList(movementlist())
          UpdateWalkAutomap(*CurrentPlayer) 
        EndIf
      
  EndSelect
  
  
  ;Is this an entrance or exit tile?
  If fields(*OnTile\Foreground)\LevelLink And Not *Player\creature_typ
    
    ;Are we inside the top level dungeon?
    If *Level\DungeonLevel = 1 And *Player\Dungeon = 1 And *OnTile = GetTile(*Level\Entrance\x, *Level\Entrance\y, *Level)
      ;Cannot go this way!
      message("MESSAGE_0440",#COLOR_WHITE)
    Else
      
      ;Put player in new level!
      PlayerEnterLevel(*Player, *Player\character_x, *Player\character_y)    
      
      ;End turn
      *Player\EndTurn = #True
      
    EndIf
    
  EndIf

  ;If nothing else is here we check for Player/Player trade
  If Not *Player\EndTurn
    
      PushListPosition(PlayerList())
      ForEach PlayerList()
        
        ;Don't trade with ourselves!
        If PlayerList() = *Player
          Continue
        EndIf
        
        ;Don't trade with dead players
        If PlayerList()\Status <> #PLAYERSTATUS_ALIVE
          Continue
        EndIf
        
        ;Are we on the same level?
        If Not PlayersOnSameLevel(*Player, PlayerList())
          Continue
        EndIf
        
        ;Standing inside same tile?
        If *Player\character_x = PlayerList()\character_x And *Player\character_y = PlayerList()\character_y
          PlayerTrade(*Player, PlayerList())
          *Player\EndTurn = #True
        EndIf
        
      Next
      PopListPosition(PlayerList())

  EndIf
  
EndProcedure


Procedure chest(x.w, y.w)
  Protected i.w
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  
  ;Curse prevents grabbing looting chests
  If PlayerHasCurse(*CurrentPlayer, #CURSE_DER_ASTARTE)
    message("MESSAGE_0179",#COLOR_GREY)
    
    ;No room in inventory?
  ElseIf Not GetBackpackspace(*CurrentPlayer)
    message("MESSAGE_0428",#COLOR_RED)
    
    ;All is OK to pick up item
  Else
    Protected ItemID.w = GetTileStat1(x, y, *Level)
    Protected *Item.item_type
    
    ;Is there no treasure? Then generate treasure on the fly!
    If Not ItemID
      LOG_WARNING("Chest does not have any pre-generated item inside!")
      Select GetTile(x, y, *Level)\Foreground
        Case #FIELD_CHEST, #FIELD_MEADOW_CHEST
          ItemID = GenerateMundaneTreasure(*Level\DungeonLevel + PlayerGetLuck(*CurrentPlayer))
          
        Case #FIELD_BLUECHEST2
          ItemID = GenerateUncommonTreasure(*Level\DungeonLevel + PlayerGetLuck(*CurrentPlayer))
          
        Case #FIELD_MEADOW_GREENCHEST2, #FIELD_GREENCHEST2
          ItemID = GenerateMagicTreasure(*Level\DungeonLevel + PlayerGetLuck(*CurrentPlayer))
      EndSelect
      
      Select GetTile(x, y, *Level)\Background
        Case #FIELD_WATER_CHEST
          ItemID = GenerateMundaneTreasure(*Level\DungeonLevel + PlayerGetLuck(*CurrentPlayer))
          
        Case  #FIELD_WATER_GREEN_CHEST
          ItemID = GenerateMagicTreasure(*Level\DungeonLevel + PlayerGetLuck(*CurrentPlayer))
      EndSelect
    EndIf
    
    ;Spawn the item
    *Item = SpawnItem(ItemID)
    
    LabyPlaySound(#SOUND_OPEN_CHEST)

    ScoreEvent(*CurrentPlayer, #SCORE_LOOT_CHEST)
    
    ;Add item into inventory
    If AddBackpackItem(*CurrentPlayer, *Item,#ITEM_GET_LOOT)
      ;Remove chest if player has room in inventory
      Select GetTile(x, y, *Level)\Foreground
        Case #FIELD_CHEST
          ClearTile(x, y, *Level)

        Case #FIELD_GREENCHEST2, #FIELD_BLUECHEST2
          ClearTile(x, y, *Level)

        Case #FIELD_MEADOW_GREENCHEST2, #FIELD_MEADOW_CHEST
          SetTile(x, y,*Level,#FIELD_GRASS)
      EndSelect
    
      Select GetTile(x, y, *Level)\Background
        Case #FIELD_WATER_GREEN_CHEST, #FIELD_WATER_CHEST
          SetTile(x, y,*Level,#FIELD_WATER)
      EndSelect
    EndIf
    
  EndIf
  
EndProcedure


Procedure gold(x.w, y.w)
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  
  If GetTileForeground(x,y, *Level) = #FIELD_GOLD
    ClearTile(x, y, *Level)
    PlayerFindGold(*CurrentPlayer)
  EndIf
  If GetTileBackground(x,y, *Level) = #FIELD_WATER_GOLD
    SetTile(x, y,*Level, #FIELD_WATER)
    PlayerFindGold(*CurrentPlayer)
  EndIf
  
EndProcedure

;check for potentially damaging tiles ->stepping on or spending turn on them
Procedure harmful_tile(*Player.character_data)
  Protected *Level.World = PlayerGetInLevel(*Player)
  Protected *OnTile.laby_tile = GetTile(*Player\character_x, *Player\character_y, *Level)
  
   Protected type.w = *OnTile\Foreground
    ;Use background if there is no foreground
    If type = 0
      type = *OnTile\Background
    EndIf
    
    Select type 
        
      Case #FIELD_POISON
        PlayerAddPoison(*Player, 10)
        
      Case #FIELD_POISONEOUS
        PlayerAddPoison(*Player, *OnTile\Stat1)
        GenerateEffectList(*Player)
        
      Case #FIELD_FIRE1,#FIELD_CAMPFIRE
        ; Feuerschild ?
        If Not spell_active(#SPELL_BREATH_OF_WINTER)
          DamagePlayer(*Player, 1, #DAMAGE_TYPE_FIRE, #ROD_FIRE )
        EndIf
        *Player\EndTurn = #True
        
      Case #FIELD_FIRE2
        If spell_active(#SPELL_BREATH_OF_WINTER) ;half damage with breath of winter
          DamagePlayer(*Player, 1 + (*OnTile\Stat1 / 2), #DAMAGE_TYPE_FIRE, #ROD_FIRE )
        Else
          DamagePlayer(*Player, *OnTile\Stat1, #DAMAGE_TYPE_FIRE, #ROD_FIRE )
        EndIf
        *Player\EndTurn = #True
        
      Case #FIELD_LAVA
        ;Take fire damage?
        If (Not spell_active(#SPELL_FLY)) And
           (Not spell_active(#SPELL_BATSHAPE)) And
           (Not spell_active(#SPELL_BIRDSHAPE))
          ;If *Level\LevelType <> #LEVELTYPE_LAVA_CAVERN
            If spell_active(#SPELL_BREATH_OF_WINTER) 
              DamagePlayer( *Player, 5, #DAMAGE_TYPE_FIRE, #ROD_FIRE )
            Else
              DamagePlayer( *Player, 3, #DAMAGE_TYPE_FIRE, #ROD_FIRE )
            EndIf
            *Player\EndTurn = #True
          ;EndIf
        EndIf 
        
      EndSelect
        
      If fields(type)\water
        on_waterfield(*Player)
      EndIf
EndProcedure

Procedure sonderfeld()
  
  Shared frame
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  Protected *OnTile.laby_tile = GetTile(*CurrentPlayer\character_x, *CurrentPlayer\character_y, *Level)
  Protected *Item.item_type
  Protected k.w
  
  Protected moved.b = #True
  If *CurrentPlayer\OldPosition\x = *CurrentPlayer\character_x And
     *CurrentPlayer\OldPosition\y = *CurrentPlayer\character_y
    moved = #False
  EndIf
  
  If moved
    
    UpdateWalkAutomap(*CurrentPlayer) ;we did move, so mark tiles for automap
    
    Protected type.w = GetTileForeground(*CurrentPlayer\character_x, *CurrentPlayer\character_y, *Level)
    
    ;Use background if there is no foreground
    If type = 0
      type = GetTileBackground(*CurrentPlayer\character_x, *CurrentPlayer\character_y, *Level)
    EndIf
    
    ;Update if player is in water
    If Not fields(type)\water 
      *CurrentPlayer\in_water = #False
    EndIf
    
    Protected etheral.b = #False
    If PlayerHasEnchantment(*CurrentPlayer, #SPELL_ETHERALNESS)
      Select type
        Case #FIELD_ALTAR2,#FIELD_HEADSTONE,#FIELD_LABORATORY2,#FIELD_BOOKS2,#FIELD_PORTCULIS1,#FIELD_ILLU_WALL_UNDETECTED
          type = 0 ;deactivate a bunch of tiles
      EndSelect
      etheral = #True
    EndIf  


    Select type 
      Case #FIELD_ALTAR2
        ; Gottlos ?
        If *CurrentPlayer\SkillsKnown[#SKILL_GOTT_DES_KRIEGES] Or *CurrentPlayer\SkillsKnown[#SKILL_GOTT_DES_TODES] Or *CurrentPlayer\SkillsKnown[#SKILL_GOETTIN_DER_WEISHEIT] Or *CurrentPlayer\SkillsKnown[#SKILL_GOETTIN_DER_HEILUNG] Or *CurrentPlayer\SkillsKnown[#SKILL_GOTT_DER_GEHEIMNISSE] Or *CurrentPlayer\SkillsKnown[#SKILL_GOTT_DES_REICHTUMS]
          If *OnTile\Stat1 > 0
            If altar()
              *OnTile\Stat1 - 1
            EndIf
            
            laby_screen()
          Else
            message("MESSAGE_0654",#COLOR_TEAL)
          EndIf
        Else
          message("MESSAGE_0655",#COLOR_TEAL)
        EndIf
        *CurrentPlayer\EndTurn = #True
        
      Case #FIELD_UNMARKED_GRAVE
        message("MESSAGE_0446", #COLOR_GREY)
        
      Case #FIELD_HEADSTONE
        If *OnTile\Stat1 = 1
          *OnTile\Stat1 = 0
          *CurrentPlayer\EndTurn = #True
          If get_chance(#CHANCE_TREASURE) < 30
            
            ;Randomize contents
            Select MyRand(#CHANCE_TREASURE,7)
                
                ; Ambush
              Case 0 To 2
                message("MESSAGE_0004",#COLOR_RED)
                AmbushPlayer(*CurrentPlayer, GenerateRandomMonster(*Level\DungeonLevel, #RANDOM_UNDEAD_MONSTER))
                
                ; Gold
              Case 3 To 4
                PlayerFindGold(*CurrentPlayer)
                
                ;Item  
              Case 5 To 7
                If GetBackpackspace(*CurrentPlayer)
                  *Item = SpawnItem( GenerateMundaneTreasure() )
                  If AddBackpackItem(*CurrentPlayer, *Item,#ITEM_GET_LOOT)
                    LabyPlaySound(#SOUND_SUCCESS)
                  EndIf
                EndIf

            EndSelect
            
          Else
            message("MESSAGE_0445",#COLOR_WHITE)
          EndIf
        EndIf
        
        ;Laboratory
      Case #FIELD_LABORATORY2
        If *OnTile\Stat1 <> 1 And GetBackpackspace()
          If Not PlayerHasCurse(*CurrentPlayer, #CURSE_DES_LEPRECHAUN)
            *OnTile\Stat1 = 1
            If get_chance(#CHANCE_TREASURE) < 20 + PlayerGetLuck(*CurrentPlayer) * 5
              *Item = SpawnItem( GenerateRandomItem(#ITEMTYPE_POTION, #True) )
              If AddBackpackItem(*CurrentPlayer, *Item,#ITEM_GET_LOOT)
                LabyPlaySound(#SOUND_SUCCESS)
              EndIf
            EndIf
          Else
            message("MESSAGE_0007",#COLOR_GREY)
          EndIf
          *CurrentPlayer\EndTurn = #True
        EndIf
        
        ;Bookcase
      Case #FIELD_BOOKS2
        If *OnTile\Stat1 <> 1 And GetBackpackspace()
          If Not PlayerHasCurse(*CurrentPlayer, #CURSE_DES_LEPRECHAUN)
            *OnTile\Stat1 = 1
            If get_chance(#CHANCE_TREASURE) < 20 + PlayerGetLuck(*CurrentPlayer) * 5
              LabyPlaySound(#SOUND_SUCCESS)
              *Item = SpawnItem(#OBJECT_SCHRIFTROLLE)
              If AddBackpackItem(*CurrentPlayer, *Item,#ITEM_GET_LOOT)
                LabyPlaySound(#SOUND_SUCCESS)
              EndIf
            EndIf
          Else
            message("MESSAGE_0007",#COLOR_GREY)
          EndIf
          *CurrentPlayer\EndTurn = #True
        EndIf
        
      Case #FIELD_WATER
        If (spell_active(#SPELL_FLY) And spell_active(#SPELL_BATSHAPE) And spell_active(#SPELL_BIRDSHAPE) And spell_active(#SPELL_WALK_ON_WATER)) = 0
          ; Treasure in pond?
          If *OnTile\Stat2 = 1 And Not etheral
            *OnTile\Stat2 = 0
            If get_chance(#CHANCE_TREASURE) < 20
              PlayerFindGold(*CurrentPlayer)
            EndIf
          EndIf
        EndIf
        
      ;Case #FIELD_WATER_GOLD
      ;  on_waterfield()
        
      ;Case #FIELD_WATER_CHEST
       ; on_waterfield()
        
      ;Case #FIELD_WATER_SKELETON
       ; on_waterfield()
        
      ;Case #FIELD_WATER_GREEN_CHEST
        ;on_waterfield()
        
      Case #FIELD_TELEPORTER
        If Not spell_active(#SPELL_TELEPORT_SHIELD)
          Protected xsave.w = *CurrentPlayer\character_x
          Protected ysave.w = *CurrentPlayer\character_y
          
          TeleportPlayer(*CurrentPlayer, GetTileStat1(xsave, ysave, *Level), GetTileStat2(xsave, ysave, *Level), *Level\LevelID, *Level\DungeonID)
          
          ;we did move, so mark tiles for automap (could be we never have been here before)
          ClearList(movementlist())
          UpdateWalkAutomap(*CurrentPlayer) 
        Else
          message("MESSAGE_1050", #COLOR_PURPLE)
        EndIf
        
      Case #FIELD_PORTCULIS1
        LabyPlaySound(#SOUND_METAL)
        *OnTile\Foreground = #FIELD_PORTCULIS2
        laby_screen()
        
      Case #FIELD_ILLU_WALL_UNDETECTED
        LabyPlaySound(#SOUND_EVASION)
        *OnTile\Foreground = #FIELD_ILLU_WALL_DETECTED
        message("MESSAGE_1002", #COLOR_WHITE)
        
      Case #FIELD_ALTAR
        
        ;Is player forsaken by the gods?
        If *CurrentPlayer\SkillsKnown[#SKILL_GOTTLOS]
          If SacrificeItem(#PB_Any, 1)
            message("MESSAGE_0012", #COLOR_TEAL)
          Else
            message("MESSAGE_0144", #COLOR_RED)
            Sternchen(160, 160, 5)
            PlayerAddCurse(*CurrentPlayer, #PB_Any, 15 + myRand(#RNG_MONSTER_DAMAGE,*Level\DungeonLevel))
          EndIf
          
          ;Remove altar in any case
          *OnTile\Foreground = 0
          *CurrentPlayer\EndTurn = #True
        EndIf
        
    EndSelect
  EndIf ;moved
    
  harmful_tile(*CurrentPlayer)
    
  ;Handle runes (only for summoned monsters and companions)
  If *CurrentPlayer\creature_typ > 0
    If *CurrentPlayer\creature_typ <> #CREATURE_COMPANION
      If type = #FIELD_RUNE1
        message("MESSAGE_0498",#COLOR_GREY)
        DamagePlayer( *CurrentPlayer, 999, #DAMAGE_TYPE_CRITICAL, #ROD_DRAIN_LIFE )
      ElseIf type = #FIELD_RUNE2
        message("MESSAGE_0499",#COLOR_GREY) 
        Protected drain_damage.w = myRand(#RNG_MONSTER_DAMAGE,*Level\DungeonLevel)+5
        DamagePlayer( *CurrentPlayer, drain_damage, #DAMAGE_TYPE_TRUE, #ROD_DRAIN_LIFE )
      EndIf
    EndIf
  EndIf
    
  If moved
    ;Look for secret doors
    Protected detect.w = PlayerGetFindDoorSkill(*CurrentPlayer)
    For k = 1 To 4
      Protected xoffs.w = *CurrentPlayer\character_x+neighbour(k)\x
      Protected yoffs.w = *CurrentPlayer\character_y+neighbour(k)\y
      
      If xoffs >= 0 And yoffs >= 0
        Protected tile.w = GetTileForeground(xoffs, yoffs, *Level)
        
        If tile = #FIELD_SECRET_DOOR Or tile = #FIELD_ILLU_WALL_UNDETECTED
          If GetTile(xoffs, yoffs, *Level)\Stat1 < detect
            
            ;Replace hidden tile with visible tile
            If tile = #FIELD_ILLU_WALL_UNDETECTED
              SetTile(xoffs, yoffs, *Level, *Level\FloorType, #FIELD_ILLU_WALL_DETECTED)
            Else
              SetTile(xoffs, yoffs, *Level, *Level\FloorType, #FIELD_DOOR1)
            EndIf
            
            ;God of secrets
            Protected *Summoner.character_data = CreatureGetSummoner(*CurrentPlayer)
            If *Summoner\SkillsKnown[#SKILL_GOTT_DER_GEHEIMNISSE]
              If *Summoner\maxlifepoints < *Summoner\LifeLimit And 
                 get_chance(#CHANCE_GODS) < 101 - (*Level\DungeonLevel * 1)
                GenerateStatchecksum(*Summoner, #False) ;check stats against manipulation
                *Summoner\maxlifepoints + 1
                GenerateStatchecksum(*Summoner, #True) ;set new checksum after legal stat change
                message("MESSAGE_0325",#COLOR_YELLOW)
              EndIf
              ;some extra (secret) love from the secret god
              ;you get an extra item 2 in 100
              Protected godchance.w = get_chance(#CHANCE_GODS)
              rngswap(#CHANCE_GODS,#CHANCE_TREASURE)
              Select godchance
                Case 1
                  TileSetItem(xoffs, yoffs, *Level, SpawnItem(GenerateMagicTreasure(*Level\DungeonLevel+20)))
                Case 2
                  TileSetItem(xoffs, yoffs, *Level, SpawnItem(GenerateUncommonTreasure(*Level\DungeonLevel+20)))
                Default
                  ;you get nothing
              EndSelect
              rngswap(#CHANCE_GODS,#CHANCE_TREASURE)
            EndIf
            
            ;clear los matrix so it will get made anew even though we did not move to new tile
            los_matrix(-1,-1)
            ClearList(movementlist())
            laby_screen()
            
            ;Do visuals
            ScoreEvent(*CurrentPlayer, #SCORE_FOUND_SECRET_DOOR)
            main_wait_release = #True
            LabyPlaySound(#SOUND_EVASION)
            LabyDelay(Options\delay_animation)
            
            
          EndIf
        EndIf
      EndIf
    Next
    
    ;Automatic activate this tile?
    If Options\auto_toggle And Not etheral
      PlayerActivateTile(*CurrentPlayer)
    EndIf
  EndIf
 
  
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 322
; FirstLine = 319
; Folding = --
; DisableDebugger
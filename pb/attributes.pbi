; --------------------------------------------------------------------------------
Procedure SoftLimit( ActualValue, MinLimit, MaxLimit )
  
  If ActualValue <= MinLimit
    ProcedureReturn MinLimit
  ElseIf ActualValue <= MaxLimit
    ProcedureReturn ActualValue
  Else
    ;1,2,3,3,4,4,5,5,6,6,6,7,7,7,8,8,8,9,9,9,9,10,10,10,10...
    Protected Value.f = (ActualValue - MaxLimit) * 2
    Protected scalar.i = MaxLimit / 4
    Value = (Sqr(Value/scalar + 0.25) - 0.5) * scalar
    ProcedureReturn Maxlimit + Round(Value,#PB_Round_Down)
  EndIf
  
EndProcedure

Procedure SoftLimitTest()
  
  Protected i.i
  For i = 16 To 40
    PrintN(Str(i)+" -> (15) "+Str(SoftLimit(i,1,15))+" ,(20) "+Str(SoftLimit(i,1,20)))
  Next i
  
EndProcedure
; --------------------------------------------------------------------------------------
;Checks if the specified player has the specified item type equipped
Procedure PlayerHasWeaponClass(*Player.character_data, ItemType.w)
  Protected i.w
  
  For i = 1 To *Player\MaxInventory 
    If Not *Player\inventory[i]
      Continue
    EndIf
    
    If item(*Player\inventory[i]\ItemID)\klasse = ItemType And *Player\inventory[i]\Equipped
      ProcedureReturn #True
    EndIf
    
    If ItemType = #CLASS_UNARMED And item(*Player\inventory[i]\ItemID)\type = #ITEMTYPE_WEAPON And *Player\inventory[i]\Equipped
      ProcedureReturn #True
    EndIf
  Next
  
  ProcedureReturn #False
  
EndProcedure


; --------------------------------------------------------------------------------------
;Checks if the specified player has the specified item type equipped and returns the location of the item in the player's invenotry
Procedure PlayerHasItemType(*Player.character_data, ItemType.w)
  Protected i.w
  
  For i = 1 To *Player\MaxInventory 
    If Not *Player\inventory[i]
      Continue
    EndIf
    
    If item(*Player\inventory[i]\ItemID)\type = ItemType And *Player\inventory[i]\Equipped
      ProcedureReturn i
    EndIf
  Next i
  
  ProcedureReturn #False
EndProcedure



; --------------------------------------------------------------------------------
Procedure.l GetPlayerGold(*Player.character_data = #Null)
  Protected i.w
  
  If Not *Player
    *Player = *CurrentPlayer
  EndIf
  
  ;Do we have a moneybag?
  For i = 1 To #BACKPACK_LIMIT
    If *Player\inventory[i] And *Player\inventory[i]\ItemID = #OBJECT_BEUTEL
      ProcedureReturn *Player\gold
    EndIf
  Next
  
  ProcedureReturn 0
  
EndProcedure

; --------------------------------------------------------------------------------
Procedure SetPlayerGold(*Player.character_data, amount.q)

  
  ;Do we have a money bag?
  Protected i.w, bag.b = #False
  For i = 1 To #BACKPACK_LIMIT
    If *Player\inventory[i] And *Player\inventory[i]\ItemID = #OBJECT_BEUTEL
      bag = #True
      Break
    EndIf
  Next

  ;Cannot have negative gold!
  If amount < 1
    amount = 0
    If bag
      RemoveItem(*Player\inventory[i])
      *Player\inventory[i] = #Null
    EndIf
  ElseIf bag = #False
    i = GetBackpackspace(*Player)
    If Not i Or Not AddBackpackItem(*Player, SpawnItem(#OBJECT_BEUTEL), #ITEM_GET_SILENT )
      message("MESSAGE_0428",#COLOR_GREY)
      ProcedureReturn #False ;inv full,could not set
    EndIf
  EndIf

   GenerateStatchecksum(*Player, #False) ;check stats against manipulation
   *Player\gold = amount
   GenerateStatchecksum(*Player, #True) ;set new checksum after legal stat change
  
EndProcedure

; --------------------------------------------------------------------------------
;Adds the specified amount of gold to the current player's inventory
Procedure PlayerGiveGold(*Player.character_data, Amount.l)
  
  If Not PlayerHasCurse(*Player, #CURSE_DES_LEPRECHAUN)
    
    ;Sound effect depends on amount of money
    If Amount = 1
      LabyPlaySound(#SOUND_GOLD1)
    Else
      LabyPlaySound(#SOUND_GOLD)
    EndIf
    
    ;Increase actual gold amount carried
    SetPlayerGold(*Player, GetPlayerGold(*Player) + Amount )
    
    ;Increase treasure score
    ;spieler(akt_spieler)\TreasurePoints + (Amount / 10.0)
  Else
    message("MESSAGE_0007", #COLOR_GREY)
  EndIf
  
  ProcedureReturn #True ;gold taken or gone
  
EndProcedure

; --------------------------------------------------------------------------------

Procedure PlayerFindGold(*Player.character_data, DoGods.b = #True )
  
  Protected *Summoner.character_data = CreatureGetSummoner(*Player)

  If Not ( PlayerHasCurse(*Player, #CURSE_DES_LEPRECHAUN) Or PlayerHasCurse(*Summoner, #CURSE_DES_LEPRECHAUN) )

    Protected divisor.l = (512 * 100) / Options\GoldGainScale
    If *Summoner\SkillsKnown[#SKILL_ARM]
      divisor = (divisor * 2 ) / 1 ;only 50% of gold for poverty
    EndIf

    Protected Amount.l
    
    ;Determine amount of gold
    Amount = 1 + (get_chance(#CHANCE_GOLD)*(50+PlayerGetLuck(*Player)))/divisor
    
    ;Check god of wealth
    If DoGods And *Summoner\SkillsKnown[#SKILL_GOTT_DES_REICHTUMS]

      ;If Not *Player\creature_typ Or *Summoner\SkillsKnown[#SKILL_BESCHWOERER]
       ;disabled check, other gods work without summoner skill too
        
        ;Check if we gain 1 life for this gold
        If get_chance(#CHANCE_GODS) < ( 600 / *Summoner\maxlifepoints )
          GenerateStatchecksum(*Summoner, #False) ;check stats against manipulation
          *Summoner\maxlifepoints = Min(*Summoner\maxlifepoints + 1, *Summoner\LifeLimit)
          GenerateStatchecksum(*Summoner, #True) ;set new checksum after legal stat change
          message("MESSAGE_0326",#COLOR_GREY)
        EndIf
        
      ;EndIf

    EndIf
    
    ;Tell them what happened
    nachricht3("MESSAGE_0006", Amount, "MESSAGE_0008")
    
    ;Now give gold!
    ProcedureReturn PlayerGiveGold(*Player, Amount)
  Else
    message("MESSAGE_0007",#COLOR_GREY)
  EndIf
  
  ProcedureReturn #False
  
EndProcedure

; --------------------------------------------------------------------------------

Procedure PlayerLoseGold(*Player.character_data, Amount.q)
  SetPlayerGold(*Player, GetPlayerGold(*Player) - Amount )
EndProcedure

; --------------------------------------------------------------------------------

Procedure GetPlayerMinArmor(*Player.character_data, i.w)
  
  Protected bonus_min.w = 0
  
  Protected ItemID.w = *Player\inventory[i]\ItemID
  
  ;Destroyed!
  If *Player\inventory[i]\Durability = 0
    bonus_min = 0
    
  ;Damaged
  ElseIf *Player\inventory[i]\Durability < item(ItemID)\MaxDurability / 2
    bonus_min = item(ItemID)\attri2 / 2
    
  ;Fully repaired
  Else
    bonus_min = item(ItemID)\attri2
  EndIf
  
  ProcedureReturn bonus_min
  
EndProcedure

; --------------------------------------------------------------------------------

Procedure GetPlayerMaxArmor(*Player.character_data, i.w)
  
  Protected bonus_max.w = 0
  
  Protected ItemID.w = *Player\inventory[i]\ItemID
  
  ;Destroyed!
  If *Player\inventory[i]\Durability = 0
    bonus_max = 0
    
  ;Damaged
  ElseIf *Player\inventory[i]\Durability < item(ItemID)\MaxDurability / 2
    bonus_max = item(ItemID)\attri3 / 2
    
  ;Fully repaired
  Else
    bonus_max = item(ItemID)\attri3
  EndIf
  
  ProcedureReturn bonus_max
  
EndProcedure

; --------------------------------------------------------------------------------

Procedure PlayerGetArmor(*Player.character_data)
  Protected i.w
  
  With *Player
    
    ;Reset first
    \armor_min = 0
    \armor_max = 0
    \armor_encumberance = 0
  
    ; Polymorphed?
    If PlayerHasCurse(*Player, #CURSE_CHICKEN)
      \armor_min = 0
      \armor_max = 1
    ElseIf PlayerHasEnchantment(*Player, #SPELL_BATSHAPE) > 0
      \armor_min = 0
      \armor_max = 4
    ElseIf PlayerHasEnchantment(*Player, #SPELL_BIRDSHAPE) > 0
      \armor_min = 0
      \armor_max = 5
    ElseIf PlayerHasEnchantment(*Player, #SPELL_CATSHAPE) > 0
      \armor_min = 1
      \armor_max = 6
    ElseIf PlayerHasEnchantment(*Player, #SPELL_WOLFSHAPE)
      \armor_min = 1
      \armor_max = 6
    ElseIf PlayerHasEnchantment(*Player, #SPELL_DRAGONSHAPE)
      \armor_min = 3
      \armor_max = 12
  
    ;No polymorph, use normal armor stats
    Else
      For i = 1 To *Player\MaxInventory 
        If Not *Player\inventory[i]
          Continue
        EndIf
        
        Protected type.w = item(*Player\inventory[i]\ItemID)\type
        If *Player\inventory[i]\Equipped And 
           (type = #ITEMTYPE_HELMET Or type = #ITEMTYPE_GLOVE Or 
            type = #ITEMTYPE_BOOTS Or type = #ITEMTYPE_ARMOR Or 
            type = #ITEMTYPE_SHIELD Or type = #ITEMTYPE_MASK)
          \armor_min + GetPlayerMinArmor(*Player, i)
          \armor_max + GetPlayerMaxArmor(*Player, i)
          \armor_encumberance + item(*Player\inventory[i]\ItemID)\attri1
        EndIf
      Next
    EndIf
      
    ;Stoneskin enchantement gives a bonus to armor
    \armor_min + ( PlayerHasEnchantment(*Player, #SPELL_STONESKIN) / 2 )
    \armor_max + PlayerHasEnchantment(*Player, #SPELL_STONESKIN)
  
  EndWith
  
  
EndProcedure

; --------------------------------------------------------------------------------

Procedure PlayerGetWeaponAttack(*Player.character_data)
  
  Protected waffe_attack.w = 0
  Protected ItemID.w
  Protected i.w
  
  For i = 1 To *Player\MaxInventory 
    If Not *Player\inventory[i]
      Continue
    EndIf
    ItemID = *Player\inventory[i]\ItemID

    If item(ItemID)\type = #ITEMTYPE_WEAPON And *Player\inventory[i]\Equipped
      Protected bonus.w = 0
      
      ;Broken
      If *Player\inventory[i]\Durability = 0
        bonus = 0
        
      ;Damaged
      ElseIf *Player\inventory[i]\Durability < item(ItemID)\MaxDurability / 2
        bonus = item(ItemID)\attri1 / 2
        
      ;Fully functional
      Else
        bonus = item(ItemID)\attri1
      EndIf
      
      If item(ItemID)\attri1 < 0
        bonus = item(ItemID)\attri1
      EndIf
      
      ;Add bonus from weapon!
      waffe_attack = waffe_attack + bonus
    EndIf
  Next
  
    ;Weapon mastery
  If *Player\SkillsKnown[#SKILL_WEAPONS_GRANDMASTERY]
    If PlayerHasItemType(*Player, #ITEMTYPE_WEAPON)
      waffe_attack + 2
    EndIf
  Else
  
    ; Kampf mit Schwertern
    If *Player\SkillsKnown[#SKILL_SCHWERTKAMPF] And PlayerHasWeaponClass(*Player, #CLASS_LONGBLADE)
      waffe_attack = waffe_attack + 2
    EndIf
    
    ; Kampf mit Aexten
    If *Player\SkillsKnown[#SKILL_AXTKAMPF]  And PlayerHasWeaponClass(*Player, #CLASS_AXE)
      waffe_attack = waffe_attack + 2
    EndIf
    
    ; Kampf mit Speeren
    If *Player\SkillsKnown[#SKILL_SPEERKAMPF] And PlayerHasWeaponClass(*Player, #CLASS_POLEARM)
      waffe_attack = waffe_attack + 2
    EndIf
    
    ; Kampf mit Haemmern
    If *Player\SkillsKnown[#SKILL_HAMMERKAMPF] And PlayerHasWeaponClass(*Player, #CLASS_HAMMER)
      waffe_attack = waffe_attack + 2
    EndIf
    
  EndIf
  
  ; Unarmed Combat
  If *Player\SkillsKnown[#SKILL_WAFFENLOSER_KAMPF] And Not PlayerHasItemType(*Player, #ITEMTYPE_WEAPON)
    waffe_attack = waffe_attack + 2
  EndIf
  
  ; Unarmed Combat without unarmed skill (halves chance to hit) or with training +2 attack
  If Not PlayerHasItemType(*Player, #ITEMTYPE_WEAPON)
    If Not *Player\SkillsKnown[#SKILL_WAFFENLOSER_KAMPF] And Not *Player\creature_typ = 0
      waffe_attack = waffe_attack / 2
    EndIf
  EndIf

  ProcedureReturn waffe_attack
  
EndProcedure

; ------------------------------------------------------------------------------------------
;Gets the player actual melee attack rating
Procedure PlayerGetMeleeAttack(*Player.character_data)
  
  Protected attack_rating.w
  
  ;Curse of Ares reduces attack to 10%
  If PlayerHasCurse(*Player, #CURSE_DES_ARES)
    ProcedureReturn 10
  EndIf
  
  ;Base attack
  attack_rating = PlayerGetAttack(*Player)
  
  ; Duelist skill
  If *Player\SkillsKnown[#SKILL_DUELIST]
    attack_rating = attack_rating + PlayerGetDexterity(*Player) / 2
  EndIf
  
  ; Battlelust skill
  If *Player\SkillsKnown[#SKILL_BATTLELUST]
    attack_rating = attack_rating + PlayerGetStrength(*Player) / 2
  EndIf   
  
  ;Base attack plus weapon bonus
  attack_rating = 40 + (attack_rating * 10) + (PlayerGetWeaponAttack(*Player) * 10)

  ;Encumbrance penality to attack
  If Not *Player\SkillsKnown[#SKILL_KAMPF_IN_RUESTUNG]
    PlayerGetArmor(*Player)
    attack_rating = (attack_rating * (50 - *Player\armor_encumberance ) ) / 50
  EndIf
  
  ;Shock spell bonus
  attack_rating + PlayerHasEnchantment(*Player, #SPELL_SHOCK)*10

  ; Fighting styles
  If *Player\style = #FIGHTSTYLE_OFFENSIVE Or *Player\style = #FIGHTSTYLE_DEFENSIVE Or
     *Player\style = #FIGHTSTYLE_IMPALE_SPEAR Or *Player\style = #FIGHTSTYLE_SUNDER_HAMMER
    attack_rating / 2
  EndIf
  If *Player\style = #FIGHTSTYLE_SWIFTBLADE Or *Player\style = #FIGHTSTYLE_SWEEPING_ATTACK
    attack_rating - 20
  EndIf
  
  ProcedureReturn attack_rating
  
EndProcedure

; ------------------------------------------------------------------------------------------

Procedure PlayerGetMinDamage(*Player.character_data)
  
  Protected schaden_min.w = 0
  Protected waffe.w = 0
  Protected i.w
  
  For i = 1 To *Player\MaxInventory 
    If Not *Player\inventory[i]
      Continue
    EndIf
    
    Protected ItemID.w = *Player\inventory[i]\ItemID
    If item(ItemID)\type = #ITEMTYPE_WEAPON And *Player\inventory[i]\Equipped = 1
      Protected bonus.w = 0
      
      If *Player\inventory[i]\Durability = 0
        bonus = 0
      ElseIf *Player\inventory[i]\Durability < item(ItemID)\MaxDurability / 2
        bonus = item(ItemID)\attri2 / 2
      Else
        bonus = item(ItemID)\attri2
      EndIf
      
      waffe = waffe + bonus
    EndIf
  Next
  
  Protected akt_str.w = PlayerGetStrength(*Player)
  
  ;Berserker doubles bonuses from strength
  If *Player\SkillsKnown[#SKILL_BERSERKER]
    akt_str = akt_str * 2
  EndIf

  ;akt_str = 2 * akt_str / 3 
  
  If waffe > 0
    schaden_min = (akt_str) + waffe
  Else
    schaden_min = akt_str
  EndIf
  
  ;Weapon mastery
  If *Player\SkillsKnown[#SKILL_WEAPONS_GRANDMASTERY]
    If PlayerHasItemType(*Player, #ITEMTYPE_WEAPON)
      schaden_min + 2
    EndIf
  Else
  
    ; Kampf mit Schwertern
    If *Player\SkillsKnown[#SKILL_SCHWERTKAMPF] And PlayerHasWeaponClass(*Player, #CLASS_LONGBLADE)
      schaden_min = schaden_min + 2
    EndIf
    
    ; Kampf mit Aexten
    If *Player\SkillsKnown[#SKILL_AXTKAMPF] And PlayerHasWeaponClass(*Player, #CLASS_AXE)
      schaden_min = schaden_min + 2
    EndIf
    
    ; Kampf mit Speeren
    If *Player\SkillsKnown[#SKILL_SPEERKAMPF] And PlayerHasWeaponClass(*Player, #CLASS_POLEARM)
      schaden_min = schaden_min + 2
    EndIf
    
    ; Hammerfighting
    If *Player\SkillsKnown[#SKILL_HAMMERKAMPF] And PlayerHasWeaponClass(*Player, #CLASS_HAMMER)
      schaden_min = schaden_min + 2
    EndIf
    
  EndIf
  
  ;Fighting without a weapon and Unarmed Combat skill halves damage and attack!
  If Not PlayerHasItemType(*Player, #ITEMTYPE_WEAPON)
    If Not *Player\SkillsKnown[#SKILL_WAFFENLOSER_KAMPF]
      schaden_min = schaden_min / 2
    Else
      schaden_min = schaden_min + 2
    EndIf
  EndIf
  
  ;Creature type bonus
  If *Player\creature_typ > 0
    If *Player\creature_schaden_min > schaden_min
      schaden_min = *Player\creature_schaden_min
    EndIf
    schaden_min + get_enchant_creature()
  EndIf
  
  ; Bloodlust bonus
  If *Player\SkillsKnown[#SKILL_BLUTRAUSCH]
    If *Player\lifepoints <= (PlayerGetMaxLife(*Player) / 4)
      schaden_min = schaden_min * 5
    ElseIf *Player\lifepoints <= (PlayerGetMaxLife(*Player) / 3)
      schaden_min = schaden_min * 4
    ElseIf *Player\lifepoints <= (PlayerGetMaxLife(*Player) / 2)
      schaden_min = schaden_min * 3
    ElseIf *Player\lifepoints <= (PlayerGetMaxLife(*Player) / 1.5)
      schaden_min = schaden_min * 2
    EndIf
  EndIf
  
  ;Spell and item bonuses
  schaden_min = schaden_min + PlayerHasEnchantment(*Player, #SPELL_SONG_OF_BATTLES) 
  schaden_min = schaden_min + PlayerHasEnchantment(*Player, #SPELL_SHOCK)
  schaden_min = schaden_min + PlayerHasEnchantment(*Player, #SPELL_POWER_STRIKE)
  schaden_min = schaden_min + *Player\damagegegenstand
  
  ; Fighting style bonus
  Select *Player\style 
    Case #FIGHTSTYLE_WHIRLING_BLADE, #FIGHTSTYLE_STAFF_DEFENSE
      schaden_min = schaden_min - schaden_min / 4    ;reduce damage by 25%
      
    Case #FIGHTSTYLE_OFFENSIVE
      schaden_min + PlayerGetMeleeAttack(*Player)/5  ;add attack do damage
  EndSelect
      
  ProcedureReturn schaden_min
  
EndProcedure

; --------------------------------------------------------------------------------

Procedure PlayerGetMaxDamage(*Player.character_data)
  
  Protected schaden_max.w = 0
  Protected waffe.w = 0
  Protected i.w
  
  For i = 1 To *Player\MaxInventory 
    If Not *Player\inventory[i]
      Continue
    EndIf
    
    Protected ItemID.w = *Player\inventory[i]\ItemID
    If item(*Player\inventory[i]\ItemID)\type = #ITEMTYPE_WEAPON And *Player\inventory[i]\Equipped
      Protected bonus.w = 0
      
      If *Player\inventory[i]\Durability = 0
        bonus = 0
      ElseIf *Player\inventory[i]\Durability < item(ItemID)\MaxDurability / 2
        bonus = item(ItemID)\attri2 / 2
      Else
        bonus = item(ItemID)\attri2
      EndIf
      
      waffe = waffe + bonus
    EndIf
  Next
  
  Protected akt_str.w = PlayerGetStrength(*Player)
  
  ;Berserker skill
  If *Player\SkillsKnown[#SKILL_BERSERKER]
    akt_str = akt_str * 2
  EndIf
  
  If waffe > 0
    schaden_max = 2 + akt_str*2 + waffe
  Else
    schaden_max = 2 + akt_str*2
  EndIf
  
  ;Weapon mastery
  If *Player\SkillsKnown[#SKILL_WEAPONS_GRANDMASTERY]
    If PlayerHasItemType(*Player, #ITEMTYPE_WEAPON)
      schaden_max + 2
    EndIf    
  Else
    ; Kampf mit Schwertern
    If *Player\SkillsKnown[#SKILL_SCHWERTKAMPF] And PlayerHasWeaponClass(*Player, #CLASS_LONGBLADE)
      schaden_max = schaden_max + 2
    EndIf
    
    ; Kampf mit Aexten
    If *Player\SkillsKnown[#SKILL_AXTKAMPF] And PlayerHasWeaponClass(*Player, #CLASS_AXE)
      schaden_max = schaden_max + 2
    EndIf
    
    ; Kampf mit Speeren
    If *Player\SkillsKnown[#SKILL_SPEERKAMPF] And PlayerHasWeaponClass(*Player, #CLASS_POLEARM)
      schaden_max = schaden_max + 2
    EndIf
    
    ; Kampf mit Haemmern
    If *Player\SkillsKnown[#SKILL_HAMMERKAMPF] And PlayerHasWeaponClass(*Player, #CLASS_HAMMER)
      schaden_max = schaden_max + 2
    EndIf
  EndIf
  
  ;Fighting without a weapon and Unarmed Combat skill halves damage and attack!
  If Not PlayerHasItemType(*Player, #ITEMTYPE_WEAPON)
    If Not *Player\SkillsKnown[#SKILL_WAFFENLOSER_KAMPF]
      schaden_max = schaden_max / 2
    Else
      schaden_max = schaden_max + 2
    EndIf
  EndIf
  
  If *Player\creature_typ > 0
    If *Player\creature_schaden_max > schaden_max
      schaden_max = *Player\creature_schaden_max
    EndIf
    schaden_max + get_enchant_creature()
  EndIf
  
  ; Blood Lust
  If *Player\SkillsKnown[#SKILL_BLUTRAUSCH]
    If (*Player\lifepoints <= (PlayerGetMaxLife(*Player) / 4))
      schaden_max = schaden_max * 5
    ElseIf (*Player\lifepoints <= (PlayerGetMaxLife(*Player) / 3))
      schaden_max = schaden_max * 4
    ElseIf (*Player\lifepoints <= (PlayerGetMaxLife(*Player) / 2))
      schaden_max = schaden_max * 3
    ElseIf (*Player\lifepoints <= (PlayerGetMaxLife(*Player) / 1.5))
      schaden_max = schaden_max * 2
    EndIf
  EndIf
  
  ;Bonus from magic and magic items
  schaden_max = schaden_max + PlayerHasEnchantment(*Player, #SPELL_SONG_OF_BATTLES) + PlayerHasEnchantment(*Player, #SPELL_POWER_STRIKE)
  schaden_max = schaden_max + *Player\damagegegenstand
  schaden_max = schaden_max + PlayerHasEnchantment(*Player, #SPELL_SHOCK)
  
  ; Fighting style bonus
  Select *Player\style 
    Case #FIGHTSTYLE_WHIRLING_BLADE, #FIGHTSTYLE_STAFF_DEFENSE
      schaden_max = schaden_max - schaden_max / 4    ;reduce damage by 25%
      
    Case #FIGHTSTYLE_OFFENSIVE
      schaden_max + PlayerGetMeleeAttack(*Player)/5   ;add attack do damage
  EndSelect
  
  ProcedureReturn schaden_max
  
EndProcedure

; --------------------------------------------------------------------------------

Procedure PlayerGetCriticalChance(*Player.character_data)

  Protected schaden_critical.w = 0
  Protected waffe.w = 0
  Protected  i.w
  
  For i = 1 To *Player\MaxInventory 
    If Not *Player\inventory[i]
      Continue
    EndIf
    
    Protected ItemID.w = *Player\inventory[i]\ItemID
    If item(*Player\inventory[i]\ItemID)\type = #ITEMTYPE_WEAPON And *Player\inventory[i]\Equipped
      Protected bonus.w = 0
      
      If *Player\inventory[i]\Durability = 0
        bonus = 0
      ElseIf *Player\inventory[i]\Durability < item(ItemID)\MaxDurability / 2
        bonus = item(ItemID)\attri3 / 2
      Else
        bonus = item(ItemID)\attri3
      EndIf
      
      waffe = waffe + bonus
    EndIf
  Next
  
  If waffe > 0
    schaden_critical = waffe
  EndIf
  
  schaden_critical = schaden_critical + PlayerGetDexterity(*Player) + PlayerGetLuck(*Player)
  
  ; Assassine ?
  If *Player\SkillsKnown[#SKILL_ASSASSINE]
    schaden_critical = schaden_critical * 2
  EndIf
  
  ; 1000 Klingen
  If PlayerHasEnchantment(*Player, #SPELL_1000_BLADES)
    schaden_critical = schaden_critical + PlayerHasEnchantment(*Player, #SPELL_1000_BLADES) * 4
  EndIf
  
  ;Limit max chance to 30% (45% with Assassin skill)
  If *Player\SkillsKnown[#SKILL_ASSASSINE]
    If schaden_critical > 45
      schaden_critical = 45
    EndIf
  Else
    If schaden_critical > 30
      schaden_critical = 30
    EndIf
  EndIf

  ; Fighting style?
  If *Player\style = #FIGHTSTYLE_IMPALE_SPEAR
    schaden_critical = schaden_critical * 2
  EndIf
  
  ProcedureReturn schaden_critical
  
EndProcedure


; --------------------------------------------------------------------------------

Procedure ranged_basic(*Player.character_data, *ranged_combat_new.ranged_combat_struct, type.w)

   
   ; Calculate attack chance
   *ranged_combat_new\attack = 4 + PlayerGetAttack(*Player)
   *ranged_combat_new\min_damage = 0
   *ranged_combat_new\max_damage = 0
   *ranged_combat_new\critical = 0
      
   Select (type)
      Case 1:
         ;Bow mastery skill? (+2 damage and attack)
         If *Player\SkillsKnown[#SKILL_BOGENSCHIESSEN]
            *ranged_combat_new\attack = *ranged_combat_new\attack + 2
            *ranged_combat_new\min_damage = *ranged_combat_new\min_damage + 2
            *ranged_combat_new\max_damage = *ranged_combat_new\max_damage + 2
         EndIf
      Case 2:
         ; Throwing weapons skill (+2 damage and attack)
         If *Player\SkillsKnown[#SKILL_WURFWAFFEN]
            *ranged_combat_new\attack = *ranged_combat_new\attack + 2
            *ranged_combat_new\min_damage = *ranged_combat_new\min_damage + 2
            *ranged_combat_new\max_damage = *ranged_combat_new\max_damage + 2
         EndIf
   EndSelect
   
    
   *ranged_combat_new\critical = PlayerGetLuck(*Player) + PlayerGetDexterity(*Player)
   If *Player\SkillsKnown[#SKILL_SCHARFSCHUETZE]
      *ranged_combat_new\critical = *ranged_combat_new\critical * 2
   EndIf

   
   ;Dexterity increases damage 
   *ranged_combat_new\min_damage = *ranged_combat_new\min_damage + PlayerGetDexterity(*Player) / 2
   *ranged_combat_new\max_damage = *ranged_combat_new\max_damage + PlayerGetDexterity(*Player)
   
   ;Precise Shot gives Perception as a bonus on damage
   If *Player\SkillsKnown[#SKILL_PRECISE_SHOT]
      *ranged_combat_new\min_damage = *ranged_combat_new\min_damage + PlayerGetPerception(*Player) / 2
      *ranged_combat_new\max_damage = *ranged_combat_new\max_damage + PlayerGetPerception(*Player)
   EndIf


EndProcedure

; --------------------------------------------------------------------------------

Procedure ranged_weapon(*Player.character_data, *ranged_combat_new.ranged_combat_struct, type.w )
  Protected  i.w
  
   Select (type)
      Case 1: ; bow
         For i = 1 To *Player\MaxInventory 
            If Not *Player\inventory[i]
              Continue
            EndIf
    
            Protected ItemID.w = *Player\inventory[i]\ItemID
            If item(ItemID)\type = #ITEMTYPE_BOW And *Player\inventory[i]\Equipped
               ;Set base attack, damage and critical bonus from the weapon
               *ranged_combat_new\attack   = *ranged_combat_new\attack + item(ItemID)\attri1
               *ranged_combat_new\attack   = *ranged_combat_new\attack + *Player\bogentreffergegenstand
               *ranged_combat_new\min_damage   = *ranged_combat_new\min_damage + item(ItemID)\attri2
               *ranged_combat_new\max_damage   = *ranged_combat_new\max_damage + item(ItemID)\attri2
               *ranged_combat_new\min_damage   = *ranged_combat_new\min_damage + *Player\bogenschadengegenstand
               *ranged_combat_new\max_damage   = *ranged_combat_new\max_damage + *Player\bogenschadengegenstand
               *ranged_combat_new\critical = *ranged_combat_new\critical + item(ItemID)\attri3
               ProcedureReturn i
            EndIf
         Next
      Case 2: ; throwing weapon
          ;*ranged_combat_new\min_damage   = *ranged_combat_new\min_damage + item(ItemID)\attri2
          ;*ranged_combat_new\max_damage   = *ranged_combat_new\max_damage + item(ItemID)\attri2
   EndSelect
   
   ProcedureReturn #Null

EndProcedure

; --------------------------------------------------------------------------------

Procedure ranged_ammunition(*Player.character_data, *ranged_combat_new.ranged_combat_struct, weaponready.w)

   Protected ammoready.w = 0
   Protected  i.w
   
   For i = 1 To *Player\MaxInventory 
      If Not *Player\inventory[i]
        Continue
      EndIf
    
      Protected ItemID.w = *Player\inventory[i]\ItemID
      If item(ItemID)\type = #ITEMTYPE_AMMUNITION And *Player\inventory[i]\Equipped
      
         If (ItemID = #OBJECT_STEINE Or ItemID = #OBJECT_STAHLKUGELN)
            ;Require a Bullet?
            If  *Player\inventory[weaponready]\ItemID <> #OBJECT_SCHLEUDER
               ;wrong type of ammo
               ProcedureReturn 0
            EndIf
         Else
            If *Player\inventory[weaponready]\ItemID = #OBJECT_SCHLEUDER
               ;wrong type of ammo
               ProcedureReturn 0
            EndIf
         EndIf
      
         ;We got what we need
                     
         ;Gain attack, damage and crit bonus from ammunition
         *ranged_combat_new\attack = *ranged_combat_new\attack + item(ItemID)\attri2
         *ranged_combat_new\min_damage = *ranged_combat_new\min_damage + item(ItemID)\attri3
         *ranged_combat_new\max_damage = *ranged_combat_new\max_damage + item(ItemID)\attri3
         *ranged_combat_new\critical = *ranged_combat_new\critical + item(ItemID)\attri4
         
         ;Done with ammunition
         ProcedureReturn i
      EndIf
   Next

   ProcedureReturn 0
     
 EndProcedure

; --------------------------------------------------------------------------------
 
 Procedure ranged_final(*Player.character_data, *ranged_combat_new.ranged_combat_struct)
   
   ;doing final general adjustements 
   *ranged_combat_new\attack = *ranged_combat_new\attack * 10
   
   ;Accuracy skill gives attack bonus equal to: Dexterity/2
   If *Player\SkillsKnown[#SKILL_ACCURACY]
     *ranged_combat_new\attack + (PlayerGetDexterity(*Player)*10) / 2
   EndIf
   
   ;Encumbrance penality to attack (5% off per encumbrance point)
   If Not *Player\SkillsKnown[#SKILL_KAMPF_IN_RUESTUNG]
      PlayerGetArmor(*Player)
      *ranged_combat_new\attack = ( *ranged_combat_new\attack * (20 - *Player\armor_encumberance ) ) / 20
   EndIf

   ;Curse of Ares reduces Attack to 1
   If PlayerHasCurse(*Player, #CURSE_DES_ARES) Or *ranged_combat_new\attack < 10
      *ranged_combat_new\attack = 10
   EndIf
    
   ;Sharpshooter skill?
   If *Player\SkillsKnown[#SKILL_SCHARFSCHUETZE]
      *ranged_combat_new\critical = Min( 45, *ranged_combat_new\critical )
   Else
      *ranged_combat_new\critical = Min( 30, *ranged_combat_new\critical )
   EndIf
 
 EndProcedure


; --------------------------------------------------------------------------------

Procedure PlayerGetLuck(*Player.character_data)
  Protected actual_luck.w

  ;Get base luck score
  actual_luck = *Player\Luck_score
  
  ; Luck spell?
  actual_luck + PlayerHasEnchantment(*Player, #SPELL_LUCK_SPELL)
  
  ;Blessing of the stars
  actual_luck + PlayerHasEnchantment(*Player, #SPELL_BLESSINGS_OF_THE_STARS)
  
  ; Luck bonus from items
  actual_luck = actual_luck + *Player\gluecksgegenstand
  
  ; Curse of Fortuna reduces luck by 10
  If PlayerHasCurse(*Player, #CURSE_FORTUNA)
    actual_luck - 10
  EndIf
  
  ;vampire weakness in daylight
  If *Player\SkillsKnown[#SKILL_VAMPIRISM] And PlayerGetInLevel(*Player)\Outdoor
    actual_luck - 5
  EndIf

  ;Limit to max value 15 (20 with Luck or 5 with Unlucky). It is possible to have negative luck (i.e bad luck)
  actual_luck = SoftLimit( actual_luck, -10, *Player\LuckLimit )
  
  ProcedureReturn actual_luck
  
EndProcedure

; --------------------------------------------------------------------------------

Procedure PlayerGetSpellPower(*Player.character_data, SpellID.w)
  
  Shared item_spell
  Protected actual_power.w
  Protected scale.w

  If Not *Player
    LOG_ERROR("*Player is NULL in PlayerGetSpellPower")
    End
  ;Else
  ;  PrintN("PlayerGetSpellPower PLayer pointer:"+str(*Player))
  EndIf

  If item_spell
    ProcedureReturn iAbs(item_spell)
  EndIf

  ;Curse of Hektate reduces spell power to 1
  If PlayerHasCurse(*Player, #CURSE_DER_HEKATE)
    ProcedureReturn 1
  EndIf
  
  ;Get base Spell Power score
  actual_power = *Player\Power_score
  
  ;Spell Power buff
  actual_power = actual_power + PlayerHasEnchantment(*Player, #SPELL_MIGHT)
  
  ; Is someone a Magelord? (+1 bonus to Spell Power per 4 points of spell power)
  If Not *Player\SkillsKnown[#SKILL_ZAUBERFUERST]
    ForEach PlayerList()
      If PlayerList()\SkillsKnown[#SKILL_ZAUBERFUERST] And PlayerList()\Status = #PLAYERSTATUS_ALIVE
        actual_power + 1 + PlayerList()\Power_score/4
        Break
      EndIf
    Next
  EndIf
  
  ;Bonus from items
  actual_power = actual_power + *Player\powergegenstand
  
  ;Blessing of the stars
  actual_power + PlayerHasEnchantment(*Player, #SPELL_BLESSINGS_OF_THE_STARS)
  
  ;vampire weakness in daylight
  If *Player\SkillsKnown[#SKILL_VAMPIRISM] And PlayerGetInLevel(*Player)\Outdoor
    actual_power - 5
  EndIf

  ; Blood magic
  Protected BloodMagic.w = 0
  scale = (PlayerGetMaxLife(*Player) * 2 ) / 3
  If *Player\SkillsKnown[#SKILL_BLUTMAGIE] And
     (Not item_spell) And 
     *Player\lifepoints <= scale
     BloodMagic = 1 + ((scale - *Player\lifepoints) * 10 ) / scale
  EndIf
  
  ;Limit to max value 15 (20 with the Magic Power skill)
  actual_power = SoftLimit( actual_power + BloodMagic, 1, *Player\PowerLimit + BloodMagic )   
  
  ; Arcane gift skill (check after adding limit so that it is always added)
  If SpellID And Not item_spell
    If *Player\SkillsKnown[#SKILL_ARKANE_GABE]
      actual_power = actual_power + spells(SpellID)\level
    EndIf
  EndIf
  

  ProcedureReturn actual_power
  
EndProcedure

; --------------------------------------------------------------------------------

Procedure PlayerGetDexterity(*Player.character_data)
  Protected actual_dexterity.w
  
  ;Curse of Artemis reduces dexterity to 1
  If PlayerHasCurse(*Player, #CURSE_DER_ARTEMIS)
    ProcedureReturn 1
  EndIf
  
  ;Get base dexterity score
  actual_dexterity = *Player\Dexterity
  
  ;Shapeshift modifiers
  If PlayerHasCurse(*Player, #CURSE_CHICKEN)
    actual_dexterity = 1
  ElseIf PlayerHasEnchantment(*Player, #SPELL_BATSHAPE)
    actual_dexterity + 6
  ElseIf PlayerHasEnchantment(*Player, #SPELL_BIRDSHAPE)
    actual_dexterity + 6
  ElseIf PlayerHasEnchantment(*Player, #SPELL_CATSHAPE)
    actual_dexterity + 8
  ElseIf PlayerHasEnchantment(*Player, #SPELL_WOLFSHAPE)
    actual_dexterity + 4
  ElseIf PlayerHasEnchantment(*Player, #SPELL_DRAGONSHAPE)
    actual_dexterity - 5
  EndIf
  
  ;Dexterity bonus from equipment
  actual_dexterity = actual_dexterity + *Player\dexteritygegenstand
  
  ;Bonus from concentration spell
  actual_dexterity = actual_dexterity + PlayerHasEnchantment(*Player, #SPELL_CONCENTRATION)
  
  ;Blessing of the stars
  actual_dexterity + PlayerHasEnchantment(*Player, #SPELL_BLESSINGS_OF_THE_STARS)
  
  ;Penality from disease
  actual_dexterity = actual_dexterity - *Player\krankheit
  
  ;vampire weakness in daylight
  If *Player\SkillsKnown[#SKILL_VAMPIRISM] And PlayerGetInLevel(*Player)\Outdoor
    actual_dexterity - 5
  EndIf

  ;Limit to max value 15 (20 with the Dexterity skill)
  actual_dexterity = SoftLimit( actual_dexterity, 1, *Player\DexterityLimit )   

  ProcedureReturn actual_dexterity
  
EndProcedure

; --------------------------------------------------------------------------------

Procedure PlayerGetMaxLife(*Player.character_data)
  
  Protected actual_maxlife.w

  ;Curse of Vexx?
  If PlayerHasCurse(*Player, #CURSE_HEX)
    ProcedureReturn *Player\Lifepoints
  EndIf
  
  ;Get base max life
  actual_maxlife = *Player\MaxLifepoints
  
  ;Polymorphed?
  If PlayerHasCurse(*Player, #CURSE_CHICKEN)
    actual_maxlife = 1
  ElseIf PlayerHasEnchantment(*Player, #SPELL_BATSHAPE)
    actual_maxlife = *Player\MaxLifepoints / 3
  ElseIf PlayerHasEnchantment(*Player, #SPELL_BIRDSHAPE)
    actual_maxlife = *Player\MaxLifepoints / 3
  ElseIf PlayerHasEnchantment(*Player, #SPELL_CATSHAPE)
    actual_maxlife = *Player\MaxLifepoints / 2
  ElseIf PlayerHasEnchantment(*Player, #SPELL_DRAGONSHAPE)
    actual_maxlife = *Player\MaxLifepoints * 3
  EndIf
  
  ;Bonus from equipment
  actual_maxlife + *Player\lifepointgegenstand
  
  ;Limit to max values ;disabled right now because that can give you MORE than allowed
  ;actual_maxlife = SoftLimit(actual_maxlife, 1, *Player\LifeLimit)
  
  ;Sturdy Trait gives +2 hp per Base Strength (check after LifeLimit so it always stacks!)
  If *Player\SkillsKnown[#SKILL_STAEMMIG]
    actual_maxlife + 2 * PlayerGetStrength(*Player)
  EndIf
  
  ProcedureReturn actual_maxlife
  
EndProcedure

;------------------------------------------------------------------------------------------------------------------
;Gets the total weight of all items in the inventory
Procedure.l PlayerGetTotalInventoryWeight(*Player.character_data)
  
  Protected weight.l = 0
  Protected i.w
  
  For i = 1 To #BACKPACK_LIMIT
    If Not *Player\inventory[i] 
      Continue
    Else
      Protected ItemID.w = *Player\inventory[i]\ItemID
    EndIf
    
    ;weapons don't count for grandmaster
    If *Player\SkillsKnown[#SKILL_WEAPONS_GRANDMASTERY] And item(ItemID)\type = #ITEMTYPE_WEAPON
      Continue
    EndIf
    
    If item(ItemID)\weight > 0
      weight + item(ItemID)\weight * (*Player\inventory[i]\Amount )
    EndIf
    
    If ItemID = #OBJECT_WASSERSCHLAUCH
      weight + 200 * *Player\inventory[i]\status
    EndIf
  Next
    
  weight + (GetPlayerGold(*Player) * 3)
  
  ;Combined staff pieces
  For i = 1 To 9
    If *Player\staff_pieces[i]
      weight + (item(#OBJECT_STAFF_LAST_COVENANT_1)\weight)
    EndIf
  Next
  
  ProcedureReturn weight
  
EndProcedure

; --------------------------------------------------------------------------------

Procedure PlayerGetEncumberance(*Player.character_data)
  
  Protected encumberanceLevel.w = 0
  
  ;Encumberance gives various movement penalities
  If Not *Player\SkillsKnown[#SKILL_PACK_MULE]
    Protected weight.l = PlayerGetTotalInventoryWeight(*Player)
    
    If PlayerHasCurse(*Player, #CURSE_MAGNETO)
      weight = weight * 2
    EndIf
    
    weight = weight / 1000 ; g -> kg

    ;Every 10 kg above 10 increases encumberance level by 1
    encumberanceLevel = Max(0, weight-10) / 10
    
    ;Every 2 points of strength reduces encumberance level by 1
    encumberanceLevel = Max(0, encumberanceLevel-PlayerGetStrength(*Player)/2)
  EndIf
  
  ProcedureReturn encumberanceLevel
  
EndProcedure

; --------------------------------------------------------------------------------

Procedure PlayerGetMaxSpeed(*Player.character_data)
  Protected actual_maxspeed.w

  ;Get base MaxSpeed score
  actual_maxspeed = *Player\MaxSpeed
  
  ;Static movement speed when polymorphed
  If PlayerHasEnchantment(*Player, #SPELL_BATSHAPE)
    actual_maxspeed = 10
  ElseIf PlayerHasEnchantment(*Player, #SPELL_BIRDSHAPE)
    actual_maxspeed = 14
  ElseIf PlayerHasEnchantment(*Player, #SPELL_CATSHAPE)
    actual_maxspeed = 10
  ElseIf PlayerHasEnchantment(*Player, #SPELL_WOLFSHAPE)
    actual_maxspeed = 10
  ElseIf PlayerHasEnchantment(*Player, #SPELL_DRAGONSHAPE)
    actual_maxspeed = 5
  EndIf
  
  ;Windmaster Spell (Double base speed)
  ForEach PlayerList()
    If PlayerList()\Status <> #PLAYERSTATUS_ALIVE
      Continue
    EndIf
    If PlayerHasEnchantment(PlayerList(), #SPELL_WINDMASTER)
      actual_maxspeed * 2
      Break
    EndIf
  Next
  
  ;Enchants
  If *Player\creature_typ > 0
    Protected ec.w = get_enchant_creature()
    If ec > 1
      actual_maxspeed = actual_maxspeed + ec -1
    EndIf
  EndIf
  
  ;Haste spells
  actual_maxspeed + PlayerHasEnchantment(*Player, #SPELL_HELPFUL_WINDS) 
  actual_maxspeed + PlayerHasEnchantment(*Player, #SPELL_SONG_OF_TRAVELS)
  actual_maxspeed + PlayerHasEnchantment(*Player, #SPELL_BLESSINGS_OF_THE_STARS)
  
  ;Bonus from equipment
  actual_maxspeed = actual_maxspeed + *Player\zugweitegegenstand
  
  ;Is someone a pathfinder? Then we gain 25% of their max speed
  If Not *Player\SkillsKnown[#SKILL_PATHFINDING]
    ForEach PlayerList()
      If PlayerList()\SkillsKnown[#SKILL_PATHFINDING]  And PlayerList()\Status = #PLAYERSTATUS_ALIVE
        actual_maxspeed + 1 + PlayerList()\MaxSpeed/4
        Break
      EndIf
    Next
  EndIf
  
  ;Sneaking reduces movement speed
  If *Player\schleichen
    actual_maxspeed = actual_maxspeed - (actual_maxspeed / 3)
  EndIf
  
  ;Encumbrance penality
  actual_maxspeed = actual_maxspeed - PlayerGetEncumberance(*Player)
  
  ;Disease penality
  actual_maxspeed = actual_maxspeed - *Player\krankheit
  
  ;Lame disadvantage?
  If *Player\SkillsKnown[#SKILL_LAHM]
    actual_maxspeed= (actual_maxspeed + 1) / 2
  EndIf
  
  ;vampire weakness in daylight
  If *Player\SkillsKnown[#SKILL_VAMPIRISM] And PlayerGetInLevel(*Player)\Outdoor
    actual_maxspeed - 5
  EndIf

  ; Paralysis curse?
  If PlayerHasCurse(*Player, #CURSE_PARALYSE)
    actual_maxspeed = 1
  EndIf
  
  ;Limit the max speed to a minimum of 1 and maximum of 25 (30 with Speed skill)
  actual_maxspeed = SoftLimit(actual_maxspeed, 1, *Player\SpeedLimit)

  ProcedureReturn actual_maxspeed
  
EndProcedure

; --------------------------------------------------------------------------------

Procedure PlayerGetStrength(*Player.character_data)
  Protected actual_strength.w
  Protected dragonShape.b

  
  ;Weakness always has 1 strength
  If PlayerHasCurse(*Player, #CURSE_WEAKNESS)
    ProcedureReturn 1
  EndIf
  
  ;Get base strength score
  actual_strength = *Player\Strength
  
  ;Polymorphed?
  dragonShape = 0
  If PlayerHasCurse(*Player, #CURSE_CHICKEN)
    actual_strength = 1
  ElseIf PlayerHasEnchantment(*Player, #SPELL_BATSHAPE)
    actual_strength - 8
  ElseIf PlayerHasEnchantment(*Player, #SPELL_BIRDSHAPE)
    actual_strength - 8
  ElseIf PlayerHasEnchantment(*Player, #SPELL_CATSHAPE)
    actual_strength - 4
  ElseIf PlayerHasEnchantment(*Player, #SPELL_WOLFSHAPE)
    actual_strength + 2
  ElseIf PlayerHasEnchantment(*Player, #SPELL_DRAGONSHAPE)
    actual_strength + 20
    dragonShape = 20
  EndIf
  
  ;Gain bonus from items
  actual_strength + *Player\staerkegegenstand 
  
  ;Spell bonus
  actual_strength + PlayerHasEnchantment(*Player, #SPELL_EARTHEN_STRENGTH)
  actual_strength + PlayerHasEnchantment(*Player, #SPELL_BLESSINGS_OF_THE_STARS)
  
  ;Disease penality
  actual_strength - *Player\krankheit

  ;vampire weakness in daylight
  If *Player\SkillsKnown[#SKILL_VAMPIRISM] And PlayerGetInLevel(*Player)\Outdoor
    actual_strength - 5
  EndIf
  
  ;Limit the value to 15 (20 if the player has Strength skill or no limit in Dragon Shape)
  actual_strength = SoftLimit( actual_strength, 1, *Player\StrengthLimit + dragonShape )   
  
  ProcedureReturn actual_strength
  
EndProcedure

; --------------------------------------------------------------------------------

Procedure PlayerGetAttack(*Player.character_data)
  Protected actual_attack.w
  Protected i.w
  
  ;Get base Attack score
  actual_attack = *Player\Attack
  
  ;Item bonus
  actual_attack = actual_attack + *Player\attackgegenstand
  
  ;Spell bonus
  actual_attack = actual_attack + PlayerHasEnchantment(*Player, #SPELL_PRECISION)
  
  ;Do we get a Leader bonus?
  If Not *Player\SkillsKnown[#SKILL_ANFUEHRER]
    ForEach PlayerList()
      If PlayerList()\SkillsKnown[#SKILL_ANFUEHRER] And PlayerList()\Status = #PLAYERSTATUS_ALIVE
        actual_attack + 1 + PlayerList()\Attack / 4
        Break
      EndIf
    Next
  EndIf

  ;Battlesong bonus
  actual_attack + PlayerHasEnchantment(*Player, #SPELL_SONG_OF_BATTLES)
  
  ;Disease penality
  actual_attack = actual_attack - *Player\krankheit
  
  ;Creature attack bonus
  If *Player\creature_typ
    actual_attack + get_enchant_creature()
  EndIf

  ;vampire weakness in daylight
  If *Player\SkillsKnown[#SKILL_VAMPIRISM] And PlayerGetInLevel(*Player)\Outdoor
    actual_attack - 5
  EndIf

  ;Drunk?
  If *Player\betrunken
    If *Player\SkillsKnown[#SKILL_DRUNKEN_MASTER]
      actual_attack + 5
    Else
      actual_attack - 2     
    EndIf
  EndIf
  
  ;Limit to be at least 1
  actual_attack = Max( 1, actual_attack )
  
  ProcedureReturn actual_attack
  
EndProcedure

; --------------------------------------------------------------------------------

Procedure PlayerGetMaxMana(*Player.character_data)
  Protected actual_maxmana.w
  
  ;Curse of Vexx?
  If PlayerHasCurse(*Player, #CURSE_VEXX)
    ProcedureReturn *Player\Mana
  EndIf
  
  ;Get base max mana
  actual_maxmana = *Player\maxmana
  
  ;Bonus from equipment
  actual_maxmana + *Player\managegenstand
  
  ;Limit to max value
  ;actual_maxmana = SoftLimit(actual_maxmana, 0, *Player\ManaLimit)
  
  ProcedureReturn actual_maxmana
EndProcedure


; --------------------------------------------------------------------------------

Procedure PlayerGetPerception(*Player.character_data)
  Protected actual_perception.w
  
  ;Get base perception socre
  actual_perception = *Player\perception
  
  ;Wizard Sight spell bonus
  actual_perception + PlayerHasEnchantment(*Player, #SPELL_WITCH_SIGHT) + PlayerHasEnchantment(*Player, #SPELL_BLESSINGS_OF_THE_STARS)
  
  ;Perception bonus from items
  actual_perception + *Player\perceptiongegenstand
  
  ;vampire weakness in daylight
  If *Player\SkillsKnown[#SKILL_VAMPIRISM] And PlayerGetInLevel(*Player)\Outdoor
    actual_perception - 5
  EndIf

  ;Drunk?
  If *Player\betrunken
    If Not *Player\SkillsKnown[#SKILL_DRUNKEN_MASTER]
      actual_perception - 2     
    EndIf
  EndIf
  
  ;Limit to 15 (20 if player has Perception skill)
  actual_perception = SoftLimit(actual_perception, 1, *Player\PerceptionLimit)   

  ProcedureReturn actual_perception
  
EndProcedure


; --------------------------------------------------------------------------------------
;Returns #True if the player has the specified ItemID equipped
Procedure PlayerHasItem(*Player.character_data, ItemID.w)
  Protected  i.w
  
  For i = 1 To *Player\MaxInventory 
    If Not *Player\inventory[i]
      Continue
    EndIf
    
    If *Player\inventory[i]\ItemID = ItemID And *Player\inventory[i]\Equipped
      ProcedureReturn #True
    EndIf
  Next
  
  ProcedureReturn #False
  
EndProcedure

; ---------------------------------------------------------------------------------------
;Returns #True if the player has at least 1 magical weapon equipped
Procedure PlayerHasMagicWeapon(*Player.character_data)

   Protected weapon.b = #False
   Protected gloves.b = #False
   Protected i.w
   
   For i = 1 To *Player\MaxInventory 
      If *Player\inventory[i]\Equipped
         If item(*Player\inventory[i]\ItemID)\type = #ITEMTYPE_WEAPON
            weapon = #True
            If *Player\inventory[i]\Enchantments & #ENCHANT_MAGIC
               ProcedureReturn #True
            EndIf
         ElseIf item(*Player\inventory[i]\ItemID)\type = #ITEMTYPE_GLOVE
            If *Player\inventory[i]\Enchantments & #ENCHANT_MAGIC
               gloves = #True
            EndIf
         EndIf
      EndIf
   Next
   
   If weapon = #False And gloves = #True ;magic gloves count too, if we are unarmed
      ProcedureReturn #True
   EndIf

   ProcedureReturn #False

EndProcedure

; ---------------------------------------------------------------------------------------
;Get all active melee weapon enchantments
Procedure.q PlayerGetWeaponEnchants(*Player.character_data)
  Protected Result.q
  Protected Unarmed.b = #True
  Protected MagicGloves.b = #False
  Protected i.w
  
  For i = 1 To *Player\MaxInventory 
    If Not *Player\inventory[i]
      Continue
    EndIf
    
    If *Player\inventory[i]\Equipped
      If item(*Player\inventory[i]\ItemID)\type = #ITEMTYPE_WEAPON
        Result = Result | *Player\inventory[i]\Enchantments
        Unarmed = #False
      ElseIf item(*Player\inventory[i]\ItemID)\type = #ITEMTYPE_GLOVE And item(*Player\inventory[i]\ItemID)\magisch
        MagicGloves = #True
      EndIf
    EndIf
  Next
  
  ;magic gloves count too, if we are unarmed
  If Unarmed And MagicGloves 
    Result = Result | #ENCHANT_MAGIC
  EndIf
  
  ;Return all active weapon enchantments
  ProcedureReturn Result

 EndProcedure
 
; ------------------------------------------------------------------------------------------

Procedure PlayerGetCastChance(*Player.character_data, SpellID.w)
  
  Protected chance.w = 0
  
  ;make bard songs 100% 
  If spells(SpellID)\school = #school_bard And *Player\SkillsKnown[#SKILL_ZAUBERLIEDER]
    ProcedureReturn 100
  EndIf
  
  If PlayerCanCastSpell(*Player, SpellID)
    chance = *Player\SpellsKnown[SpellID] & 127
  Else
    ProcedureReturn 0
  EndIf
  
  ;not free magic or scroll lore spell?
  ; -> skills that adjust cast chance
  If (*Player\SpellsKnown[SpellID] & #L_SCROLL) = 0
    
    ;Sorcery gives +99%
    If *Player\SkillsKnown[#SKILL_SORCERY]
      chance = Max(99, chance)
    EndIf
    
    ;Native magic gives +25%
    If *Player\SkillsKnown[#SKILL_NATIVE_MAGIE]
      chance = Min(100, chance + 25)
    EndIf
  EndIf

  
  ;Armor mastery?
  If Not *Player\SkillsKnown[#SKILL_KAMPF_IN_RUESTUNG]
    PlayerGetArmor(*Player)
    chance = chance - (*Player\armor_encumberance * 5)
  EndIf

  If *Player\betrunken
    If *Player\SkillsKnown[#SKILL_DRUNKEN_MASTER]
      chance - 20
    Else
      chance - 50      
    EndIf
  EndIf

  chance = Max(0,chance)
 
  ProcedureReturn chance
  
EndProcedure

; --------------------------------------------------------------------------------------

Procedure PlayerGetMagicResistance(*Player.character_data)
  
  ;Get base resistance
  Protected resi.w = *Player\magic_resistance
  
  ;Protection from Magic spell?
  Protected ward.w = PlayerHasEnchantment(*Player, #SPELL_WARD_AGAINST_MAGIC)
  If  ward > 0
   resi = resi + ward
  EndIf

  ;Limit
  resi = Min(resi, 100)
  
  ProcedureReturn resi
  
EndProcedure

; --------------------------------------------------------------------------------------
Procedure PlayerChangeResistance(*Player.character_data, type.i, adjustment.i)
  
   GenerateStatchecksum(*Player, #False) ;check stats against manipulation
  Select type
    Case #DAMAGE_TYPE_FIRE  
      *Player\fire_resistance + adjustment
    Case #DAMAGE_TYPE_ICE
      *Player\cold_resistance + adjustment
    Case #DAMAGE_TYPE_LIGHTNING    
      *Player\lightning_resistance + adjustment
    Case #DAMAGE_TYPE_POISON    
      *Player\poison_resistance + adjustment
    Case #DAMAGE_TYPE_MAGIC
      *Player\magic_resistance + adjustment
  EndSelect
   GenerateStatchecksum(*Player, #True) ;set new checksum after legal stat change
  
EndProcedure

; --------------------------------------------------------------------------------------

Procedure poison_resistance(*Player.character_data)
  

  Protected resi.w = *Player\poison_resistance
  If PlayerHasEnchantment(*Player, #SPELL_POISON_PROTECTION) > 0
   resi = resi + PlayerHasEnchantment(*Player, #SPELL_POISON_PROTECTION)
  EndIf
  
  If resi > 100
    resi = 100
  EndIf
  ProcedureReturn resi
  
EndProcedure

; --------------------------------------------------------------------------------------

Procedure fire_resistance(*Player.character_data)

  Protected resi.w = *Player\fire_resistance
  If PlayerHasEnchantment(*Player, #SPELL_FIRESHIELD) > 0
   resi = resi + PlayerHasEnchantment(*Player, #SPELL_FIRESHIELD)
  EndIf
  If resi > 100
    resi = 100
  EndIf
  ProcedureReturn resi
  
EndProcedure

; --------------------------------------------------------------------------------------

Procedure cold_resistance(*Player.character_data)
  
  Protected resi.w = *Player\cold_resistance
  If PlayerHasEnchantment(*Player, #SPELL_ICESHIELD) > 0
   resi = resi + PlayerHasEnchantment(*Player, #SPELL_ICESHIELD)
  EndIf
  If resi > 100
    resi = 100
  EndIf
  ProcedureReturn resi
  
EndProcedure

; --------------------------------------------------------------------------------------

Procedure lightning_resistance(*Player.character_data)
  
  Protected resi.w = *Player\lightning_resistance
  
  If PlayerHasEnchantment(*Player, #SPELL_PROTECTION_LIGHTNING) > 0
     resi = resi + PlayerHasEnchantment(*Player, #SPELL_PROTECTION_LIGHTNING)
  EndIf
  
  ProcedureReturn Min(resi, 100)
  
EndProcedure

; --------------------------------------------------------------------------------------
;basic used for secret doors, traps and hidden treasure
Procedure PlayerGetSearchSkill(*Player.character_data)
  
  Protected find.w = PlayerGetPerception(*Player) * 10
  find = find - PlayerGetInLevel(*Player)\DungeonLevel

  ProcedureReturn find
  
EndProcedure

; --------------------------------------------------------------------------------------
Procedure PlayerGetFindDoorSkill(*Player.character_data, bound.b = #True)
  
  Protected uplimit.w = 90
  Protected find.w = PlayerGetSearchSkill(*Player)
  
  ;0% chance if we have the Unobservant flaw
  If *CurrentPlayer\SkillsKnown[#SKILL_UNAUFMERKSAM]
    ProcedureReturn 0
  EndIf

  ;sense earth gives bonus to detect doors
  If *Player\SkillsKnown[#SKILL_ERDE_SPUEREN]
     find = find + 30
     uplimit = 100 ;and allows to reach 100%
  EndIf
  
  ;Limit value to between 0% and 90%
  If bound
    find = Limit(find, 0, uplimit)
  EndIf
  
  ProcedureReturn find
  
EndProcedure

; --------------------------------------------------------------------------------------

Procedure PlayerGetFindTrapSkill(*Player.character_data, bound.b = #True)
  
  Protected find.w = PlayerGetSearchSkill(*Player)
  Protected max.w = 90
  
  ;trap sense pushes natural find by 50%
  If PlayerHasEnchantment(*Player, #SPELL_SENSE_TRAPS)
    find = (find * 3)/2
  EndIf

  ;20 extra for traps - one would expect to be on the lookout for those
  find = find + 20
  
  ;Visions skill gives detection 30% bonus to all but doors
  If *Player\SkillsKnown[#SKILL_VISIONEN]
     find = find + 30
  EndIf

  ;Gain bonus from Trap Sense spell
  find = find + PlayerHasEnchantment(*Player, #SPELL_TRAP_ALERT) * 10
  
  ;Danger Sense gives +70% detection bonus
  If *Player\SkillsKnown[#SKILL_GEFAHREN_SPUEREN]
    find = find + #DangerSenseBonus
  EndIf
  
  ;+2% chance per point of Trap Lore
  find + *Player\fallenlehre * 2
  
  ;trap lore skill gives detection 30% bonus and max of 100%
  If *Player\SkillsKnown[#SKILL_FALLENKUNDE]
    find = find + 30
    max = 100
  EndIf
  
  ;Unobservant disadvantage always fails
  If *Player\SkillsKnown[#SKILL_UNAUFMERKSAM]
    max = 0
  EndIf
  
  If bound
    find = Limit(find, 0, max)
  EndIf
  
  ProcedureReturn find
EndProcedure
; --------------------------------------------------------------------------------------

Procedure PlayerGetFindTreasureSkill(*Player.character_data, bound.b = #True)
  
  Protected find.w = PlayerGetSearchSkill(*Player)

  ;Visions skill gives detection 30% bonus to all but doors
  If *Player\SkillsKnown[#SKILL_VISIONEN]
     find = find + 30
  EndIf

  ;treasure hunter skill grants 100%
  If *Player\SkillsKnown[#SKILL_SCHATZJAEGER]
     ProcedureReturn 100
  EndIf

  ;Unobservant characters cannot find anything
  If *Player\SkillsKnown[#SKILL_UNAUFMERKSAM]
    find = 0
  EndIf
  
  ;Limit value to between 0% and 90%
  If bound
    find = Limit( find, 0, 90 )
  EndIf
  
  ProcedureReturn find
  
EndProcedure

; --------------------------------------------------------------------------------
Procedure PlayerGetDodge(*Player.character_data, meleeAttack.b = #False)
  Protected chance.w = 0
  
  ;10% base dodge per point of dexterity
  chance = PlayerGetDexterity(*Player) * 10
  
  ;Half of armor encumberance is deducted from dodge
  If Not *Player\SkillsKnown[#SKILL_KAMPF_IN_RUESTUNG]
    chance - (*Player\armor_encumberance / 2)*5
  EndIf
  
  ;Parry bonus?
  If meleeAttack
    If *Player\SkillsKnown[#SKILL_PARRY]
      If PlayerHasItemType(*Player, #ITEMTYPE_SHIELD) ;Double bonus with shield
        chance + PlayerGetMeleeAttack(*Player)-40       ; -40% so we dont include base attack chance
      Else
        chance + (PlayerGetMeleeAttack(*Player)-40) / 2 ; -40% so we dont include base attack chance
      EndIf    
    EndIf
  EndIf
  
  ;Weight encumberance reduces dodge by 10% per encumberance level
  chance - PlayerGetEncumberance(*Player)*10
  
  ;Combat style
  If *Player\style = #FIGHTSTYLE_DEFENSIVE And meleeAttack
    chance + PlayerGetMeleeAttack(*Player) / 2
  EndIf
  
  ;Haste spell
  If PlayerHasEnchantment(*Player, #SPELL_HASTE)
    chance + 20
  EndIf
  
  ;Drunk?
  If *Player\betrunken
    If *Player\SkillsKnown[#SKILL_DRUNKEN_MASTER]
      chance + 50
    Else
      chance - 20      
    EndIf
  EndIf
  
  ProcedureReturn chance  
  
EndProcedure

; --------------------------------------------------------------------------------
Procedure PlayerGetSneakSkill(*Player.character_data, ApplyLimit.w = #True)
  
  Protected chance.w
  Protected maxlimit.w 
  
  ;Base sneak skill
  If *Player\SkillsKnown[#SKILL_SCHLEICHEN]
    chance = 25 + (PlayerGetDexterity(*Player) * 10)    ;with Stealth: 25% + 10% per dex
    maxlimit = 100
  Else
    chance = (PlayerGetDexterity(*Player) * 5)          ;without Stealth: 5% per dex
    maxlimit = 80
  EndIf
  
  ;Polymorphed?
  If PlayerHasCurse(*Player, #CURSE_CHICKEN)
    chance = 0
  ElseIf PlayerHasEnchantment(*Player, #SPELL_BATSHAPE)
    chance = 70
  ElseIf PlayerHasEnchantment(*Player, #SPELL_BIRDSHAPE)
    chance = 70
  ElseIf PlayerHasEnchantment(*Player, #SPELL_CATSHAPE)
    chance = 70
  ElseIf PlayerHasEnchantment(*Player, #SPELL_DRAGONSHAPE)
    chance = 0
  EndIf
  
  If *Player\betrunken
    chance = chance - 50
  EndIf
  
  ;Luck adjusts sneak skill
  chance + PlayerGetLuck(*Player) * 5
  
  ;Equipment bonus
  chance + *Player\stealthgegenstand
  
  ;Encumbrance reduces sneak
  If Not *Player\SkillsKnown[#SKILL_KAMPF_IN_RUESTUNG]
    PlayerGetArmor(*Player)
    chance - *Player\armor_encumberance * 5
  EndIf
  
  ;Limit sneak between 0% and 80%
  If ApplyLimit
    chance = Limit(chance, 0, maxlimit)
  EndIf
  
  ProcedureReturn chance
  
EndProcedure

; ---------------------------------------------------------------------------------------
;Player is trying to sneak past a monster
Procedure PlayerDoSneak(*Player.character_data, *monster.monster_type, active.b = #False )
  
  Protected chance.w, maxlimit.w
  
  ;Are we even trying to sneak? And we cannot sneak past alert monsters
  If Not *Player\schleichen Or *monster\status = #MONSTERSTATUS_ALERT
    ProcedureReturn #False
  EndIf
  
  ;Get base sneak skill
  chance = PlayerGetSneakSkill(*Player,#False)
  
  ; -2% per level of the monster
  chance - (monster(*monster\number)\minlevel * 2)
  
    ; Sleeping monster gives +40%
  If *monster\status = #MONSTERSTATUS_SCHLAEFT
    chance + 40
    ; Blind monster gives +20%
  ElseIf *monster\status = #MONSTERSTATUS_BLIND
    chance + 20
  ElseIf active And PlayerHasEnchantment(*Player, #SPELL_INVISIBILITY) = 1 And
         (Not MonsterHasTrait(*Monster\number, #MONSTERABILITY_CAN_SEE_INVISIBILE) )
    chance + 20
  EndIf   
  
  If *Player\SkillsKnown[#SKILL_SCHLEICHEN]
    maxlimit = 100
  Else
    maxlimit = 80
  EndIf
  ;Limit sneak between 0% and 80%
  chance = Limit(chance, 0,maxlimit)
    
  ;Did we succeed?
  If chance >= get_chance(#CHANCE_SNEAK)
    ProcedureReturn #True
  EndIf
  
  ;No!  
  ProcedureReturn  #False
EndProcedure

; --------------------------------------------------------------------------------------
Procedure PlayerGetVision(*Player.character_data)
  
  ;Base vision
  ;Now calculate the exact pixel vision range.
  Protected sight.w = 0
  Protected area.d = 0
  
    ;Blind?
  If PlayerHasCurse(*Player, #CURSE_BLINDHEIT)
    ProcedureReturn 20
  EndIf
    
  ;Polymorphed?
  If PlayerHasEnchantment(*Player, #SPELL_BATSHAPE)
    area = 8
  ElseIf PlayerHasEnchantment(*Player, #SPELL_CATSHAPE)
    area = 6
  ElseIf PlayerHasEnchantment(*Player, #SPELL_WOLFSHAPE)
    area = 5
  ElseIf PlayerHasEnchantment(*Player, #SPELL_DRAGONSHAPE)
    area = 4
  ElseIf PlayerHasEnchantment(*Player, #SPELL_BIRDSHAPE)
    area = 7
  Else
    
    ;Light spell?
    ForEach *Player\Enchantments()
      If spells(*Player\Enchantments()\SpellID)\Light
        sight + *Player\Enchantments()\Power
        Break
      EndIf
    Next
    
    ;we add the squares of the different light sources to effectively add their lighted area
    sight = sight*sight
    
    ;*Player\light should be a sum of squares already
    area = Sqr(*Player\light + sight) + 0.8
    
  EndIf
  
  ;Bonus from song
  area + PlayerHasEnchantment(*Player, #SPELL_SONG_OF_HOPE)
  
  ;each point in sight is considered 24 pixels
  ; Each point in Perception gives +4 pixels
  sight = area * 24 + PlayerGetPerception(*Player)*4
  
  ;Infinite vision?
  If PlayerGetInLevel(*Player)\Outdoor Or *Player\SkillsKnown[#SKILL_NACHTSICHT] Or PlayerHasEnchantment(*Player, #SPELL_AURORA)
    area = (#HALF_MATRIX_SIZE-1) - 0.5
    area = 32 * Sqr(area*area*2) ;just enough to completely see all squares
    sight = area+1 ;rounded up
  EndIf 
  
  ; Short sighted? (halves vision)
  If *Player\SkillsKnown[#SKILL_KURZSICHTIG]
    sight / 2
  EndIf
  
  ; Magical Darkness?
  If HasLevelMod(PlayerGetInLevel(*Player),#LEVELMOD_MAGICAL_DARKNESS)
    sight / 2
  EndIf
    
  ;Minimum vision
  If sight < 20
    sight = 20
  EndIf
  
  ProcedureReturn sight
  
EndProcedure

; --------------------------------------------------------------------------------------
Procedure ScoreEvent(*Player.character_data, event.w)

  ;Creature events score for their controller
  If *Player\creature_typ
     *Player = CreatureGetSummoner(*Player)
  EndIf

;  LevelPoints.f                               ;10 per level reached. limit all other scores
;  AdventurePoints.f                           ;exploring rooms, disarming traps, etc.
;  CombatPoints.f                              ;killing monsters
;  TreasurePoints.f                            ;finding gold, treasure looting chests, etc.
;  QuestPoints.f                               ;solving quests
  
  GenerateStatchecksum(*Player, #False) ;check stats agains manipulation
  Select event
    Case #SCORE_NEW_LEVEL
      *Player\LevelPoints + 10
      *Player\Statistics\LevelsExplored + 1
      
    Case #SCORE_MONSTER_KILL
      *Player\CombatPoints + 0.2
      *Player\Statistics\MonstersKilled + 1
      
    Case #SCORE_MONSTER_SNEAK
      *Player\CombatPoints + 0.2
      
    Case #SCORE_MONSTER_CHARM
      *Player\CombatPoints + 0.2
      
    Case #SCORE_TRAP_DETECT
      *Player\AdventurePoints + 0.2
      
    Case #SCORE_TRAP_TRIGGERED
      *Player\AdventurePoints + 0.1
      
    Case #SCORE_TRAP_DODGED
      *Player\AdventurePoints + 0.2
      
    Case #SCORE_TRAP_DISARMED
      *Player\AdventurePoints + 0.5
      *Player\Statistics\TrapsDisarmed + 1
      
    Case #SCORE_FOUND_SECRET_DOOR
      *Player\AdventurePoints + 0.2
      *Player\Statistics\SecretDoorsFound + 1
      
    Case #SCORE_FOUND_HIDDEN_TREASURE
      *Player\AdventurePoints + 0.2
      
    Case #SCORE_OPEN_DOOR
      *Player\AdventurePoints + 0.05
      *Player\Statistics\DoorsOpened + 1
      
    Case #SCORE_UNLOCK_DOOR
      *Player\AdventurePoints + 0.1
      
    Case #SCORE_UNLOCK_CHEST
      *Player\AdventurePoints + 0.2
      
    Case #SCORE_LOOT_CHEST
      *Player\AdventurePoints + 0.1
      
    Case #SCORE_DIG_TREASURE
      *Player\AdventurePoints + 0.2
      
    Case #SCORE_ROOM_EXPLORED
      *Player\AdventurePoints + 1
      *Player\Statistics\RoomsExplored + 1
  EndSelect
  
  GenerateStatchecksum(*Player, #True) ;set new checksum after legal stat change
  
EndProcedure

;------------------------------------------------------------------------------------------------------------------
;This calculates and gets the player's current highscore
Procedure PlayerGetHighScore(*Player.character_data)  
  Protected.i LevelPoints, GoldPoints, MonsterPoints, AdventurePoints, StaffPiecePoints
  
  ;Adventure points
  LevelPoints = *Player\LevelPoints
  
  ;Gold points
  GoldPoints = Min(GetPlayerGold(*Player) / 50, LevelPoints)
  
  ;Monster points
  MonsterPoints = Min(*Player\CombatPoints, LevelPoints)
  
  ;Adventure points
  AdventurePoints = Min(*Player\AdventurePoints, LevelPoints)

  ;100 points per staff piece
  StaffPiecePoints = count_bits(Game\StaffPiecesFound) * 100
  
  ;Calculate and return total score
  ProcedureReturn LevelPoints + GoldPoints + MonsterPoints + AdventurePoints + StaffPiecePoints
  
EndProcedure
;------------------------------------------------------------------------------------------------------------------
;This generates a checksum of player's base data
Procedure GenerateStatchecksum(*Player.character_data, overwrite.b = #False)
  
  With Options
    If \HungerScale < 100: file_integrity = #False: EndIf
    If \ThirstScale < 100: file_integrity = #False: EndIf
    If \MonsterHpScale < 100: file_integrity = #False: EndIf
    If \MonsterResistenceScale < 100: file_integrity = #False: EndIf
    If \MonsterDamageScale < 100: file_integrity = #False: EndIf
    If \MonsterAttackScale < 100: file_integrity = #False: EndIf
    If \MonsterDodgeScale < 100: file_integrity = #False: EndIf
    If \TrapDamageScale < 100: file_integrity = #False: EndIf
    If \AmbushRateScale < 100: file_integrity = #False: EndIf
    If \GoldGainScale > 100: file_integrity = #False: EndIf
  EndWith
  
  Protected c$ = "Xq2EJP4YZaEGo"
  
  With *Player
    c$ = c$ + Str( \MaxLifepoints) + "|"
    
    c$ = c$ + Str( \LifeGain) + "|"
    c$ = c$ + Str( \LifeLimit) + "|"
    
    c$ = c$ + Str( \MaxMana) + "|"
    c$ = c$ + Str( \ManaGain) + "|"
    c$ = c$ + Str( \ManaLimit) + "|"
    
    c$ = c$ + Str( \Attack) + "|"
    c$ = c$ + Str( \Circle) + "|"
    
    c$ = c$ + Str( \Strength) + "|"
    c$ = c$ + Str( \StrengthLimit) + "|"
    
    c$ = c$ + Str( \Dexterity) + "|"
    c$ = c$ + Str( \DexterityLimit) + "|"
    
    c$ = c$ + Str( \MaxSpeed) + "|"
    c$ = c$ + Str( \SpeedLimit) + "|"
    
    c$ = c$ + Str( \Perception) + "|"
    c$ = c$ + Str( \PerceptionLimit ) + "|"
    
    c$ = c$ + Str( \Luck_score) + "|"
    c$ = c$ + Str( \LuckLimit) + "|"
    
    c$ = c$ + Str( \Power_score) + "|"
    c$ = c$ + Str( \PowerLimit) + "|"
    
    c$ = c$ + Str( \fire_resistance) + "|"
    c$ = c$ + Str( \cold_resistance) + "|"
    c$ = c$ + Str( \lightning_resistance) + "|"
    c$ = c$ + Str( \poison_resistance) + "|"
    c$ = c$ + Str( \magic_resistance) + "|"
    
    c$ = c$ + Str( \Gold) + "|" + Str(#RNG_A2)
    
    c$ = c$ + Str( \goblinlehre) + "|"
    c$ = c$ + Str( \spinnenlehre) + "|"
    c$ = c$ + Str( \untotenlehre) + "|"
    c$ = c$ + Str( \pflanzenlehre) + "|"
    c$ = c$ + Str( \tierkunde) + "|"
    c$ = c$ + Str( \demonlore) + "|"
    c$ = c$ + Str( \fallenlehre) + "|"
    c$ = c$ + Str( \giftlehre) + "|"
    
    c$ = c$ + Str(Game\StaffPieceNumber) + "|"
    c$ = c$ + Str(Game\StaffPiecesFound) + "|"
    c$ = c$ + Str(Game\Permadeath) + "|"
    
    c$ = c$ + Str(\Statistics\CharacterLevel) + "|"
    c$ = c$ + Str(\Statistics\LevelsExplored) + "|"
    
    c$ =  AsciiSHA1(c$)
    
    If overwrite
      If file_integrity And Game\AllowHighscoreUpload
        \StatChecksum$ = c$
      Else ;don't create a correct sum if integrity is considered broken already
        \StatChecksum$ = ""
      EndIf
    ElseIf \StatChecksum$ <> c$  ;disable highscore upload
      file_integrity = #False
      Game\AllowHighscoreUpload = #False
    EndIf
    
  EndWith  
  
EndProcedure

;------------------------------------------------------------------------------------------------------------------
;This generates the list of visible effect icons (hunger/thirst/spells/curses)
Procedure GenerateEffectList(*Player.character_data)

  ClearList(EffectList())
  With EffectList()
 ;Sneaking
  If *Player\schleichen > 0
    AddElement(EffectList())
    \type = #EFFECT_TYPE_OTHER
    \sprite = #SPRITE_TILESET_NEGATIVE_EFFECTS;(#SPRITE_TILESET_SPELLS,#SPRITE_TILESET_NEGATIVE_EFFECTS,#SPRITE_TILESET_SKILLS
    \icon_number = 40
    \number = 0
    \name = GetString("MESSAGE_0078")
    \textcolor = RGB(150,150,150)
    \mouseovertext$ = GetString("MESSAGE_0150")
  EndIf
  
   If *Player\SkillsKnown[#SKILL_ZAUBERWEBEN]
    AddElement(EffectList())
    \type = #EFFECT_TYPE_SKILL
    \sprite = #SPRITE_TILESET_SKILLS;(#SPRITE_TILESET_SPELLS,#SPRITE_TILESET_NEGATIVE_EFFECTS,#SPRITE_TILESET_SKILLS
    \icon_number = 10
    \number = *Player\spellweaving
    \name = GetString(skills(#SKILL_ZAUBERWEBEN)\hash + "_name" )
    \textcolor = RGB(255,255,255)
    \mouseovertext$ = GetString(skills(#SKILL_ZAUBERWEBEN)\hash + "_text")
   EndIf

   If *Player\SkillsKnown[#SKILL_KAMPFTECHNIKEN]
    AddElement(EffectList())
    \type = #EFFECT_TYPE_SKILL
    \sprite = #SPRITE_TILESET_NEGATIVE_EFFECTS;(#SPRITE_TILESET_SPELLS,#SPRITE_TILESET_NEGATIVE_EFFECTS,#SPRITE_TILESET_SKILLS
    \icon_number = 43 + *Player\style
    \number = 0
    \name = GetString(skills(#SKILL_FIGHTSTYLE_NORMAL + *Player\style)\hash + "_name" )
    \textcolor = RGB(255,255,255)
    \mouseovertext$ = GetString(skills(#SKILL_FIGHTSTYLE_NORMAL + *Player\style)\hash + "_text")
   EndIf
   
  SortStructuredList(*Player\Enchantments(),#PB_Sort_Ascending,OffsetOf(ActiveEnchantment\Duration), TypeOf(ActiveEnchantment\Duration)) 
  ;Active enchantments
  ForEach *Player\Enchantments()
    Protected SpellID.w = *Player\Enchantments()\SpellID
    Protected Duration.w = *Player\Enchantments()\Duration
    AddElement(EffectList())
    \type = #EFFECT_TYPE_SPELL
    \sprite = #SPRITE_TILESET_SPELLS
    \icon_number = SpellID
    \number = Duration
    ;If Duration = #ENDLESS
      \name = GetString(spells(SpellID)\hash + "_name" )
    ;ElseIf Duration = #META_MAGIC
    ;  \name = spells(SpellID)\name[language] + " (1*)"
    ;Else
    ;  \name = spells(SpellID)\name[language] +" ("+Str(Duration)+")"
    ;EndIf
    \textcolor = RGB(255,255,1)
    \mouseovertext$ = GetString(spells(SpellID)\hash + "_text")
    If SpellID = #SPELL_SHIELD
      \mouseovertext$ = \mouseovertext$ + " " + GetString("MESSAGE_0878") + Str(*Player\Enchantments()\Power)
    EndIf
    \endable = #False
    If Duration <> 0 And *Player\Enchantments()\Source = 0
      \endable = #True
    EndIf
  Next
  
  ;show enchant creature spells for creature itself too (those are in active list of owner)
  Protected ench.w = 0

  If *Player\creature_typ > 0
    ench.w = get_enchant_creature()
  EndIf
  If ench > 0
    AddElement(EffectList())
    \type = #EFFECT_TYPE_SPELL
    \sprite = #SPRITE_TILESET_ENCHANTMENTS
    \icon_number = 10
    \number = 0
    Select ench
       Case 1
         \name = GetString(spells(#SPELL_ENHANCE_CREATURE_1)\hash + "_name" )
         \mouseovertext$ = GetString(spells(#SPELL_ENHANCE_CREATURE_1)\hash + "_text")
       Case 2
         \name = GetString(spells(#SPELL_ENHANCE_CREATURE_2)\hash + "_name" )
         \mouseovertext$ = GetString(spells(#SPELL_ENHANCE_CREATURE_2)\hash + "_text")
       Case 3
         \name = GetString(spells(#SPELL_ENHANCE_CREATURE_3)\hash + "_name" )
         \mouseovertext$ = GetString(spells(#SPELL_ENHANCE_CREATURE_3)\hash + "_text")
       Case 4
         \name = GetString(spells(#SPELL_ENHANCE_CREATURE_4)\hash + "_name" )
         \mouseovertext$ = GetString(spells(#SPELL_ENHANCE_CREATURE_4)\hash + "_text")
    EndSelect
    \textcolor = RGB(150,150,150)
  EndIf

  ; damaged weapon or armor ?
  Protected waffe_kaputt.b = 0
  Protected ruestung_kaputt.b = 0
  Protected i.w, unarmed.b = #True
  *Player\arrow_count = 0

  For i = 1 To *Player\MaxInventory 
    If Not *Player\inventory[i]
      Continue
    EndIf
    
    Protected ItemID.w = *Player\inventory[i]\ItemID
    If *Player\inventory[i]\Equipped
      If item(ItemID)\type = #ITEMTYPE_AMMUNITION ;also count number of arrows in selected stack
        *Player\arrow_count = *Player\inventory[i]\Amount
      ElseIf item(ItemID)\type = #ITEMTYPE_WEAPON
        unarmed = #False
      EndIf
      If *Player\inventory[i]\Durability < item(ItemID)\MaxDurability/2
        Select item(ItemID)\type
          Case #ITEMTYPE_WEAPON
            waffe_kaputt = 1
          Case #ITEMTYPE_HELMET,#ITEMTYPE_GLOVE,#ITEMTYPE_BOOTS,#ITEMTYPE_ARMOR,#ITEMTYPE_SHIELD,#ITEMTYPE_BELT,#ITEMTYPE_MASK
            ruestung_kaputt = 1
        EndSelect
      EndIf
    EndIf
  Next
  If waffe_kaputt > 0
    AddElement(EffectList())
    \type = #EFFECT_TYPE_OTHER
    \sprite = #SPRITE_TILESET_NEGATIVE_EFFECTS
    \icon_number = 0
    \number = 0
    \name = GetString("MESSAGE_0646")
    \textcolor = RGB(255,1,1)
    \mouseovertext$ = GetString("MESSAGE_0151")
  EndIf
  If ruestung_kaputt > 0
    AddElement(EffectList())
    \type = #EFFECT_TYPE_OTHER
    \sprite = #SPRITE_TILESET_NEGATIVE_EFFECTS
    \icon_number = 1
    \number = 0
    \name = GetString("MESSAGE_0647")
    \textcolor = RGB(255,1,1)
    \mouseovertext$ = GetString("MESSAGE_0152")
  EndIf
  
  If unarmed And (Not *Player\SkillsKnown[#SKILL_KEIN_ANGRIFF]) And (Not *Player\creature_typ)
    AddElement(EffectList())
    \type = #EFFECT_TYPE_OTHER
    \sprite = #SPRITE_TILESET_NEGATIVE_EFFECTS
    \icon_number = 55
    \number = 0
    \name = GetString("MESSAGE_no_weapon_name")
    \textcolor = RGB(255,1,1)
    If *Player\SkillsKnown[#SKILL_WAFFENLOSER_KAMPF]
      \mouseovertext$ = GetString("MESSAGE_no_weapon_text2")
    Else
      \mouseovertext$ = GetString("MESSAGE_no_weapon_text")
    EndIf
  EndIf
    
  
  ; Close to dying?
  If *Player\Lifepoints <= PlayerGetMaxLife(*Player)/6
    AddElement(EffectList())
    \type = #EFFECT_TYPE_OTHER
    \sprite = #SPRITE_TILESET_NEGATIVE_EFFECTS
    \icon_number = 2
    \number = 0
    \name = GetString("MESSAGE_0662")
    \textcolor = RGB(255,1,1)
    \mouseovertext$ = GetString("MESSAGE_0153")
  ElseIf *Player\Lifepoints <= PlayerGetMaxLife(*Player)/4 ;Or spieler(akt_spieler)\Lifepoints <= 5
    AddElement(EffectList())
    \type = #EFFECT_TYPE_OTHER
    \sprite = #SPRITE_TILESET_NEGATIVE_EFFECTS
    \icon_number = 2
    \number = 0
    \name = GetString("MESSAGE_0661")
    \textcolor = RGB(255,1,1)
    \mouseovertext$ = GetString("MESSAGE_0153")
  EndIf
  
  ;Drunk?
  If *Player\betrunken > 0
    AddElement(EffectList())
    \type = #EFFECT_TYPE_OTHER
    \sprite = #SPRITE_TILESET_NEGATIVE_EFFECTS
    \icon_number = 3
    \number = 0
    \name = GetString("MESSAGE_0699")
    \textcolor = RGB(1,255,1)
    \mouseovertext$ = GetString("MESSAGE_0199")
  EndIf
  
  ;Draw encumberance level
  Protected encumberanceLevel.w = PlayerGetEncumberance(*Player)
  If encumberanceLevel > 0
    AddElement(EffectList())
    \type = #EFFECT_TYPE_OTHER
    \sprite = #SPRITE_TILESET_NEGATIVE_EFFECTS
    \icon_number = 4
    \number = encumberanceLevel
    \name = GetString("MESSAGE_0086")
    \textcolor = RGB(255,1,1)
    \mouseovertext$ = GetString("MESSAGE_0218")
  EndIf
  
  If *Player\poison > 0
    AddElement(EffectList())
    \type = #EFFECT_TYPE_OTHER
    \sprite = #SPRITE_TILESET_NEGATIVE_EFFECTS
    \icon_number = 5
    \number = *Player\poison
    \name = GetString("MESSAGE_0645")
    \textcolor = RGB(1,255,1)
    \mouseovertext$ = GetString("MESSAGE_0219")
  EndIf

  If *Player\verhungern > 0
    AddElement(EffectList())
    \type = #EFFECT_TYPE_OTHER
    \sprite = #SPRITE_TILESET_NEGATIVE_EFFECTS
    \icon_number = 6
    \mouseovertext$ = GetString("MESSAGE_0220")

    Select *Player\verhungern
        
      ;hungry
      Case 1
        \number = #STARVING_2-*Player\hunger
        \name = GetString("MESSAGE_0097")
        \textcolor = RGB(1,1,255)
        
      ;very hungry
      Case 2
        \number = #STARVING_3-*Player\hunger
        \name = GetString("MESSAGE_0098")
        \textcolor = RGB(1,1,255)
        
      ;almost starving
      Case 3
        \number = #STARVING_4-*Player\hunger
        \name = GetString("MESSAGE_0751")
        \textcolor = RGB(200,128,1)
        
      ;starving
      Case 4  
        \number = #STARVING_5-*Player\hunger
        \name = GetString("MESSAGE_0099")
        \textcolor = RGB(255,1,1)
        
      ;starving II
      Case 5  
        \number = *Player\hunger-#STARVING_4
        \name = GetString("MESSAGE_0772")
        \textcolor = RGB(255,1,1)
        
    EndSelect
  EndIf
  
  If *Player\verdursten > 0
    AddElement(EffectList())
    \type = #EFFECT_TYPE_OTHER
    \sprite = #SPRITE_TILESET_NEGATIVE_EFFECTS
    If *Player\SkillsKnown[#SKILL_VAMPIRISM]
      \icon_number = 39
      \mouseovertext$ = GetString("MESSAGE_0235")
    Else
      \icon_number = 7
      \mouseovertext$ = GetString("MESSAGE_0234")
    EndIf

    If *Player\durst < #DEHYDRATION_1
      \number = #DEHYDRATION_1-*Player\durst
    EndIf
    If *Player\durst >= #DEHYDRATION_1 And *Player\durst < #DEHYDRATION_2
      \number = #DEHYDRATION_2-*Player\durst
    EndIf
    If *Player\durst >= #DEHYDRATION_2 And *Player\durst < #DEHYDRATION_3
      \number = #DEHYDRATION_3-*Player\durst
    EndIf
    If *Player\durst >= #DEHYDRATION_3 And *Player\durst < #DEHYDRATION_4
      \number = #DEHYDRATION_4-*Player\durst
    EndIf
    If *Player\durst >= #DEHYDRATION_4
      \number = *Player\durst-#DEHYDRATION_4
    EndIf
    Select *Player\verdursten
      Case 1
        \name = GetString("MESSAGE_0094")
        \textcolor = RGB(1,1,255)
      Case 2
        \name = GetString("MESSAGE_0095")
        \textcolor = RGB(200,128,1)
      Case 3
        \name = GetString("MESSAGE_0096")
        \textcolor = RGB(255,1,1)
      Case 4
        \name = GetString("MESSAGE_0773")
        \textcolor = RGB(255,1,1)
    EndSelect
  EndIf

  If *Player\krankheit > 0
    AddElement(EffectList())
    \type = #EFFECT_TYPE_OTHER
    \sprite = #SPRITE_TILESET_NEGATIVE_EFFECTS
    \icon_number = 8
    \number = *Player\krankheit
    \name = GetString("MESSAGE_0825")
    \textcolor = RGB(1,255,1)
    \mouseovertext$ = GetString("MESSAGE_0236")
  EndIf
  
  If PlayerGetInLevel(*Player)\Outdoor
    AddElement(EffectList())
    \type = #EFFECT_TYPE_OTHER
    \sprite = #SPRITE_TILESET_NEGATIVE_EFFECTS
    \icon_number = 38
    \number = 0
    \name = GetString("MESSAGE_0458")
    \textcolor = RGB(255,255,1)
    \mouseovertext$ = GetString("MESSAGE_0459")
  EndIf

  ;Display each active curse
  ForEach *Player\CurseList()
    Protected CurseID.w = *Player\CurseList()\CurseID  
    AddElement(EffectList())
    \type = #EFFECT_TYPE_CURSE
    \sprite = #SPRITE_TILESET_NEGATIVE_EFFECTS
    \icon_number = Curse(CurseID)\Icon
    \number = 0
    \name = GetString(Curse(CurseID)\hash+"_name")
    \textcolor = RGB(150,150,150)
    \mouseovertext$ = GetString(Curse(CurseID)\hash+"_text")
    If *Player\SkillsKnown[#SKILL_FAVOURED_OF_THE_GODS]
      \number = *Player\CurseList()\Duration
    EndIf
  Next

  If *Player\charge
    AddElement(EffectList())
    \type = #EFFECT_TYPE_OTHER
    \sprite = #SPRITE_TILESET_NEGATIVE_EFFECTS
    \icon_number = 42
    \number = *Player\charge_counter
    \name = GetString("SKILL_Charge_Attack_name")
    \textcolor = RGB(255,255,1)
    \mouseovertext$ = GetString("SKILL_Charge_Attack_text2")
  EndIf

  EndWith
  
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 1106
; FirstLine = 1073
; Folding = ----------
; EnableXP
; Vor und Nachteile durch Skills


Procedure InitializePlayer(*Player.character_data)
  Protected j.w, i.w
  Protected PotionID.w, MushroomID.w, ItemID.w, BookID.w
  Protected scroll_known.w
  Protected tmp_sav.w
  
  If *Player\creature_typ = 0
    j = #NR_OF_STARTINGSKILLS
    For i = 1 To #NR_OF_SKILLS
      If *Player\SkillsKnown[i]
        j = j - skills(i)\kosten
      EndIf
    Next i
    If j < 0 ;cheater detected
      file_integrity = #False ;disable highscore upload
    EndIf
  EndIf

  ;fill quick slots with available active skills
  DoSkillSelectionScreen(*Player)

  ;Identify all scrolls?
  If *Player\SkillsKnown[#SKILL_ARCANE_WRITINGS] Or *Player\SkillsKnown[#SKILL_SCROLLORE]
    scroll_known = #L_SCROLLNAME
  Else
    scroll_known = #False
  EndIf

  ;PrintN("Player:"+*Player\Name+" ListSize:"+str(ListSize(PlayerList()))+" scroll_known:"+str(scroll_known))
  
  ;set initial spell chance & scroll known status
  For i = 1 To #NR_OF_SPELLS
    If spells(i)\school = #school_bard
      *Player\SpellsKnown[i] = 100 | scroll_known    ;100% cast chance
    ElseIf spells(i)\school = -1
      *Player\SpellsKnown[i] = 0  ;special spells not from schools
    Else
      *Player\SpellsKnown[i] = 50  | scroll_known    ;50% cast chance
    EndIf
  Next

  If *Player\SkillsKnown[#SKILL_LEYKONTAKT]
    *Player\SpellsKnown[#SPELL_LEYLINES] = 100 ;100% cast chance
  EndIf

  If *Player\SkillsKnown[#SKILL_HEILKUNDE]
    *Player\SpellsKnown[#SPELL_FIRST_AID] = 100 ;100% cast chance
  EndIf

  If *Player\SkillsKnown[#SKILL_VAMPIRISM]
    *Player\SpellsKnown[#SPELL_BATSHAPE_VAMPIRE] = 100 ;100% cast chance
  EndIf
  
  ;PrintN("scroll, spellNr.:"+str(33)+" ID: "+Spells(33)\hash+" known:"+str(*Player\SpellsKnown[33]) )
  

  ; Default equipment
  If *Player\creature_typ = 0

  If Not *Player\SkillsKnown[#SKILL_ARM]
    AddBackpackItem(*Player,  SpawnItem(#OBJECT_FACKEL1, 5), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player,  SpawnItem(#OBJECT_BROT, 2), #ITEM_GET_SILENT )
    If *Player\SkillsKnown[#SKILL_VEGETARIAN];Vegetarians start with tofu
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_TOFU, 3), #ITEM_GET_SILENT )
    Else ;others get drumsticks
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_HUEHNCHEN, 3), #ITEM_GET_SILENT )
    EndIf
    AddBackpackItem(*Player,  SpawnItem(#OBJECT_WASSERSCHLAUCH), #ITEM_GET_SILENT )
    AddBackpackItem(*Player,  SpawnItem(#OBJECT_WASSERSCHLAUCH), #ITEM_GET_SILENT )
    
    ;Only equip our dagger if we dont know kung-fu
    If *Player\SkillsKnown[#SKILL_WAFFENLOSER_KAMPF] Or *Player\SkillsKnown[#SKILL_SCHWACHE_ARME]
      AddBackpackItem(*Player, SpawnItem(#OBJECT_DAGGER), #ITEM_GET_SILENT )
    Else
      AddBackpackItem(*Player, SpawnItem(#OBJECT_DAGGER), #ITEM_GET_SILENT , #GETITEM_EQUIP)
    EndIf
    
    ;Sling with 20 stones! Only if no Weak Fingers
    If Not *Player\SkillsKnown[#SKILL_CLUMSY]
      If *Player\SkillsKnown[#SKILL_BOGENSCHIESSEN]
        AddBackpackItem(*Player,  SpawnItem(#OBJECT_SCHLEUDER), #ITEM_GET_SILENT , #False )
        AddBackpackItem(*Player,  SpawnItem(#OBJECT_STEINE, 20), #ITEM_GET_SILENT , #False )
      Else
        AddBackpackItem(*Player,  SpawnItem(#OBJECT_SCHLEUDER), #ITEM_GET_SILENT , #GETITEM_EQUIP )
        AddBackpackItem(*Player,  SpawnItem(#OBJECT_STEINE, 20), #ITEM_GET_SILENT , #GETITEM_EQUIP )
      EndIf
    EndIf
    
    ;Spawn a strong healing potion
    For j = 0 To ArraySize(RandomPotionItems())
      PotionID = RandomPotionItems(j)\ItemID
      If item(PotionID)\attri1 = #SPELL_TRUE_HEALING
        i = AddBackpackItem(*Player, SpawnItem(PotionID,3), #ITEM_GET_SILENT )
        *Player\Inventory[i]\Identified = #True
        *Player\know_item[PotionID] = #True ;item is identified,so we learn to recognise
        Break
      EndIf
    Next
  Else
    ;Poverty players still get 2 candles to survive on
    AddBackpackItem(*Player,  SpawnItem(#OBJECT_CANDLE, 2), #ITEM_GET_SILENT)    
  EndIf
  
  ;testing items?
  CompilerIf #DEBUG_SWITCH_EXTRA_ITEMS 
    AddBackpackItem(*Player, SpawnItem(#OBJECT_UMHANG_GRAU), #ITEM_GET_SILENT )
    AddBackpackItem(*Player, SpawnItem(#OBJECT_ARCHMAGE_ROBE), #ITEM_GET_SILENT )
    AddBackpackItem(*Player, SpawnItem(#OBJECT_RING_KLEIN4), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_DIETRICHE), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_AMULETT5), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_ADVENTURER_HAT), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_BUCH), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_EDELSTEIN_SCHWARZ), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_KRISTALLKUGEL), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_RING3), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_KALLIGRAFIE_SET), #ITEM_GET_SILENT )
    AddBackpackItem(*Player, SpawnItem(#OBJECT_ANTIMAGIC_SPHERE), #ITEM_GET_SILENT )
    AddBackpackItem(*Player, SpawnItem(#OBJECT_CLOVER), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_ALPTRAEUME), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_MASK_PERCEPTION), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_MASK_VISION), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_MASK_PURIFY), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_MASK_STEEL), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_SLEEPING_POWDER), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_PRISM), #ITEM_GET_SILENT )
    AddBackpackItem(*Player, SpawnItem(#OBJECT_MUSIC_BOX), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_KETTE1), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_KETTE2), #ITEM_GET_SILENT )
    ;i = AddBackpackItem(*Player, SpawnItem(#OBJECT_SPITZHACKE), #ITEM_GET_SILENT )
    ;*Player\Inventory[i]\Durability = 1
    CompilerIf #DEBUG_SWITCH_TEST_BOOK
      i = AddBackpackItem(*Player, SpawnItem(#OBJECT_BOOK_01, 1, 1), #ITEM_GET_SILENT )
    CompilerEndIf
    ; *Player\Inventory[i]\Identified = #True
    
    ;Spawn 50 potion of the gods
    For j = 0 To ArraySize(RandomPotionItems())
      PotionID = RandomPotionItems(j)\ItemID
      If item(PotionID)\attri1 = #SPELL_DIVINITY
      ;If item(PotionID)\attri1 = #SPELL_DRAGONSHAPE
      ;If item(PotionID)\attri1 = #SPELL_HEROISM
        i = AddBackpackItem(*Player, SpawnItem(PotionID, 50, 1), #ITEM_GET_SILENT )
        *Player\Inventory[i]\Identified = #True
        *Player\know_item[PotionID] = #True ;item is identified,so we learn to recognise
        Break
      EndIf
    Next

    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_LICHT_HAMMER), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_EDELSTEIN_ROT), #ITEM_GET_SILENT )
    ;Protected *Item.item_type = SpawnItem(#OBJECT_DOOMBRINGER)
    ;AddBackpackItem(*Player, *Item , #ITEM_GET_SILENT )
    ;*Item\durability = 144
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_SCHRIFTROLLE, 10, #SPELL_CHAOS, 256 + 7), #ITEM_GET_SILENT )
    ;AddBackpackItem(*Player, SpawnItem(#OBJECT_SCHRIFTROLLE, 10, #SPELL_FLAMEBURST, 256 + 7), #ITEM_GET_SILENT )
  CompilerEndIf

  EndIf
  
  ;  Combat Training
  If *Player\SkillsKnown[#SKILL_COMBAT_TRAINING]
    *Player\Attack+3
  EndIf
  
  ; Constitution
  If *Player\SkillsKnown[#SKILL_CONSTITUTION]
    *Player\Lifepoints = *Player\Lifepoints + 9
    *Player\MaxLifepoints = *Player\MaxLifepoints + 9
    *Player\LifeGain = 4
    *Player\LifeLimit = *Player\LifeLimit + 50
  EndIf
  
  CompilerIf #DEBUG_SWITCH_EXTRA_HP
    *Player\Lifepoints = 150
    *Player\MaxLifepoints = 150
    *Player\LifeGain = 5
    *Player\LifeLimit = 200
  CompilerEndIf
  
  ; Strength
  If *Player\SkillsKnown[#SKILL_STRENGTH]
    *Player\Strength + 3
    *Player\StrengthLimit + 5
  EndIf
  
  ; Pathfinding
  If *Player\SkillsKnown[#SKILL_PATHFINDING]
    *Player\MaxSpeed + 2
  EndIf
  
  ;Mage Lord
  If *Player\SkillsKnown[#SKILL_ZAUBERFUERST]
    *Player\Power_score + 2
  EndIf

  ;Spell Weaving
   If *Player\SkillsKnown[#SKILL_ZAUBERWEBEN]
     *Player\spellweaving = 1
   EndIf
  
  ;Leader
  If *Player\SkillsKnown[#SKILL_ANFUEHRER]
    *Player\Attack + 2
  EndIf
  
  ; Dexterity
  If *Player\SkillsKnown[#SKILL_GEWANDTHEIT]
    *Player\Dexterity + 3
    *Player\DexterityLimit + 5
  EndIf
  
  ;Clumsy
  If *Player\SkillsKnown[#SKILL_CLUMSY]
    *Player\DexterityLimit - 5
  EndIf
  
  ; Indiana Jones
  If *Player\SkillsKnown[#SKILL_SCHATZJAEGER] And *Player\creature_typ = 0
    AddBackpackItem(*Player,  SpawnItem(#OBJECT_SCHAUFEL), #ITEM_GET_SILENT, #GETITEM_QUICKSLOT )
    If Not *Player\SkillsKnown[#SKILL_ARM]
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_GOLDENER_SCHLUESSEL,3), #ITEM_GET_SILENT )
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_WHIP), #ITEM_GET_SILENT , #GETITEM_EQUIP)
    EndIf
  EndIf
  
  ; Veteran
  If *Player\SkillsKnown[#SKILL_VETERAN]
    If *Player\creature_typ = 0
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_HELM1), #ITEM_GET_SILENT , #GETITEM_EQUIP)
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_LEDERRUESTUNG1), #ITEM_GET_SILENT , #GETITEM_EQUIP)
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_SCHILD1), #ITEM_GET_SILENT , #GETITEM_EQUIP)
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_MORNINGSTAR1), #ITEM_GET_SILENT , #GETITEM_EQUIP)
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_HANDSCHUHE1), #ITEM_GET_SILENT , #GETITEM_EQUIP)
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_STIEFEL1), #ITEM_GET_SILENT , #GETITEM_EQUIP)
    EndIf
    *Player\goblinlehre+2
    *Player\spinnenlehre+2
    *Player\untotenlehre+2
    *Player\pflanzenlehre+2
    *Player\tierkunde+2
    *Player\demonlore+2
    *Player\fallenlehre+2
    *Player\giftlehre+2
  EndIf
  
  ; Fletching
  If *Player\SkillsKnown[#SKILL_PFEILMACHER]
    AddBackpackItem(*Player,  SpawnItem(#OBJECT_PFEIL1,item(#OBJECT_PFEIL1)\attri1), #ITEM_GET_SILENT, #GETITEM_QUICKSLOT)
    AddBackpackItem(*Player,  SpawnItem(#OBJECT_PFEIL2,item(#OBJECT_PFEIL2)\attri1), #ITEM_GET_SILENT, #GETITEM_QUICKSLOT)
    AddBackpackItem(*Player,  SpawnItem(#OBJECT_PFEILE_SCHWARZ,item(#OBJECT_PFEILE_SCHWARZ)\attri1), #ITEM_GET_SILENT, #GETITEM_QUICKSLOT)
  EndIf
  
  ;Pack mule
  If *Player\SkillsKnown[#SKILL_PACK_MULE]
    *Player\MaxInventory = #BACKPACK_LIMIT - 2
  EndIf  
  
  ; Giftkenntnis
  If *Player\SkillsKnown[#SKILL_GIFTKENNTNIS]
    
    ;Increase poison lore by 2
    *Player\giftlehre + 2

    ;mark all poison mushrooms & potions as known items
    For j = 0 To ArraySize(RandomPotionItems())
      PotionID = RandomPotionItems(j)\ItemID
      If item(PotionID)\attri1 = #SPELL_WEAK_POISON Or item(PotionID)\attri1 = #SPELL_STRONG_POISON
         *Player\know_item[PotionID] = #True
      EndIf
    Next
    For j = 0 To ArraySize(RandomMushroomItems())
      MushroomID = RandomMushroomItems(j)\ItemID
      If item(MushroomID)\attri1 = #SPELL_WEAK_POISON Or item(MushroomID)\attri1 = #SPELL_STRONG_POISON
         *Player\know_item[MushroomID] = #True
      EndIf
    Next
    
    ;Spawn poison potions
    If *Player\creature_typ = 0
      For j = 0 To ArraySize(RandomPotionItems())
        PotionID = RandomPotionItems(j)\ItemID
        If item(PotionID)\attri1 = #SPELL_STRONG_POISON
          i = AddBackpackItem(*Player, SpawnItem(PotionID, 5), #ITEM_GET_SILENT )
          *Player\Inventory[i]\Identified = #True
          Break
        EndIf
      Next
    EndIf

  EndIf
  
  ;Drunken master
  If *Player\SkillsKnown[#SKILL_DRUNKEN_MASTER] And *Player\creature_typ = 0
    AddBackpackItem(*Player, SpawnItem(#OBJECT_BIER), #ITEM_GET_SILENT)
    AddBackpackItem(*Player, SpawnItem(#OBJECT_BRANDY), #ITEM_GET_SILENT)
    AddBackpackItem(*Player, SpawnItem(#OBJECT_WEIN), #ITEM_GET_SILENT)
    AddBackpackItem(*Player, SpawnItem(#OBJECT_CIDER), #ITEM_GET_SILENT)
    AddBackpackItem(*Player, SpawnItem(#OBJECT_MEAD), #ITEM_GET_SILENT)
  EndIf
  
  ; Bogenschiessen
  If *Player\SkillsKnown[#SKILL_BOGENSCHIESSEN] And *Player\creature_typ = 0
    AddBackpackItem(*Player,  SpawnItem(#OBJECT_BOGEN), #ITEM_GET_SILENT , #GETITEM_EQUIP)
    AddBackpackItem(*Player,  SpawnItem(#OBJECT_PFEIL,item(#OBJECT_PFEIL)\attri1), #ITEM_GET_SILENT , #GETITEM_QUICKSLOT | #GETITEM_EQUIP)
  EndIf
  
  ; Magielehre
  If *Player\SkillsKnown[#SKILL_MAGIELEHRE]
    *Player\circle+3
  EndIf
  CompilerIf #DEBUG_SWITCH_POWERMAGE
    If *Player\creature_typ = 0
      *Player\circle = 15
    EndIf
  CompilerEndIf
  
  ; Native Magie
  If *Player\SkillsKnown[#SKILL_NATIVE_MAGIE]
    *Player\circle + 1
;    *Player\Power_score + 1
  EndIf
  
  ; Power
  If *Player\SkillsKnown[#SKILL_ZAUBERMACHT]
    *Player\Power_score + 3
    *Player\PowerLimit + 5
    CompilerIf #DEBUG_SWITCH_POWERMAGE
      If *Player\creature_typ = 0
        ;*Player\Power_score + 10
        *Player\PowerLimit + 10
      EndIf
    CompilerEndIf
  EndIf
  
  ; Magieresistenz
  If *Player\SkillsKnown[#SKILL_MAGIERESISTENZ]
    *Player\magic_resistance+70
  EndIf
  If *Player\SkillsKnown[#SKILL_MAGIESCHWAECHE]
    *Player\magic_resistance = -100
  EndIf
  
  ; Giftresistenz
  If *Player\SkillsKnown[#SKILL_GIFTRESISTENZ]
    *Player\poison_resistance + 70
  EndIf
  If *Player\SkillsKnown[#SKILL_GIFTSCHWAECHE]
    *Player\poison_resistance = -100
  EndIf

  If *Player\SkillsKnown[#SKILL_RESIST_FIRE]
    *Player\fire_resistance + 50
  EndIf

  If *Player\SkillsKnown[#SKILL_RESIST_COLD]
    *Player\cold_resistance + 50
  EndIf

  If *Player\SkillsKnown[#SKILL_RESIST_LIGHTNING]
    *Player\lightning_resistance + 50
  EndIf

  ;Vampiric resistances
  If *Player\SkillsKnown[#SKILL_VAMPIRISM]
     *Player\poison_resistance + 30
     *Player\cold_resistance + 50
     *Player\fire_resistance -100
     AddBackpackItem(*Player,  SpawnItem(#OBJECT_BLOOD,3), #ITEM_GET_SILENT )
  EndIf
  
  ; Mana
  If *Player\SkillsKnown[#SKILL_MANA]
    *Player\Mana = 21
    *Player\MaxMana = 21
    *Player\ManaGain = 4
    *Player\ManaLimit = 200
  EndIf
  
  ; Natural Mana
  If *Player\SkillsKnown[#SKILL_NATURAL_MANA]
    *Player\Mana+2
    *Player\MaxMana+2
  EndIf
  
  CompilerIf #DEBUG_SWITCH_POWERMAGE
    If *Player\creature_typ = 0
      *Player\Mana = 120
      *Player\MaxMana = 120
      *Player\ManaGain = 40
    EndIf
  CompilerEndIf

  ;Herb Lore
  If *Player\SkillsKnown[#SKILL_KRAEUTERKUNDE]

   ;mark all mushrooms as known items
    For j = 0 To ArraySize( RandomMushroomItems() )
      *Player\know_item[RandomMushroomItems(j)\ItemID] = #True
    Next

    If *Player\creature_typ = 0
      
      ;Spawn 5 random mushrooms in our inventory
      For i = 1 To 5
        ItemID = GenerateRandomItem(#ITEMTYPE_MUSHROOM, #True, 1)
        AddBackpackItem(*Player,  SpawnItem(ItemID), #ITEM_GET_SILENT )
      Next
      
      ;Spawn 5 healing herbs as well
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_KRAEUTER,5), #ITEM_GET_SILENT )
    EndIf
  EndIf

 
  ;Alchemy
  If *Player\SkillsKnown[#SKILL_ALCHEMIE]
    
   ;mark all potions as known items
    For j = 0 To ArraySize(RandomPotionItems())
      PotionID = RandomPotionItems(j)\ItemID
      *Player\know_item[PotionID] = #True
    Next

    ;Generate 5 random mushrooms in our ivnentory
    If *Player\creature_typ = 0
      For i = 1 To 5
        ItemID = GenerateRandomItem(#ITEMTYPE_MUSHROOM, #True, 1)
        AddBackpackItem(*Player,  SpawnItem(ItemID), #ITEM_GET_SILENT )
      Next
    EndIf

  EndIf
  
  ; Thaumaturgie
  If *Player\SkillsKnown[#SKILL_THAUMATURGIE] And *Player\creature_typ = 0
    
    ;Add 5 random wands or gems to inventory
    For i = 1 To 5
      If MyRand(#CHANCE_COINTOSS,1)
        ItemID = GenerateRandomItem(#ITEMTYPE_BASTON, #True, #MAXLEVELS)
      Else
        ItemID = GenerateRandomItem(#ITEMTYPE_EMERALD, #True, #MAXLEVELS)
      EndIf
      AddBackpackItem(*Player,  SpawnItem(ItemID), #ITEM_GET_SILENT )
    Next
    
  EndIf
  
  ;Arcane writings
  If *Player\SkillsKnown[#SKILL_ARCANE_WRITINGS] And *Player\creature_typ = 0
    
    ;add 5 random scrolls
    For i = 1 To 5
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_SCHRIFTROLLE), #ITEM_GET_SILENT )
    Next
    
  EndIf
  
  ; Trap Lore
  If *Player\SkillsKnown[#SKILL_FALLENKUNDE]
    *Player\fallenlehre + 2
  EndIf
  
  ;Perception
  If *Player\SkillsKnown[#SKILL_WAHRNEHMUNG]
    *Player\Perception+3
    *Player\PerceptionLimit + 5
  EndIf

  ;short sighted
  If *Player\SkillsKnown[#SKILL_KURZSICHTIG]
    *Player\PerceptionLimit - 5
  EndIf
  
  ;Speed
  If *Player\SkillsKnown[#SKILL_SWIFT]
    *Player\Speed + 4
    *Player\MaxSpeed + 4
    *Player\SpeedLimit + 5
  EndIf
  
  ;Luck
  If *Player\SkillsKnown[#SKILL_GLUECK]
    *Player\luck_score+3
    *Player\LuckLimit + 5
  EndIf

  ; Spelunker
  If *Player\SkillsKnown[#SKILL_SPELUNKER]
    AddBackpackItem(*Player,  SpawnItem(#OBJECT_LAMPE1), #ITEM_GET_SILENT )
    AddBackpackItem(*Player,  SpawnItem(#OBJECT_OEL, 5), #ITEM_GET_SILENT )
    AddBackpackItem(*Player,  SpawnItem(#OBJECT_SEIL_MAGISCH), #ITEM_GET_SILENT, #GETITEM_QUICKSLOT )
    AddBackpackItem(*Player,  SpawnItem(#OBJECT_SPITZHACKE), #ITEM_GET_SILENT, #GETITEM_QUICKSLOT )
    AddBackpackItem(*Player,  SpawnItem(#OBJECT_SCHAUFEL), #ITEM_GET_SILENT, #GETITEM_QUICKSLOT )
  EndIf
  
  ; Heirloom
  If *Player\SkillsKnown[#SKILL_ERBSCHAFT] And *Player\creature_typ = 0
    i = Getbackpackspace(*Player)
    ; Goldsack
    *Player\Inventory[i] = SpawnItem(#OBJECT_BEUTEL)
    SetPlayerGold(*Player, 5000)
    
    CompilerIf #DEBUG_SWITCH_EXTRA_ITEMS
      SetPlayerGold(*Player, 40000)
    CompilerEndIf
  EndIf
  
  ;Creatures and Poverty gain no extra starting items
  If *Player\creature_typ = 0 ;And Not *Player\SkillsKnown[#SKILL_ARM] ;poverty now instead gives less gold
  
    ; Swordfighting
    If *Player\SkillsKnown[#SKILL_SCHWERTKAMPF] Or *Player\SkillsKnown[#SKILL_WEAPONS_GRANDMASTERY]
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_LONGSWORD, 1), #ITEM_GET_SILENT , #GETITEM_EQUIP)
    EndIf
    
    ; Axtkampf
    If *Player\SkillsKnown[#SKILL_AXTKAMPF] Or *Player\SkillsKnown[#SKILL_WEAPONS_GRANDMASTERY]
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_AXE3), #ITEM_GET_SILENT , #GETITEM_EQUIP)
    EndIf
    
    ; Speerkampf
    If *Player\SkillsKnown[#SKILL_SPEERKAMPF] Or *Player\SkillsKnown[#SKILL_WEAPONS_GRANDMASTERY]
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_SPEAR1), #ITEM_GET_SILENT , #GETITEM_EQUIP)
    EndIf
    
    ; Hammerkampf
    If *Player\SkillsKnown[#SKILL_HAMMERKAMPF] Or *Player\SkillsKnown[#SKILL_WEAPONS_GRANDMASTERY]
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_HAMMER), #ITEM_GET_SILENT , #GETITEM_EQUIP)
    EndIf
    
    ;Weapons Grandmastery gain Steel Sickle (exotic weapon)
    If *Player\SkillsKnown[#SKILL_WEAPONS_GRANDMASTERY]
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_SENSE2), #ITEM_GET_SILENT)
    EndIf
    
    ; Combat in armor gains a free platemail
    If *Player\SkillsKnown[#SKILL_KAMPF_IN_RUESTUNG]
      AddBackpackItem(*Player, SpawnItem(#OBJECT_PLATTENPANZER1), #ITEM_GET_SILENT , #GETITEM_EQUIP)
    EndIf
    
    ; Throwing weapons
    If *Player\SkillsKnown[#SKILL_WURFWAFFEN]
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_DAGGER, 5), #ITEM_GET_SILENT )
    EndIf
    
    ; Throwing weapons
    If *Player\SkillsKnown[#SKILL_SCHLEICHEN]
      AddBackpackItem(*Player, SpawnItem(#OBJECT_SLEEPING_POWDER,12), #ITEM_GET_SILENT )
    EndIf
    
    ; Survival Expert
    If *Player\SkillsKnown[#SKILL_UEBERLEBEN]
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_FALLENWERKZEUG), #ITEM_GET_SILENT, #GETITEM_QUICKSLOT )
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_ANGEL), #ITEM_GET_SILENT, #GETITEM_QUICKSLOT )
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_HUEHNCHEN), #ITEM_GET_SILENT )
      AddBackpackItem(*Player,  SpawnItem(#OBJECT_KRAEUTER, 5), #ITEM_GET_SILENT )
    EndIf
    
    ; Ring mastery
    If *Player\SkillsKnown[#SKILL_RINGMEISTERUNG]
      Select (MyRand(#CHANCE_TREASURE,11)+1)
        Case 1: ItemID = #OBJECT_RING2
        Case 2: ItemID = #OBJECT_RING_BLAU
        Case 3: ItemID = #OBJECT_RING_ROT
        Case 4: ItemID = #OBJECT_RING_GRUEN
        Case 5: ItemID = #OBJECT_RING1
        Case 6: ItemID = #OBJECT_TOTENKOPFRING
        Case 7: ItemID = #OBJECT_RING_KLEIN1
        Case 8: ItemID = #OBJECT_RING_KLEIN2
        Case 9: ItemID = #OBJECT_RING_KLEIN3
        Case 10: ItemID = #OBJECT_RING_KLEIN4
        Case 11: ItemID = #OBJECT_RING_KLEIN5
        Case 12: ItemID = #OBJECT_RING_KLEIN6
      EndSelect
      AddBackpackItem(*Player,  SpawnItem(ItemID), #ITEM_GET_SILENT , #GETITEM_EQUIP)
    EndIf
  
  EndIf
  
  
  ; Elven blood
  If *Player\SkillsKnown[#SKILL_ELFENBLUT]
    *Player\Attack = *Player\Attack + 1
    *Player\Strength = *Player\Strength + 1
    *Player\Dexterity = *Player\Dexterity + 1
    *Player\Perception = *Player\Perception + 1
    *Player\Luck_score = *Player\Luck_score + 1
    If Not *Player\SkillsKnown[#SKILL_NO_MAGIC]
      *Player\Power_score = *Player\Power_score + 1
    EndIf
    *Player\magic_resistance + 20
  EndIf
  
  ; Weak
  If *Player\SkillsKnown[#SKILL_SCHWACH]
    *Player\Lifepoints = 10
    *Player\MaxLifepoints = 10
    *Player\LifeGain = 2
    *Player\LifeLimit = 50
  EndIf
  
  ; Low Mana
  If *Player\SkillsKnown[#SKILL_GERINGES_MANA]
    *Player\Mana = 3
    *Player\MaxMana = 3
    *Player\ManaGain = 2
    *Player\ManaLimit = 50
  EndIf
  
  ;No magic means no mana or spellpower
  If *Player\SkillsKnown[#SKILL_NO_MAGIC]
    *Player\Mana = 0
    *Player\MaxMana = 0
    *Player\ManaLimit = 0
    *Player\ManaGain = 0
    *Player\Power_score = 0
  EndIf
  
  ;Unlucky
  If *Player\SkillsKnown[#SKILL_UNLUCKY]
    *Player\luck_score - 3
    *Player\LuckLimit - 10
  EndIf
  
  ;Vegetarians start with 1 block of tofu
  If *Player\SkillsKnown[#SKILL_VEGETARIAN]; And Not *Player\SkillsKnown[#SKILL_ARM]
    AddBackpackItem(*Player,  SpawnItem(#OBJECT_TOFU, 1), #ITEM_GET_SILENT )
  EndIf
  
  ; Free Magic ?
  tmp_sav = *Player\circle
  If *Player\SkillsKnown[#SKILL_FREIE_MAGIE]
    For i = 1 To tmp_sav
      *Player\circle = i
      SelectFreeMagic(*Player)
    Next
  EndIf
  
  ; inital help for single mages : one crysolit per pick invested in the way of magic
  ;If Not *Player\SkillsKnown[#SKILL_ARM]
    Protected crysolit.b = 0
    If Game\NrOfPlayers = 1
      For i = 1 To #NR_OF_SKILLS
        If *Player\SkillsKnown[i] And (skills(i)\gruppe = #SKILLTYPE_WAY_OF_MAGIC Or i = #SKILL_GOTT_DES_TODES Or i = #SKILL_GOETTIN_DER_WEISHEIT Or i = #SKILL_NATIVE_MAGIE)
          crysolit + skills(i)\kosten
        EndIf
      Next
      If crysolit > 0
        AddBackpackItem(*Player,  SpawnItem(#OBJECT_CRYSOLIT, crysolit), #ITEM_GET_SILENT )
      EndIf
    EndIf
  ;EndIf
  
  ;Cartography
  If *Player\SkillsKnown[#SKILL_KARTOGRAPHIE]
     *Player\MapMode = 2
  Else
     *Player\MapMode = 0
  EndIf
   
  ;Calculate max life and speed, do last so all skills are properly applied!
  *Player\speed = PlayerGetMaxSpeed(*Player)
  *Player\Lifepoints = PlayerGetMaxLife(*Player)
  *Player\Mana = PlayerGetMaxMana(*Player)
  *Player\inv_pos = 1

  GenerateStatchecksum(*Player, #True)
  UpdateQuickbarSpells(*Player) ;for fighting styles


EndProcedure

; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 550
; FirstLine = 518
; Folding = --
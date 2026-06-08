;
; ------------------------------------------------------------
;
;   init_items.pbi
;   Contains data for initializing all items that are used
;   throughout the game
;
; ------------------------------------------------------------
; 
;qualitaet: 0: keine, 1: hat Wert 1-3, 2: item hat Ladungen Anzahl = attri1, 3: hat Wert:2,4,6

Procedure InitializeMushrooms()
  Protected Dim MushroomTypes.w(19)
  Protected MushroomID.w
  
  ;All mushroom effects
  MushroomTypes(0) = #SPELL_HEAL
  MushroomTypes(1) = #SPELL_MANA
  MushroomTypes(2) = #SPELL_WEAK_POISON
  MushroomTypes(3) = #SPELL_STRONG_POISON
  MushroomTypes(4) = #SPELL_PARALYSIS
  MushroomTypes(5) = #SPELL_WEAKNESS
  MushroomTypes(6) = #SPELL_EARTHEN_STRENGTH
  MushroomTypes(7) = #SPELL_GREATER_MANA  
  MushroomTypes(8) = #SPELL_GAIN_LIFE
  MushroomTypes(9) = #SPELL_LOSE_LIFE
  MushroomTypes(10) = #SPELL_GAIN_MANA
  MushroomTypes(11) = #SPELL_LOSE_MANA
  MushroomTypes(12) = #SPELL_GAIN_MAGIC_RESIST
  MushroomTypes(13) = #SPELL_GAIN_POISON_RESIST
  MushroomTypes(14) = #SPELL_LOSE_MAGIC_RESIST
  MushroomTypes(15) = #SPELL_LOSE_POISON_RESIST
  MushroomTypes(16) = 0 ;useless, but still works as food  
  MushroomTypes(17) = #SPELL_WEAK_POISON ;more than 1 poison 'shroom :)
  MushroomTypes(18) = #SPELL_STRONG_POISON
  MushroomTypes(19) = 0 ;useless, but still works as food  (2nd simply edible 'shroom)

  ;Make sure it fits
  If ArraySize(MushroomTypes()) > ArraySize(RandomMushroomItems())
    LOG_ERROR("There are more mushroom effects than there are mushrooms available!")
    ProcedureReturn
  EndIf
  
  ;Randomize the mushrooms
  RandomizeArray( MushroomTypes() )
  
  ;Apply potion effects
  For MushroomID = 0 To ArraySize(MushroomTypes())
    item( RandomMushroomItems(MushroomID)\ItemID )\attri1 = MushroomTypes(MushroomID)
  Next MushroomID
EndProcedure

; -------------------------------------------------------------------------------------------------------------------

Procedure InitializePotions()
  Protected Dim PotionTypes.w(40)
  Protected PotionID.w
  
  ;All potion effects
  PotionTypes(0) = #SPELL_HEAL
  PotionTypes(1) = #SPELL_SHIELD
  PotionTypes(2) = #SPELL_LIFEBOND
  PotionTypes(2) = #SPELL_SELF_HYPNOSIS
  PotionTypes(3) = #SPELL_POWER_STRIKE
  PotionTypes(4) = #SPELL_ICESHIELD
  PotionTypes(5) = #SPELL_FIRESHIELD
  PotionTypes(6) = #SPELL_INVISIBILITY
  PotionTypes(7) = #SPELL_MIGHT
  PotionTypes(8) = #SPELL_REGENERATION
  PotionTypes(9) = #SPELL_POISON_PROTECTION
  PotionTypes(10) = #SPELL_SENSE_TRAPS
  PotionTypes(11) = #SPELL_BREATH_OF_WINTER
  PotionTypes(12) = #SPELL_FIREAURA
  PotionTypes(13) = #SPELL_BATSHAPE
  PotionTypes(14) = #SPELL_WOLFSHAPE
  PotionTypes(15) = #SPELL_BIRDSHAPE
  PotionTypes(16) = #SPELL_DRAGONSHAPE
  PotionTypes(17) = #SPELL_WALK_ON_WATER
  PotionTypes(18) = #SPELL_INVULNERABILITY
  PotionTypes(19) = #SPELL_WARD_AGAINST_MAGIC
  PotionTypes(20) = #SPELL_WARD_AGAINST_MISSILES
  PotionTypes(21) = #SPELL_WITCH_SIGHT
  PotionTypes(22) = #SPELL_VIEW_INVISIBLE
  PotionTypes(23) = #SPELL_CURE_POISON
  PotionTypes(24) = #SPELL_FLY
  PotionTypes(25) = #SPELL_ILLUSION
  PotionTypes(26) = #SPELL_HASTE
  PotionTypes(27) = #SPELL_TRUE_HEALING
  PotionTypes(28) = #SPELL_HEROISM
  PotionTypes(29) = #SPELL_DIVINITY
  PotionTypes(30) = #SPELL_PARALYSIS
  PotionTypes(31) = #SPELL_WEAKNESS
  PotionTypes(32) = #SPELL_WEAK_POISON
  PotionTypes(33) = #SPELL_STRONG_POISON
  PotionTypes(34) = #SPELL_MANA
  PotionTypes(35) = #SPELL_GREATER_MANA
  PotionTypes(36) = #SPELL_MANA_VOID
  PotionTypes(37) = #SPELL_PROTECTION_PETRIFY
  PotionTypes(38) = #SPELL_PROTECTION_LIGHTNING
  PotionTypes(39) = #SPELL_STONESKIN
  PotionTypes(40) = 0 ;useless, still quenches thirst
  
  ;Make sure it fits
  If ArraySize(PotionTypes()) > ArraySize(RandomPotionItems())
    LOG_ERROR("There are more potion effects than there are potions available!")
    ProcedureReturn
  EndIf
  
  ;Randomize the potions
  RandomizeArray( PotionTypes() )

  ;sort array to have it ordered by itemID
  SortStructuredArray(RandomPotionItems(), #PB_Sort_Ascending, OffsetOf(RandomItemStruct\ItemID), #PB_Word)

  
  ;Apply potion effects
  For PotionID = 0 To ArraySize(PotionTypes())
    item( RandomPotionItems(PotionID)\ItemID )\attri1 = PotionTypes(PotionID)
    item( RandomPotionItems(PotionID)\ItemID )\BaseValue = 15 + spells(PotionTypes(PotionID))\level * 5
    If PotionTypes(PotionID) = #SPELL_HEROISM
      RandomPotionItems(PotionID)\MinLevel = 5
      item( RandomPotionItems(PotionID)\ItemID )\MinLevel = 5
    ElseIf PotionTypes(PotionID) = #SPELL_DIVINITY
      RandomPotionItems(PotionID)\MinLevel = 10
      item( RandomPotionItems(PotionID)\ItemID )\MinLevel = 10
    Else
      RandomPotionItems(PotionID)\MinLevel = 1
      item( RandomPotionItems(PotionID)\ItemID )\MinLevel = 1
    EndIf
  Next PotionID
  ;re-sort array to have it ordered by level
  SortStructuredArray(RandomPotionItems(), #PB_Sort_Ascending, OffsetOf(RandomItemStruct\MinLevel), #PB_Word)

EndProcedure

; -------------------------------------------------------------------------------------------------------------------
;Resets items and does also initializes the random treasure tables
Procedure InitializeItems()
  LoadingScreen("Initializing items...")
  
  Protected i.w, ItemID.w
  
  ;Fast way to reset every value to 0
  Dim item.ItemStructure(#NR_OF_ITEMS)

; -------------------------------------------------------------------------------------------------------------------
item(0)\hash = "ITEM_NULL_item"

;- WEAPONS: Daggers
; DOLCH
item(#OBJECT_DAGGER)\hash = "ITEM_Dagger"
item(#OBJECT_DAGGER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_DAGGER)\use_type = #USE_EQUIP
item(#OBJECT_DAGGER)\klasse = #CLASS_DAGGER
item(#OBJECT_DAGGER)\BaseValue = 5
item(#OBJECT_DAGGER)\weight = 500
item(#OBJECT_DAGGER)\attri1 = 0 ; attack bonus
item(#OBJECT_DAGGER)\attri2 = 1 ; damage
item(#OBJECT_DAGGER)\attri3 = 5 ; critical
item(#OBJECT_DAGGER)\attri4 = 1 ; 1 or 2 handed
item(#OBJECT_DAGGER)\MinLevel = 1
item(#OBJECT_DAGGER)\MaxDurability = 120
item(#OBJECT_DAGGER)\Stackable = #True

item(#OBJECT_DAGGER2)\hash = "ITEM_Dagger_Saw"
item(#OBJECT_DAGGER2)\type = #ITEMTYPE_WEAPON
item(#OBJECT_DAGGER2)\use_type = #USE_EQUIP
item(#OBJECT_DAGGER2)\klasse = #CLASS_DAGGER
item(#OBJECT_DAGGER2)\BaseValue = 8
item(#OBJECT_DAGGER2)\weight = 500
item(#OBJECT_DAGGER2)\attri1 = 0 ; attack bonus
item(#OBJECT_DAGGER2)\attri2 = 4 ; damage
item(#OBJECT_DAGGER2)\attri3 = 6 ; critical
item(#OBJECT_DAGGER2)\attri4 = 1 ; hands
item(#OBJECT_DAGGER2)\MinLevel = 7
item(#OBJECT_DAGGER2)\MaxDurability = 130

item(#OBJECT_DAGGER3)\hash = "ITEM_Long_Dagger"
item(#OBJECT_DAGGER3)\type = #ITEMTYPE_WEAPON
item(#OBJECT_DAGGER3)\use_type = #USE_EQUIP
item(#OBJECT_DAGGER3)\klasse = #CLASS_DAGGER
item(#OBJECT_DAGGER3)\BaseValue = 10
item(#OBJECT_DAGGER3)\weight = 600
item(#OBJECT_DAGGER3)\attri1 = 0 ; attack bonus
item(#OBJECT_DAGGER3)\attri2 = 7 ; damage
item(#OBJECT_DAGGER3)\attri3 = 7 ; critical
item(#OBJECT_DAGGER3)\attri4 = 1 ; hands
item(#OBJECT_DAGGER3)\MinLevel = 14
item(#OBJECT_DAGGER3)\MaxDurability = 140

item(#OBJECT_DAGGER4)\hash = "ITEM_Battle_Dagger"
item(#OBJECT_DAGGER4)\type = #ITEMTYPE_WEAPON
item(#OBJECT_DAGGER4)\use_type = #USE_EQUIP
item(#OBJECT_DAGGER4)\klasse = #CLASS_DAGGER
item(#OBJECT_DAGGER4)\BaseValue = 12
item(#OBJECT_DAGGER4)\weight = 600
item(#OBJECT_DAGGER4)\attri1 = 0 ; attack bonus
item(#OBJECT_DAGGER4)\attri2 = 10 ; damage
item(#OBJECT_DAGGER4)\attri3 = 12 ; critical
item(#OBJECT_DAGGER4)\attri4 = 1 ; hands
item(#OBJECT_DAGGER4)\MinLevel = 21
item(#OBJECT_DAGGER4)\MaxDurability = 170

item(#OBJECT_DAGGER5)\hash = "ITEM_Serpent_Dagger"
item(#OBJECT_DAGGER5)\type = #ITEMTYPE_WEAPON
item(#OBJECT_DAGGER5)\use_type = #USE_EQUIP
item(#OBJECT_DAGGER5)\klasse = #CLASS_DAGGER
item(#OBJECT_DAGGER5)\BaseValue = 14
item(#OBJECT_DAGGER5)\weight = 600
item(#OBJECT_DAGGER5)\attri1 = 0 ; attack bonus
item(#OBJECT_DAGGER5)\attri2 = 13 ; damage
item(#OBJECT_DAGGER5)\attri3 = 19 ; critical
item(#OBJECT_DAGGER5)\attri4 = 1 ; hands
item(#OBJECT_DAGGER5)\MinLevel = 28
item(#OBJECT_DAGGER5)\MaxDurability = 140

;- WEAPONS: Shortblade
item(#OBJECT_KURZSCHWERT)\hash = "ITEM_Shortsword"
item(#OBJECT_KURZSCHWERT)\type = #ITEMTYPE_WEAPON
item(#OBJECT_KURZSCHWERT)\use_type = #USE_EQUIP
item(#OBJECT_KURZSCHWERT)\klasse = #CLASS_SHORTBLADE
item(#OBJECT_KURZSCHWERT)\BaseValue = 30
item(#OBJECT_KURZSCHWERT)\weight = 3500
item(#OBJECT_KURZSCHWERT)\attri1 = 1 ; attack bonus
item(#OBJECT_KURZSCHWERT)\attri2 = 4 ; damage
item(#OBJECT_KURZSCHWERT)\attri3 = 5 ; critical
item(#OBJECT_KURZSCHWERT)\attri4 = 1 ; hands
item(#OBJECT_KURZSCHWERT)\MinLevel = 3
item(#OBJECT_KURZSCHWERT)\MaxDurability = 170

item(#OBJECT_ZAUBERDEGEN)\hash = "ITEM_Magical_Rapier"
item(#OBJECT_ZAUBERDEGEN)\type = #ITEMTYPE_WEAPON
item(#OBJECT_ZAUBERDEGEN)\use_type = #USE_EQUIP
item(#OBJECT_ZAUBERDEGEN)\klasse = #CLASS_SHORTBLADE
item(#OBJECT_ZAUBERDEGEN)\BaseValue = 150
item(#OBJECT_ZAUBERDEGEN)\weight = 1300
item(#OBJECT_ZAUBERDEGEN)\magisch = #True
item(#OBJECT_ZAUBERDEGEN)\attri1 = 2 ; attack bonus
item(#OBJECT_ZAUBERDEGEN)\attri2 = 5 ; damage
item(#OBJECT_ZAUBERDEGEN)\attri3 = 7 ; critical
item(#OBJECT_ZAUBERDEGEN)\attri4 = 1 ; hands
item(#OBJECT_ZAUBERDEGEN)\MinLevel = 5
item(#OBJECT_ZAUBERDEGEN)\BaseEnchantments = #ENCHANT_MAGIC
item(#OBJECT_ZAUBERDEGEN)\MaxDurability = 180

item(#OBJECT_FLORETTE)\hash = "ITEM_Florett"
item(#OBJECT_FLORETTE)\type = #ITEMTYPE_WEAPON
item(#OBJECT_FLORETTE)\use_type = #USE_EQUIP
item(#OBJECT_FLORETTE)\klasse = #CLASS_SHORTBLADE
item(#OBJECT_FLORETTE)\BaseValue = 18
item(#OBJECT_FLORETTE)\weight = 900
item(#OBJECT_FLORETTE)\attri1 = 1 ; attack bonus
item(#OBJECT_FLORETTE)\attri2 = 10 ; damage
item(#OBJECT_FLORETTE)\attri3 = 8 ; critical
item(#OBJECT_FLORETTE)\attri4 = 1 ; hands
item(#OBJECT_FLORETTE)\MinLevel = 17
item(#OBJECT_FLORETTE)\MaxDurability = 140

item(#OBJECT_DEGEN)\hash = "ITEM_Rapier"
item(#OBJECT_DEGEN)\type = #ITEMTYPE_WEAPON
item(#OBJECT_DEGEN)\use_type = #USE_EQUIP
item(#OBJECT_DEGEN)\klasse = #CLASS_SHORTBLADE
item(#OBJECT_DEGEN)\BaseValue = 15
item(#OBJECT_DEGEN)\weight = 1300
item(#OBJECT_DEGEN)\attri1 = 1 ; attack bonus
item(#OBJECT_DEGEN)\attri2 = 17 ; damage
item(#OBJECT_DEGEN)\attri3 = 6 ; critical
item(#OBJECT_DEGEN)\attri4 = 1 ; hands
item(#OBJECT_DEGEN)\MinLevel = 33
item(#OBJECT_DEGEN)\MaxDurability = 150

item(#OBJECT_FALCHION2)\hash = "ITEM_Great_Falchion"
item(#OBJECT_FALCHION2)\type = #ITEMTYPE_WEAPON
item(#OBJECT_FALCHION2)\use_type = #USE_EQUIP
item(#OBJECT_FALCHION2)\klasse = #CLASS_SHORTBLADE
item(#OBJECT_FALCHION2)\BaseValue = 60
item(#OBJECT_FALCHION2)\weight = 3800
item(#OBJECT_FALCHION2)\attri1 = 1 ; attack bonus
item(#OBJECT_FALCHION2)\attri2 = 28 ; damage
item(#OBJECT_FALCHION2)\attri3 = 15 ; critical
item(#OBJECT_FALCHION2)\attri4 = 1 ; hands
item(#OBJECT_FALCHION2)\MinLevel = 57
item(#OBJECT_FALCHION2)\MaxDurability = 260

;- WEAPONS: Longblade
; LANGSCHWERT
item(#OBJECT_LONGSWORD)\hash = "ITEM_Longsword"
item(#OBJECT_LONGSWORD)\type = #ITEMTYPE_WEAPON
item(#OBJECT_LONGSWORD)\use_type = #USE_EQUIP
item(#OBJECT_LONGSWORD)\klasse = #CLASS_LONGBLADE
item(#OBJECT_LONGSWORD)\BaseValue = 40
item(#OBJECT_LONGSWORD)\weight = 5000
item(#OBJECT_LONGSWORD)\attri1 = 1 ; attack bonus
item(#OBJECT_LONGSWORD)\attri2 = 4 ; damage
item(#OBJECT_LONGSWORD)\attri3 = 5 ; critical
item(#OBJECT_LONGSWORD)\attri4 = 1 ; hands
item(#OBJECT_LONGSWORD)\MinLevel = 4
item(#OBJECT_LONGSWORD)\MaxDurability = 240

item(#OBJECT_BREITSCHWERT)\hash = "ITEM_Broadsword"
item(#OBJECT_BREITSCHWERT)\type = #ITEMTYPE_WEAPON
item(#OBJECT_BREITSCHWERT)\use_type = #USE_EQUIP
item(#OBJECT_BREITSCHWERT)\klasse = #CLASS_LONGBLADE
item(#OBJECT_BREITSCHWERT)\BaseValue = 50
item(#OBJECT_BREITSCHWERT)\weight = 5500
item(#OBJECT_BREITSCHWERT)\attri1 = 1 ; attack bonus
item(#OBJECT_BREITSCHWERT)\attri2 = 5 ; damage
item(#OBJECT_BREITSCHWERT)\attri3 = 0 ; critical
item(#OBJECT_BREITSCHWERT)\attri4 = 1 ; hands
item(#OBJECT_BREITSCHWERT)\MinLevel = 6
item(#OBJECT_BREITSCHWERT)\MaxDurability = 250

item(#OBJECT_ZWEIHAENDER)\hash = "ITEM_Two-Handed_Sword"
item(#OBJECT_ZWEIHAENDER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_ZWEIHAENDER)\use_type = #USE_EQUIP
item(#OBJECT_ZWEIHAENDER)\klasse = #CLASS_LONGBLADE
item(#OBJECT_ZWEIHAENDER)\BaseValue = 80
item(#OBJECT_ZWEIHAENDER)\weight = 6200
item(#OBJECT_ZWEIHAENDER)\attri1 = 2 ; attack bonus
item(#OBJECT_ZWEIHAENDER)\attri2 = 8 ; damage
item(#OBJECT_ZWEIHAENDER)\attri3 = 5 ; critical
item(#OBJECT_ZWEIHAENDER)\attri4 = 2 ; hands
item(#OBJECT_ZWEIHAENDER)\MinLevel = 7
item(#OBJECT_ZWEIHAENDER)\MaxDurability = 290

item(#OBJECT_ZAUBERSCHWERT1)\hash = "ITEM_Sword_of_the_Last_Knight"
item(#OBJECT_ZAUBERSCHWERT1)\type = #ITEMTYPE_WEAPON
item(#OBJECT_ZAUBERSCHWERT1)\use_type = #USE_EQUIP
item(#OBJECT_ZAUBERSCHWERT1)\klasse = #CLASS_LONGBLADE
item(#OBJECT_ZAUBERSCHWERT1)\BaseValue = 240
item(#OBJECT_ZAUBERSCHWERT1)\weight = 5000
item(#OBJECT_ZAUBERSCHWERT1)\magisch = 1
item(#OBJECT_ZAUBERSCHWERT1)\attri1 = 2 ; attack bonus
item(#OBJECT_ZAUBERSCHWERT1)\attri2 = 6 ; damage
item(#OBJECT_ZAUBERSCHWERT1)\attri3 = 10 ; critical
item(#OBJECT_ZAUBERSCHWERT1)\attri4 = 1 ; hands
item(#OBJECT_ZAUBERSCHWERT1)\MinLevel = 8
item(#OBJECT_ZAUBERSCHWERT1)\BaseEnchantments = #ENCHANT_MAGIC
item(#OBJECT_ZAUBERSCHWERT1)\MaxDurability = 240

item(#OBJECT_FALCHION)\hash = "ITEM_Falchion"
item(#OBJECT_FALCHION)\type = #ITEMTYPE_WEAPON
item(#OBJECT_FALCHION)\use_type = #USE_EQUIP
item(#OBJECT_FALCHION)\klasse = #CLASS_LONGBLADE
item(#OBJECT_FALCHION)\BaseValue = 50
item(#OBJECT_FALCHION)\weight = 3200
item(#OBJECT_FALCHION)\attri1 = 1 ; attack bonus
item(#OBJECT_FALCHION)\attri2 = 8 ; damage
item(#OBJECT_FALCHION)\attri3 = 10 ; critical
item(#OBJECT_FALCHION)\attri4 = 1 ; hands
item(#OBJECT_FALCHION)\MinLevel = 11
item(#OBJECT_FALCHION)\MaxDurability = 240

item(#OBJECT_FLAMMENSCHWERT)\hash = "ITEM_Flaming_Sword"
item(#OBJECT_FLAMMENSCHWERT)\type = #ITEMTYPE_WEAPON
item(#OBJECT_FLAMMENSCHWERT)\use_type = #USE_EQUIP
item(#OBJECT_FLAMMENSCHWERT)\klasse = #CLASS_LONGBLADE
item(#OBJECT_FLAMMENSCHWERT)\BaseValue = 600
item(#OBJECT_FLAMMENSCHWERT)\weight = 5000
item(#OBJECT_FLAMMENSCHWERT)\magisch = 1
item(#OBJECT_FLAMMENSCHWERT)\attri1 = 2 ; attack bonus
item(#OBJECT_FLAMMENSCHWERT)\attri2 = 10 ; damage
item(#OBJECT_FLAMMENSCHWERT)\attri3 = 7 ; critical
item(#OBJECT_FLAMMENSCHWERT)\attri4 = 1 ; hands
item(#OBJECT_FLAMMENSCHWERT)\MinLevel = 15
item(#OBJECT_FLAMMENSCHWERT)\BaseEnchantments = #ENCHANT_FLAMEAURA | #ENCHANT_MAGIC | #ENCHANT_FIRE
item(#OBJECT_FLAMMENSCHWERT)\MaxDurability = 240

item(#OBJECT_BREITSCHWERT2)\hash = "ITEM_Giant_Broadsword"
item(#OBJECT_BREITSCHWERT2)\type = #ITEMTYPE_WEAPON
item(#OBJECT_BREITSCHWERT2)\use_type = #USE_EQUIP
item(#OBJECT_BREITSCHWERT2)\klasse = #CLASS_LONGBLADE
item(#OBJECT_BREITSCHWERT2)\BaseValue = 60
item(#OBJECT_BREITSCHWERT2)\weight = 5700
item(#OBJECT_BREITSCHWERT2)\attri1 = 1 ; attack bonus
item(#OBJECT_BREITSCHWERT2)\attri2 = 11 ; damage
item(#OBJECT_BREITSCHWERT2)\attri3 = 5 ; critical
item(#OBJECT_BREITSCHWERT2)\attri4 = 1 ; hands
item(#OBJECT_BREITSCHWERT2)\MinLevel = 17
item(#OBJECT_BREITSCHWERT2)\MaxDurability = 280

; ZWEIHAENDER
item(#OBJECT_BASTARD_SWORD)\hash = "ITEM_Bastard_Sword_(2H)"
item(#OBJECT_BASTARD_SWORD)\type = #ITEMTYPE_WEAPON
item(#OBJECT_BASTARD_SWORD)\use_type = #USE_EQUIP
item(#OBJECT_BASTARD_SWORD)\klasse = #CLASS_LONGBLADE
item(#OBJECT_BASTARD_SWORD)\BaseValue = 50
item(#OBJECT_BASTARD_SWORD)\weight = 6000
item(#OBJECT_BASTARD_SWORD)\attri1 = 0 ; attack bonus
item(#OBJECT_BASTARD_SWORD)\attri2 = 17 ; damage
item(#OBJECT_BASTARD_SWORD)\attri3 = 5 ; critical
item(#OBJECT_BASTARD_SWORD)\attri4 = 2 ; hands
item(#OBJECT_BASTARD_SWORD)\MinLevel = 24
item(#OBJECT_BASTARD_SWORD)\MaxDurability = 320

item(#OBJECT_EISSCHWERT)\hash = "ITEM_Ice_Sword"
item(#OBJECT_EISSCHWERT)\type = #ITEMTYPE_WEAPON
item(#OBJECT_EISSCHWERT)\use_type = #USE_EQUIP
item(#OBJECT_EISSCHWERT)\klasse = #CLASS_LONGBLADE
item(#OBJECT_EISSCHWERT)\BaseValue = 600
item(#OBJECT_EISSCHWERT)\weight = 5000
item(#OBJECT_EISSCHWERT)\magisch = 1
item(#OBJECT_EISSCHWERT)\attri1 = 2 ; attack bonus
item(#OBJECT_EISSCHWERT)\attri2 = 17 ; damage
item(#OBJECT_EISSCHWERT)\attri3 = 7 ; critical
item(#OBJECT_EISSCHWERT)\attri4 = 1 ; hands
item(#OBJECT_EISSCHWERT)\MinLevel = 30
item(#OBJECT_EISSCHWERT)\BaseEnchantments = #ENCHANT_FROSTAURA | #ENCHANT_MAGIC | #ENCHANT_COLD
item(#OBJECT_EISSCHWERT)\MaxDurability = 240

item(#OBJECT_ZAUBERSCHWERT3)\hash = "ITEM_Dragonslayer_(+7_Att/Dam)"
item(#OBJECT_ZAUBERSCHWERT3)\type = #ITEMTYPE_WEAPON
item(#OBJECT_ZAUBERSCHWERT3)\use_type = #USE_EQUIP
item(#OBJECT_ZAUBERSCHWERT3)\klasse = #CLASS_LONGBLADE
item(#OBJECT_ZAUBERSCHWERT3)\BaseValue = 150
item(#OBJECT_ZAUBERSCHWERT3)\weight = 5100
item(#OBJECT_ZAUBERSCHWERT3)\magisch = 1
item(#OBJECT_ZAUBERSCHWERT3)\attri1 = 1 ; attack bonus
item(#OBJECT_ZAUBERSCHWERT3)\attri2 = 23 ; damage
item(#OBJECT_ZAUBERSCHWERT3)\attri3 = 8 ; critical
item(#OBJECT_ZAUBERSCHWERT3)\attri4 = 1 ; hands
item(#OBJECT_ZAUBERSCHWERT3)\MinLevel = 40
item(#OBJECT_ZAUBERSCHWERT3)\BaseEnchantments = #ENCHANT_MAGIC | #ENCHANT_DRAGONSLAYER
item(#OBJECT_ZAUBERSCHWERT3)\MaxDurability = 240

item(#OBJECT_GIFTSCHWERT)\hash = "ITEM_Poison_Sword"
item(#OBJECT_GIFTSCHWERT)\type = #ITEMTYPE_WEAPON
item(#OBJECT_GIFTSCHWERT)\use_type = #USE_EQUIP
item(#OBJECT_GIFTSCHWERT)\klasse = #CLASS_LONGBLADE
item(#OBJECT_GIFTSCHWERT)\BaseValue = 600
item(#OBJECT_GIFTSCHWERT)\weight = 5000
item(#OBJECT_GIFTSCHWERT)\magisch = 1
item(#OBJECT_GIFTSCHWERT)\attri1 = 2 ; attack bonus
item(#OBJECT_GIFTSCHWERT)\attri2 = 25 ; damage
item(#OBJECT_GIFTSCHWERT)\attri3 = 7 ; critical
item(#OBJECT_GIFTSCHWERT)\attri4 = 1 ; hands
item(#OBJECT_GIFTSCHWERT)\MinLevel = 45
item(#OBJECT_GIFTSCHWERT)\BaseEnchantments = #ENCHANT_POISON | #ENCHANT_MAGIC
item(#OBJECT_GIFTSCHWERT)\MaxDurability = 240

item(#OBJECT_ZWEIHAENDER2)\hash = "ITEM_Great_Sword"
item(#OBJECT_ZWEIHAENDER2)\type = #ITEMTYPE_WEAPON
item(#OBJECT_ZWEIHAENDER2)\use_type = #USE_EQUIP
item(#OBJECT_ZWEIHAENDER2)\klasse = #CLASS_LONGBLADE
item(#OBJECT_ZWEIHAENDER2)\BaseValue = 90
item(#OBJECT_ZWEIHAENDER2)\weight = 5700
item(#OBJECT_ZWEIHAENDER2)\attri1 = 2 ; attack bonus
item(#OBJECT_ZWEIHAENDER2)\attri2 = 34 ; damage
item(#OBJECT_ZWEIHAENDER2)\attri3 = 10 ; critical
item(#OBJECT_ZWEIHAENDER2)\attri4 = 2 ; hands
item(#OBJECT_ZWEIHAENDER2)\MinLevel = 52
item(#OBJECT_ZWEIHAENDER2)\MaxDurability = 300

item(#OBJECT_SCHWERT_DES_LICHTS)\hash = "ITEM_Sword_of_Light"
item(#OBJECT_SCHWERT_DES_LICHTS)\type = #ITEMTYPE_WEAPON
item(#OBJECT_SCHWERT_DES_LICHTS)\use_type = #USE_EQUIP
item(#OBJECT_SCHWERT_DES_LICHTS)\klasse = #CLASS_LONGBLADE
item(#OBJECT_SCHWERT_DES_LICHTS)\BaseValue = 1000
item(#OBJECT_SCHWERT_DES_LICHTS)\weight = 5000
item(#OBJECT_SCHWERT_DES_LICHTS)\magisch = 1
item(#OBJECT_SCHWERT_DES_LICHTS)\attri1 = 2 ; attack bonus
item(#OBJECT_SCHWERT_DES_LICHTS)\attri2 = 33 ; damage
item(#OBJECT_SCHWERT_DES_LICHTS)\attri3 = 10 ; critical
item(#OBJECT_SCHWERT_DES_LICHTS)\attri4 = 1 ; hands
item(#OBJECT_SCHWERT_DES_LICHTS)\MinLevel = 60
item(#OBJECT_SCHWERT_DES_LICHTS)\BaseEnchantments = #ENCHANT_MAGIC | #ENCHANT_LIGHT
item(#OBJECT_SCHWERT_DES_LICHTS)\MaxDurability = 240

item(#OBJECT_SCHWERT2)\hash = "ITEM_Demonslayer_(+7_Att/Dam)"
item(#OBJECT_SCHWERT2)\type = #ITEMTYPE_WEAPON
item(#OBJECT_SCHWERT2)\use_type = #USE_EQUIP
item(#OBJECT_SCHWERT2)\klasse = #CLASS_LONGBLADE
item(#OBJECT_SCHWERT2)\BaseValue = 150
item(#OBJECT_SCHWERT2)\weight = 5100
item(#OBJECT_SCHWERT2)\magisch = 1
item(#OBJECT_SCHWERT2)\attri1 = 1 ; attack bonus
item(#OBJECT_SCHWERT2)\attri2 = 36 ; damage
item(#OBJECT_SCHWERT2)\attri3 = 8 ; critical
item(#OBJECT_SCHWERT2)\attri4 = 1 ; hands
item(#OBJECT_SCHWERT2)\MinLevel = 66
item(#OBJECT_SCHWERT2)\BaseEnchantments = #ENCHANT_MAGIC | #ENCHANT_DEMONSLAYER
item(#OBJECT_SCHWERT2)\MaxDurability = 240

item(#OBJECT_UNBREAKABLE_SWORD)\hash = "ITEM_Unbreakable"
item(#OBJECT_UNBREAKABLE_SWORD)\type = #ITEMTYPE_WEAPON
item(#OBJECT_UNBREAKABLE_SWORD)\use_type = #USE_EQUIP
item(#OBJECT_UNBREAKABLE_SWORD)\klasse = #CLASS_LONGBLADE
item(#OBJECT_UNBREAKABLE_SWORD)\BaseValue = 200
item(#OBJECT_UNBREAKABLE_SWORD)\weight = 3200
item(#OBJECT_UNBREAKABLE_SWORD)\attri1 = 1 ; attack bonus
item(#OBJECT_UNBREAKABLE_SWORD)\attri2 = 38 ; damage
item(#OBJECT_UNBREAKABLE_SWORD)\attri3 = 5 ; critical
item(#OBJECT_UNBREAKABLE_SWORD)\attri4 = 1 ; hands
item(#OBJECT_UNBREAKABLE_SWORD)\MinLevel = 70
item(#OBJECT_UNBREAKABLE_SWORD)\magisch = #True
item(#OBJECT_UNBREAKABLE_SWORD)\BaseEnchantments = #ENCHANT_MAGIC
item(#OBJECT_UNBREAKABLE_SWORD)\MaxDurability = 1000

;- WEAPONS: Axes
item(#OBJECT_AXE1)\hash = "ITEM_Axe_(1H)"
item(#OBJECT_AXE1)\type = #ITEMTYPE_WEAPON
item(#OBJECT_AXE1)\use_type = #USE_EQUIP
item(#OBJECT_AXE1)\klasse = #CLASS_AXE
item(#OBJECT_AXE1)\BaseValue = 40
item(#OBJECT_AXE1)\weight = 3000
item(#OBJECT_AXE1)\attri1 = -1 ; attack bonus
item(#OBJECT_AXE1)\attri2 = 5 ; damage
item(#OBJECT_AXE1)\attri3 = 7 ; critical
item(#OBJECT_AXE1)\attri4 = 1 ; hands
item(#OBJECT_AXE1)\MinLevel = 5
item(#OBJECT_AXE1)\MaxDurability = 175

item(#OBJECT_AXE3)\hash = "ITEM_Axe_(2H)"
item(#OBJECT_AXE3)\type = #ITEMTYPE_WEAPON
item(#OBJECT_AXE3)\use_type = #USE_EQUIP
item(#OBJECT_AXE3)\klasse = #CLASS_AXE
item(#OBJECT_AXE3)\BaseValue = 40
item(#OBJECT_AXE3)\weight = 5500
item(#OBJECT_AXE3)\attri1 = 1 ; attack bonus
item(#OBJECT_AXE3)\attri2 = 8 ; damage
item(#OBJECT_AXE3)\attri3 = 6 ; critical
item(#OBJECT_AXE3)\attri4 = 2 ; hands
item(#OBJECT_AXE3)\MinLevel = 8
item(#OBJECT_AXE3)\MaxDurability = 230

item(#OBJECT_LICHTAXT)\hash = "ITEM_Axe_of_Light"
item(#OBJECT_LICHTAXT)\type = #ITEMTYPE_WEAPON
item(#OBJECT_LICHTAXT)\use_type = #USE_EQUIP
item(#OBJECT_LICHTAXT)\klasse = #CLASS_AXE
item(#OBJECT_LICHTAXT)\BaseValue = 1000
item(#OBJECT_LICHTAXT)\weight = 4200
item(#OBJECT_LICHTAXT)\magisch = 1
item(#OBJECT_LICHTAXT)\attri1 = 2 ; attack bonus
item(#OBJECT_LICHTAXT)\attri2 = 10 ; damage
item(#OBJECT_LICHTAXT)\attri3 = 9 ; critical
item(#OBJECT_LICHTAXT)\attri4 = 1 ; hands
item(#OBJECT_LICHTAXT)\MinLevel = 15
item(#OBJECT_LICHTAXT)\BaseEnchantments = #ENCHANT_MAGIC | #ENCHANT_LIGHT
item(#OBJECT_LICHTAXT)\MaxDurability = 210

item(#OBJECT_STABAXT1)\hash = "ITEM_Poleaxe_(2H)"
item(#OBJECT_STABAXT1)\type = #ITEMTYPE_WEAPON
item(#OBJECT_STABAXT1)\use_type = #USE_EQUIP
item(#OBJECT_STABAXT1)\klasse = #CLASS_AXE
item(#OBJECT_STABAXT1)\BaseValue = 45
item(#OBJECT_STABAXT1)\weight = 6000
item(#OBJECT_STABAXT1)\attri1 = 0 ; attack bonus
item(#OBJECT_STABAXT1)\attri2 = 14 ; damage
item(#OBJECT_STABAXT1)\attri3 = 16 ; critical
item(#OBJECT_STABAXT1)\attri4 = 2 ; hands
item(#OBJECT_STABAXT1)\MinLevel = 18
item(#OBJECT_STABAXT1)\MaxDurability = 240

item(#OBJECT_AXE2)\hash = "ITEM_Axe"
item(#OBJECT_AXE2)\type = #ITEMTYPE_WEAPON
item(#OBJECT_AXE2)\use_type = #USE_EQUIP
item(#OBJECT_AXE2)\klasse = #CLASS_AXE
item(#OBJECT_AXE2)\BaseValue = 30
item(#OBJECT_AXE2)\weight = 3000
item(#OBJECT_AXE2)\attri1 = 1 ; attack bonus
item(#OBJECT_AXE2)\attri2 = 14 ; damage
item(#OBJECT_AXE2)\attri3 = 5 ; critical
item(#OBJECT_AXE2)\attri4 = 1 ; hands
item(#OBJECT_AXE2)\MinLevel = 22
item(#OBJECT_AXE2)\MaxDurability = 210

item(#OBJECT_STABAXT2)\hash = "ITEM_Poleaxe_(2H)"
item(#OBJECT_STABAXT2)\type = #ITEMTYPE_WEAPON
item(#OBJECT_STABAXT2)\use_type = #USE_EQUIP
item(#OBJECT_STABAXT2)\klasse = #CLASS_AXE
item(#OBJECT_STABAXT2)\BaseValue = 55
item(#OBJECT_STABAXT2)\weight = 6500
item(#OBJECT_STABAXT2)\attri1 = 2 ; attack bonus
item(#OBJECT_STABAXT2)\attri2 = 19 ; damage
item(#OBJECT_STABAXT2)\attri3 = 17 ; critical
item(#OBJECT_STABAXT2)\attri4 = 2 ; hands
item(#OBJECT_STABAXT2)\MinLevel = 27
item(#OBJECT_STABAXT2)\MaxDurability = 240

item(#OBJECT_GIFTAXT)\hash = "ITEM_Poison_Axe"
item(#OBJECT_GIFTAXT)\type = #ITEMTYPE_WEAPON
item(#OBJECT_GIFTAXT)\use_type = #USE_EQUIP
item(#OBJECT_GIFTAXT)\klasse = #CLASS_AXE
item(#OBJECT_GIFTAXT)\BaseValue = 650
item(#OBJECT_GIFTAXT)\weight = 5300
item(#OBJECT_GIFTAXT)\magisch = 1
item(#OBJECT_GIFTAXT)\attri1 = 2 ; attack bonus
item(#OBJECT_GIFTAXT)\attri2 = 18 ; damage
item(#OBJECT_GIFTAXT)\attri3 = 9 ; critical
item(#OBJECT_GIFTAXT)\attri4 = 1 ; hands
item(#OBJECT_GIFTAXT)\MinLevel = 30
item(#OBJECT_GIFTAXT)\BaseEnchantments = #ENCHANT_POISON | #ENCHANT_MAGIC
item(#OBJECT_GIFTAXT)\MaxDurability = 210

item(#OBJECT_MAGISCHE_AXT)\hash = "ITEM_Magic_Axe_(2H)"
item(#OBJECT_MAGISCHE_AXT)\type = #ITEMTYPE_WEAPON
item(#OBJECT_MAGISCHE_AXT)\use_type = #USE_EQUIP
item(#OBJECT_MAGISCHE_AXT)\klasse = #CLASS_AXE
item(#OBJECT_MAGISCHE_AXT)\BaseValue = 600
item(#OBJECT_MAGISCHE_AXT)\weight = 4200
item(#OBJECT_MAGISCHE_AXT)\magisch = 1
item(#OBJECT_MAGISCHE_AXT)\attri1 = 2 ; attack bonus
item(#OBJECT_MAGISCHE_AXT)\attri2 = 26 ; damage
item(#OBJECT_MAGISCHE_AXT)\attri3 = 18 ; critical
item(#OBJECT_MAGISCHE_AXT)\attri4 = 2 ; hands
item(#OBJECT_MAGISCHE_AXT)\MinLevel = 38
item(#OBJECT_MAGISCHE_AXT)\BaseEnchantments = #ENCHANT_MAGIC
item(#OBJECT_MAGISCHE_AXT)\MaxDurability = 210

item(#OBJECT_POLEAXE)\hash = "ITEM_Poleaxe"
item(#OBJECT_POLEAXE)\type = #ITEMTYPE_WEAPON
item(#OBJECT_POLEAXE)\use_type = #USE_EQUIP
item(#OBJECT_POLEAXE)\klasse = #CLASS_AXE
item(#OBJECT_POLEAXE)\BaseValue = 20
item(#OBJECT_POLEAXE)\weight = 4000
item(#OBJECT_POLEAXE)\attri1 = 0 ; attack bonus
item(#OBJECT_POLEAXE)\attri2 = 24 ; damage
item(#OBJECT_POLEAXE)\attri3 = 8 ; critical
item(#OBJECT_POLEAXE)\attri4 = 1 ; hands
item(#OBJECT_POLEAXE)\MinLevel = 42
item(#OBJECT_POLEAXE)\MaxDurability = 240

item(#OBJECT_EISAXT)\hash = "ITEM_Ice_Axe"
item(#OBJECT_EISAXT)\type = #ITEMTYPE_WEAPON
item(#OBJECT_EISAXT)\use_type = #USE_EQUIP
item(#OBJECT_EISAXT)\klasse = #CLASS_AXE
item(#OBJECT_EISAXT)\BaseValue = 650
item(#OBJECT_EISAXT)\weight = 5300
item(#OBJECT_EISAXT)\magisch = 1
item(#OBJECT_EISAXT)\attri1 = 2 ; attack bonus
item(#OBJECT_EISAXT)\attri2 = 25 ; damage
item(#OBJECT_EISAXT)\attri3 = 9 ; critical
item(#OBJECT_EISAXT)\attri4 = 1 ; hands
item(#OBJECT_EISAXT)\MinLevel = 45
item(#OBJECT_EISAXT)\BaseEnchantments = #ENCHANT_FROSTAURA | #ENCHANT_MAGIC | #ENCHANT_COLD
item(#OBJECT_EISAXT)\MaxDurability = 210

item(#OBJECT_GOLDENE_AXT)\hash = "ITEM_Golden_Poleaxe_(2h)"
item(#OBJECT_GOLDENE_AXT)\type = #ITEMTYPE_WEAPON
item(#OBJECT_GOLDENE_AXT)\use_type = #USE_EQUIP
item(#OBJECT_GOLDENE_AXT)\klasse = #CLASS_AXE
item(#OBJECT_GOLDENE_AXT)\BaseValue = 140
item(#OBJECT_GOLDENE_AXT)\weight = 5200
item(#OBJECT_GOLDENE_AXT)\attri1 = 3 ; attack bonus
item(#OBJECT_GOLDENE_AXT)\attri2 = 33 ; damage
item(#OBJECT_GOLDENE_AXT)\attri3 = 10 ; critical
item(#OBJECT_GOLDENE_AXT)\attri4 = 2 ; hands
item(#OBJECT_GOLDENE_AXT)\MinLevel = 50
item(#OBJECT_GOLDENE_AXT)\MaxDurability = 300

item(#OBJECT_BLUTIGE_AXT)\hash = "ITEM_Bloody_Battleaxe_(2H)"
item(#OBJECT_BLUTIGE_AXT)\type = #ITEMTYPE_WEAPON
item(#OBJECT_BLUTIGE_AXT)\use_type = #USE_EQUIP
item(#OBJECT_BLUTIGE_AXT)\klasse = #CLASS_AXE
item(#OBJECT_BLUTIGE_AXT)\BaseValue = 140
item(#OBJECT_BLUTIGE_AXT)\weight = 6500
item(#OBJECT_BLUTIGE_AXT)\attri1 = 1 ; attack bonus
item(#OBJECT_BLUTIGE_AXT)\attri2 = 38 ; damage
item(#OBJECT_BLUTIGE_AXT)\attri3 = 27 ; critical
item(#OBJECT_BLUTIGE_AXT)\attri4 = 2 ; hands
item(#OBJECT_BLUTIGE_AXT)\MinLevel = 58
item(#OBJECT_BLUTIGE_AXT)\MaxDurability = 210

item(#OBJECT_FEUERAXT)\hash = "ITEM_Flaming_Axe"
item(#OBJECT_FEUERAXT)\type = #ITEMTYPE_WEAPON
item(#OBJECT_FEUERAXT)\use_type = #USE_EQUIP
item(#OBJECT_FEUERAXT)\klasse = #CLASS_AXE
item(#OBJECT_FEUERAXT)\BaseValue = 650
item(#OBJECT_FEUERAXT)\weight = 5300
item(#OBJECT_FEUERAXT)\magisch = 1
item(#OBJECT_FEUERAXT)\attri1 = 1 ; attack bonus
item(#OBJECT_FEUERAXT)\attri2 = 33 ; damage
item(#OBJECT_FEUERAXT)\attri3 = 9 ; critical
item(#OBJECT_FEUERAXT)\attri4 = 1 ; hands
item(#OBJECT_FEUERAXT)\MinLevel = 60
item(#OBJECT_FEUERAXT)\BaseEnchantments = #ENCHANT_FLAMEAURA | #ENCHANT_MAGIC | #ENCHANT_FIRE
item(#OBJECT_FEUERAXT)\MaxDurability = 210

item(#OBJECT_NIGHTSLAYER)\hash = "ITEM_Nightslayer_(2h)"
item(#OBJECT_NIGHTSLAYER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_NIGHTSLAYER)\use_type = #USE_EQUIP
item(#OBJECT_NIGHTSLAYER)\klasse = #CLASS_AXE
item(#OBJECT_NIGHTSLAYER)\BaseValue = 3000
item(#OBJECT_NIGHTSLAYER)\weight = 7600
item(#OBJECT_NIGHTSLAYER)\attri1 = 2   ;Attack
item(#OBJECT_NIGHTSLAYER)\attri2 = 48  ;Damage
item(#OBJECT_NIGHTSLAYER)\attri3 = 18  ;Critical
item(#OBJECT_NIGHTSLAYER)\attri4 = 2   ;2 handed
item(#OBJECT_NIGHTSLAYER)\magisch =  #True
item(#OBJECT_NIGHTSLAYER)\MinLevel = 74
item(#OBJECT_NIGHTSLAYER)\BaseEnchantments = #ENCHANT_MAGIC
item(#OBJECT_NIGHTSLAYER)\MaxDurability = 1000

item(#OBJECT_DOOMBRINGER)\hash = "ITEM_Doombringer_(2H)"
item(#OBJECT_DOOMBRINGER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_DOOMBRINGER)\use_type = #USE_EQUIP
item(#OBJECT_DOOMBRINGER)\klasse = #CLASS_AXE
item(#OBJECT_DOOMBRINGER)\BaseValue = 3000
item(#OBJECT_DOOMBRINGER)\weight = 7100
item(#OBJECT_DOOMBRINGER)\attri1 = 0      ;attack
item(#OBJECT_DOOMBRINGER)\attri2 = 60     ;damage
item(#OBJECT_DOOMBRINGER)\attri3 = 0      ;crit
item(#OBJECT_DOOMBRINGER)\attri4 = 2      ;hands
item(#OBJECT_DOOMBRINGER)\BaseEnchantments = #ENCHANT_MAGIC | #ENCHANT_EXPLODING
item(#OBJECT_DOOMBRINGER)\MinLevel = 90
item(#OBJECT_DOOMBRINGER)\MaxDurability = 230
;- WEAPONS: Polearms
; KAMPFSTAB
item(#OBJECT_FIGHTING_STICK)\hash = "ITEM_Fighting_Stick_(2H)"
item(#OBJECT_FIGHTING_STICK)\type = #ITEMTYPE_WEAPON
item(#OBJECT_FIGHTING_STICK)\use_type = #USE_EQUIP
item(#OBJECT_FIGHTING_STICK)\klasse = #CLASS_POLEARM
item(#OBJECT_FIGHTING_STICK)\BaseValue = 10
item(#OBJECT_FIGHTING_STICK)\weight = 2000
item(#OBJECT_FIGHTING_STICK)\attri1 = 4 ; attack bonus
item(#OBJECT_FIGHTING_STICK)\attri2 = 4 ; damage
item(#OBJECT_FIGHTING_STICK)\attri3 = 15 ; critical
item(#OBJECT_FIGHTING_STICK)\attri4 = 2 ; hands
item(#OBJECT_FIGHTING_STICK)\MinLevel = 2
item(#OBJECT_FIGHTING_STICK)\MaxDurability = 200

; SPEER
item(#OBJECT_SPEAR1)\hash = "ITEM_Spear"
item(#OBJECT_SPEAR1)\type = #ITEMTYPE_WEAPON
item(#OBJECT_SPEAR1)\use_type = #USE_EQUIP
item(#OBJECT_SPEAR1)\klasse = #CLASS_POLEARM
item(#OBJECT_SPEAR1)\BaseValue = 30
item(#OBJECT_SPEAR1)\weight = 2500
item(#OBJECT_SPEAR1)\attri1 = 2 ; attack bonus
item(#OBJECT_SPEAR1)\attri2 = 6 ; damage
item(#OBJECT_SPEAR1)\attri3 = 10 ; critical
item(#OBJECT_SPEAR1)\attri4 = 1 ; hands
item(#OBJECT_SPEAR1)\MinLevel = 6
item(#OBJECT_SPEAR1)\MaxDurability = 180

item(#OBJECT_STABAXT4)\hash = "ITEM_Steel_Halbred_(2H)"
item(#OBJECT_STABAXT4)\type = #ITEMTYPE_WEAPON
item(#OBJECT_STABAXT4)\use_type = #USE_EQUIP
item(#OBJECT_STABAXT4)\klasse = #CLASS_POLEARM
item(#OBJECT_STABAXT4)\BaseValue = 190
item(#OBJECT_STABAXT4)\weight = 4200
item(#OBJECT_STABAXT4)\attri1 = 4 ; attack bonus
item(#OBJECT_STABAXT4)\attri2 = 9 ; damage
item(#OBJECT_STABAXT4)\attri3 = 12 ; critical
item(#OBJECT_STABAXT4)\attri4 = 2 ; hands
item(#OBJECT_STABAXT4)\MinLevel = 9
item(#OBJECT_STABAXT4)\MaxDurability = 280

; SPEER2
item(#OBJECT_SPEAR2)\hash = "ITEM_Spear_(2H)"
item(#OBJECT_SPEAR2)\type = #ITEMTYPE_WEAPON
item(#OBJECT_SPEAR2)\use_type = #USE_EQUIP
item(#OBJECT_SPEAR2)\klasse = #CLASS_POLEARM
item(#OBJECT_SPEAR2)\BaseValue = 50
item(#OBJECT_SPEAR2)\weight = 3500
item(#OBJECT_SPEAR2)\attri1 = 2 ; attack bonus
item(#OBJECT_SPEAR2)\attri2 = 11 ; damage
item(#OBJECT_SPEAR2)\attri3 = 5 ; critical
item(#OBJECT_SPEAR2)\attri4 = 2 ; hands
item(#OBJECT_SPEAR2)\MinLevel = 12
item(#OBJECT_SPEAR2)\MaxDurability = 200

item(#OBJECT_GIFTSPEER)\hash = "ITEM_Poisonous_Spear_(2H)"
item(#OBJECT_GIFTSPEER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_GIFTSPEER)\use_type = #USE_EQUIP
item(#OBJECT_GIFTSPEER)\klasse = #CLASS_POLEARM
item(#OBJECT_GIFTSPEER)\BaseValue = 700
item(#OBJECT_GIFTSPEER)\weight = 4200
item(#OBJECT_GIFTSPEER)\magisch = 1
item(#OBJECT_GIFTSPEER)\attri1 = 3 ; attack bonus
item(#OBJECT_GIFTSPEER)\attri2 = 12 ; damage
item(#OBJECT_GIFTSPEER)\attri3 = 17 ; critical
item(#OBJECT_GIFTSPEER)\attri4 = 2 ; hands
item(#OBJECT_GIFTSPEER)\MinLevel = 15
item(#OBJECT_GIFTSPEER)\BaseEnchantments = #ENCHANT_POISON | #ENCHANT_MAGIC
item(#OBJECT_GIFTSPEER)\MaxDurability = 210

item(#OBJECT_STABAXT3)\hash = "ITEM_Steel_Poleaxe_(2H)"
item(#OBJECT_STABAXT3)\type = #ITEMTYPE_WEAPON
item(#OBJECT_STABAXT3)\use_type = #USE_EQUIP
item(#OBJECT_STABAXT3)\klasse = #CLASS_POLEARM
item(#OBJECT_STABAXT3)\BaseValue = 80
item(#OBJECT_STABAXT3)\weight = 3800
item(#OBJECT_STABAXT3)\attri1 = 4 ; attack bonus
item(#OBJECT_STABAXT3)\attri2 = 18 ; damage
item(#OBJECT_STABAXT3)\attri3 = 10 ; critical
item(#OBJECT_STABAXT3)\attri4 = 2 ; hands
item(#OBJECT_STABAXT3)\MinLevel = 25
item(#OBJECT_STABAXT3)\MaxDurability = 280

item(#OBJECT_LICHTSPEER)\hash = "ITEM_Spear_of_Light_(2H)"
item(#OBJECT_LICHTSPEER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_LICHTSPEER)\use_type = #USE_EQUIP
item(#OBJECT_LICHTSPEER)\klasse = #CLASS_POLEARM
item(#OBJECT_LICHTSPEER)\BaseValue = 1000
item(#OBJECT_LICHTSPEER)\weight = 4200
item(#OBJECT_LICHTSPEER)\magisch = 1
item(#OBJECT_LICHTSPEER)\attri1 = 3 ; attack bonus
item(#OBJECT_LICHTSPEER)\attri2 = 21 ; damage
item(#OBJECT_LICHTSPEER)\attri3 = 7 ; critical
item(#OBJECT_LICHTSPEER)\attri4 = 2 ; hands
item(#OBJECT_LICHTSPEER)\MinLevel = 30
item(#OBJECT_LICHTSPEER)\BaseEnchantments = #ENCHANT_MAGIC | #ENCHANT_LIGHT
item(#OBJECT_LICHTSPEER)\MaxDurability = 210

item(#OBJECT_PIKE)\hash = "ITEM_Pike_(2H)"
item(#OBJECT_PIKE)\type = #ITEMTYPE_WEAPON
item(#OBJECT_PIKE)\use_type = #USE_EQUIP
item(#OBJECT_PIKE)\klasse = #CLASS_POLEARM
item(#OBJECT_PIKE)\BaseValue = 40
item(#OBJECT_PIKE)\weight = 3500
item(#OBJECT_PIKE)\attri1 = 1 ; attack bonus
item(#OBJECT_PIKE)\attri2 = 30 ; damage
item(#OBJECT_PIKE)\attri3 = 10 ; critical
item(#OBJECT_PIKE)\attri4 = 2 ; hands
item(#OBJECT_PIKE)\MinLevel = 40
item(#OBJECT_PIKE)\MaxDurability = 200

item(#OBJECT_FEUERSPEER)\hash = "ITEM_Flaming_Spear_(2H)"
item(#OBJECT_FEUERSPEER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_FEUERSPEER)\use_type = #USE_EQUIP
item(#OBJECT_FEUERSPEER)\klasse = #CLASS_POLEARM
item(#OBJECT_FEUERSPEER)\BaseValue = 700
item(#OBJECT_FEUERSPEER)\weight = 4200
item(#OBJECT_FEUERSPEER)\magisch = 1
item(#OBJECT_FEUERSPEER)\attri1 = 3 ; attack bonus
item(#OBJECT_FEUERSPEER)\attri2 = 30 ; damage
item(#OBJECT_FEUERSPEER)\attri3 = 7 ; critical
item(#OBJECT_FEUERSPEER)\attri4 = 2 ; hands
item(#OBJECT_FEUERSPEER)\MinLevel = 45
item(#OBJECT_FEUERSPEER)\BaseEnchantments = #ENCHANT_FLAMEAURA | #ENCHANT_MAGIC | #ENCHANT_FIRE
item(#OBJECT_FEUERSPEER)\MaxDurability = 210

item(#OBJECT_GOLDENER_DREIZACK)\hash = "ITEM_Golden_Pike_(2H)"
item(#OBJECT_GOLDENER_DREIZACK)\type = #ITEMTYPE_WEAPON
item(#OBJECT_GOLDENER_DREIZACK)\use_type = #USE_EQUIP
item(#OBJECT_GOLDENER_DREIZACK)\klasse = #CLASS_POLEARM
item(#OBJECT_GOLDENER_DREIZACK)\BaseValue = 120
item(#OBJECT_GOLDENER_DREIZACK)\weight = 4200
item(#OBJECT_GOLDENER_DREIZACK)\attri1 = 5 ; attack bonus
item(#OBJECT_GOLDENER_DREIZACK)\attri2 = 32 ; damage
item(#OBJECT_GOLDENER_DREIZACK)\attri3 = 12 ; critical
item(#OBJECT_GOLDENER_DREIZACK)\attri4 = 2 ; hands
item(#OBJECT_GOLDENER_DREIZACK)\MinLevel = 48
item(#OBJECT_GOLDENER_DREIZACK)\MaxDurability = 300

item(#OBJECT_EISSPEER)\hash = "ITEM_Ice_Spear_(2H)"
item(#OBJECT_EISSPEER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_EISSPEER)\use_type = #USE_EQUIP
item(#OBJECT_EISSPEER)\klasse = #CLASS_POLEARM
item(#OBJECT_EISSPEER)\BaseValue = 700
item(#OBJECT_EISSPEER)\weight = 4200
item(#OBJECT_EISSPEER)\magisch = 1
item(#OBJECT_EISSPEER)\attri1 = 3 ; attack bonus
item(#OBJECT_EISSPEER)\attri2 = 39 ; damage
item(#OBJECT_EISSPEER)\attri3 = 7 ; critical
item(#OBJECT_EISSPEER)\attri4 = 2 ; hands
item(#OBJECT_EISSPEER)\MinLevel = 60
item(#OBJECT_EISSPEER)\BaseEnchantments = #ENCHANT_FROSTAURA | #ENCHANT_MAGIC | #ENCHANT_COLD
item(#OBJECT_EISSPEER)\MaxDurability = 210

item(#OBJECT_ROTER_SPEER)\hash = "ITEM_Red_Spear"
item(#OBJECT_ROTER_SPEER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_ROTER_SPEER)\use_type = #USE_EQUIP
item(#OBJECT_ROTER_SPEER)\klasse = #CLASS_POLEARM
item(#OBJECT_ROTER_SPEER)\BaseValue = 100
item(#OBJECT_ROTER_SPEER)\weight = 3800
item(#OBJECT_ROTER_SPEER)\attri1 = 2 ; attack bonus
item(#OBJECT_ROTER_SPEER)\attri2 = 43 ; damage
item(#OBJECT_ROTER_SPEER)\attri3 = 12 ; critical
item(#OBJECT_ROTER_SPEER)\attri4 = 1 ; hands
item(#OBJECT_ROTER_SPEER)\MinLevel = 80
item(#OBJECT_ROTER_SPEER)\MaxDurability = 210

item(#OBJECT_SPEAR_DENSITY)\hash = "ITEM_Spear_Density"
item(#OBJECT_SPEAR_DENSITY)\type = #ITEMTYPE_WEAPON
item(#OBJECT_SPEAR_DENSITY)\use_type = #USE_EQUIP
item(#OBJECT_SPEAR_DENSITY)\klasse = #CLASS_POLEARM
item(#OBJECT_SPEAR_DENSITY)\BaseValue = 100
item(#OBJECT_SPEAR_DENSITY)\weight = 13333
item(#OBJECT_SPEAR_DENSITY)\attri1 = -4 ; attack bonus
item(#OBJECT_SPEAR_DENSITY)\attri2 = 80 ; damage
item(#OBJECT_SPEAR_DENSITY)\attri3 = 0 ; critical
item(#OBJECT_SPEAR_DENSITY)\attri4 = 2 ; hands
item(#OBJECT_SPEAR_DENSITY)\MinLevel = 120
item(#OBJECT_SPEAR_DENSITY)\BaseEnchantments = #ENCHANT_MAGIC | #ENCHANT_PIERCING | #ENCHANT_ICERAY
item(#OBJECT_SPEAR_DENSITY)\MaxDurability = 9999

;- WEAPONS: Hammers/Maces
; MORGENSTERN1
item(#OBJECT_MORNINGSTAR1)\hash = "ITEM_Morning_Star_(1H)"
item(#OBJECT_MORNINGSTAR1)\type = #ITEMTYPE_WEAPON
item(#OBJECT_MORNINGSTAR1)\use_type = #USE_EQUIP
item(#OBJECT_MORNINGSTAR1)\klasse = #CLASS_HAMMER
item(#OBJECT_MORNINGSTAR1)\BaseValue = 40
item(#OBJECT_MORNINGSTAR1)\weight = 5000
item(#OBJECT_MORNINGSTAR1)\attri1 = 0 ; attack bonus
item(#OBJECT_MORNINGSTAR1)\attri2 = 7 ; damage
item(#OBJECT_MORNINGSTAR1)\attri3 = 15 ; critical
item(#OBJECT_MORNINGSTAR1)\attri4 = 1 ; hands
item(#OBJECT_MORNINGSTAR1)\MinLevel = 6
item(#OBJECT_MORNINGSTAR1)\MaxDurability = 300

; KRIEGSHAMMER2
item(#OBJECT_HAMMER)\hash = "ITEM_War_Hammer_(2H)"
item(#OBJECT_HAMMER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_HAMMER)\use_type = #USE_EQUIP
item(#OBJECT_HAMMER)\klasse = #CLASS_HAMMER
item(#OBJECT_HAMMER)\BaseValue = 55
item(#OBJECT_HAMMER)\weight = 8000
item(#OBJECT_HAMMER)\attri1 = -1 ; attack bonus
item(#OBJECT_HAMMER)\attri2 = 10 ; damage
item(#OBJECT_HAMMER)\attri3 = 10 ; critical
item(#OBJECT_HAMMER)\attri4 = 2 ; hands
item(#OBJECT_HAMMER)\MinLevel = 8
item(#OBJECT_HAMMER)\MaxDurability = 340

item(#OBJECT_EIS_HAMMER)\hash = "ITEM_Icehammer_(2H)"
item(#OBJECT_EIS_HAMMER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_EIS_HAMMER)\use_type = #USE_EQUIP
item(#OBJECT_EIS_HAMMER)\klasse = #CLASS_HAMMER
item(#OBJECT_EIS_HAMMER)\BaseValue = 600
item(#OBJECT_EIS_HAMMER)\weight = 7800
item(#OBJECT_EIS_HAMMER)\magisch = 1
item(#OBJECT_EIS_HAMMER)\attri1 = -1 ; attack bonus
item(#OBJECT_EIS_HAMMER)\attri2 = 14 ; damage
item(#OBJECT_EIS_HAMMER)\attri3 = 5 ; critical
item(#OBJECT_EIS_HAMMER)\attri4 = 2 ; hands
item(#OBJECT_EIS_HAMMER)\MinLevel = 15
item(#OBJECT_EIS_HAMMER)\BaseEnchantments = #ENCHANT_FROSTAURA | #ENCHANT_MAGIC | #ENCHANT_COLD
item(#OBJECT_EIS_HAMMER)\MaxDurability = 320

item(#OBJECT_EISEN_HAMMER)\hash = "ITEM_Ironhammer_(2H)"
item(#OBJECT_EISEN_HAMMER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_EISEN_HAMMER)\use_type = #USE_EQUIP
item(#OBJECT_EISEN_HAMMER)\klasse = #CLASS_HAMMER
item(#OBJECT_EISEN_HAMMER)\BaseValue = 40
item(#OBJECT_EISEN_HAMMER)\weight = 7600
item(#OBJECT_EISEN_HAMMER)\attri1 = -1 ; attack bonus
item(#OBJECT_EISEN_HAMMER)\attri2 = 18 ; damage
item(#OBJECT_EISEN_HAMMER)\attri3 = 5 ; critical
item(#OBJECT_EISEN_HAMMER)\attri4 = 2 ; hands
item(#OBJECT_EISEN_HAMMER)\MinLevel = 20
item(#OBJECT_EISEN_HAMMER)\MaxDurability = 320

item(#OBJECT_FEUER_HAMMER)\hash = "ITEM_Firehammer_(2H)"
item(#OBJECT_FEUER_HAMMER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_FEUER_HAMMER)\use_type = #USE_EQUIP
item(#OBJECT_FEUER_HAMMER)\klasse = #CLASS_HAMMER
item(#OBJECT_FEUER_HAMMER)\BaseValue = 600
item(#OBJECT_FEUER_HAMMER)\weight = 7800
item(#OBJECT_FEUER_HAMMER)\magisch = 1
item(#OBJECT_FEUER_HAMMER)\attri1 = -1 ; attack bonus
item(#OBJECT_FEUER_HAMMER)\attri2 = 25 ; damage
item(#OBJECT_FEUER_HAMMER)\attri3 = 5 ; critical
item(#OBJECT_FEUER_HAMMER)\attri4 = 2 ; hands
item(#OBJECT_FEUER_HAMMER)\MinLevel = 30
item(#OBJECT_FEUER_HAMMER)\BaseEnchantments = #ENCHANT_FLAMEAURA | #ENCHANT_MAGIC | #ENCHANT_FIRE
item(#OBJECT_FEUER_HAMMER)\MaxDurability = 320

; MORGENSTERN2
item(#OBJECT_MORNINGSTAR2)\hash = "ITEM_Morning_Star_(2H)"
item(#OBJECT_MORNINGSTAR2)\type = #ITEMTYPE_WEAPON
item(#OBJECT_MORNINGSTAR2)\use_type = #USE_EQUIP
item(#OBJECT_MORNINGSTAR2)\klasse = #CLASS_HAMMER
item(#OBJECT_MORNINGSTAR2)\BaseValue = 45
item(#OBJECT_MORNINGSTAR2)\weight = 7000
item(#OBJECT_MORNINGSTAR2)\attri1 = -2 ; attack bonus
item(#OBJECT_MORNINGSTAR2)\attri2 = 32 ; damage
item(#OBJECT_MORNINGSTAR2)\attri3 = 15 ; critical
item(#OBJECT_MORNINGSTAR2)\attri4 = 2 ; hands
item(#OBJECT_MORNINGSTAR2)\MinLevel = 37
item(#OBJECT_MORNINGSTAR2)\MaxDurability = 350

item(#OBJECT_LICHT_HAMMER)\hash = "ITEM_Hammer_of_Light_(2H)"
item(#OBJECT_LICHT_HAMMER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_LICHT_HAMMER)\use_type = #USE_EQUIP
item(#OBJECT_LICHT_HAMMER)\klasse = #CLASS_HAMMER
item(#OBJECT_LICHT_HAMMER)\BaseValue = 1000
item(#OBJECT_LICHT_HAMMER)\weight = 7500
item(#OBJECT_LICHT_HAMMER)\magisch = 1
item(#OBJECT_LICHT_HAMMER)\attri1 = -1 ; attack bonus
item(#OBJECT_LICHT_HAMMER)\attri2 = 36 ; damage
item(#OBJECT_LICHT_HAMMER)\attri3 = 5 ; critical
item(#OBJECT_LICHT_HAMMER)\attri4 = 2 ; hands
item(#OBJECT_LICHT_HAMMER)\MinLevel = 45
item(#OBJECT_LICHT_HAMMER)\BaseEnchantments = #ENCHANT_LIGHT | #ENCHANT_MAGIC
item(#OBJECT_LICHT_HAMMER)\MaxDurability = 320

item(#OBJECT_GOLDENER_HAMMER)\hash = "ITEM_Golden_Warhammer"
item(#OBJECT_GOLDENER_HAMMER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_GOLDENER_HAMMER)\use_type = #USE_EQUIP
item(#OBJECT_GOLDENER_HAMMER)\klasse = #CLASS_HAMMER
item(#OBJECT_GOLDENER_HAMMER)\BaseValue = 120
item(#OBJECT_GOLDENER_HAMMER)\weight = 8200
item(#OBJECT_GOLDENER_HAMMER)\attri1 = 0 ; attack bonus
item(#OBJECT_GOLDENER_HAMMER)\attri2 = 36 ; damage
item(#OBJECT_GOLDENER_HAMMER)\attri3 = 8 ; critical
item(#OBJECT_GOLDENER_HAMMER)\attri4 = 1 ; hands
item(#OBJECT_GOLDENER_HAMMER)\MinLevel = 54
item(#OBJECT_GOLDENER_HAMMER)\MaxDurability = 400

item(#OBJECT_GIFT_HAMMER)\hash = "ITEM_Poison_Hammer_(2H)"
item(#OBJECT_GIFT_HAMMER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_GIFT_HAMMER)\use_type = #USE_EQUIP
item(#OBJECT_GIFT_HAMMER)\klasse = #CLASS_HAMMER
item(#OBJECT_GIFT_HAMMER)\BaseValue = 550
item(#OBJECT_GIFT_HAMMER)\weight = 7800
item(#OBJECT_GIFT_HAMMER)\magisch = #True
item(#OBJECT_GIFT_HAMMER)\attri1 = -1 ; attack bonus
item(#OBJECT_GIFT_HAMMER)\attri2 = 47 ; damage
item(#OBJECT_GIFT_HAMMER)\attri3 = 12 ; critical
item(#OBJECT_GIFT_HAMMER)\attri4 = 2 ; hands
item(#OBJECT_GIFT_HAMMER)\MinLevel = 60
item(#OBJECT_GIFT_HAMMER)\BaseEnchantments = #ENCHANT_POISON | #ENCHANT_MAGIC
item(#OBJECT_GIFT_HAMMER)\MaxDurability = 320

item(#OBJECT_GOLDENER_MORGENSTERN)\hash = "ITEM_Golden_Battlemace"
item(#OBJECT_GOLDENER_MORGENSTERN)\type = #ITEMTYPE_WEAPON
item(#OBJECT_GOLDENER_MORGENSTERN)\use_type = #USE_EQUIP
item(#OBJECT_GOLDENER_MORGENSTERN)\klasse = #CLASS_HAMMER
item(#OBJECT_GOLDENER_MORGENSTERN)\BaseValue = 130
item(#OBJECT_GOLDENER_MORGENSTERN)\weight = 6100
item(#OBJECT_GOLDENER_MORGENSTERN)\attri1 = 0 ; attack bonus
item(#OBJECT_GOLDENER_MORGENSTERN)\attri2 = 42 ; damage
item(#OBJECT_GOLDENER_MORGENSTERN)\attri3 = 8 ; critical
item(#OBJECT_GOLDENER_MORGENSTERN)\attri4 = 1 ; hands
item(#OBJECT_GOLDENER_MORGENSTERN)\MinLevel = 64
item(#OBJECT_GOLDENER_MORGENSTERN)\MaxDurability = 400

item(#OBJECT_SUNSTAR)\hash = "ITEM_Sunstar"
item(#OBJECT_SUNSTAR)\type = #ITEMTYPE_WEAPON
item(#OBJECT_SUNSTAR)\use_type = #USE_EQUIP
item(#OBJECT_SUNSTAR)\klasse = #CLASS_HAMMER
item(#OBJECT_SUNSTAR)\BaseValue = 1250
item(#OBJECT_SUNSTAR)\weight = 4300
item(#OBJECT_SUNSTAR)\magisch = #True
item(#OBJECT_SUNSTAR)\attri1 = -1      ;attack
item(#OBJECT_SUNSTAR)\attri2 = 44      ;damage
item(#OBJECT_SUNSTAR)\attri3 = 10     ;crit
item(#OBJECT_SUNSTAR)\attri4 = 1      ;Hands
item(#OBJECT_SUNSTAR)\MinLevel = 68
item(#OBJECT_SUNSTAR)\BaseEnchantments = #ENCHANT_MAGIC | #ENCHANT_FIRE | #ENCHANT_LIGHT
item(#OBJECT_SUNSTAR)\MaxDurability = 300

item(#OBJECT_MAUL)\hash = "ITEM_Maul_(2h)"
item(#OBJECT_MAUL)\type = #ITEMTYPE_WEAPON
item(#OBJECT_MAUL)\use_type = #USE_EQUIP
item(#OBJECT_MAUL)\klasse = #CLASS_HAMMER
item(#OBJECT_MAUL)\BaseValue = 80
item(#OBJECT_MAUL)\weight = 8800
item(#OBJECT_MAUL)\attri1 = -4   ;Attack
item(#OBJECT_MAUL)\attri2 = 64  ;Damage
item(#OBJECT_MAUL)\attri3 = 8  ;Critical
item(#OBJECT_MAUL)\attri4 = 2   ;2 handed
item(#OBJECT_MAUL)\magisch =  #True
item(#OBJECT_MAUL)\MinLevel = 82
item(#OBJECT_MAUL)\MaxDurability = 350

item(#OBJECT_PELTIER_HAMMER)\hash = "ITEM_Peltierhammer_(2H)"
item(#OBJECT_PELTIER_HAMMER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_PELTIER_HAMMER)\use_type = #USE_EQUIP
item(#OBJECT_PELTIER_HAMMER)\klasse = #CLASS_HAMMER
item(#OBJECT_PELTIER_HAMMER)\BaseValue = 4600
item(#OBJECT_PELTIER_HAMMER)\weight = 7800
item(#OBJECT_PELTIER_HAMMER)\magisch = 1
item(#OBJECT_PELTIER_HAMMER)\attri1 = -3 ; attack bonus
item(#OBJECT_PELTIER_HAMMER)\attri2 = 76 ; damage
item(#OBJECT_PELTIER_HAMMER)\attri3 = 12 ; critical
item(#OBJECT_PELTIER_HAMMER)\attri4 = 2 ; hands
item(#OBJECT_PELTIER_HAMMER)\MinLevel = 100
item(#OBJECT_PELTIER_HAMMER)\BaseEnchantments = #ENCHANT_FROSTAURA | #ENCHANT_MAGIC | #ENCHANT_COLD | #ENCHANT_FLAMEAURA | #ENCHANT_FIRE
item(#OBJECT_PELTIER_HAMMER)\MaxDurability = 320

;- WEAPONS: Exotic
; PEITSCHE
item(#OBJECT_WHIP)\hash = "ITEM_Whip"
item(#OBJECT_WHIP)\type = #ITEMTYPE_WEAPON
item(#OBJECT_WHIP)\use_type = #USE_EQUIP
item(#OBJECT_WHIP)\klasse = #CLASS_EXOTIC
item(#OBJECT_WHIP)\BaseValue = 10
item(#OBJECT_WHIP)\weight = 800
item(#OBJECT_WHIP)\attri1 = 2 ; attack bonus
item(#OBJECT_WHIP)\attri2 = 6 ; damage
item(#OBJECT_WHIP)\attri3 = 10 ; critical
item(#OBJECT_WHIP)\attri4 = 1 ; hands
item(#OBJECT_WHIP)\MinLevel = 7
item(#OBJECT_WHIP)\MaxDurability = 120

item(#OBJECT_SENSE1)\hash = "ITEM_Wooden_Sickle"
item(#OBJECT_SENSE1)\type = #ITEMTYPE_WEAPON
item(#OBJECT_SENSE1)\use_type = #USE_EQUIP
item(#OBJECT_SENSE1)\klasse = #CLASS_EXOTIC
item(#OBJECT_SENSE1)\BaseValue = 30
item(#OBJECT_SENSE1)\weight = 800
item(#OBJECT_SENSE1)\attri1 = 0 ; attack bonus
item(#OBJECT_SENSE1)\attri2 = 9 ; damage
item(#OBJECT_SENSE1)\attri3 = 15 ; critical
item(#OBJECT_SENSE1)\attri4 = 2 ; hands
item(#OBJECT_SENSE1)\MinLevel = 10
item(#OBJECT_SENSE1)\MaxDurability = 140

; NUNCHAKU
item(#OBJECT_NUNCHAKUS)\hash = "ITEM_Nunchakus_(2H)"
item(#OBJECT_NUNCHAKUS)\type = #ITEMTYPE_WEAPON
item(#OBJECT_NUNCHAKUS)\use_type = #USE_EQUIP
item(#OBJECT_NUNCHAKUS)\klasse = #CLASS_EXOTIC
item(#OBJECT_NUNCHAKUS)\BaseValue = 30
item(#OBJECT_NUNCHAKUS)\weight = 600
item(#OBJECT_NUNCHAKUS)\attri1 = 7 ; attack bonus
item(#OBJECT_NUNCHAKUS)\attri2 = 9 ; damage
item(#OBJECT_NUNCHAKUS)\attri3 = 3 ; critical
item(#OBJECT_NUNCHAKUS)\attri4 = 2 ; hands
item(#OBJECT_NUNCHAKUS)\MinLevel = 16
item(#OBJECT_NUNCHAKUS)\MaxDurability = 200

item(#OBJECT_SENSE2)\hash = "ITEM_Steel_Sickle"
item(#OBJECT_SENSE2)\type = #ITEMTYPE_WEAPON
item(#OBJECT_SENSE2)\use_type = #USE_EQUIP
item(#OBJECT_SENSE2)\klasse = #CLASS_EXOTIC
item(#OBJECT_SENSE2)\BaseValue = 50
item(#OBJECT_SENSE2)\weight = 1100
item(#OBJECT_SENSE2)\attri1 = 0 ; attack bonus
item(#OBJECT_SENSE2)\attri2 = 18 ; damage
item(#OBJECT_SENSE2)\attri3 = 19 ; critical
item(#OBJECT_SENSE2)\attri4 = 2 ; hands
item(#OBJECT_SENSE2)\MinLevel = 26
item(#OBJECT_SENSE2)\MaxDurability = 190

;Thunder Whip
item(#OBJECT_LIGHTNING_WHIP)\hash = "ITEM_Lightning_Whip"
item(#OBJECT_LIGHTNING_WHIP)\type = #ITEMTYPE_WEAPON
item(#OBJECT_LIGHTNING_WHIP)\use_type = #USE_EQUIP
item(#OBJECT_LIGHTNING_WHIP)\klasse = #CLASS_EXOTIC
item(#OBJECT_LIGHTNING_WHIP)\BaseValue = 250
item(#OBJECT_LIGHTNING_WHIP)\weight = 800
item(#OBJECT_LIGHTNING_WHIP)\attri1 = 2 ; attack bonus
item(#OBJECT_LIGHTNING_WHIP)\attri2 = 19 ; damage
item(#OBJECT_LIGHTNING_WHIP)\attri3 = 10 ; critical
item(#OBJECT_LIGHTNING_WHIP)\attri4 = 1 ; hands
item(#OBJECT_LIGHTNING_WHIP)\MinLevel = 34
item(#OBJECT_LIGHTNING_WHIP)\BaseEnchantments = #ENCHANT_MAGIC | #ENCHANT_LIGHTNING
item(#OBJECT_LIGHTNING_WHIP)\magisch = #True
item(#OBJECT_LIGHTNING_WHIP)\MaxDurability = 120

;- WEAPONS: Eldritch
item(#OBJECT_ELDRITCH_DAGGER)\hash = "ITEM_Eldritch_Dagger"
item(#OBJECT_ELDRITCH_DAGGER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_ELDRITCH_DAGGER)\use_type = #USE_EQUIP
item(#OBJECT_ELDRITCH_DAGGER)\klasse = #CLASS_DAGGER
item(#OBJECT_ELDRITCH_DAGGER)\BaseValue = 40
item(#OBJECT_ELDRITCH_DAGGER)\weight = 400
item(#OBJECT_ELDRITCH_DAGGER)\magisch = #True
item(#OBJECT_ELDRITCH_DAGGER)\attri1 = 2     ;attack
item(#OBJECT_ELDRITCH_DAGGER)\attri2 = 4     ;damage
item(#OBJECT_ELDRITCH_DAGGER)\attri3 = 25    ;crit
item(#OBJECT_ELDRITCH_DAGGER)\attri4 = 1     ;hands
item(#OBJECT_ELDRITCH_DAGGER)\MinLevel = 0 ;does not appear normally
item(#OBJECT_ELDRITCH_DAGGER)\BaseEnchantments = #ENCHANT_MAGIC
item(#OBJECT_ELDRITCH_DAGGER)\MaxDurability = 100

item(#OBJECT_ELDRITCH_STAFF)\hash = "ITEM_Eldritch_Staff"
item(#OBJECT_ELDRITCH_STAFF)\type = #ITEMTYPE_WEAPON
item(#OBJECT_ELDRITCH_STAFF)\use_type = #USE_EQUIP
item(#OBJECT_ELDRITCH_STAFF)\klasse = #CLASS_POLEARM
item(#OBJECT_ELDRITCH_STAFF)\BaseValue = 40
item(#OBJECT_ELDRITCH_STAFF)\weight = 2500
item(#OBJECT_ELDRITCH_STAFF)\magisch = #True
item(#OBJECT_ELDRITCH_STAFF)\attri1 = 6     ;attack
item(#OBJECT_ELDRITCH_STAFF)\attri2 = 8    ;damage
item(#OBJECT_ELDRITCH_STAFF)\attri3 = 0    ;crit
item(#OBJECT_ELDRITCH_STAFF)\attri4 = 2     ;hands
item(#OBJECT_ELDRITCH_STAFF)\MinLevel = 0 ;does not appear normally
item(#OBJECT_ELDRITCH_STAFF)\BaseEnchantments = #ENCHANT_MAGIC
item(#OBJECT_ELDRITCH_STAFF)\MaxDurability = 250

item(#OBJECT_ELDRITCH_RAPIER)\hash = "ITEM_Eldritch_Rapier"
item(#OBJECT_ELDRITCH_RAPIER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_ELDRITCH_RAPIER)\use_type = #USE_EQUIP
item(#OBJECT_ELDRITCH_RAPIER)\klasse = #CLASS_SHORTBLADE
item(#OBJECT_ELDRITCH_RAPIER)\BaseValue = 40
item(#OBJECT_ELDRITCH_RAPIER)\weight = 2500
item(#OBJECT_ELDRITCH_RAPIER)\magisch = #True
item(#OBJECT_ELDRITCH_RAPIER)\attri1 = 4     ;attack
item(#OBJECT_ELDRITCH_RAPIER)\attri2 = 7     ;damage
item(#OBJECT_ELDRITCH_RAPIER)\attri3 = 15    ;crit
item(#OBJECT_ELDRITCH_RAPIER)\attri4 = 1     ;hands
item(#OBJECT_ELDRITCH_RAPIER)\MinLevel = 0 ;does not appear normally
item(#OBJECT_ELDRITCH_RAPIER)\BaseEnchantments = #ENCHANT_MAGIC
item(#OBJECT_ELDRITCH_RAPIER)\MaxDurability = 150

item(#OBJECT_ELDRITCH_SWORD)\hash = "ITEM_Eldritch_Sword"
item(#OBJECT_ELDRITCH_SWORD)\type = #ITEMTYPE_WEAPON
item(#OBJECT_ELDRITCH_SWORD)\use_type = #USE_EQUIP
item(#OBJECT_ELDRITCH_SWORD)\klasse = #CLASS_LONGBLADE
item(#OBJECT_ELDRITCH_SWORD)\BaseValue = 40
item(#OBJECT_ELDRITCH_SWORD)\weight = 4000
item(#OBJECT_ELDRITCH_SWORD)\magisch = #True
item(#OBJECT_ELDRITCH_SWORD)\attri1 = 2     ;attack
item(#OBJECT_ELDRITCH_SWORD)\attri2 = 10     ;damage
item(#OBJECT_ELDRITCH_SWORD)\attri3 = 10    ;crit
item(#OBJECT_ELDRITCH_SWORD)\attri4 = 1     ;hands
item(#OBJECT_ELDRITCH_SWORD)\MinLevel = 0 ;does not appear normally
item(#OBJECT_ELDRITCH_SWORD)\BaseEnchantments = #ENCHANT_MAGIC
item(#OBJECT_ELDRITCH_SWORD)\MaxDurability = 240

item(#OBJECT_ELDRITCH_SPEAR)\hash = "ITEM_Eldritch_Spear"
item(#OBJECT_ELDRITCH_SPEAR)\type = #ITEMTYPE_WEAPON
item(#OBJECT_ELDRITCH_SPEAR)\use_type = #USE_EQUIP
item(#OBJECT_ELDRITCH_SPEAR)\klasse = #CLASS_POLEARM
item(#OBJECT_ELDRITCH_SPEAR)\BaseValue = 40
item(#OBJECT_ELDRITCH_SPEAR)\weight = 3000
item(#OBJECT_ELDRITCH_SPEAR)\magisch = #True
item(#OBJECT_ELDRITCH_SPEAR)\attri1 = 5     ;attack
item(#OBJECT_ELDRITCH_SPEAR)\attri2 = 17    ;damage
item(#OBJECT_ELDRITCH_SPEAR)\attri3 = 20    ;crit
item(#OBJECT_ELDRITCH_SPEAR)\attri4 = 2     ;hands
item(#OBJECT_ELDRITCH_SPEAR)\MinLevel = 0 ;does not appear normally
item(#OBJECT_ELDRITCH_SPEAR)\BaseEnchantments = #ENCHANT_MAGIC
item(#OBJECT_ELDRITCH_SPEAR)\MaxDurability = 180

item(#OBJECT_ELDRITCH_AXE)\hash = "ITEM_Eldritch_Axe"
item(#OBJECT_ELDRITCH_AXE)\type = #ITEMTYPE_WEAPON
item(#OBJECT_ELDRITCH_AXE)\use_type = #USE_EQUIP
item(#OBJECT_ELDRITCH_AXE)\klasse = #CLASS_AXE
item(#OBJECT_ELDRITCH_AXE)\BaseValue = 40
item(#OBJECT_ELDRITCH_AXE)\weight = 4000
item(#OBJECT_ELDRITCH_AXE)\magisch = #True
item(#OBJECT_ELDRITCH_AXE)\attri1 = 1    ;attack
item(#OBJECT_ELDRITCH_AXE)\attri2 = 15    ;damage
item(#OBJECT_ELDRITCH_AXE)\attri3 = 15    ;crit
item(#OBJECT_ELDRITCH_AXE)\attri4 = 1     ;hands
item(#OBJECT_ELDRITCH_AXE)\MinLevel = 0 ;does not appear normally
item(#OBJECT_ELDRITCH_AXE)\BaseEnchantments = #ENCHANT_MAGIC
item(#OBJECT_ELDRITCH_AXE)\MaxDurability = 350

item(#OBJECT_ELDRITCH_HAMMER)\hash = "ITEM_Eldritch_Hammer"
item(#OBJECT_ELDRITCH_HAMMER)\type = #ITEMTYPE_WEAPON
item(#OBJECT_ELDRITCH_HAMMER)\use_type = #USE_EQUIP
item(#OBJECT_ELDRITCH_HAMMER)\klasse = #CLASS_HAMMER
item(#OBJECT_ELDRITCH_HAMMER)\BaseValue = 40
item(#OBJECT_ELDRITCH_HAMMER)\weight = 4000
item(#OBJECT_ELDRITCH_HAMMER)\magisch = #True
item(#OBJECT_ELDRITCH_HAMMER)\attri1 = -2     ;attack
item(#OBJECT_ELDRITCH_HAMMER)\attri2 = 20     ;damage
item(#OBJECT_ELDRITCH_HAMMER)\attri3 = 0     ;crit
item(#OBJECT_ELDRITCH_HAMMER)\attri4 = 1     ;hands
item(#OBJECT_ELDRITCH_HAMMER)\MinLevel = 0 ;does not appear normally
item(#OBJECT_ELDRITCH_HAMMER)\BaseEnchantments = #ENCHANT_MAGIC
item(#OBJECT_ELDRITCH_HAMMER)\MaxDurability = 400

item(#OBJECT_ELDRITCH_HALBERD)\hash = "ITEM_Eldritch_Halberd"
item(#OBJECT_ELDRITCH_HALBERD)\type = #ITEMTYPE_WEAPON
item(#OBJECT_ELDRITCH_HALBERD)\use_type = #USE_EQUIP
item(#OBJECT_ELDRITCH_HALBERD)\klasse = #CLASS_POLEARM
item(#OBJECT_ELDRITCH_HALBERD)\BaseValue = 40
item(#OBJECT_ELDRITCH_HALBERD)\weight = 4400
item(#OBJECT_ELDRITCH_HALBERD)\magisch = #True
item(#OBJECT_ELDRITCH_HALBERD)\attri1 = 2     ;attack
item(#OBJECT_ELDRITCH_HALBERD)\attri2 = 24     ;damage
item(#OBJECT_ELDRITCH_HALBERD)\attri3 = 13     ;crit
item(#OBJECT_ELDRITCH_HALBERD)\attri4 = 2     ;hands
item(#OBJECT_ELDRITCH_HALBERD)\MinLevel = 0 ;does not appear normally
item(#OBJECT_ELDRITCH_HALBERD)\BaseEnchantments = #ENCHANT_MAGIC
item(#OBJECT_ELDRITCH_HALBERD)\MaxDurability = 250

; ----------------------------------------------------------------------------------------------------------------------
;- RANGED WEAPONS
;Bei Munition: attri1=Anzahl attri2=attack attri3=damage attri4=critical
;    Status: 1=verzaubert, 2=vergiftet

item(#OBJECT_BOGEN)\hash = "ITEM_Bow"
item(#OBJECT_BOGEN)\type = #ITEMTYPE_BOW
item(#OBJECT_BOGEN)\use_type = #USE_EQUIP
item(#OBJECT_BOGEN)\BaseValue = 45
item(#OBJECT_BOGEN)\weight = 2200
item(#OBJECT_BOGEN)\attri1 = 1 ; attack bonus
item(#OBJECT_BOGEN)\attri2 = 3 ; damage bonus
item(#OBJECT_BOGEN)\attri3 = 10 ; Crit bonus
item(#OBJECT_BOGEN)\attri4 = 2
item(#OBJECT_BOGEN)\MinLevel = 1

item(#OBJECT_ARMBRUST)\hash = "ITEM_Crossbow"
item(#OBJECT_ARMBRUST)\type = #ITEMTYPE_BOW
item(#OBJECT_ARMBRUST)\use_type = #USE_EQUIP
item(#OBJECT_ARMBRUST)\BaseValue = 55
item(#OBJECT_ARMBRUST)\weight = 3600
item(#OBJECT_ARMBRUST)\attri1 = 3 ; attack bonus
item(#OBJECT_ARMBRUST)\attri2 = 4 ; damage bonus
item(#OBJECT_ARMBRUST)\attri3 = 10 ; Crit bonus
item(#OBJECT_ARMBRUST)\attri4 = 2
item(#OBJECT_ARMBRUST)\MinLevel = 1

item(#OBJECT_HEAVY_CROSSBOW)\hash = "ITEM_Heavy_Crossbow"
item(#OBJECT_HEAVY_CROSSBOW)\type = #ITEMTYPE_BOW
item(#OBJECT_HEAVY_CROSSBOW)\use_type = #USE_EQUIP
item(#OBJECT_HEAVY_CROSSBOW)\BaseValue = 90
item(#OBJECT_HEAVY_CROSSBOW)\weight = 4500
item(#OBJECT_HEAVY_CROSSBOW)\attri1 = 3 ; attack bonus
item(#OBJECT_HEAVY_CROSSBOW)\attri2 = 6 ; damage bonus
item(#OBJECT_HEAVY_CROSSBOW)\attri3 = 8 ; Crit bonus
item(#OBJECT_HEAVY_CROSSBOW)\attri4 = 2
item(#OBJECT_HEAVY_CROSSBOW)\MinLevel = 3

item(#OBJECT_BOGEN_GRUEN)\hash = "ITEM_Bow_of_the_Elves"
item(#OBJECT_BOGEN_GRUEN)\type = #ITEMTYPE_BOW
item(#OBJECT_BOGEN_GRUEN)\use_type = #USE_EQUIP
item(#OBJECT_BOGEN_GRUEN)\BaseValue = 45
item(#OBJECT_BOGEN_GRUEN)\weight = 1800
item(#OBJECT_BOGEN_GRUEN)\magisch = #True
item(#OBJECT_BOGEN_GRUEN)\attri1 = 2 ; attack bonus
item(#OBJECT_BOGEN_GRUEN)\attri2 = 5 ; damage bonus
item(#OBJECT_BOGEN_GRUEN)\attri3 = 10 ; Crit bonus
item(#OBJECT_BOGEN_GRUEN)\attri4 = 2
item(#OBJECT_BOGEN_GRUEN)\BaseEnchantments = #ENCHANT_MAGIC
item(#OBJECT_BOGEN_GRUEN)\MinLevel = 4

item(#OBJECT_ZAUBERBOGEN)\hash = "ITEM_Magic_Bow"
item(#OBJECT_ZAUBERBOGEN)\type = #ITEMTYPE_BOW
item(#OBJECT_ZAUBERBOGEN)\use_type = #USE_EQUIP
item(#OBJECT_ZAUBERBOGEN)\BaseValue = 300
item(#OBJECT_ZAUBERBOGEN)\weight = 2300
item(#OBJECT_ZAUBERBOGEN)\magisch = 1
item(#OBJECT_ZAUBERBOGEN)\attri1 = 3 ; attack bonus
item(#OBJECT_ZAUBERBOGEN)\attri2 = 8 ; damage bonus
item(#OBJECT_ZAUBERBOGEN)\attri3 = 10 ; Crit bonus
item(#OBJECT_ZAUBERBOGEN)\attri4 = 2
item(#OBJECT_ZAUBERBOGEN)\BaseEnchantments = #ENCHANT_MAGIC
item(#OBJECT_ZAUBERBOGEN)\MinLevel = 10

item(#OBJECT_SCHLEUDER)\hash = "ITEM_Sling"
item(#OBJECT_SCHLEUDER)\type = #ITEMTYPE_BOW
item(#OBJECT_SCHLEUDER)\use_type = #USE_EQUIP
item(#OBJECT_SCHLEUDER)\BaseValue = 15
item(#OBJECT_SCHLEUDER)\weight = 200
item(#OBJECT_SCHLEUDER)\attri1 = 1 ; attack bonus
item(#OBJECT_SCHLEUDER)\attri2 = 2 ; damage bonus
item(#OBJECT_SCHLEUDER)\attri3 = 5 ; Crit bonus
item(#OBJECT_SCHLEUDER)\attri4 = 2
item(#OBJECT_SCHLEUDER)\MinLevel = 1

item(#OBJECT_STAHLKUGELN)\hash = "ITEM_Steel_Balls"
item(#OBJECT_STAHLKUGELN)\type = #ITEMTYPE_AMMUNITION
item(#OBJECT_STAHLKUGELN)\use_type = #USE_EQUIP
item(#OBJECT_STAHLKUGELN)\BaseValue = 4
item(#OBJECT_STAHLKUGELN)\weight = 20
item(#OBJECT_STAHLKUGELN)\attri1 = 20 ; stack size
item(#OBJECT_STAHLKUGELN)\attri2 = 1 ; attack bonus
item(#OBJECT_STAHLKUGELN)\attri3 = 1 ; damage bonus
item(#OBJECT_STAHLKUGELN)\attri4 = 5 ; Crit bonus
item(#OBJECT_STAHLKUGELN)\Stackable = #True
item(#OBJECT_STAHLKUGELN)\MinLevel = 1

item(#OBJECT_STEINE)\hash = "ITEM_Stones"
item(#OBJECT_STEINE)\type = #ITEMTYPE_AMMUNITION
item(#OBJECT_STEINE)\use_type = #USE_EQUIP
item(#OBJECT_STEINE)\BaseValue = 4
item(#OBJECT_STEINE)\weight = 40
item(#OBJECT_STEINE)\attri1 = 10 ; stack size
item(#OBJECT_STEINE)\attri2 = 0 ; attack bonus
item(#OBJECT_STEINE)\attri3 = 1 ; damage bonus
item(#OBJECT_STEINE)\attri4 = 5 ; Crit bonus
item(#OBJECT_STEINE)\Stackable = #True
item(#OBJECT_STEINE)\MinLevel = 1

item(#OBJECT_ZAUBERPFEIL)\hash = "ITEM_Elven_Arrows"
item(#OBJECT_ZAUBERPFEIL)\type = #ITEMTYPE_AMMUNITION
item(#OBJECT_ZAUBERPFEIL)\use_type = #USE_EQUIP
item(#OBJECT_ZAUBERPFEIL)\BaseValue = 10
item(#OBJECT_ZAUBERPFEIL)\weight = 20
item(#OBJECT_ZAUBERPFEIL)\magisch = 1
item(#OBJECT_ZAUBERPFEIL)\attri1 = 20 ; stack size
item(#OBJECT_ZAUBERPFEIL)\attri2 = 2 ; attack bonus
item(#OBJECT_ZAUBERPFEIL)\attri3 = 3 ; damage bonus
item(#OBJECT_ZAUBERPFEIL)\attri4 = 15 ; Crit bonus
item(#OBJECT_ZAUBERPFEIL)\BaseEnchantments = #ENCHANT_MAGIC
item(#OBJECT_ZAUBERPFEIL)\Stackable = #True
item(#OBJECT_ZAUBERPFEIL)\MinLevel = 2

item(#OBJECT_PFEIL)\hash = "ITEM_Arrows"
item(#OBJECT_PFEIL)\type = #ITEMTYPE_AMMUNITION
item(#OBJECT_PFEIL)\use_type = #USE_EQUIP
item(#OBJECT_PFEIL)\BaseValue = 4
item(#OBJECT_PFEIL)\weight = 30
item(#OBJECT_PFEIL)\BaseEnchantments = 0
item(#OBJECT_PFEIL)\attri1 = 10 ; stack size
item(#OBJECT_PFEIL)\attri2 = 0 ; attack bonus
item(#OBJECT_PFEIL)\attri3 = 1 ; damage bonus
item(#OBJECT_PFEIL)\attri4 = 5 ; Crit bonus
item(#OBJECT_PFEIL)\Stackable = #True
item(#OBJECT_PFEIL)\MinLevel = 1

item(#OBJECT_PFEILE_SCHWARZ)\hash = "ITEM_Ogre_Arrows"
item(#OBJECT_PFEILE_SCHWARZ)\type = #ITEMTYPE_AMMUNITION
item(#OBJECT_PFEILE_SCHWARZ)\use_type = #USE_EQUIP
item(#OBJECT_PFEILE_SCHWARZ)\BaseValue = 66
item(#OBJECT_PFEILE_SCHWARZ)\weight = 30
item(#OBJECT_PFEILE_SCHWARZ)\magisch = 1
item(#OBJECT_PFEILE_SCHWARZ)\attri1 = 10  ; Amount
item(#OBJECT_PFEILE_SCHWARZ)\attri2 = 0   ; Att
item(#OBJECT_PFEILE_SCHWARZ)\attri3 = 19   ; Dam
item(#OBJECT_PFEILE_SCHWARZ)\attri4 = 5   ; Crit
item(#OBJECT_PFEILE_SCHWARZ)\Stackable = #True
item(#OBJECT_PFEILE_SCHWARZ)\MinLevel = 15

item(#OBJECT_PFEIL1)\hash = "ITEM_Exploding_Arrows"
item(#OBJECT_PFEIL1)\type = #ITEMTYPE_AMMUNITION
item(#OBJECT_PFEIL1)\use_type = #USE_EQUIP
item(#OBJECT_PFEIL1)\BaseValue = 42
item(#OBJECT_PFEIL1)\weight = 30
item(#OBJECT_PFEIL1)\magisch = 1
item(#OBJECT_PFEIL1)\attri1 = 10  ; Amount
item(#OBJECT_PFEIL1)\attri2 = 0   ; Att
item(#OBJECT_PFEIL1)\attri3 = 3   ; Dam
item(#OBJECT_PFEIL1)\attri4 = 5   ; Crit
item(#OBJECT_PFEIL1)\BaseEnchantments = #ENCHANT_MAGIC | #ENCHANT_FIRE | #ENCHANT_EXPLODING
item(#OBJECT_PFEIL1)\Stackable = #True
item(#OBJECT_PFEIL1)\MinLevel = 10

item(#OBJECT_PFEIL2)\hash = "ITEM_Naga_Arrows"
item(#OBJECT_PFEIL2)\type = #ITEMTYPE_AMMUNITION
item(#OBJECT_PFEIL2)\use_type = #USE_EQUIP
item(#OBJECT_PFEIL2)\BaseValue = 12
item(#OBJECT_PFEIL2)\weight = 30
item(#OBJECT_PFEIL2)\magisch = 1
item(#OBJECT_PFEIL2)\attri1 = 10  ; Amount
item(#OBJECT_PFEIL2)\attri2 = 0   ; Att
item(#OBJECT_PFEIL2)\attri3 = 2   ; Dam
item(#OBJECT_PFEIL2)\attri4 = 5   ; Crit
item(#OBJECT_PFEIL2)\BaseEnchantments = #ENCHANT_MAGIC | #ENCHANT_POISON
item(#OBJECT_PFEIL2)\Stackable = #True
item(#OBJECT_PFEIL2)\MinLevel = 3

item(#OBJECT_PFEIL3)\hash = "ITEM_Freezing_Arrows"
item(#OBJECT_PFEIL3)\type = #ITEMTYPE_AMMUNITION
item(#OBJECT_PFEIL3)\use_type = #USE_EQUIP
item(#OBJECT_PFEIL3)\BaseValue = 37
item(#OBJECT_PFEIL3)\weight = 30
item(#OBJECT_PFEIL3)\magisch = 1
item(#OBJECT_PFEIL3)\attri1 = 10  ; Amount
item(#OBJECT_PFEIL3)\attri2 = 0   ; Att
item(#OBJECT_PFEIL3)\attri3 = 4   ; Dam
item(#OBJECT_PFEIL3)\attri4 = 5   ; Crit
item(#OBJECT_PFEIL3)\BaseEnchantments = #ENCHANT_MAGIC | #ENCHANT_COLD | #ENCHANT_ICERAY
item(#OBJECT_PFEIL3)\Stackable = #True
item(#OBJECT_PFEIL3)\MinLevel = 6

item(#OBJECT_PFEIL4)\hash = "ITEM_Aiming_Arrows"
item(#OBJECT_PFEIL4)\type = #ITEMTYPE_AMMUNITION
item(#OBJECT_PFEIL4)\use_type = #USE_EQUIP
item(#OBJECT_PFEIL4)\BaseValue = 17
item(#OBJECT_PFEIL4)\weight = 30
item(#OBJECT_PFEIL4)\magisch = 1
item(#OBJECT_PFEIL4)\attri1 = 10  ; Amount
item(#OBJECT_PFEIL4)\attri2 = 0   ; Att
item(#OBJECT_PFEIL4)\attri3 = 5   ; Dam
item(#OBJECT_PFEIL4)\attri4 = 15   ; Crit
item(#OBJECT_PFEIL4)\BaseEnchantments = #ENCHANT_MAGIC | #ENCHANT_TRUESTRIKE
item(#OBJECT_PFEIL4)\Stackable = #True
item(#OBJECT_PFEIL4)\MinLevel = 14

item(#OBJECT_KOECHER)\hash = "ITEM_Magic_Arrows"
item(#OBJECT_KOECHER)\type = #ITEMTYPE_AMMUNITION
item(#OBJECT_KOECHER)\use_type = #USE_EQUIP
item(#OBJECT_KOECHER)\BaseValue = 2
item(#OBJECT_KOECHER)\weight = 30
item(#OBJECT_KOECHER)\magisch = #True
item(#OBJECT_KOECHER)\attri1 = 10 ; stack size
item(#OBJECT_KOECHER)\attri2 = 1 ; attack bonus
item(#OBJECT_KOECHER)\attri3 = 4 ; damage bonus
item(#OBJECT_KOECHER)\attri4 = 10 ; Crit bonus
item(#OBJECT_KOECHER)\Stackable = #True
item(#OBJECT_KOECHER)\BaseEnchantments = #ENCHANT_MAGIC
item(#OBJECT_KOECHER)\MinLevel = 7


; ----------------------------------------------------------------------------------------------------------------------
;attri1 = encumbrance
;attri2 = min 
;attri3 = max
; Status: 3=verzaubert

;- ARMOR: Helmets
item(#OBJECT_HELM1)\hash = "ITEM_Leather_Helmet"
item(#OBJECT_HELM1)\type = #ITEMTYPE_HELMET
item(#OBJECT_HELM1)\use_type = #USE_EQUIP
item(#OBJECT_HELM1)\BaseValue = 5
item(#OBJECT_HELM1)\weight = 800
item(#OBJECT_HELM1)\attri1 = 1 ; encumbrance
item(#OBJECT_HELM1)\attri2 = 1 ; armor min
item(#OBJECT_HELM1)\attri3 = 2 ; armor max
item(#OBJECT_HELM1)\MinLevel = 1
item(#OBJECT_HELM1)\MaxDurability = 100

; Knochenhelm
item(#OBJECT_HELM2)\hash = "ITEM_Bone_Helmet"
item(#OBJECT_HELM2)\type = #ITEMTYPE_HELMET
item(#OBJECT_HELM2)\use_type = #USE_EQUIP
item(#OBJECT_HELM2)\BaseValue = 10
item(#OBJECT_HELM2)\weight = 1200
item(#OBJECT_HELM2)\attri1 = 1 ; encumbrance
item(#OBJECT_HELM2)\attri2 = 2 ; armor min
item(#OBJECT_HELM2)\attri3 = 2 ; armor max
item(#OBJECT_HELM2)\MinLevel = 4
item(#OBJECT_HELM2)\MaxDurability = 200

; invisisbility
item(#OBJECT_TARNKAPPE)\hash = "ITEM_Magic_Cap"
item(#OBJECT_TARNKAPPE)\type = #ITEMTYPE_HELMET
item(#OBJECT_TARNKAPPE)\use_type = #USE_EQUIP
item(#OBJECT_TARNKAPPE)\BaseValue = 2000
item(#OBJECT_TARNKAPPE)\weight = 400
item(#OBJECT_TARNKAPPE)\attri1 = 5 ;high encumberance
item(#OBJECT_TARNKAPPE)\attri2 = 0 ; armor min
item(#OBJECT_TARNKAPPE)\attri3 = 0 ; armor max
item(#OBJECT_TARNKAPPE)\MinLevel = 30
item(#OBJECT_TARNKAPPE)\MaxDurability = 50

item(#OBJECT_FEDERHUT)\hash = "ITEM_Cap_of_the_Master_Archer"
item(#OBJECT_FEDERHUT)\type = #ITEMTYPE_HELMET
item(#OBJECT_FEDERHUT)\use_type = #USE_EQUIP
item(#OBJECT_FEDERHUT)\BaseValue = 400
item(#OBJECT_FEDERHUT)\weight = 200
item(#OBJECT_FEDERHUT)\attri3 = 10
item(#OBJECT_FEDERHUT)\magisch = #True
item(#OBJECT_FEDERHUT)\MinLevel = 7
item(#OBJECT_FEDERHUT)\MaxDurability = 110

item(#OBJECT_ZAUBERERHUT)\hash = "ITEM_Hat_of_the_Archmage"
item(#OBJECT_ZAUBERERHUT)\type = #ITEMTYPE_HELMET
item(#OBJECT_ZAUBERERHUT)\use_type = #USE_EQUIP
item(#OBJECT_ZAUBERERHUT)\BaseValue = 800
item(#OBJECT_ZAUBERERHUT)\weight = 300
item(#OBJECT_ZAUBERERHUT)\magisch = #True
item(#OBJECT_ZAUBERERHUT)\MinLevel = 15
item(#OBJECT_ZAUBERERHUT)\MaxDurability = 80

item(#OBJECT_GRUENERHELM)\hash = "ITEM_Helmet_of_the_Green_Knight"
item(#OBJECT_GRUENERHELM)\type = #ITEMTYPE_HELMET
item(#OBJECT_GRUENERHELM)\use_type = #USE_EQUIP
item(#OBJECT_GRUENERHELM)\BaseValue = 350
item(#OBJECT_GRUENERHELM)\weight = 1100
item(#OBJECT_GRUENERHELM)\attri1 = 1 ; encumbrance
item(#OBJECT_GRUENERHELM)\attri2 = 0 ; armor min
item(#OBJECT_GRUENERHELM)\attri3 = 8 ; armor max
item(#OBJECT_GRUENERHELM)\magisch = #True
item(#OBJECT_GRUENERHELM)\MinLevel = 10
item(#OBJECT_GRUENERHELM)\MaxDurability = 180

item(#OBJECT_MUETZE)\hash = "ITEM_Leather_Hat"
item(#OBJECT_MUETZE)\type = #ITEMTYPE_HELMET
item(#OBJECT_MUETZE)\use_type = #USE_EQUIP
item(#OBJECT_MUETZE)\BaseValue = 4
item(#OBJECT_MUETZE)\weight = 200
item(#OBJECT_MUETZE)\attri1 = 1 ; encumbrance
item(#OBJECT_MUETZE)\attri2 = 0 ; armor min
item(#OBJECT_MUETZE)\attri3 = 1 ; armor max
item(#OBJECT_MUETZE)\MinLevel = 1
item(#OBJECT_MUETZE)\MaxDurability = 100

item(#OBJECT_HELM_WEISS)\hash = "ITEM_Helm_of_Mana"
item(#OBJECT_HELM_WEISS)\type = #ITEMTYPE_HELMET
item(#OBJECT_HELM_WEISS)\use_type = #USE_EQUIP
item(#OBJECT_HELM_WEISS)\BaseValue = 150
item(#OBJECT_HELM_WEISS)\weight = 1100
item(#OBJECT_HELM_WEISS)\attri1 = 2 ; encumbrance
item(#OBJECT_HELM_WEISS)\attri2 = 1 ; armor min
item(#OBJECT_HELM_WEISS)\attri3 = 2 ; armor max
item(#OBJECT_HELM_WEISS)\magisch = #True
item(#OBJECT_HELM_WEISS)\MinLevel = 10
item(#OBJECT_HELM_WEISS)\MaxDurability = 100

item(#OBJECT_ADVENTURER_HAT)\hash = "ITEM_Adventurer's_Hat"
item(#OBJECT_ADVENTURER_HAT)\type = #ITEMTYPE_HELMET
item(#OBJECT_ADVENTURER_HAT)\use_type = #USE_EQUIP
item(#OBJECT_ADVENTURER_HAT)\BaseValue = 150
item(#OBJECT_ADVENTURER_HAT)\weight = 200
item(#OBJECT_ADVENTURER_HAT)\attri1 = 0 ; encumbrance
item(#OBJECT_ADVENTURER_HAT)\attri2 = 0 ; armor min
item(#OBJECT_ADVENTURER_HAT)\attri3 = 0 ; armor max
item(#OBJECT_ADVENTURER_HAT)\magisch = #True
item(#OBJECT_ADVENTURER_HAT)\MinLevel = 6
item(#OBJECT_ADVENTURER_HAT)\MaxDurability = 60

item(#OBJECT_STAHLHELM1)\hash = "ITEM_Steel_Helmet"
item(#OBJECT_STAHLHELM1)\type = #ITEMTYPE_HELMET
item(#OBJECT_STAHLHELM1)\use_type = #USE_EQUIP
item(#OBJECT_STAHLHELM1)\BaseValue = 25
item(#OBJECT_STAHLHELM1)\weight = 1800
item(#OBJECT_STAHLHELM1)\attri1 = 2 ; encumbrance
item(#OBJECT_STAHLHELM1)\attri2 = 2 ; armor min
item(#OBJECT_STAHLHELM1)\attri3 = 3 ; armor max
item(#OBJECT_STAHLHELM1)\MinLevel = 4
item(#OBJECT_STAHLHELM1)\MaxDurability = 200

item(#OBJECT_STAHLHELM2)\hash = "ITEM_Steel_Helmet_with_Chain"
item(#OBJECT_STAHLHELM2)\type = #ITEMTYPE_HELMET
item(#OBJECT_STAHLHELM2)\use_type = #USE_EQUIP
item(#OBJECT_STAHLHELM2)\BaseValue = 35
item(#OBJECT_STAHLHELM2)\weight = 2100
item(#OBJECT_STAHLHELM2)\attri1 = 3 ; encumbrance
item(#OBJECT_STAHLHELM2)\attri2 = 2 ; armor min
item(#OBJECT_STAHLHELM2)\attri3 = 4 ; armor max
item(#OBJECT_STAHLHELM2)\MinLevel = 7
item(#OBJECT_STAHLHELM2)\MaxDurability = 200

item(#OBJECT_KRONE1)\hash = "ITEM_Crown_of_the_Sidhe_Queen"
item(#OBJECT_KRONE1)\type = #ITEMTYPE_HELMET
item(#OBJECT_KRONE1)\use_type = #USE_EQUIP
item(#OBJECT_KRONE1)\qualitaet = #QUALITY_LOW
item(#OBJECT_KRONE1)\BaseValue = 200
item(#OBJECT_KRONE1)\weight = 2700
item(#OBJECT_KRONE1)\attri1 = 0 ; encumbrance
item(#OBJECT_KRONE1)\attri2 = 0 ; armor min
item(#OBJECT_KRONE1)\attri3 = 1 ; armor max
item(#OBJECT_KRONE1)\magisch = 1
item(#OBJECT_KRONE1)\MinLevel = 3
item(#OBJECT_KRONE1)\MaxDurability = 75

item(#OBJECT_KRONE2)\hash = "ITEM_Crown_of_the_Dragons"
item(#OBJECT_KRONE2)\type = #ITEMTYPE_HELMET
item(#OBJECT_KRONE2)\use_type = #USE_EQUIP
item(#OBJECT_KRONE2)\qualitaet = #QUALITY_LOW
item(#OBJECT_KRONE2)\BaseValue = 200
item(#OBJECT_KRONE2)\weight = 2800
item(#OBJECT_KRONE2)\attri1 = 0 ; encumbrance
item(#OBJECT_KRONE2)\attri2 = 0 ; armor min
item(#OBJECT_KRONE2)\attri3 = 1 ; armor max
item(#OBJECT_KRONE2)\magisch = 1
item(#OBJECT_KRONE2)\MinLevel = 3
item(#OBJECT_KRONE2)\MaxDurability = 75

;- ARMOR: Boots
item(#OBJECT_STIEFEL1)\hash = "ITEM_Leather_Boots"
item(#OBJECT_STIEFEL1)\type = #ITEMTYPE_BOOTS
item(#OBJECT_STIEFEL1)\use_type = #USE_EQUIP
item(#OBJECT_STIEFEL1)\BaseValue = 20
item(#OBJECT_STIEFEL1)\weight = 1200
item(#OBJECT_STIEFEL1)\attri1 = 0 ; encumbrance
item(#OBJECT_STIEFEL1)\attri2 = 0 ; armor min
item(#OBJECT_STIEFEL1)\attri3 = 1 ; armor max
item(#OBJECT_STIEFEL1)\MinLevel = 1
item(#OBJECT_STIEFEL1)\MaxDurability = 150

item(#OBJECT_STIEFEL2)\hash = "ITEM_Leather_Boots"
item(#OBJECT_STIEFEL2)\type = #ITEMTYPE_BOOTS
item(#OBJECT_STIEFEL2)\use_type = #USE_EQUIP
item(#OBJECT_STIEFEL2)\BaseValue = 40
item(#OBJECT_STIEFEL2)\weight = 1400
item(#OBJECT_STIEFEL2)\attri1 = 1 ; encumbrance
item(#OBJECT_STIEFEL2)\attri2 = 1 ; armor min
item(#OBJECT_STIEFEL2)\attri3 = 2 ; armor max
item(#OBJECT_STIEFEL2)\MinLevel = 4
item(#OBJECT_STIEFEL2)\MaxDurability = 170

item(#OBJECT_PLATED_GREAVES)\hash = "ITEM_Plated_Greaves"
item(#OBJECT_PLATED_GREAVES)\type = #ITEMTYPE_BOOTS
item(#OBJECT_PLATED_GREAVES)\use_type = #USE_EQUIP
item(#OBJECT_PLATED_GREAVES)\BaseValue = 80
item(#OBJECT_PLATED_GREAVES)\weight = 2300
item(#OBJECT_PLATED_GREAVES)\attri1 = 2 ; encumbrance
item(#OBJECT_PLATED_GREAVES)\attri2 = 3 ; armor min
item(#OBJECT_PLATED_GREAVES)\attri3 = 3 ; armor max
item(#OBJECT_PLATED_GREAVES)\MinLevel = 8
item(#OBJECT_PLATED_GREAVES)\MaxDurability = 300

item(#OBJECT_STIEFEL_DUNKEL)\hash = "ITEM_Shoes_of_Hermes"
item(#OBJECT_STIEFEL_DUNKEL)\type = #ITEMTYPE_BOOTS
item(#OBJECT_STIEFEL_DUNKEL)\use_type = #USE_EQUIP
item(#OBJECT_STIEFEL_DUNKEL)\BaseValue = 500
item(#OBJECT_STIEFEL_DUNKEL)\weight = 700
item(#OBJECT_STIEFEL_DUNKEL)\magisch = #True
item(#OBJECT_STIEFEL_DUNKEL)\MinLevel = 12
item(#OBJECT_STIEFEL_DUNKEL)\MaxDurability = 200

item(#OBJECT_SCHUHE1)\hash = "ITEM_Shoes_of_Waterwalking"
item(#OBJECT_SCHUHE1)\type = #ITEMTYPE_BOOTS
item(#OBJECT_SCHUHE1)\use_type = #USE_EQUIP
item(#OBJECT_SCHUHE1)\BaseValue = 200
item(#OBJECT_SCHUHE1)\weight = 400
item(#OBJECT_SCHUHE1)\attri1 = 1 ; encumbrance
item(#OBJECT_SCHUHE1)\attri2 = 0 ; armor min
item(#OBJECT_SCHUHE1)\attri3 = 1 ; armor max
item(#OBJECT_SCHUHE1)\magisch = #True
item(#OBJECT_SCHUHE1)\MinLevel = 6
item(#OBJECT_SCHUHE1)\MaxDurability = 130

item(#OBJECT_SCHUHE2)\hash = "ITEM_Shoes_of_Icewalking"
item(#OBJECT_SCHUHE2)\type = #ITEMTYPE_BOOTS
item(#OBJECT_SCHUHE2)\use_type = #USE_EQUIP
item(#OBJECT_SCHUHE2)\qualitaet = #QUALITY_HIGH
item(#OBJECT_SCHUHE2)\magisch = #True
item(#OBJECT_SCHUHE2)\BaseValue = 200
item(#OBJECT_SCHUHE2)\weight = 400
item(#OBJECT_SCHUHE2)\attri1 = 1 ; encumbrance
item(#OBJECT_SCHUHE2)\attri2 = 0 ; armor min
item(#OBJECT_SCHUHE2)\attri3 = 1 ; armor max
item(#OBJECT_SCHUHE2)\MinLevel = 1
item(#OBJECT_SCHUHE2)\MaxDurability = 130

item(#OBJECT_SCHUHE3)\hash = "ITEM_Shoes_of_Firewalking"
item(#OBJECT_SCHUHE3)\type = #ITEMTYPE_BOOTS
item(#OBJECT_SCHUHE3)\use_type = #USE_EQUIP
item(#OBJECT_SCHUHE3)\qualitaet = #QUALITY_HIGH
item(#OBJECT_SCHUHE3)\BaseValue = 200
item(#OBJECT_SCHUHE3)\magisch =  #True
item(#OBJECT_SCHUHE3)\weight = 450
item(#OBJECT_SCHUHE3)\attri1 = 1 ; encumbrance
item(#OBJECT_SCHUHE3)\attri2 = 0 ; armor min
item(#OBJECT_SCHUHE3)\attri3 = 1 ; armor max
item(#OBJECT_SCHUHE3)\MinLevel = 1
item(#OBJECT_SCHUHE3)\MaxDurability = 130

;- ARMOR: Gloves
item(#OBJECT_HANDSCHUHE1)\hash = "ITEM_Gloves"
item(#OBJECT_HANDSCHUHE1)\type = #ITEMTYPE_GLOVE
item(#OBJECT_HANDSCHUHE1)\use_type = #USE_EQUIP
item(#OBJECT_HANDSCHUHE1)\BaseValue = 5
item(#OBJECT_HANDSCHUHE1)\weight = 200
item(#OBJECT_HANDSCHUHE1)\attri1 = 1 ; encumbrance
item(#OBJECT_HANDSCHUHE1)\attri2 = 0 ; armor min
item(#OBJECT_HANDSCHUHE1)\attri3 = 1 ; armor max
item(#OBJECT_HANDSCHUHE1)\MinLevel = 1
item(#OBJECT_HANDSCHUHE1)\MaxDurability = 60

item(#OBJECT_HANDSCHUHE2)\hash = "ITEM_Gloves"
item(#OBJECT_HANDSCHUHE2)\type = #ITEMTYPE_GLOVE
item(#OBJECT_HANDSCHUHE2)\use_type = #USE_EQUIP
item(#OBJECT_HANDSCHUHE2)\BaseValue = 7
item(#OBJECT_HANDSCHUHE2)\weight = 300
item(#OBJECT_HANDSCHUHE2)\attri1 = 1 ; encumbrance
item(#OBJECT_HANDSCHUHE2)\attri2 = 1 ; armor min
item(#OBJECT_HANDSCHUHE2)\attri3 = 2 ; armor max
item(#OBJECT_HANDSCHUHE2)\MinLevel = 4
item(#OBJECT_HANDSCHUHE2)\MaxDurability = 75

item(#OBJECT_HANDSCHUHE3)\hash = "ITEM_Gloves_of_Gargantua"
item(#OBJECT_HANDSCHUHE3)\type = #ITEMTYPE_GLOVE
item(#OBJECT_HANDSCHUHE3)\use_type = #USE_EQUIP
item(#OBJECT_HANDSCHUHE3)\BaseValue = 600
item(#OBJECT_HANDSCHUHE3)\weight = 300
item(#OBJECT_HANDSCHUHE3)\magisch = #True
item(#OBJECT_HANDSCHUHE3)\attri1 = 1 ; encumbrance
item(#OBJECT_HANDSCHUHE3)\MinLevel = 15
item(#OBJECT_HANDSCHUHE3)\MaxDurability = 75

item(#OBJECT_GLOVES_OF_PICKPOCKET)\hash = "ITEM_Gloves_of_Pickpocketing"
item(#OBJECT_GLOVES_OF_PICKPOCKET)\type = #ITEMTYPE_GLOVE
item(#OBJECT_GLOVES_OF_PICKPOCKET)\use_type = #USE_EQUIP
item(#OBJECT_GLOVES_OF_PICKPOCKET)\BaseValue = 100
item(#OBJECT_GLOVES_OF_PICKPOCKET)\weight = 200
item(#OBJECT_GLOVES_OF_PICKPOCKET)\magisch = #True
item(#OBJECT_GLOVES_OF_PICKPOCKET)\MinLevel = 1
item(#OBJECT_GLOVES_OF_PICKPOCKET)\MaxDurability = 75

;- ARMOR: Shields
item(#OBJECT_SCHILD1)\hash = "ITEM_Round_Shield"
item(#OBJECT_SCHILD1)\type = #ITEMTYPE_SHIELD
item(#OBJECT_SCHILD1)\use_type = #USE_EQUIP
item(#OBJECT_SCHILD1)\BaseValue = 7
item(#OBJECT_SCHILD1)\weight = 2300
item(#OBJECT_SCHILD1)\attri1 = 2 ; encumbrance
item(#OBJECT_SCHILD1)\attri2 = 3 ; armor min
item(#OBJECT_SCHILD1)\attri3 = 3 ; armor max
item(#OBJECT_SCHILD1)\MinLevel = 1
item(#OBJECT_SCHILD1)\MaxDurability = 200

item(#OBJECT_SCHILD2)\hash = "ITEM_Kite_Shield"
item(#OBJECT_SCHILD2)\type = #ITEMTYPE_SHIELD
item(#OBJECT_SCHILD2)\use_type = #USE_EQUIP
item(#OBJECT_SCHILD2)\BaseValue = 15
item(#OBJECT_SCHILD2)\weight = 3100
item(#OBJECT_SCHILD2)\attri1 = 4 ; encumbrance
item(#OBJECT_SCHILD2)\attri2 = 3 ; armor min
item(#OBJECT_SCHILD2)\attri3 = 4 ; armor max
item(#OBJECT_SCHILD2)\MinLevel = 7
item(#OBJECT_SCHILD2)\MaxDurability = 300

item(#OBJECT_REGENBOGENSCHILD)\hash = "ITEM_Magical_Shield"
item(#OBJECT_REGENBOGENSCHILD)\type = #ITEMTYPE_SHIELD
item(#OBJECT_REGENBOGENSCHILD)\use_type = #USE_EQUIP
item(#OBJECT_REGENBOGENSCHILD)\BaseValue = 150
item(#OBJECT_REGENBOGENSCHILD)\weight = 2100
item(#OBJECT_REGENBOGENSCHILD)\attri1 = 2 ; encumbrance
item(#OBJECT_REGENBOGENSCHILD)\attri2 = 3 ; armor min
item(#OBJECT_REGENBOGENSCHILD)\attri3 = 4 ; armor max
item(#OBJECT_REGENBOGENSCHILD)\attri4 = 2
item(#OBJECT_REGENBOGENSCHILD)\magisch = #True
item(#OBJECT_REGENBOGENSCHILD)\MinLevel = 1
item(#OBJECT_REGENBOGENSCHILD)\MaxDurability = 300

item(#OBJECT_SCHILD_ROTBLAU)\hash = "ITEM_Magic_Kite_Shield"
item(#OBJECT_SCHILD_ROTBLAU)\type = #ITEMTYPE_SHIELD
item(#OBJECT_SCHILD_ROTBLAU)\use_type = #USE_EQUIP
item(#OBJECT_SCHILD_ROTBLAU)\BaseValue = 300
item(#OBJECT_SCHILD_ROTBLAU)\weight = 3300
item(#OBJECT_SCHILD_ROTBLAU)\attri1 = 4 ; encumbrance
item(#OBJECT_SCHILD_ROTBLAU)\attri2 = 4 ; armor min
item(#OBJECT_SCHILD_ROTBLAU)\attri3 = 5 ; armor max
item(#OBJECT_SCHILD_ROTBLAU)\magisch = #True
item(#OBJECT_SCHILD_ROTBLAU)\MinLevel = 10
item(#OBJECT_SCHILD_ROTBLAU)\MaxDurability = 250

item(#OBJECT_SCHILD_GOLDROT)\hash = "ITEM_Shield_of_Arrow_Protection"
item(#OBJECT_SCHILD_GOLDROT)\type = #ITEMTYPE_SHIELD
item(#OBJECT_SCHILD_GOLDROT)\use_type = #USE_EQUIP
item(#OBJECT_SCHILD_GOLDROT)\BaseValue = 500
item(#OBJECT_SCHILD_GOLDROT)\weight = 3800
item(#OBJECT_SCHILD_GOLDROT)\attri1 = 4 ; encumbrance
item(#OBJECT_SCHILD_GOLDROT)\attri2 = 2 ; armor min
item(#OBJECT_SCHILD_GOLDROT)\attri3 = 4 ; armor max
item(#OBJECT_SCHILD_GOLDROT)\magisch = #True
item(#OBJECT_SCHILD_GOLDROT)\MinLevel = 15
item(#OBJECT_SCHILD_GOLDROT)\MaxDurability = 220

item(#OBJECT_SCHILD_LOEWE_BLAUWEISS)\hash = "ITEM_Shield_of_Luck"
item(#OBJECT_SCHILD_LOEWE_BLAUWEISS)\type = #ITEMTYPE_SHIELD
item(#OBJECT_SCHILD_LOEWE_BLAUWEISS)\use_type = #USE_EQUIP
item(#OBJECT_SCHILD_LOEWE_BLAUWEISS)\BaseValue = 300
item(#OBJECT_SCHILD_LOEWE_BLAUWEISS)\weight = 4300
item(#OBJECT_SCHILD_LOEWE_BLAUWEISS)\attri1 = 4 ; encumbrance
item(#OBJECT_SCHILD_LOEWE_BLAUWEISS)\attri2 = 3 ; armor min
item(#OBJECT_SCHILD_LOEWE_BLAUWEISS)\attri3 = 4 ; armor max
item(#OBJECT_SCHILD_LOEWE_BLAUWEISS)\magisch = #True
item(#OBJECT_SCHILD_LOEWE_BLAUWEISS)\MinLevel = 15
item(#OBJECT_SCHILD_LOEWE_BLAUWEISS)\MaxDurability = 220

;- ARMOR: Body Armour
item(#OBJECT_LEDERRUESTUNG1)\hash = "ITEM_Leather_Armor"
item(#OBJECT_LEDERRUESTUNG1)\type = #ITEMTYPE_ARMOR
item(#OBJECT_LEDERRUESTUNG1)\use_type = #USE_EQUIP
item(#OBJECT_LEDERRUESTUNG1)\BaseValue = 30
item(#OBJECT_LEDERRUESTUNG1)\weight = 2000
item(#OBJECT_LEDERRUESTUNG1)\attri1 = 2 ; encumbrance
item(#OBJECT_LEDERRUESTUNG1)\attri2 = 0 ; armor min
item(#OBJECT_LEDERRUESTUNG1)\attri3 = 2 ; armor max
item(#OBJECT_LEDERRUESTUNG1)\MinLevel = 1
item(#OBJECT_LEDERRUESTUNG1)\MaxDurability = 175

item(#OBJECT_LEDERRUESTUNG2)\hash = "ITEM_Enforced_Leather_Armor"
item(#OBJECT_LEDERRUESTUNG2)\type = #ITEMTYPE_ARMOR
item(#OBJECT_LEDERRUESTUNG2)\use_type = #USE_EQUIP
item(#OBJECT_LEDERRUESTUNG2)\BaseValue = 40
item(#OBJECT_LEDERRUESTUNG2)\weight = 2500
item(#OBJECT_LEDERRUESTUNG2)\attri1 = 4 ; encumbrance
item(#OBJECT_LEDERRUESTUNG2)\attri2 = 1 ; armor min
item(#OBJECT_LEDERRUESTUNG2)\attri3 = 2 ; armor max
item(#OBJECT_LEDERRUESTUNG2)\MinLevel = 5
item(#OBJECT_LEDERRUESTUNG2)\MaxDurability = 200

item(#OBJECT_SCHUPPENPANZER)\hash = "ITEM_Scalemail"
item(#OBJECT_SCHUPPENPANZER)\type = #ITEMTYPE_ARMOR
item(#OBJECT_SCHUPPENPANZER)\use_type = #USE_EQUIP
item(#OBJECT_SCHUPPENPANZER)\BaseValue = 60
item(#OBJECT_SCHUPPENPANZER)\weight = 3800
item(#OBJECT_SCHUPPENPANZER)\attri1 = 6 ; encumbrance
item(#OBJECT_SCHUPPENPANZER)\attri2 = 2 ; armor min
item(#OBJECT_SCHUPPENPANZER)\attri3 = 3 ; armor max
item(#OBJECT_SCHUPPENPANZER)\MinLevel = 8
item(#OBJECT_SCHUPPENPANZER)\MaxDurability = 240

item(#OBJECT_KETTENHEMD)\hash = "ITEM_Chainmail"
item(#OBJECT_KETTENHEMD)\type = #ITEMTYPE_ARMOR
item(#OBJECT_KETTENHEMD)\use_type = #USE_EQUIP
item(#OBJECT_KETTENHEMD)\BaseValue = 65
item(#OBJECT_KETTENHEMD)\weight = 5300
item(#OBJECT_KETTENHEMD)\attri1 = 5 ; encumbrance
item(#OBJECT_KETTENHEMD)\attri2 = 1 ; armor min
item(#OBJECT_KETTENHEMD)\attri3 = 4 ; armor max
item(#OBJECT_KETTENHEMD)\MinLevel = 9
item(#OBJECT_KETTENHEMD)\MaxDurability = 240

item(#OBJECT_PLATTENPANZER1)\hash = "ITEM_Platemail"
item(#OBJECT_PLATTENPANZER1)\type = #ITEMTYPE_ARMOR
item(#OBJECT_PLATTENPANZER1)\use_type = #USE_EQUIP
item(#OBJECT_PLATTENPANZER1)\BaseValue = 150
item(#OBJECT_PLATTENPANZER1)\weight = 10700
item(#OBJECT_PLATTENPANZER1)\attri1 = 8 ; encumbrance
item(#OBJECT_PLATTENPANZER1)\attri2 = 3 ; armor min
item(#OBJECT_PLATTENPANZER1)\attri3 = 5 ; armor max
item(#OBJECT_PLATTENPANZER1)\MinLevel = 12
item(#OBJECT_PLATTENPANZER1)\MaxDurability = 280

item(#OBJECT_PLATTENPANZER2)\hash = "ITEM_Full_Armor"
item(#OBJECT_PLATTENPANZER2)\type = #ITEMTYPE_ARMOR
item(#OBJECT_PLATTENPANZER2)\use_type = #USE_EQUIP
item(#OBJECT_PLATTENPANZER2)\BaseValue = 200
item(#OBJECT_PLATTENPANZER2)\weight = 12900
item(#OBJECT_PLATTENPANZER2)\attri1 = 9 ; encumbrance
item(#OBJECT_PLATTENPANZER2)\attri2 = 4 ; armor min
item(#OBJECT_PLATTENPANZER2)\attri3 = 5 ; armor max
item(#OBJECT_PLATTENPANZER2)\MinLevel = 14
item(#OBJECT_PLATTENPANZER2)\MaxDurability = 320

item(#OBJECT_ZAUBERRUESTUNG1)\hash = "ITEM_Magical_Armor"
item(#OBJECT_ZAUBERRUESTUNG1)\type = #ITEMTYPE_ARMOR
item(#OBJECT_ZAUBERRUESTUNG1)\use_type = #USE_EQUIP
item(#OBJECT_ZAUBERRUESTUNG1)\BaseValue = 600
item(#OBJECT_ZAUBERRUESTUNG1)\weight = 7800
item(#OBJECT_ZAUBERRUESTUNG1)\attri1 = 6 ; encumbrance
item(#OBJECT_ZAUBERRUESTUNG1)\attri2 = 3 ; armor min
item(#OBJECT_ZAUBERRUESTUNG1)\attri3 = 6 ; armor max
item(#OBJECT_ZAUBERRUESTUNG1)\magisch = #True
item(#OBJECT_ZAUBERRUESTUNG1)\MinLevel = 22
item(#OBJECT_ZAUBERRUESTUNG1)\MaxDurability = 225

item(#OBJECT_RUESTUNG_ROT)\hash = "ITEM_Full_Armor_of_Fire_Resist"
item(#OBJECT_RUESTUNG_ROT)\type = #ITEMTYPE_ARMOR
item(#OBJECT_RUESTUNG_ROT)\use_type = #USE_EQUIP
item(#OBJECT_RUESTUNG_ROT)\BaseValue = 1200
item(#OBJECT_RUESTUNG_ROT)\weight = 13300
item(#OBJECT_RUESTUNG_ROT)\attri1 = 9 ; encumbrance
item(#OBJECT_RUESTUNG_ROT)\attri2 = 4 ; armor min
item(#OBJECT_RUESTUNG_ROT)\attri3 = 5 ; armor max
item(#OBJECT_RUESTUNG_ROT)\magisch = #True
item(#OBJECT_RUESTUNG_ROT)\MinLevel = 24
item(#OBJECT_RUESTUNG_ROT)\MaxDurability = 320

item(#OBJECT_RUESTUNG_BLAU)\hash = "ITEM_Full_Armor_of_Cold_Resist"
item(#OBJECT_RUESTUNG_BLAU)\type = #ITEMTYPE_ARMOR
item(#OBJECT_RUESTUNG_BLAU)\use_type = #USE_EQUIP
item(#OBJECT_RUESTUNG_BLAU)\BaseValue = 1200
item(#OBJECT_RUESTUNG_BLAU)\weight = 13300
item(#OBJECT_RUESTUNG_BLAU)\attri1 = 9 ; encumbrance
item(#OBJECT_RUESTUNG_BLAU)\attri2 = 4 ; armor min
item(#OBJECT_RUESTUNG_BLAU)\attri3 = 5 ; armor max
item(#OBJECT_RUESTUNG_BLAU)\magisch = #True
item(#OBJECT_RUESTUNG_BLAU)\MinLevel = 24
item(#OBJECT_RUESTUNG_BLAU)\MaxDurability = 320

item(#OBJECT_RUESTUNG_GOLD)\hash = "ITEM_Full_Armor_of_Poison_Resist"
item(#OBJECT_RUESTUNG_GOLD)\type = #ITEMTYPE_ARMOR
item(#OBJECT_RUESTUNG_GOLD)\use_type = #USE_EQUIP
item(#OBJECT_RUESTUNG_GOLD)\BaseValue = 1200
item(#OBJECT_RUESTUNG_GOLD)\weight = 13300
item(#OBJECT_RUESTUNG_GOLD)\attri1 = 9 ; encumbrance
item(#OBJECT_RUESTUNG_GOLD)\attri2 = 4 ; armor min
item(#OBJECT_RUESTUNG_GOLD)\attri3 = 5 ; armor max
item(#OBJECT_RUESTUNG_GOLD)\magisch = #True
item(#OBJECT_RUESTUNG_GOLD)\MinLevel = 24
item(#OBJECT_RUESTUNG_GOLD)\MaxDurability = 320

item(#OBJECT_ZAUBERRUESTUNG1)\hash = "ITEM_Magical_Chainmail"
item(#OBJECT_ZAUBERRUESTUNG1)\type = #ITEMTYPE_ARMOR
item(#OBJECT_ZAUBERRUESTUNG1)\use_type = #USE_EQUIP
item(#OBJECT_ZAUBERRUESTUNG1)\BaseValue = 400
item(#OBJECT_ZAUBERRUESTUNG1)\weight = 5600
item(#OBJECT_ZAUBERRUESTUNG1)\magisch = #True
item(#OBJECT_ZAUBERRUESTUNG1)\attri1 = 4 ; encumbrance
item(#OBJECT_ZAUBERRUESTUNG1)\attri2 = 5 ; armor min
item(#OBJECT_ZAUBERRUESTUNG1)\attri3 = 6 ; armor max
item(#OBJECT_ZAUBERRUESTUNG1)\MinLevel = 8
item(#OBJECT_ZAUBERRUESTUNG1)\MaxDurability = 250

item(#OBJECT_ZAUBERRUESTUNG2)\hash = "ITEM_Magical_Leather_Armor"
item(#OBJECT_ZAUBERRUESTUNG2)\type = #ITEMTYPE_ARMOR
item(#OBJECT_ZAUBERRUESTUNG2)\use_type = #USE_EQUIP
item(#OBJECT_ZAUBERRUESTUNG2)\BaseValue = 120
item(#OBJECT_ZAUBERRUESTUNG2)\weight = 2300
item(#OBJECT_ZAUBERRUESTUNG2)\attri1 = 4 ; encumbrance
item(#OBJECT_ZAUBERRUESTUNG2)\attri2 = 3 ; armor min
item(#OBJECT_ZAUBERRUESTUNG2)\attri3 = 4 ; armor max
item(#OBJECT_ZAUBERRUESTUNG2)\magisch = #True
item(#OBJECT_ZAUBERRUESTUNG2)\MinLevel = 3
item(#OBJECT_ZAUBERRUESTUNG2)\MaxDurability = 220

;- ARMOR: Body Armour - Capes
itemID=#OBJECT_UMHANG_BRAUN
item(itemID)\hash = "ITEM_Cape"
item(itemID)\type = #ITEMTYPE_ARMOR
item(itemID)\use_type = #USE_EQUIP
item(itemID)\BaseValue = 10
item(itemID)\weight = 1000
item(itemID)\attri1 = 0 ; encumbrance
item(itemID)\attri2 = 0 ; armor min
item(itemID)\attri3 = 1 ; armor max
item(itemID)\MinLevel = 1
item(itemID)\MaxDurability = 100

ItemID=#OBJECT_UMHANG_VIOLETT
item(itemID)\hash = "ITEM_Robe_of_the_Sidhe"
item(ItemID)\type = #ITEMTYPE_ARMOR
item(ItemID)\use_type = #USE_EQUIP
item(ItemID)\qualitaet = #QUALITY_LOW
item(ItemID)\BaseValue = 200
item(ItemID)\weight = 800
item(ItemID)\attri1 = 0 ; encumbrance
item(ItemID)\attri2 = 0 ; armor min
item(ItemID)\attri3 = 1 ; armor max
item(ItemID)\magisch = #True
item(ItemID)\MinLevel = 1
item(ItemID)\MaxDurability = 100

item(#OBJECT_ARCHMAGE_ROBE)\hash = "ITEM_Robe_of_the_Archmagi"
item(#OBJECT_ARCHMAGE_ROBE)\type = #ITEMTYPE_ARMOR
item(#OBJECT_ARCHMAGE_ROBE)\use_type = #USE_EQUIP
item(#OBJECT_ARCHMAGE_ROBE)\BaseValue = 2000
item(#OBJECT_ARCHMAGE_ROBE)\weight = 800
item(#OBJECT_ARCHMAGE_ROBE)\attri1 = 0 ; encumbrance
item(#OBJECT_ARCHMAGE_ROBE)\attri2 = 1 ; armor min
item(#OBJECT_ARCHMAGE_ROBE)\attri3 = 1 ; armor max
item(#OBJECT_ARCHMAGE_ROBE)\magisch = #True
item(#OBJECT_ARCHMAGE_ROBE)\MinLevel = 30
item(#OBJECT_ARCHMAGE_ROBE)\MaxDurability = 200

item(#OBJECT_UMHANG_BLAU)\hash = "ITEM_Robe_of_the_Mad_Magician"
item(#OBJECT_UMHANG_BLAU)\type = #ITEMTYPE_ARMOR
item(#OBJECT_UMHANG_BLAU)\use_type = #USE_EQUIP
item(#OBJECT_UMHANG_BLAU)\BaseValue = 300
item(#OBJECT_UMHANG_BLAU)\weight = 800
item(#OBJECT_UMHANG_BLAU)\attri1 = 0 ; encumbrance
item(#OBJECT_UMHANG_BLAU)\attri2 = 0 ; armor min
item(#OBJECT_UMHANG_BLAU)\attri3 = 1 ; armor max
item(#OBJECT_UMHANG_BLAU)\magisch = #True
item(#OBJECT_UMHANG_BLAU)\MinLevel = 1
item(#OBJECT_UMHANG_BLAU)\MaxDurability = 300

item(#OBJECT_UMHANG2)\hash = "ITEM_Robe_of_Shadows"
item(#OBJECT_UMHANG2)\type = #ITEMTYPE_ARMOR
item(#OBJECT_UMHANG2)\use_type = #USE_EQUIP
item(#OBJECT_UMHANG2)\BaseValue = 200
item(#OBJECT_UMHANG2)\weight = 600
item(#OBJECT_UMHANG2)\attri1 = 0 ; encumbrance
item(#OBJECT_UMHANG2)\attri2 = 0 ; armor min
item(#OBJECT_UMHANG2)\attri3 = 1 ; armor max
item(#OBJECT_UMHANG2)\magisch = #True
item(#OBJECT_UMHANG2)\MinLevel = 1
item(#OBJECT_UMHANG2)\MaxDurability = 100

ItemID=#OBJECT_UMHANG_ROT
item(ItemID)\hash = "ITEM_Robe_of_Dragonscales"
item(ItemID)\type = #ITEMTYPE_ARMOR
item(ItemID)\use_type = #USE_EQUIP
item(ItemID)\qualitaet = #QUALITY_LOW
item(ItemID)\BaseValue = 200
item(ItemID)\weight = 2200
item(ItemID)\attri1 = 2 ; encumbrance
item(ItemID)\attri2 = 3 ; armor min
item(ItemID)\attri3 = 3 ; armor max
item(ItemID)\magisch = #True
item(ItemID)\MinLevel = 4
item(ItemID)\MaxDurability = 400

itemID=#OBJECT_UMHANG_GRAU
item(itemID)\hash = "ITEM_Robe_of_the_Fairies"
item(itemID)\type = #ITEMTYPE_ARMOR
item(itemID)\use_type = #USE_EQUIP
item(itemID)\BaseValue = 230
item(itemID)\weight = 300
item(itemID)\attri1 = 0 ; encumbrance
item(itemID)\attri2 = 0 ; armor min
item(itemID)\attri3 = 1 ; armor max
item(itemID)\magisch = 1
item(itemID)\MinLevel = 4
item(itemID)\MaxDurability = 80

itemID=#OBJECT_UMHANG_WEISS ;usused for now
itemID=#OBJECT_UMHANG_GRUEN ;usused for now
itemID=#OBJECT_UMHANG3 ;usused for now

itemID=#OBJECT_UMHANG_HELLBLAU
item(itemID)\hash = "ITEM_Robe_of_Eternal_Frost"
item(itemID)\type = #ITEMTYPE_ARMOR
item(itemID)\use_type = #USE_EQUIP
item(itemID)\BaseValue = 300
item(itemID)\weight = 800
item(itemID)\attri1 = 0 ; encumbrance
item(itemID)\attri2 = 0 ; armor min
item(itemID)\attri3 = 1 ; armor max
item(itemID)\magisch = 1
item(itemID)\MinLevel = 5
item(itemID)\MaxDurability = 80

;- ARMOR: Masks
itemID=#OBJECT_MASK_PERCEPTION
item(itemID)\hash = "ITEM_Mask_of_the_Forgotten_King"
item(itemID)\type = #ITEMTYPE_MASK
item(itemID)\use_type = #USE_EQUIP
item(itemID)\qualitaet = #QUALITY_LOW
item(itemID)\BaseValue = 200
item(itemID)\weight = 380
item(itemID)\attri1 = 1 ;encumbrance
item(itemID)\attri2 = 0 ;armor min
item(itemID)\attri3 = 1 ;armor max
item(itemID)\magisch = #True
item(itemID)\MaxDurability = 90
item(itemID)\MinLevel = 4

itemID=#OBJECT_MASK_VISION
item(itemID)\hash = "ITEM_Mask_of_Vision"
item(itemID)\type = #ITEMTYPE_MASK
item(itemID)\use_type = #USE_EQUIP
item(itemID)\qualitaet = #QUALITY_NONE
item(itemID)\BaseValue = 400
item(itemID)\weight = 380
item(itemID)\attri1 = 2 ;encumbrance
item(itemID)\attri2 = 0 ;armor min
item(itemID)\attri3 = 1 ;armor max
item(itemID)\magisch = #True
item(itemID)\MaxDurability = 90
item(itemID)\MinLevel = 5

itemID=#OBJECT_MASK_PURIFY
item(itemID)\hash = "ITEM_Mask_of_Purification"
item(itemID)\type = #ITEMTYPE_MASK
item(itemID)\use_type = #USE_EQUIP
item(itemID)\qualitaet = #QUALITY_LOW
item(itemID)\BaseValue = 500
item(itemID)\weight = 480
item(itemID)\attri1 = 4 ;encumbrance
item(itemID)\attri2 = 1 ;armor min
item(itemID)\attri3 = 1 ;armor max
item(itemID)\magisch = #True
item(itemID)\MaxDurability = 90
item(itemID)\MinLevel = 7

itemID=#OBJECT_MASK_STEEL
item(itemID)\hash = "ITEM_Mask_of_Steel"
item(itemID)\type = #ITEMTYPE_MASK
item(itemID)\use_type = #USE_EQUIP
item(itemID)\qualitaet = #QUALITY_NONE
item(itemID)\BaseValue = 300
item(itemID)\weight = 720
item(itemID)\attri1 = 3 ;encumbrance
item(itemID)\attri2 = 2 ;armor min
item(itemID)\attri3 = 3 ;armor max
item(itemID)\magisch = #False
item(itemID)\MaxDurability = 200
item(itemID)\MinLevel = 2

;- ARMOR: Belts
item(#OBJECT_GUERTEL_DUNKEL)\hash = "ITEM_Belt_of_Midnight"
item(#OBJECT_GUERTEL_DUNKEL)\type = #ITEMTYPE_BELT
item(#OBJECT_GUERTEL_DUNKEL)\use_type = #USE_EQUIP
item(#OBJECT_GUERTEL_DUNKEL)\BaseValue = 50
item(#OBJECT_GUERTEL_DUNKEL)\weight = 230
item(#OBJECT_GUERTEL_DUNKEL)\attri1 = 0 ; encumbrance
item(#OBJECT_GUERTEL_DUNKEL)\attri2 = 0 ; armor min
item(#OBJECT_GUERTEL_DUNKEL)\attri3 = 0 ; armor max
item(#OBJECT_GUERTEL_DUNKEL)\Magisch = #True
item(#OBJECT_GUERTEL_DUNKEL)\MinLevel = 1

item(#OBJECT_GUERTEL)\hash = "ITEM_Belt_of_Giant_Strength"
item(#OBJECT_GUERTEL)\type = #ITEMTYPE_BELT
item(#OBJECT_GUERTEL)\use_type = #USE_EQUIP
item(#OBJECT_GUERTEL)\qualitaet = #QUALITY_LOW
item(#OBJECT_GUERTEL)\BaseValue = 200
item(#OBJECT_GUERTEL)\weight = 600
item(#OBJECT_GUERTEL)\magisch = #True
item(#OBJECT_GUERTEL)\MinLevel = 5

; ----------------------------------------------------------------------------------------------------------------------
;- LIGHT

item(#OBJECT_LAMPE1)\hash = "ITEM_Lamp"
item(#OBJECT_LAMPE1)\type = #ITEMTYPE_LIGHT
item(#OBJECT_LAMPE1)\use_type = #USE_IGNITE
item(#OBJECT_LAMPE1)\qualitaet = #QUALITY_CHARGED
item(#OBJECT_LAMPE1)\BaseValue = 15
item(#OBJECT_LAMPE1)\weight = 400
item(#OBJECT_LAMPE1)\attri1 = 150
item(#OBJECT_LAMPE1)\Stackable = #True
item(#OBJECT_LAMPE1)\MinLevel = 3
item(#OBJECT_LAMPE1)\klasse = 1 ;can break

item(#OBJECT_FACKEL1)\hash = "ITEM_Torch"
item(#OBJECT_FACKEL1)\type = #ITEMTYPE_LIGHT
item(#OBJECT_FACKEL1)\use_type = #USE_IGNITE
item(#OBJECT_FACKEL1)\qualitaet = #QUALITY_CHARGED
item(#OBJECT_FACKEL1)\BaseValue = 3
item(#OBJECT_FACKEL1)\weight = 300
item(#OBJECT_FACKEL1)\attri1 = 100
item(#OBJECT_FACKEL1)\Stackable = #True
item(#OBJECT_FACKEL1)\MinLevel = 1

item(#OBJECT_OEL)\hash = "ITEM_Oil"
item(#OBJECT_OEL)\type = #ITEMTYPE_OTHER
item(#OBJECT_OEL)\use_type = #USE_USE
item(#OBJECT_OEL)\BaseValue = 3
item(#OBJECT_OEL)\weight = 200
item(#OBJECT_OEL)\Stackable = #True
item(#OBJECT_OEL)\MinLevel = 2
item(#OBJECT_OEL)\klasse = 1 ;can break

item(#OBJECT_CANDLE)\hash = "ITEM_Candle"
item(#OBJECT_CANDLE)\type = #ITEMTYPE_LIGHT
item(#OBJECT_CANDLE)\use_type = #USE_IGNITE
item(#OBJECT_CANDLE)\BaseValue = 2
item(#OBJECT_CANDLE)\weight = 200
item(#OBJECT_CANDLE)\qualitaet = #QUALITY_CHARGED
item(#OBJECT_CANDLE)\attri1 = 75
item(#OBJECT_CANDLE)\Stackable = #True
item(#OBJECT_CANDLE)\MinLevel = 1

; ----------------------------------------------------------------------------------------------------------------------
;- FOOD
;attri 1 - Nutrition (or alcohol level for beverages)
;attri 2 - Hydration
;attri 3 - Meat (cannot be eaten by vegetarians)

item(#OBJECT_BROT)\hash = "ITEM_Bread"
item(#OBJECT_BROT)\type = #ITEMTYPE_FOOD
item(#OBJECT_BROT)\use_type = #USE_EAT
item(#OBJECT_BROT)\BaseValue = 10
item(#OBJECT_BROT)\weight = 600
item(#OBJECT_BROT)\attri1 = 120
item(#OBJECT_BROT)\Stackable = #True
item(#OBJECT_BROT)\MinLevel = 1

item(#OBJECT_SCHINKEN)\hash = "ITEM_Ham"
item(#OBJECT_SCHINKEN)\type = #ITEMTYPE_FOOD
item(#OBJECT_SCHINKEN)\use_type = #USE_EAT
item(#OBJECT_SCHINKEN)\BaseValue = 20
item(#OBJECT_SCHINKEN)\weight = 800
item(#OBJECT_SCHINKEN)\attri1 = 140
item(#OBJECT_SCHINKEN)\attri3 = #True
item(#OBJECT_SCHINKEN)\Stackable = #True
item(#OBJECT_SCHINKEN)\MinLevel = 1

item(#OBJECT_HUMAN_MEAT)\hash = "ITEM_Human_meat"
item(#OBJECT_HUMAN_MEAT)\type = #ITEMTYPE_FOOD
item(#OBJECT_HUMAN_MEAT)\use_type = #USE_EAT
item(#OBJECT_HUMAN_MEAT)\BaseValue = 6
item(#OBJECT_HUMAN_MEAT)\weight = 800
item(#OBJECT_HUMAN_MEAT)\attri1 = 120
item(#OBJECT_HUMAN_MEAT)\attri3 = #True
item(#OBJECT_HUMAN_MEAT)\Stackable = #True
item(#OBJECT_HUMAN_MEAT)\MinLevel = 0        ;cannot be found naturally

item(#OBJECT_HUEHNCHEN)\hash = "ITEM_Chicken"
item(#OBJECT_HUEHNCHEN)\type = #ITEMTYPE_FOOD
item(#OBJECT_HUEHNCHEN)\use_type = #USE_EAT
item(#OBJECT_HUEHNCHEN)\BaseValue = 15
item(#OBJECT_HUEHNCHEN)\weight = 400
item(#OBJECT_HUEHNCHEN)\attri1 = 100
item(#OBJECT_HUEHNCHEN)\attri3 = #True
item(#OBJECT_HUEHNCHEN)\Stackable = #True
item(#OBJECT_HUEHNCHEN)\MinLevel = 1

item(#OBJECT_APFEL)\hash = "ITEM_Apple"
item(#OBJECT_APFEL)\type = #ITEMTYPE_FOOD
item(#OBJECT_APFEL)\use_type = #USE_EAT
item(#OBJECT_APFEL)\BaseValue = 3
item(#OBJECT_APFEL)\weight = 150
item(#OBJECT_APFEL)\attri1 = 30
item(#OBJECT_APFEL)\attri2 = 10
item(#OBJECT_APFEL)\Stackable = #True
item(#OBJECT_APFEL)\MinLevel = 1

item(#OBJECT_APFEL_GRUEN)\hash = "ITEM_Magic_Apple"
item(#OBJECT_APFEL_GRUEN)\type = #ITEMTYPE_FOOD
item(#OBJECT_APFEL_GRUEN)\use_type = #USE_EAT
item(#OBJECT_APFEL_GRUEN)\BaseValue = 0
item(#OBJECT_APFEL_GRUEN)\weight = 150
item(#OBJECT_APFEL_GRUEN)\attri1 = 60
item(#OBJECT_APFEL_GRUEN)\attri2 = 10
item(#OBJECT_APFEL_GRUEN)\Stackable = #True
item(#OBJECT_APFEL_GRUEN)\MinLevel = 0 ;cannot be found naturally

item(#OBJECT_ERDBEERE)\hash = "ITEM_Strawberry"
item(#OBJECT_ERDBEERE)\type = #ITEMTYPE_FOOD
item(#OBJECT_ERDBEERE)\use_type = #USE_EAT
item(#OBJECT_ERDBEERE)\BaseValue = 3
item(#OBJECT_ERDBEERE)\weight = 50
item(#OBJECT_ERDBEERE)\attri1 = 25
item(#OBJECT_ERDBEERE)\attri2 = 12
item(#OBJECT_ERDBEERE)\Stackable = #True
item(#OBJECT_ERDBEERE)\MinLevel = 1

item(#OBJECT_BANANEN)\hash = "ITEM_Bananas"
item(#OBJECT_BANANEN)\type = #ITEMTYPE_FOOD
item(#OBJECT_BANANEN)\use_type = #USE_EAT
item(#OBJECT_BANANEN)\BaseValue = 3
item(#OBJECT_BANANEN)\weight = 200
item(#OBJECT_BANANEN)\attri1 = 40
item(#OBJECT_BANANEN)\attri2 = 0
item(#OBJECT_BANANEN)\Stackable = #True
item(#OBJECT_BANANEN)\MinLevel = 1

item(#OBJECT_BIRNE)\hash = "ITEM_Pear"
item(#OBJECT_BIRNE)\type = #ITEMTYPE_FOOD
item(#OBJECT_BIRNE)\use_type = #USE_EAT
item(#OBJECT_BIRNE)\BaseValue = 3
item(#OBJECT_BIRNE)\weight = 1500
item(#OBJECT_BIRNE)\attri1 = 35
item(#OBJECT_BIRNE)\attri2 = 15
item(#OBJECT_BIRNE)\Stackable = #True
item(#OBJECT_BIRNE)\MinLevel = 1

item(#OBJECT_ANANAS)\hash = "ITEM_Pineapple"
item(#OBJECT_ANANAS)\type = #ITEMTYPE_FOOD
item(#OBJECT_ANANAS)\use_type = #USE_EAT
item(#OBJECT_ANANAS)\BaseValue = 3
item(#OBJECT_ANANAS)\weight = 300
item(#OBJECT_ANANAS)\attri1 = 45
item(#OBJECT_ANANAS)\attri2 = 20
item(#OBJECT_ANANAS)\Stackable = #True
item(#OBJECT_ANANAS)\MinLevel = 1

item(#OBJECT_TOMATE)\hash = "ITEM_Tomato"
item(#OBJECT_TOMATE)\type = #ITEMTYPE_FOOD
item(#OBJECT_TOMATE)\use_type = #USE_EAT
item(#OBJECT_TOMATE)\BaseValue = 3
item(#OBJECT_TOMATE)\weight = 60
item(#OBJECT_TOMATE)\attri1 = 15
item(#OBJECT_TOMATE)\attri2 = 7
item(#OBJECT_TOMATE)\Stackable = #True
item(#OBJECT_TOMATE)\MinLevel = 1

item(#OBJECT_KIRSCHEN)\hash = "ITEM_Cherries"
item(#OBJECT_KIRSCHEN)\type = #ITEMTYPE_FOOD
item(#OBJECT_KIRSCHEN)\use_type = #USE_EAT
item(#OBJECT_KIRSCHEN)\BaseValue = 3
item(#OBJECT_KIRSCHEN)\weight = 30
item(#OBJECT_KIRSCHEN)\attri1 = 10
item(#OBJECT_KIRSCHEN)\attri2 = 5
item(#OBJECT_KIRSCHEN)\Stackable = #True
item(#OBJECT_KIRSCHEN)\MinLevel = 1

item(#OBJECT_ZITRONE)\hash = "ITEM_Lemon"
item(#OBJECT_ZITRONE)\type = #ITEMTYPE_FOOD
item(#OBJECT_ZITRONE)\use_type = #USE_EAT
item(#OBJECT_ZITRONE)\BaseValue = 3
item(#OBJECT_ZITRONE)\weight = 150
item(#OBJECT_ZITRONE)\attri1 = 20
item(#OBJECT_ZITRONE)\attri2 = 10
item(#OBJECT_ZITRONE)\Stackable = #True
item(#OBJECT_ZITRONE)\MinLevel = 1

item(#OBJECT_ORANGE)\hash = "ITEM_Orange"
item(#OBJECT_ORANGE)\type = #ITEMTYPE_FOOD
item(#OBJECT_ORANGE)\use_type = #USE_EAT
item(#OBJECT_ORANGE)\BaseValue = 3
item(#OBJECT_ORANGE)\weight = 150
item(#OBJECT_ORANGE)\attri1 = 33
item(#OBJECT_ORANGE)\attri2 = 16
item(#OBJECT_ORANGE)\Stackable = #True
item(#OBJECT_ORANGE)\MinLevel = 1

item(#OBJECT_TRAUBEN)\hash = "ITEM_Grapes"
item(#OBJECT_TRAUBEN)\type = #ITEMTYPE_FOOD
item(#OBJECT_TRAUBEN)\use_type = #USE_EAT
item(#OBJECT_TRAUBEN)\BaseValue = 3
item(#OBJECT_TRAUBEN)\weight = 200
item(#OBJECT_TRAUBEN)\attri1 = 37
item(#OBJECT_TRAUBEN)\attri2 = 15
item(#OBJECT_TRAUBEN)\Stackable = #True
item(#OBJECT_TRAUBEN)\MinLevel = 1

item(#OBJECT_WASSERSCHLAUCH)\hash = "ITEM_Waterskin"
item(#OBJECT_WASSERSCHLAUCH)\type = #ITEMTYPE_OTHER
item(#OBJECT_WASSERSCHLAUCH)\use_type = #USE_DRINK
item(#OBJECT_WASSERSCHLAUCH)\qualitaet = #QUALITY_CHARGED
item(#OBJECT_WASSERSCHLAUCH)\BaseValue = 10
item(#OBJECT_WASSERSCHLAUCH)\weight = 100
item(#OBJECT_WASSERSCHLAUCH)\attri1 = 5
item(#OBJECT_WASSERSCHLAUCH)\attri2 = 60
item(#OBJECT_WASSERSCHLAUCH)\MinLevel = 17

item(#OBJECT_BLOOD)\hash = "ITEM_Blood"
item(#OBJECT_BLOOD)\type = #ITEMTYPE_OTHER
item(#OBJECT_BLOOD)\use_type = #USE_DRINK
item(#OBJECT_BLOOD)\BaseValue = 8
item(#OBJECT_BLOOD)\weight = 200
item(#OBJECT_BLOOD)\attri1 = 80
item(#OBJECT_BLOOD)\Stackable = #True
item(#OBJECT_BLOOD)\MinLevel = 0  ;does not appear naturally

item(#OBJECT_HONIG)\hash = "ITEM_Honey"
item(#OBJECT_HONIG)\type = #ITEMTYPE_FOOD
item(#OBJECT_HONIG)\use_type = #USE_EAT
item(#OBJECT_HONIG)\BaseValue = 5
item(#OBJECT_HONIG)\weight = 300
item(#OBJECT_HONIG)\attri1 = 50
item(#OBJECT_HONIG)\Stackable = #True
item(#OBJECT_HONIG)\MinLevel = 1

item(#OBJECT_TOFU)\hash = "ITEM_Tofu"
item(#OBJECT_TOFU)\type = #ITEMTYPE_FOOD
item(#OBJECT_TOFU)\use_type = #USE_EAT
item(#OBJECT_TOFU)\BaseValue = 10
item(#OBJECT_TOFU)\weight = 200
item(#OBJECT_TOFU)\attri1 = 50
item(#OBJECT_TOFU)\Stackable = #True
item(#OBJECT_TOFU)\MinLevel = 1

item(#OBJECT_BIER)\hash = "ITEM_Beer"
item(#OBJECT_BIER)\type = #ITEMTYPE_ALCOHOLIC
item(#OBJECT_BIER)\use_type = #USE_DRINK
item(#OBJECT_BIER)\BaseValue = 5
item(#OBJECT_BIER)\weight = 550
item(#OBJECT_BIER)\attri1 = 15
item(#OBJECT_BIER)\attri2 = 35
item(#OBJECT_BIER)\Stackable = #True
item(#OBJECT_BIER)\MinLevel = 1
item(#OBJECT_BIER)\klasse = 1 ;can break

item(#OBJECT_WEIN)\hash = "ITEM_Wine"
item(#OBJECT_WEIN)\type = #ITEMTYPE_ALCOHOLIC
item(#OBJECT_WEIN)\use_type = #USE_DRINK
item(#OBJECT_WEIN)\BaseValue = 6
item(#OBJECT_WEIN)\weight = 600
item(#OBJECT_WEIN)\attri1 = 25
item(#OBJECT_WEIN)\attri2 = 35
item(#OBJECT_WEIN)\Stackable = #True
item(#OBJECT_WEIN)\MinLevel = 1
item(#OBJECT_WEIN)\klasse = 1 ;can break

ItemID = #OBJECT_MEAD
item(ItemID)\hash = "ITEM_Mead"
item(ItemID)\type = #ITEMTYPE_ALCOHOLIC
item(ItemID)\use_type = #USE_DRINK
item(ItemID)\BaseValue = 6
item(ItemID)\weight = 400
item(ItemID)\attri1 = 20
item(ItemID)\attri2 = 35
item(ItemID)\Stackable = #True
item(ItemID)\MinLevel = 1
item(ItemID)\klasse = 1 ;can break

ItemID = #OBJECT_CIDER
item(ItemID)\hash = "ITEM_Cider"
item(ItemID)\type = #ITEMTYPE_ALCOHOLIC
item(ItemID)\use_type = #USE_DRINK
item(ItemID)\BaseValue = 6
item(ItemID)\weight = 400
item(ItemID)\attri1 = 15
item(ItemID)\attri2 = 35
item(ItemID)\Stackable = #True
item(ItemID)\MinLevel = 1
item(ItemID)\klasse = 1 ;can break

ItemID = #OBJECT_BRANDY
item(ItemID)\hash = "ITEM_Brandy"
item(ItemID)\type = #ITEMTYPE_ALCOHOLIC
item(ItemID)\use_type = #USE_DRINK
item(ItemID)\BaseValue = 6
item(ItemID)\weight = 600
item(ItemID)\attri1 = 30
item(ItemID)\attri2 = 35
item(ItemID)\Stackable = #True
item(ItemID)\MinLevel = 1
item(ItemID)\klasse = 1 ;can break

item(#OBJECT_FISCH)\hash = "ITEM_Fish"
item(#OBJECT_FISCH)\type = #ITEMTYPE_FOOD
item(#OBJECT_FISCH)\use_type = #USE_EAT
item(#OBJECT_FISCH)\BaseValue = 4
item(#OBJECT_FISCH)\weight = 580
item(#OBJECT_FISCH)\attri1 = 60
item(#OBJECT_FISCH)\attri3 = #True
item(#OBJECT_FISCH)\Stackable = #True
item(#OBJECT_FISCH)\MinLevel = 1

item(#OBJECT_NAHRUNG)\hash = "ITEM_Food_Ration"
item(#OBJECT_NAHRUNG)\type = #ITEMTYPE_FOOD
item(#OBJECT_NAHRUNG)\use_type = #USE_EAT
item(#OBJECT_NAHRUNG)\BaseValue = 30
item(#OBJECT_NAHRUNG)\weight = 1200
item(#OBJECT_NAHRUNG)\attri1 = 150
item(#OBJECT_NAHRUNG)\attri2 = 150
item(#OBJECT_NAHRUNG)\attri3 = #True
item(#OBJECT_NAHRUNG)\Stackable = #True
item(#OBJECT_NAHRUNG)\MinLevel = 2

; ----------------------------------------------------------------------------------------------------------------------
;- WONDROUS ITEMS

item(#OBJECT_KARTE)\hash = "ITEM_Map"
item(#OBJECT_KARTE)\type = #ITEMTYPE_TOOL
item(#OBJECT_KARTE)\use_type = #USE_VIEW
item(#OBJECT_KARTE)\BaseValue = 900
item(#OBJECT_KARTE)\weight = 200
item(#OBJECT_KARTE)\MinLevel = 0 ;cannot be found naturally

item(#OBJECT_BUCH)\hash = "ITEM_Grimoire"
item(#OBJECT_BUCH)\type = #ITEMTYPE_BOOK
item(#OBJECT_BUCH)\use_type = #USE_USE
item(#OBJECT_BUCH)\BaseValue = 1600
item(#OBJECT_BUCH)\weight = 400
item(#OBJECT_BUCH)\unique = #True
item(#OBJECT_BUCH)\magisch = #True
item(#OBJECT_BUCH)\MinLevel = 28

item(#OBJECT_BOOK_OF_SORCERY)\hash = "ITEM_Book_of_Sorcery"
item(#OBJECT_BOOK_OF_SORCERY)\type = #ITEMTYPE_BOOK
item(#OBJECT_BOOK_OF_SORCERY)\use_type = #USE_EQUIP
item(#OBJECT_BOOK_OF_SORCERY)\BaseValue = 750
item(#OBJECT_BOOK_OF_SORCERY)\weight = 400
item(#OBJECT_BOOK_OF_SORCERY)\magisch = #True
item(#OBJECT_BOOK_OF_SORCERY)\MinLevel = 18

item(#OBJECT_KRAEUTER)\hash = "ITEM_Healing_Herbs"
item(#OBJECT_KRAEUTER)\type = #ITEMTYPE_OTHER
item(#OBJECT_KRAEUTER)\use_type = #USE_USE
item(#OBJECT_KRAEUTER)\BaseValue = 2
item(#OBJECT_KRAEUTER)\weight = 100
item(#OBJECT_KRAEUTER)\Stackable = #True
item(#OBJECT_KRAEUTER)\MinLevel = 1

item(#OBJECT_ZAUBEREI)\hash = "ITEM_Frozen_Lightning"
item(#OBJECT_ZAUBEREI)\type = #ITEMTYPE_OTHER
item(#OBJECT_ZAUBEREI)\use_type = #USE_USE
item(#OBJECT_ZAUBEREI)\BaseValue = 500
item(#OBJECT_ZAUBEREI)\weight = 500
item(#OBJECT_ZAUBEREI)\attri1 = 15
item(#OBJECT_ZAUBEREI)\magisch =  #True
item(#OBJECT_ZAUBEREI)\MinLevel = 10
item(#OBJECT_ZAUBEREI)\klasse = 1 ;can break

item(#OBJECT_BEUTEL)\hash = "ITEM_Moneybag"
item(#OBJECT_BEUTEL)\type = #ITEMTYPE_OTHER
item(#OBJECT_BEUTEL)\use_type = #USE_SPECIAL
item(#OBJECT_BEUTEL)\weight = 100
item(#OBJECT_BEUTEL)\MinLevel = 0 ;does not appear naturally

item(#OBJECT_HORN)\hash = "ITEM_Unicorn_Horn_(Heals_Poison)"
item(#OBJECT_HORN)\type = #ITEMTYPE_OTHER
item(#OBJECT_HORN)\use_type = #USE_USE
item(#OBJECT_HORN)\BaseValue = 40
item(#OBJECT_HORN)\weight = 280
item(#OBJECT_HORN)\magisch = 1
item(#OBJECT_HORN)\Stackable = #True
item(#OBJECT_HORN)\MinLevel = 7
item(#OBJECT_HORN)\klasse = 2 ;can break

item(#OBJECT_CRYSOLIT)\hash = "ITEM_Crysolit"
item(#OBJECT_CRYSOLIT)\type = #ITEMTYPE_OTHER
item(#OBJECT_CRYSOLIT)\use_type = #USE_USE
item(#OBJECT_CRYSOLIT)\BaseValue = 6
item(#OBJECT_CRYSOLIT)\weight = 100
item(#OBJECT_CRYSOLIT)\Stackable = #True
item(#OBJECT_CRYSOLIT)\MinLevel = 1
item(#OBJECT_CRYSOLIT)\klasse = 1 ;can break

item(#OBJECT_BUCH3)\hash = "ITEM_Lorebook"
item(#OBJECT_BUCH3)\type = #ITEMTYPE_OTHER
item(#OBJECT_BUCH3)\use_type = #USE_READ
item(#OBJECT_BUCH3)\BaseValue = 150
item(#OBJECT_BUCH3)\weight = 400
item(#OBJECT_BUCH3)\Stackable = #True
item(#OBJECT_BUCH3)\MinLevel = 1

item(#OBJECT_TUTANKHAMUM)\hash = "ITEM_Dimensional_Gate"
item(#OBJECT_TUTANKHAMUM)\type = #ITEMTYPE_OTHER
item(#OBJECT_TUTANKHAMUM)\use_type = #USE_SPECIAL
item(#OBJECT_TUTANKHAMUM)\qualitaet = #QUALITY_CHARGED
item(#OBJECT_TUTANKHAMUM)\BaseValue = 1500
item(#OBJECT_TUTANKHAMUM)\weight = 1300
item(#OBJECT_TUTANKHAMUM)\unique = 1
item(#OBJECT_TUTANKHAMUM)\magisch = 1
item(#OBJECT_TUTANKHAMUM)\attri1 = 3
item(#OBJECT_TUTANKHAMUM)\MinLevel = 25
item(#OBJECT_TUTANKHAMUM)\klasse = 2 ;can break

item(#OBJECT_STUNDENGLAS)\hash = "ITEM_Hourglass"
item(#OBJECT_STUNDENGLAS)\type = #ITEMTYPE_OTHER
item(#OBJECT_STUNDENGLAS)\use_type = #USE_SPECIAL
item(#OBJECT_STUNDENGLAS)\qualitaet = #QUALITY_CHARGED
item(#OBJECT_STUNDENGLAS)\BaseValue = 800
item(#OBJECT_STUNDENGLAS)\weight = 1700
item(#OBJECT_STUNDENGLAS)\magisch = 1
item(#OBJECT_STUNDENGLAS)\attri1 = 10
item(#OBJECT_STUNDENGLAS)\MinLevel = 15
item(#OBJECT_STUNDENGLAS)\klasse = 1 ;can break

item(#OBJECT_BESEN)\hash = "ITEM_Broomstick"
item(#OBJECT_BESEN)\type = #ITEMTYPE_OTHER
item(#OBJECT_BESEN)\use_type = #USE_USE
item(#OBJECT_BESEN)\BaseValue = 0
item(#OBJECT_BESEN)\weight = 2200
item(#OBJECT_BESEN)\MinLevel = 0     ;does not appear naturally
item(#OBJECT_BESEN)\klasse = 2 ;can break

item(#OBJECT_SCHRIFTROLLE)\hash = "ITEM_Scroll"
item(#OBJECT_SCHRIFTROLLE)\type = #ITEMTYPE_SCROLL
item(#OBJECT_SCHRIFTROLLE)\use_type = #USE_READ
item(#OBJECT_SCHRIFTROLLE)\BaseValue = 10
item(#OBJECT_SCHRIFTROLLE)\weight = 30
item(#OBJECT_SCHRIFTROLLE)\magisch = #False
item(#OBJECT_SCHRIFTROLLE)\Stackable = #True
item(#OBJECT_SCHRIFTROLLE)\MinLevel = 1

item(#OBJECT_IDENTIFIED_SCROLL)\hash = "ITEM_Scroll"
item(#OBJECT_IDENTIFIED_SCROLL)\type = #ITEMTYPE_SCROLL
item(#OBJECT_IDENTIFIED_SCROLL)\use_type = #USE_READ
item(#OBJECT_IDENTIFIED_SCROLL)\BaseValue = 30
item(#OBJECT_IDENTIFIED_SCROLL)\weight = 0 * 200
item(#OBJECT_IDENTIFIED_SCROLL)\magisch = #False
item(#OBJECT_IDENTIFIED_SCROLL)\Stackable = #True
item(#OBJECT_IDENTIFIED_SCROLL)\MinLevel = 0     ;does not appear naturally

item(#OBJECT_SPIEGEL)\hash = "ITEM_Obsidian_Mirror"
item(#OBJECT_SPIEGEL)\type = #ITEMTYPE_OTHER
item(#OBJECT_SPIEGEL)\use_type = #USE_VIEW
item(#OBJECT_SPIEGEL)\qualitaet = #QUALITY_CHARGED
item(#OBJECT_SPIEGEL)\BaseValue = 1500
item(#OBJECT_SPIEGEL)\weight = 3200
item(#OBJECT_SPIEGEL)\unique = 1
item(#OBJECT_SPIEGEL)\magisch = 1
item(#OBJECT_SPIEGEL)\attri1 = 15
item(#OBJECT_SPIEGEL)\MinLevel = 22
item(#OBJECT_SPIEGEL)\klasse = 1 ;can break

item(#OBJECT_KRISTALLKUGEL)\hash = "ITEM_Crystal_Ball"
item(#OBJECT_KRISTALLKUGEL)\type = #ITEMTYPE_OTHER
item(#OBJECT_KRISTALLKUGEL)\use_type = #USE_VIEW
item(#OBJECT_KRISTALLKUGEL)\qualitaet = #QUALITY_CHARGED
item(#OBJECT_KRISTALLKUGEL)\unique = 1
item(#OBJECT_KRISTALLKUGEL)\magisch = 1
item(#OBJECT_KRISTALLKUGEL)\BaseValue = 1200
item(#OBJECT_KRISTALLKUGEL)\weight = 2300
item(#OBJECT_KRISTALLKUGEL)\attri1 = 10
item(#OBJECT_KRISTALLKUGEL)\MinLevel = 18
item(#OBJECT_KRISTALLKUGEL)\klasse = 1 ;can break

item(#OBJECT_ALPTRAEUME)\hash = "ITEM_Ghost_in_a_Bottle"
item(#OBJECT_ALPTRAEUME)\type = #ITEMTYPE_OTHER
item(#OBJECT_ALPTRAEUME)\use_type = #USE_USE
item(#OBJECT_ALPTRAEUME)\BaseValue = 200
item(#OBJECT_ALPTRAEUME)\weight = 300
item(#OBJECT_ALPTRAEUME)\magisch = #True
item(#OBJECT_ALPTRAEUME)\MinLevel = 3
item(#OBJECT_ALPTRAEUME)\klasse = 1 ;can break

item(#OBJECT_WUNDERLAMPE)\hash = "ITEM_Magic_Lamp"
item(#OBJECT_WUNDERLAMPE)\type = #ITEMTYPE_OTHER
item(#OBJECT_WUNDERLAMPE)\use_type = #USE_USE
item(#OBJECT_WUNDERLAMPE)\BaseValue = 700
item(#OBJECT_WUNDERLAMPE)\weight = 350
item(#OBJECT_WUNDERLAMPE)\magisch = #True
item(#OBJECT_WUNDERLAMPE)\MinLevel = 14

item(#OBJECT_UDJAT)\hash = "ITEM_Udjat_Eye"
item(#OBJECT_UDJAT)\type = #ITEMTYPE_OTHER
item(#OBJECT_UDJAT)\use_type = #USE_NONE
item(#OBJECT_UDJAT)\qualitaet = #QUALITY_CHARGED
item(#OBJECT_UDJAT)\BaseValue = 12000
item(#OBJECT_UDJAT)\weight = 1666
item(#OBJECT_UDJAT)\unique = #True
item(#OBJECT_UDJAT)\magisch = 1
item(#OBJECT_UDJAT)\attri1 = 3
item(#OBJECT_UDJAT)\MinLevel = 40
item(#OBJECT_UDJAT)\klasse = 2 ;can break

item(#OBJECT_MEDUSAHAUPT)\hash = "ITEM_Head_of_Medusa"
item(#OBJECT_MEDUSAHAUPT)\type = #ITEMTYPE_OTHER
item(#OBJECT_MEDUSAHAUPT)\use_type = #USE_USE
item(#OBJECT_MEDUSAHAUPT)\BaseValue = 800
item(#OBJECT_MEDUSAHAUPT)\weight = 3800
item(#OBJECT_MEDUSAHAUPT)\attri1 = #SPELL_PETRIFY
item(#OBJECT_MEDUSAHAUPT)\attri2 = 10
item(#OBJECT_MEDUSAHAUPT)\magisch = #True
item(#OBJECT_MEDUSAHAUPT)\MinLevel = 20

item(#OBJECT_HERZ1)\hash = "ITEM_Heartstone"
item(#OBJECT_HERZ1)\type = #ITEMTYPE_OTHER
item(#OBJECT_HERZ1)\use_type = #USE_NONE
item(#OBJECT_HERZ1)\BaseValue = 3000
item(#OBJECT_HERZ1)\weight = 32000
;item(#OBJECT_HERZ1)\unique = #True
item(#OBJECT_HERZ1)\magisch = #True
item(#OBJECT_HERZ1)\MinLevel = 20
item(#OBJECT_HERZ1)\klasse = 1 ;can break

ItemID = #OBJECT_CLOVER
item(ItemID)\hash = "ITEM_Clover"
item(ItemID)\type = #ITEMTYPE_OTHER
item(ItemID)\use_type = #USE_USE
item(ItemID)\BaseValue = 10
item(ItemID)\weight = 50
item(ItemID)\attri2 = #SPELL_LUCK_SPELL
item(ItemID)\attri1 = 1 ;max charges
item(ItemID)\attri3 = 5 ;power level
item(ItemID)\magisch = #True
item(ItemID)\qualitaet = #QUALITY_CHARGED   ;Charged item
item(ItemID)\MinLevel = 1
item(ItemID)\Stackable = #True

ItemID = #OBJECT_ANTIMAGIC_SPHERE
item(ItemID)\hash = "ITEM_Antimagic_Sphere"
item(ItemID)\type = #ITEMTYPE_OTHER
item(ItemID)\use_type = #USE_USE
item(ItemID)\BaseValue = 50
item(ItemID)\weight = 500
item(ItemID)\attri2 = #SPELL_WARD_AGAINST_MAGIC
item(ItemID)\attri1 = 1 ;max charges
item(ItemID)\attri3 = 20 ;power level
item(ItemID)\magisch = #True
item(ItemID)\MinLevel = 5
item(ItemID)\qualitaet = #QUALITY_CHARGED   ;Charged item
item(ItemID)\Stackable = #True
item(ItemID)\klasse = 1 ;can break

ItemID = #OBJECT_SLEEPING_POWDER
item(ItemID)\hash = "ITEM_Sleeping_Powder"
item(ItemID)\type = #ITEMTYPE_OTHER
item(ItemID)\use_type = #USE_USE
item(ItemID)\BaseValue = 10
item(ItemID)\weight = 120
item(ItemID)\attri2 = #SPELL_SLEEP_POWDER
item(ItemID)\attri1 = 1 ;max charges
item(ItemID)\attri3 = 12 ;power level
item(ItemID)\magisch = #False
item(ItemID)\qualitaet = #QUALITY_CHARGED   ;Charged item
item(ItemID)\MinLevel = 1
item(ItemID)\Stackable = #True

ItemID = #OBJECT_PRISM
item(ItemID)\hash = "ITEM_Prism"
item(ItemID)\type = #ITEMTYPE_OTHER
item(ItemID)\use_type = #USE_USE
item(ItemID)\BaseValue = 45
item(ItemID)\weight = 550
item(ItemID)\attri2 = #SPELL_PRISMATIC_SPRAY
item(ItemID)\attri1 = 1 ;max charges
item(ItemID)\attri3 = 8 ;power level
item(ItemID)\magisch = #True
item(ItemID)\qualitaet = #QUALITY_CHARGED   ;Charged item
item(ItemID)\MinLevel = 15
item(ItemID)\Stackable = #True
item(ItemID)\klasse = 1 ;can break

ItemID = #OBJECT_MUSIC_BOX
item(ItemID)\hash = "ITEM_Music_Box"
item(ItemID)\type = #ITEMTYPE_OTHER
item(ItemID)\use_type = #USE_USE
item(ItemID)\BaseValue = 40
item(ItemID)\weight = 160
item(ItemID)\attri3 = 30 ;power level
item(ItemID)\magisch = #True
item(ItemID)\MinLevel = 5
item(ItemID)\klasse = 1 ;can break

; ----------------------------------------------------------------------------------------------------------------------
;- MAGIC STAFF AND WANDS

;attri1 = Which spell
;Quality: 1=normal (20%), 2=elder(10%), 3=ancient(5%)

item(#OBJECT_WAND1)\hash = "ITEM_Staff_of_Destroy_Plants"
item(#OBJECT_WAND1)\type = #ITEMTYPE_BASTON
item(#OBJECT_WAND1)\use_type = #USE_USE
item(#OBJECT_WAND1)\qualitaet = #QUALITY_LOW
item(#OBJECT_WAND1)\BaseValue = 400
item(#OBJECT_WAND1)\weight = 200
item(#OBJECT_WAND1)\attri1 = #SPELL_DESTROY_PLANT
item(#OBJECT_WAND1)\MinLevel = 8

item(#OBJECT_WAND2)\hash = "ITEM_Staff_of_Poisoning"
item(#OBJECT_WAND2)\type = #ITEMTYPE_BASTON
item(#OBJECT_WAND2)\use_type = #USE_USE
item(#OBJECT_WAND2)\qualitaet = #QUALITY_LOW
item(#OBJECT_WAND2)\BaseValue = 400
item(#OBJECT_WAND2)\weight = 200
item(#OBJECT_WAND2)\attri1 = #SPELL_POISON_BOLT
item(#OBJECT_WAND2)\MinLevel = 8

item(#OBJECT_WAND3)\hash = "ITEM_Staff_of_Eternal_Sleep"
item(#OBJECT_WAND3)\type = #ITEMTYPE_BASTON
item(#OBJECT_WAND3)\use_type = #USE_USE
item(#OBJECT_WAND3)\qualitaet = #QUALITY_LOW
item(#OBJECT_WAND3)\BaseValue = 400
item(#OBJECT_WAND3)\weight = 200
item(#OBJECT_WAND3)\attri1 = #SPELL_SLEEP
item(#OBJECT_WAND3)\MinLevel = 8

item(#OBJECT_WAND4)\hash = "ITEM_Staff_of_Telekinesis"
item(#OBJECT_WAND4)\type = #ITEMTYPE_BASTON
item(#OBJECT_WAND4)\use_type = #USE_USE
item(#OBJECT_WAND4)\qualitaet = #QUALITY_LOW
item(#OBJECT_WAND4)\BaseValue = 500
item(#OBJECT_WAND4)\weight = 200
item(#OBJECT_WAND4)\attri1 = #SPELL_TELEKINESIS
item(#OBJECT_WAND4)\MinLevel = 10

item(#OBJECT_WAND5)\hash = "ITEM_Staff_of_Vacuum"
item(#OBJECT_WAND5)\type = #ITEMTYPE_BASTON
item(#OBJECT_WAND5)\use_type = #USE_USE
item(#OBJECT_WAND5)\qualitaet = #QUALITY_LOW
item(#OBJECT_WAND5)\BaseValue = 500
item(#OBJECT_WAND5)\weight = 200
item(#OBJECT_WAND5)\attri1 = #SPELL_VACUUM
item(#OBJECT_WAND5)\MinLevel = 10

item(#OBJECT_WAND6)\hash = "ITEM_Staff_of_Blindness"
item(#OBJECT_WAND6)\type = #ITEMTYPE_BASTON
item(#OBJECT_WAND6)\use_type = #USE_USE
item(#OBJECT_WAND6)\qualitaet = #QUALITY_LOW
item(#OBJECT_WAND6)\BaseValue = 500
item(#OBJECT_WAND6)\weight = 200
item(#OBJECT_WAND6)\attri1 = #SPELL_BLIND
item(#OBJECT_WAND6)\MinLevel = 10

item(#OBJECT_WAND7)\hash = "ITEM_Staff_of_Planeshifting"
item(#OBJECT_WAND7)\type = #ITEMTYPE_BASTON
item(#OBJECT_WAND7)\use_type = #USE_USE
item(#OBJECT_WAND7)\qualitaet = #QUALITY_LOW
item(#OBJECT_WAND7)\BaseValue = 500
item(#OBJECT_WAND7)\weight = 200
item(#OBJECT_WAND7)\attri1 = #SPELL_DIMENSIONAL_SWAP
item(#OBJECT_WAND7)\MinLevel = 10

item(#OBJECT_WAND8)\hash = "ITEM_Staff_of_Withering"
item(#OBJECT_WAND8)\type = #ITEMTYPE_BASTON
item(#OBJECT_WAND8)\use_type = #USE_USE
item(#OBJECT_WAND8)\qualitaet = #QUALITY_LOW
item(#OBJECT_WAND8)\BaseValue = 500
item(#OBJECT_WAND8)\weight = 200
item(#OBJECT_WAND8)\attri1 = #SPELL_WITHER
item(#OBJECT_WAND8)\MinLevel = 10

item(#OBJECT_WAND9)\hash = "ITEM_Staff_of_Deathcloud"
item(#OBJECT_WAND9)\type = #ITEMTYPE_BASTON
item(#OBJECT_WAND9)\use_type = #USE_USE
item(#OBJECT_WAND9)\qualitaet = #QUALITY_LOW
item(#OBJECT_WAND9)\BaseValue = 500
item(#OBJECT_WAND9)\weight = 200
item(#OBJECT_WAND9)\attri1 = #SPELL_CLOUD_OF_DEATH
item(#OBJECT_WAND9)\MinLevel = 12

item(#OBJECT_ZAUBERSTAB_GRUEN)\hash = "ITEM_Staff_of_Portals"
item(#OBJECT_ZAUBERSTAB_GRUEN)\type = #ITEMTYPE_BASTON
item(#OBJECT_ZAUBERSTAB_GRUEN)\use_type = #USE_USE
item(#OBJECT_ZAUBERSTAB_GRUEN)\qualitaet = #QUALITY_LOW
item(#OBJECT_ZAUBERSTAB_GRUEN)\BaseValue = 800
item(#OBJECT_ZAUBERSTAB_GRUEN)\weight = 500
item(#OBJECT_ZAUBERSTAB_GRUEN)\attri1 = #SPELL_PORTAL
item(#OBJECT_ZAUBERSTAB_GRUEN)\MinLevel = 18

item(#OBJECT_ZAUBERSTAB_BLAU)\hash = "ITEM_Staff_of_Protection"
item(#OBJECT_ZAUBERSTAB_BLAU)\type = #ITEMTYPE_BASTON
item(#OBJECT_ZAUBERSTAB_BLAU)\use_type = #USE_USE
item(#OBJECT_ZAUBERSTAB_BLAU)\qualitaet = #QUALITY_LOW
item(#OBJECT_ZAUBERSTAB_BLAU)\BaseValue = 600
item(#OBJECT_ZAUBERSTAB_BLAU)\weight = 500
item(#OBJECT_ZAUBERSTAB_BLAU)\attri1 = #SPELL_SHIELD
item(#OBJECT_ZAUBERSTAB_BLAU)\MinLevel = 16

item(#OBJECT_ZAUBERSTAB_ROT)\hash = "ITEM_Staff_of_Death"
item(#OBJECT_ZAUBERSTAB_ROT)\type = #ITEMTYPE_BASTON
item(#OBJECT_ZAUBERSTAB_ROT)\use_type = #USE_USE
item(#OBJECT_ZAUBERSTAB_ROT)\qualitaet = #QUALITY_LOW
item(#OBJECT_ZAUBERSTAB_ROT)\BaseValue = 600
item(#OBJECT_ZAUBERSTAB_ROT)\weight = 500
item(#OBJECT_ZAUBERSTAB_ROT)\attri1 = #SPELL_WORD_OF_DEATH
item(#OBJECT_ZAUBERSTAB_ROT)\MinLevel = 16

item(#OBJECT_ZAUBERSTAB_PURPUR)\hash = "ITEM_Staff_of_Light"
item(#OBJECT_ZAUBERSTAB_PURPUR)\type = #ITEMTYPE_BASTON
item(#OBJECT_ZAUBERSTAB_PURPUR)\use_type = #USE_USE
item(#OBJECT_ZAUBERSTAB_PURPUR)\qualitaet = #QUALITY_LOW
item(#OBJECT_ZAUBERSTAB_PURPUR)\BaseValue = 700
item(#OBJECT_ZAUBERSTAB_PURPUR)\weight = 500
item(#OBJECT_ZAUBERSTAB_PURPUR)\attri1 = #SPELL_POLARLIGHT
item(#OBJECT_ZAUBERSTAB_PURPUR)\MinLevel = 17

item(#OBJECT_ZAUBERSTAB_WEISS)\hash = "ITEM_Staff_of_Healing"
item(#OBJECT_ZAUBERSTAB_WEISS)\type = #ITEMTYPE_BASTON
item(#OBJECT_ZAUBERSTAB_WEISS)\use_type = #USE_USE
item(#OBJECT_ZAUBERSTAB_WEISS)\qualitaet = #QUALITY_LOW
item(#OBJECT_ZAUBERSTAB_WEISS)\BaseValue = 800
item(#OBJECT_ZAUBERSTAB_WEISS)\weight = 500
item(#OBJECT_ZAUBERSTAB_WEISS)\attri1 = #SPELL_HEAL
item(#OBJECT_ZAUBERSTAB_WEISS)\MinLevel = 19

item(#OBJECT_ZAUBERSTAB_GRAU)\hash = "ITEM_Staff_of_Midas"
item(#OBJECT_ZAUBERSTAB_GRAU)\type = #ITEMTYPE_BASTON
item(#OBJECT_ZAUBERSTAB_GRAU)\use_type = #USE_USE
item(#OBJECT_ZAUBERSTAB_GRAU)\qualitaet = #QUALITY_LOW
item(#OBJECT_ZAUBERSTAB_GRAU)\BaseValue = 2000
item(#OBJECT_ZAUBERSTAB_GRAU)\weight = 500
item(#OBJECT_ZAUBERSTAB_GRAU)\attri1 = #SPELL_MIDAS_TOUCH
item(#OBJECT_ZAUBERSTAB_GRAU)\MinLevel = 25

item(#OBJECT_ZAUBERSTAB_GELB)\hash = "ITEM_Staff_of_Opening"
item(#OBJECT_ZAUBERSTAB_GELB)\type = #ITEMTYPE_BASTON
item(#OBJECT_ZAUBERSTAB_GELB)\use_type = #USE_USE
item(#OBJECT_ZAUBERSTAB_GELB)\qualitaet = #QUALITY_LOW
item(#OBJECT_ZAUBERSTAB_GELB)\BaseValue = 800
item(#OBJECT_ZAUBERSTAB_GELB)\weight = 500
item(#OBJECT_ZAUBERSTAB_GELB)\attri1 = #SPELL_OPEN
item(#OBJECT_ZAUBERSTAB_GELB)\MinLevel = 19

item(#OBJECT_ZAUBERSTAB_ORANGE)\hash = "ITEM_Staff_of_Fire"
item(#OBJECT_ZAUBERSTAB_ORANGE)\type = #ITEMTYPE_BASTON
item(#OBJECT_ZAUBERSTAB_ORANGE)\use_type = #USE_USE
item(#OBJECT_ZAUBERSTAB_ORANGE)\qualitaet = #QUALITY_LOW
item(#OBJECT_ZAUBERSTAB_ORANGE)\BaseValue = 500
item(#OBJECT_ZAUBERSTAB_ORANGE)\weight = 500
item(#OBJECT_ZAUBERSTAB_ORANGE)\attri1 = #SPELL_DRAGONFIRE
item(#OBJECT_ZAUBERSTAB_ORANGE)\MinLevel = 15

item(#OBJECT_ZAUBERSTAB_TUERKIS)\hash = "ITEM_Staff_of_Coldness"
item(#OBJECT_ZAUBERSTAB_TUERKIS)\type = #ITEMTYPE_BASTON
item(#OBJECT_ZAUBERSTAB_TUERKIS)\use_type = #USE_USE
item(#OBJECT_ZAUBERSTAB_TUERKIS)\qualitaet = #QUALITY_LOW
item(#OBJECT_ZAUBERSTAB_TUERKIS)\BaseValue = 300
item(#OBJECT_ZAUBERSTAB_TUERKIS)\weight = 500
item(#OBJECT_ZAUBERSTAB_TUERKIS)\attri1 = #SPELL_FROSTBOLT
item(#OBJECT_ZAUBERSTAB_TUERKIS)\MinLevel = 14

item(#OBJECT_ZAUBERSTAB2)\hash = "ITEM_Staff_of_Winds"
item(#OBJECT_ZAUBERSTAB2)\type = #ITEMTYPE_BASTON
item(#OBJECT_ZAUBERSTAB2)\use_type = #USE_USE
item(#OBJECT_ZAUBERSTAB2)\qualitaet = #QUALITY_LOW
item(#OBJECT_ZAUBERSTAB2)\BaseValue = 450
item(#OBJECT_ZAUBERSTAB2)\weight = 500
item(#OBJECT_ZAUBERSTAB2)\attri1 = #SPELL_WHIRLWIND
item(#OBJECT_ZAUBERSTAB2)\MinLevel = 13

item(#OBJECT_ZAUBERSTAB3)\hash = "ITEM_Staff_of_Meteors"
item(#OBJECT_ZAUBERSTAB3)\type = #ITEMTYPE_BASTON
item(#OBJECT_ZAUBERSTAB3)\use_type = #USE_USE
item(#OBJECT_ZAUBERSTAB3)\qualitaet = #QUALITY_LOW
item(#OBJECT_ZAUBERSTAB3)\BaseValue = 900
item(#OBJECT_ZAUBERSTAB3)\weight = 500
item(#OBJECT_ZAUBERSTAB3)\attri1 = #SPELL_METEOR
item(#OBJECT_ZAUBERSTAB3)\MinLevel = 15

item(#OBJECT_ZAUBERSTAB4)\hash = "ITEM_Staff_of_Dryness"
item(#OBJECT_ZAUBERSTAB4)\type = #ITEMTYPE_BASTON
item(#OBJECT_ZAUBERSTAB4)\use_type = #USE_USE
item(#OBJECT_ZAUBERSTAB4)\qualitaet = #QUALITY_LOW
item(#OBJECT_ZAUBERSTAB4)\BaseValue = 400
item(#OBJECT_ZAUBERSTAB4)\weight = 500
item(#OBJECT_ZAUBERSTAB4)\attri1 = #SPELL_DEHYDRATION
item(#OBJECT_ZAUBERSTAB4)\MinLevel = 14

item(#OBJECT_ZAUBERSTAB5)\hash = "ITEM_Staff_of_Water"
item(#OBJECT_ZAUBERSTAB5)\type = #ITEMTYPE_BASTON
item(#OBJECT_ZAUBERSTAB5)\use_type = #USE_USE
item(#OBJECT_ZAUBERSTAB5)\qualitaet = #QUALITY_LOW
item(#OBJECT_ZAUBERSTAB5)\BaseValue = 900
item(#OBJECT_ZAUBERSTAB5)\weight = 500
item(#OBJECT_ZAUBERSTAB5)\attri1 = #SPELL_TIDAL_WAVE
item(#OBJECT_ZAUBERSTAB5)\MinLevel = 15

item(#OBJECT_ZAUBERSTAB6)\hash = "ITEM_Staff_of_Fire"
item(#OBJECT_ZAUBERSTAB6)\type = #ITEMTYPE_BASTON
item(#OBJECT_ZAUBERSTAB6)\use_type = #USE_USE
item(#OBJECT_ZAUBERSTAB6)\qualitaet = #QUALITY_LOW
item(#OBJECT_ZAUBERSTAB6)\BaseValue = 800
item(#OBJECT_ZAUBERSTAB6)\weight = 500
item(#OBJECT_ZAUBERSTAB6)\attri1 = #SPELL_FIREBALL
item(#OBJECT_ZAUBERSTAB6)\MinLevel = 16

item(#OBJECT_ZAUBERSTAB7)\hash = "ITEM_Staff_of_Starfire"
item(#OBJECT_ZAUBERSTAB7)\type = #ITEMTYPE_BASTON
item(#OBJECT_ZAUBERSTAB7)\use_type = #USE_USE
item(#OBJECT_ZAUBERSTAB7)\qualitaet = #QUALITY_LOW
item(#OBJECT_ZAUBERSTAB7)\BaseValue = 1000
item(#OBJECT_ZAUBERSTAB7)\weight = 500
item(#OBJECT_ZAUBERSTAB7)\attri1 = #SPELL_STARFIRE
item(#OBJECT_ZAUBERSTAB7)\MinLevel = 16

item(#OBJECT_ZAUBERSTAB8)\hash = "ITEM_Staff_of_the_Undead"
item(#OBJECT_ZAUBERSTAB8)\type = #ITEMTYPE_BASTON
item(#OBJECT_ZAUBERSTAB8)\use_type = #USE_USE
item(#OBJECT_ZAUBERSTAB8)\qualitaet = #QUALITY_LOW
item(#OBJECT_ZAUBERSTAB8)\BaseValue = 400
item(#OBJECT_ZAUBERSTAB8)\weight = 500
item(#OBJECT_ZAUBERSTAB8)\attri1 = #SPELL_BANISH_UNDEAD
item(#OBJECT_ZAUBERSTAB8)\MinLevel = 15

; -------------------------------------------------------------------------------------------------------------------
;- GEMS
#GEM_PRICE_FACTOR = 3
item(#OBJECT_EDELSTEIN_TUERKIS)\hash = "ITEM_Turquoise_Gem"
item(#OBJECT_EDELSTEIN_TUERKIS)\type = #ITEMTYPE_EMERALD
item(#OBJECT_EDELSTEIN_TUERKIS)\use_type = #USE_NONE
item(#OBJECT_EDELSTEIN_TUERKIS)\BaseValue = 450 * #GEM_PRICE_FACTOR
item(#OBJECT_EDELSTEIN_TUERKIS)\weight = 80
item(#OBJECT_EDELSTEIN_TUERKIS)\Stackable = #True
item(#OBJECT_EDELSTEIN_TUERKIS)\MinLevel = 1
item(#OBJECT_EDELSTEIN_TUERKIS)\BaseEnchantments = #ENCHANT_POISON

item(#OBJECT_EDELSTEIN_GELB)\hash = "ITEM_Topaz"
item(#OBJECT_EDELSTEIN_GELB)\type = #ITEMTYPE_EMERALD
item(#OBJECT_EDELSTEIN_GELB)\use_type = #USE_NONE
item(#OBJECT_EDELSTEIN_GELB)\BaseValue = 350 * #GEM_PRICE_FACTOR
item(#OBJECT_EDELSTEIN_GELB)\weight = 80
item(#OBJECT_EDELSTEIN_GELB)\Stackable = #True
item(#OBJECT_EDELSTEIN_GELB)\MinLevel = 1
item(#OBJECT_EDELSTEIN_GELB)\BaseEnchantments = #ENCHANT_LIGHTNING

item(#OBJECT_EDELSTEIN_BLAU)\hash = "ITEM_Sapphire"
item(#OBJECT_EDELSTEIN_BLAU)\type = #ITEMTYPE_EMERALD
item(#OBJECT_EDELSTEIN_BLAU)\use_type = #USE_NONE
item(#OBJECT_EDELSTEIN_BLAU)\BaseValue = 500 * #GEM_PRICE_FACTOR
item(#OBJECT_EDELSTEIN_BLAU)\weight = 80
item(#OBJECT_EDELSTEIN_BLAU)\Stackable = #True
item(#OBJECT_EDELSTEIN_BLAU)\MinLevel = 1
item(#OBJECT_EDELSTEIN_BLAU)\BaseEnchantments = #ENCHANT_COLD

item(#OBJECT_EDELSTEIN_ROT)\hash = "ITEM_Ruby"
item(#OBJECT_EDELSTEIN_ROT)\type = #ITEMTYPE_EMERALD
item(#OBJECT_EDELSTEIN_ROT)\use_type = #USE_NONE
item(#OBJECT_EDELSTEIN_ROT)\BaseValue = 600 * #GEM_PRICE_FACTOR
item(#OBJECT_EDELSTEIN_ROT)\weight = 80
item(#OBJECT_EDELSTEIN_ROT)\Stackable = #True
item(#OBJECT_EDELSTEIN_ROT)\MinLevel = 1
item(#OBJECT_EDELSTEIN_ROT)\BaseEnchantments = #ENCHANT_FIRE

item(#OBJECT_BERNSTEIN)\hash = "ITEM_Amberstone"
item(#OBJECT_BERNSTEIN)\type = #ITEMTYPE_EMERALD
item(#OBJECT_BERNSTEIN)\use_type = #USE_NONE
item(#OBJECT_BERNSTEIN)\BaseValue = 400 * #GEM_PRICE_FACTOR
item(#OBJECT_BERNSTEIN)\weight = 80
item(#OBJECT_BERNSTEIN)\Stackable = #True
item(#OBJECT_BERNSTEIN)\MinLevel = 1
item(#OBJECT_BERNSTEIN)\BaseEnchantments = #ENCHANT_DRAGONSLAYER

item(#OBJECT_EDELSTEIN_GRUEN)\hash = "ITEM_Emerald"
item(#OBJECT_EDELSTEIN_GRUEN)\type = #ITEMTYPE_EMERALD
item(#OBJECT_EDELSTEIN_GRUEN)\use_type = #USE_NONE
item(#OBJECT_EDELSTEIN_GRUEN)\BaseValue = 550 * #GEM_PRICE_FACTOR
item(#OBJECT_EDELSTEIN_GRUEN)\weight = 80
item(#OBJECT_EDELSTEIN_GRUEN)\Stackable = #True
item(#OBJECT_EDELSTEIN_GRUEN)\MinLevel = 1
item(#OBJECT_EDELSTEIN_GRUEN)\BaseEnchantments = #ENCHANT_PIERCING

item(#OBJECT_EDELSTEIN_WEISS)\hash = "ITEM_Diamond"
item(#OBJECT_EDELSTEIN_WEISS)\type = #ITEMTYPE_EMERALD
item(#OBJECT_EDELSTEIN_WEISS)\use_type = #USE_NONE
item(#OBJECT_EDELSTEIN_WEISS)\BaseValue = 500 * #GEM_PRICE_FACTOR
item(#OBJECT_EDELSTEIN_WEISS)\weight = 80
item(#OBJECT_EDELSTEIN_WEISS)\Stackable = #True
item(#OBJECT_EDELSTEIN_WEISS)\MinLevel = 1
item(#OBJECT_EDELSTEIN_WEISS)\BaseEnchantments = #ENCHANT_LIGHT

item(#OBJECT_EDELSTEIN_SCHWARZ)\hash = "ITEM_Onyx"
item(#OBJECT_EDELSTEIN_SCHWARZ)\type = #ITEMTYPE_EMERALD
item(#OBJECT_EDELSTEIN_SCHWARZ)\use_type = #USE_NONE
item(#OBJECT_EDELSTEIN_SCHWARZ)\BaseValue = 370 * #GEM_PRICE_FACTOR
item(#OBJECT_EDELSTEIN_SCHWARZ)\weight = 80
item(#OBJECT_EDELSTEIN_SCHWARZ)\Stackable = #True
item(#OBJECT_EDELSTEIN_SCHWARZ)\MinLevel = 3
item(#OBJECT_EDELSTEIN_SCHWARZ)\BaseEnchantments = #ENCHANT_VAMPYRIC

item(#OBJECT_JADE)\hash = "ITEM_Jade"
item(#OBJECT_JADE)\type = #ITEMTYPE_EMERALD
item(#OBJECT_JADE)\use_type = #USE_NONE
item(#OBJECT_JADE)\BaseValue = 370 * #GEM_PRICE_FACTOR
item(#OBJECT_JADE)\weight = 80
item(#OBJECT_JADE)\Stackable = #True
item(#OBJECT_JADE)\MinLevel = 1
item(#OBJECT_JADE)\BaseEnchantments = #ENCHANT_DEMONSLAYER

item(#OBJECT_MONDSTEIN)\hash = "ITEM_Moonstone"
item(#OBJECT_MONDSTEIN)\type = #ITEMTYPE_EMERALD
item(#OBJECT_MONDSTEIN)\use_type = #USE_NONE
item(#OBJECT_MONDSTEIN)\BaseValue = 400 * #GEM_PRICE_FACTOR
item(#OBJECT_MONDSTEIN)\weight = 80
item(#OBJECT_MONDSTEIN)\Stackable = #True
item(#OBJECT_MONDSTEIN)\MinLevel = 1
item(#OBJECT_MONDSTEIN)\BaseEnchantments = #ENCHANT_FROSTAURA

item(#OBJECT_OPAL)\hash = "ITEM_Opal"
item(#OBJECT_OPAL)\type = #ITEMTYPE_EMERALD
item(#OBJECT_OPAL)\use_type = #USE_NONE
item(#OBJECT_OPAL)\BaseValue = 300 * #GEM_PRICE_FACTOR
item(#OBJECT_OPAL)\weight = 80
item(#OBJECT_OPAL)\Stackable = #True
item(#OBJECT_OPAL)\MinLevel = 1
item(#OBJECT_OPAL)\BaseEnchantments = #ENCHANT_FLAMEAURA

item(#OBJECT_TIGERAUGE)\hash = "ITEM_Tigereye"
item(#OBJECT_TIGERAUGE)\type = #ITEMTYPE_EMERALD
item(#OBJECT_TIGERAUGE)\use_type = #USE_NONE
item(#OBJECT_TIGERAUGE)\BaseValue = 350 * #GEM_PRICE_FACTOR
item(#OBJECT_TIGERAUGE)\weight = 80
item(#OBJECT_TIGERAUGE)\Stackable = #True
item(#OBJECT_TIGERAUGE)\MinLevel = 1
item(#OBJECT_TIGERAUGE)\BaseEnchantments = #ENCHANT_EXPLODING

; ------------------------------------------------------------------------------------------------------------------
;- MAGIC RINGS

item(#OBJECT_RING_KLEIN1)\hash = "ITEM_Ring_of_Shadows"
item(#OBJECT_RING_KLEIN1)\type = #ITEMTYPE_RING
item(#OBJECT_RING_KLEIN1)\use_type = #USE_EQUIP
item(#OBJECT_RING_KLEIN1)\qualitaet = #QUALITY_LOW
item(#OBJECT_RING_KLEIN1)\BaseValue = 150
item(#OBJECT_RING_KLEIN1)\weight = 20
item(#OBJECT_RING_KLEIN1)\MinLevel = 1

item(#OBJECT_RING_KLEIN2)\hash = "ITEM_Ring_of_the_Elves"
item(#OBJECT_RING_KLEIN2)\type = #ITEMTYPE_RING
item(#OBJECT_RING_KLEIN2)\use_type = #USE_EQUIP
item(#OBJECT_RING_KLEIN2)\qualitaet = #QUALITY_LOW
item(#OBJECT_RING_KLEIN2)\BaseValue = 150
item(#OBJECT_RING_KLEIN2)\weight = 20
item(#OBJECT_RING_KLEIN2)\MinLevel = 1

item(#OBJECT_RING_KLEIN3)\hash = "ITEM_Ring_of_the_Naga"
item(#OBJECT_RING_KLEIN3)\type = #ITEMTYPE_RING
item(#OBJECT_RING_KLEIN3)\use_type = #USE_EQUIP
item(#OBJECT_RING_KLEIN3)\qualitaet = #QUALITY_LOW
item(#OBJECT_RING_KLEIN3)\BaseValue = 150
item(#OBJECT_RING_KLEIN3)\weight = 20
item(#OBJECT_RING_KLEIN3)\MinLevel = 1

item(#OBJECT_RING_KLEIN4)\hash = "ITEM_Ring_of_the_Fairy_Queen"
item(#OBJECT_RING_KLEIN4)\type = #ITEMTYPE_RING
item(#OBJECT_RING_KLEIN4)\use_type = #USE_EQUIP
item(#OBJECT_RING_KLEIN4)\qualitaet = #QUALITY_LOW
item(#OBJECT_RING_KLEIN4)\BaseValue = 150
item(#OBJECT_RING_KLEIN4)\weight = 20
item(#OBJECT_RING_KLEIN4)\MinLevel = 1

item(#OBJECT_RING_KLEIN5)\hash = "ITEM_Ring_of_Gehenna"
item(#OBJECT_RING_KLEIN5)\type = #ITEMTYPE_RING
item(#OBJECT_RING_KLEIN5)\use_type = #USE_EQUIP
item(#OBJECT_RING_KLEIN5)\qualitaet = #QUALITY_DURATION
item(#OBJECT_RING_KLEIN5)\BaseValue = 400
item(#OBJECT_RING_KLEIN5)\weight = 20
item(#OBJECT_RING_KLEIN5)\MinLevel = 8
item(#OBJECT_RING_KLEIN5)\attri1 = 0 ;endless duration
item(#OBJECT_RING_KLEIN5)\attri2 = #SPELL_FIREAURA
item(#OBJECT_RING_KLEIN5)\attri3 = 2 ;power level

item(#OBJECT_RING_KLEIN6)\hash = "ITEM_Ring_of_the_Snowqueen"
item(#OBJECT_RING_KLEIN6)\type = #ITEMTYPE_RING
item(#OBJECT_RING_KLEIN6)\use_type = #USE_EQUIP
item(#OBJECT_RING_KLEIN6)\qualitaet = #QUALITY_DURATION
item(#OBJECT_RING_KLEIN6)\BaseValue = 400
item(#OBJECT_RING_KLEIN6)\weight = 20
item(#OBJECT_RING_KLEIN6)\MinLevel = 8
item(#OBJECT_RING_KLEIN6)\attri1 = 0 ;endless duration
item(#OBJECT_RING_KLEIN6)\attri2 = #SPELL_BREATH_OF_WINTER
item(#OBJECT_RING_KLEIN6)\attri3 = 2 ;power level

item(#OBJECT_RING1)\hash = "ITEM_Ring_of_the_Naiads"
item(#OBJECT_RING1)\type = #ITEMTYPE_RING
item(#OBJECT_RING1)\use_type = #USE_EQUIP
item(#OBJECT_RING1)\BaseValue = 220
item(#OBJECT_RING1)\weight = 20
item(#OBJECT_RING1)\MinLevel = 1

item(#OBJECT_TOTENKOPFRING)\hash = "ITEM_Ring_of_Ogre_Strength"
item(#OBJECT_TOTENKOPFRING)\type = #ITEMTYPE_RING
item(#OBJECT_TOTENKOPFRING)\use_type = #USE_EQUIP
item(#OBJECT_TOTENKOPFRING)\qualitaet = #QUALITY_LOW
item(#OBJECT_TOTENKOPFRING)\BaseValue = 200
item(#OBJECT_TOTENKOPFRING)\weight = 20
item(#OBJECT_TOTENKOPFRING)\MinLevel = 3

item(#OBJECT_RING_ROT)\hash = "ITEM_Ring_of_Lost_Dreams"
item(#OBJECT_RING_ROT)\type = #ITEMTYPE_RING
item(#OBJECT_RING_ROT)\use_type = #USE_EQUIP
item(#OBJECT_RING_ROT)\qualitaet = #QUALITY_LOW
item(#OBJECT_RING_ROT)\BaseValue = 200
item(#OBJECT_RING_ROT)\weight = 20
item(#OBJECT_RING_ROT)\MinLevel = 4

item(#OBJECT_RING_GRUEN)\hash = "ITEM_Ring_of_Bloodlust"
item(#OBJECT_RING_GRUEN)\type = #ITEMTYPE_RING
item(#OBJECT_RING_GRUEN)\use_type = #USE_EQUIP
item(#OBJECT_RING_GRUEN)\qualitaet = #QUALITY_LOW
item(#OBJECT_RING_GRUEN)\BaseValue = 150
item(#OBJECT_RING_GRUEN)\weight = 20
item(#OBJECT_RING_GRUEN)\MinLevel = 1

item(#OBJECT_RING2)\hash = "ITEM_Ring_of_the_Dwarves"
item(#OBJECT_RING2)\type = #ITEMTYPE_RING
item(#OBJECT_RING2)\use_type = #USE_EQUIP
item(#OBJECT_RING2)\qualitaet = #QUALITY_DURATION
item(#OBJECT_RING2)\BaseValue = 700
item(#OBJECT_RING2)\weight = 20
item(#OBJECT_RING2)\MinLevel = 10
item(#OBJECT_RING2)\attri1 = 0 ;endless duration
item(#OBJECT_RING2)\attri2 = #SPELL_TRAP_ALERT
item(#OBJECT_RING2)\attri3 = 3 ;power level

item(#OBJECT_RING3)\hash = "ITEM_Ring_of_Life"
item(#OBJECT_RING3)\type = #ITEMTYPE_RING
item(#OBJECT_RING3)\use_type = #USE_EQUIP
item(#OBJECT_RING3)\qualitaet = #QUALITY_DURATION
item(#OBJECT_RING3)\BaseValue = 1800
item(#OBJECT_RING3)\weight = 20
item(#OBJECT_RING3)\attri1 = 350 ;duration charges 0 -> endless
item(#OBJECT_RING3)\attri2 = #SPELL_REGENERATION ;which spell
item(#OBJECT_RING3)\attri3 = 1 ;spell power
item(#OBJECT_RING3)\MinLevel = 24

item(#OBJECT_RING_BLAU)\hash = "ITEM_Ring_of_the_Sidhe"
item(#OBJECT_RING_BLAU)\type = #ITEMTYPE_RING
item(#OBJECT_RING_BLAU)\use_type = #USE_EQUIP
item(#OBJECT_RING_BLAU)\qualitaet = #QUALITY_LOW
item(#OBJECT_RING_BLAU)\BaseValue = 200
item(#OBJECT_RING_BLAU)\weight = 20
item(#OBJECT_RING_BLAU)\MinLevel = 7

; ------------------------------------------------------------------------------------------------------------------
;- TOOLS

item(#OBJECT_DIETRICHE)\hash = "ITEM_Lockpicks"
item(#OBJECT_DIETRICHE)\type = #ITEMTYPE_TOOL
item(#OBJECT_DIETRICHE)\use_type = #USE_USE
item(#OBJECT_DIETRICHE)\BaseValue = 100
item(#OBJECT_DIETRICHE)\weight = 200
item(#OBJECT_DIETRICHE)\attri1 = 20
item(#OBJECT_DIETRICHE)\MinLevel = 8
item(#OBJECT_DIETRICHE)\MaxDurability = 100

item(#OBJECT_FALLENWERKZEUG)\hash = "ITEM_Trap_Toolkit"
item(#OBJECT_FALLENWERKZEUG)\type = #ITEMTYPE_TOOL
item(#OBJECT_FALLENWERKZEUG)\use_type = #USE_USE
item(#OBJECT_FALLENWERKZEUG)\BaseValue = 100
item(#OBJECT_FALLENWERKZEUG)\weight = 600
item(#OBJECT_FALLENWERKZEUG)\attri1 = 10
item(#OBJECT_FALLENWERKZEUG)\MinLevel = 2
item(#OBJECT_FALLENWERKZEUG)\MaxDurability = 100
item(#OBJECT_FALLENWERKZEUG)\Klasse = 2

item(#OBJECT_ANGEL)\hash = "ITEM_Fishing_Rod"
item(#OBJECT_ANGEL)\type = #ITEMTYPE_TOOL
item(#OBJECT_ANGEL)\use_type = #USE_SPECIAL
item(#OBJECT_ANGEL)\BaseValue = 15
item(#OBJECT_ANGEL)\weight = 600
item(#OBJECT_ANGEL)\MinLevel = 1
item(#OBJECT_ANGEL)\MaxDurability = 100
item(#OBJECT_ANGEL)\Klasse = 2

item(#OBJECT_KALLIGRAFIE_SET)\hash = "ITEM_Calligraphy_Set"
item(#OBJECT_KALLIGRAFIE_SET)\type = #ITEMTYPE_TOOL
item(#OBJECT_KALLIGRAFIE_SET)\use_type = #USE_USE
item(#OBJECT_KALLIGRAFIE_SET)\qualitaet = #QUALITY_CHARGED
item(#OBJECT_KALLIGRAFIE_SET)\BaseValue = 100
item(#OBJECT_KALLIGRAFIE_SET)\weight = 200
item(#OBJECT_KALLIGRAFIE_SET)\attri1 = 3
item(#OBJECT_KALLIGRAFIE_SET)\MinLevel = 10
item(#OBJECT_KALLIGRAFIE_SET)\Klasse = 1

item(#OBJECT_KESSEL)\hash = "ITEM_Mortar_of_Alchemy"
item(#OBJECT_KESSEL)\type = #ITEMTYPE_TOOL
item(#OBJECT_KESSEL)\use_type = #USE_USE
item(#OBJECT_KESSEL)\BaseValue = 1600
item(#OBJECT_KESSEL)\weight = 10000
item(#OBJECT_KESSEL)\unique = #True
item(#OBJECT_KESSEL)\MinLevel = 20
item(#OBJECT_KESSEL)\Klasse = 1

item(#OBJECT_SEIL)\hash = "ITEM_Rope"
item(#OBJECT_SEIL)\type = #ITEMTYPE_TOOL
item(#OBJECT_SEIL)\use_type = #USE_SPECIAL
item(#OBJECT_SEIL)\BaseValue = 20
item(#OBJECT_SEIL)\weight = 1200
item(#OBJECT_SEIL)\Stackable = #True
item(#OBJECT_SEIL)\MinLevel = 1

item(#OBJECT_SEIL_MAGISCH)\hash = "ITEM_Magic_Rope"
item(#OBJECT_SEIL_MAGISCH)\type = #ITEMTYPE_TOOL
item(#OBJECT_SEIL_MAGISCH)\use_type = #USE_SPECIAL
item(#OBJECT_SEIL_MAGISCH)\BaseValue = 500
item(#OBJECT_SEIL_MAGISCH)\weight = 900
item(#OBJECT_SEIL_MAGISCH)\magisch = #True
item(#OBJECT_SEIL_MAGISCH)\Stackable = #True
item(#OBJECT_SEIL_MAGISCH)\MinLevel = 0;22

item(#OBJECT_SILBERNER_SCHLUESSEL)\hash = "ITEM_Silver_Key"
item(#OBJECT_SILBERNER_SCHLUESSEL)\type = #ITEMTYPE_TOOL
item(#OBJECT_SILBERNER_SCHLUESSEL)\use_type = #USE_USE
item(#OBJECT_SILBERNER_SCHLUESSEL)\BaseValue = 10
item(#OBJECT_SILBERNER_SCHLUESSEL)\weight = 80
item(#OBJECT_SILBERNER_SCHLUESSEL)\Stackable = #True
item(#OBJECT_SILBERNER_SCHLUESSEL)\MinLevel = 1

item(#OBJECT_GOLDENER_SCHLUESSEL)\hash = "ITEM_Golden_Key"
item(#OBJECT_GOLDENER_SCHLUESSEL)\type = #ITEMTYPE_TOOL
item(#OBJECT_GOLDENER_SCHLUESSEL)\use_type = #USE_USE
item(#OBJECT_GOLDENER_SCHLUESSEL)\BaseValue = 30
item(#OBJECT_GOLDENER_SCHLUESSEL)\weight = 120
item(#OBJECT_GOLDENER_SCHLUESSEL)\Stackable = #True
item(#OBJECT_GOLDENER_SCHLUESSEL)\MinLevel = 1

item(#OBJECT_SPITZHACKE)\hash = "ITEM_Pickaxe"
item(#OBJECT_SPITZHACKE)\type = #ITEMTYPE_TOOL
item(#OBJECT_SPITZHACKE)\use_type = #USE_USE
item(#OBJECT_SPITZHACKE)\klasse = #CLASS_AXE
item(#OBJECT_SPITZHACKE)\BaseValue = 30
item(#OBJECT_SPITZHACKE)\weight = 5000
item(#OBJECT_SPITZHACKE)\MinLevel = 1
item(#OBJECT_SPITZHACKE)\MaxDurability = 100
item(#OBJECT_SPITZHACKE)\Klasse = 2

item(#OBJECT_SCHAUFEL)\hash = "ITEM_Shovel"
item(#OBJECT_SCHAUFEL)\type = #ITEMTYPE_TOOL
item(#OBJECT_SCHAUFEL)\use_type = #USE_SPECIAL
item(#OBJECT_SCHAUFEL)\BaseValue = 30
item(#OBJECT_SCHAUFEL)\weight = 3100
item(#OBJECT_SCHAUFEL)\MinLevel = 1
item(#OBJECT_SCHAUFEL)\MaxDurability = 100
item(#OBJECT_SCHAUFEL)\Klasse = 2
; ------------------------------------------------------------------------------------------------------------------

;- POTIONS
For i = 0 To 40 ;59 is true max
  item(#OBJECT_TRANK1+i)\type = #ITEMTYPE_POTION
  item(#OBJECT_TRANK1+i)\use_type = #USE_DRINK
  item(#OBJECT_TRANK1+i)\weight = 200
  item(#OBJECT_TRANK1+i)\Stackable = #True
  item(#OBJECT_TRANK1+i)\MinLevel = 1
Next i

; ------------------------------------------------------------------------------------------------------------------
;- MUSHROOMS

For i = 0 To 9
  item(#OBJECT_PILZE_SCHWARZ+i)\type = #ITEMTYPE_MUSHROOM
  item(#OBJECT_PILZE_SCHWARZ+i)\use_type = #USE_EAT
  item(#OBJECT_PILZE_SCHWARZ+i)\weight = 80
  item(#OBJECT_PILZE_SCHWARZ+i)\MinLevel = 1
  item(#OBJECT_PILZE_SCHWARZ+i)\Stackable = #True
Next i

ItemID = #OBJECT_BROWN_MUSHROOMS
item(ItemID)\type = #ITEMTYPE_MUSHROOM
item(ItemID)\use_type = #USE_EAT
item(ItemID)\weight = 80
item(ItemID)\MinLevel = 1
item(ItemID)\Stackable = #True

For i = 0 To 8
  ItemID = #OBJECT_MUSHROOM_TEAL+i
  item(ItemID)\type = #ITEMTYPE_MUSHROOM
  item(ItemID)\use_type = #USE_EAT
  item(ItemID)\weight = 80
  item(ItemID)\MinLevel = 1
  item(ItemID)\Stackable = #True
Next i

; ------------------------------------------------------------------------------------------------------------------
;- MAGICAL AMULETS

item(#OBJECT_AMULET_CHRONO_SHIELD)\hash = "ITEM_Amulet_of_the_Timelord"
item(#OBJECT_AMULET_CHRONO_SHIELD)\type = #ITEMTYPE_NECKLACE
item(#OBJECT_AMULET_CHRONO_SHIELD)\use_type = #USE_EQUIP
item(#OBJECT_AMULET_CHRONO_SHIELD)\qualitaet = #QUALITY_DURATION
item(#OBJECT_AMULET_CHRONO_SHIELD)\BaseValue = 2500
item(#OBJECT_AMULET_CHRONO_SHIELD)\weight = 200
item(#OBJECT_AMULET_CHRONO_SHIELD)\MinLevel = 25
item(#OBJECT_AMULET_CHRONO_SHIELD)\attri1 = 0 ;duration endless
item(#OBJECT_AMULET_CHRONO_SHIELD)\attri2 = #SPELL_CHRONOSHIELD
item(#OBJECT_AMULET_CHRONO_SHIELD)\attri3 = 33 ;power level

item(#OBJECT_AMULETT1)\hash = "ITEM_Amulet_of_the_Ghosts"
item(#OBJECT_AMULETT1)\type = #ITEMTYPE_NECKLACE
item(#OBJECT_AMULETT1)\use_type = #USE_EQUIP
item(#OBJECT_AMULETT1)\qualitaet = #QUALITY_DURATION
item(#OBJECT_AMULETT1)\BaseValue = 150
item(#OBJECT_AMULETT1)\weight = 200
item(#OBJECT_AMULETT1)\MinLevel = 5
item(#OBJECT_AMULETT1)\attri1 = 0 ;endless duration
item(#OBJECT_AMULETT1)\attri2 = #SPELL_VIEW_INVISIBLE
item(#OBJECT_AMULETT1)\attri3 = 1 ;power level

item(#OBJECT_AMULETT2)\hash = "ITEM_Amulet_of_the_Witchqueen"
item(#OBJECT_AMULETT2)\type = #ITEMTYPE_NECKLACE
item(#OBJECT_AMULETT2)\use_type = #USE_EQUIP
item(#OBJECT_AMULETT2)\qualitaet = #QUALITY_HIGH
item(#OBJECT_AMULETT2)\BaseValue = 200
item(#OBJECT_AMULETT2)\weight = 200
item(#OBJECT_AMULETT2)\MinLevel = 6

item(#OBJECT_AMULETT3)\hash = "ITEM_Amulet_of_the_Mountainking"
item(#OBJECT_AMULETT3)\type = #ITEMTYPE_NECKLACE
item(#OBJECT_AMULETT3)\use_type = #USE_EQUIP
item(#OBJECT_AMULETT3)\qualitaet = #QUALITY_DURATION
item(#OBJECT_AMULETT3)\BaseValue = 300
item(#OBJECT_AMULETT3)\weight = 200
item(#OBJECT_AMULETT3)\MinLevel = 7
item(#OBJECT_AMULETT3)\attri1 = 0 ;endless duration
item(#OBJECT_AMULETT3)\attri2 = #SPELL_PROTECTION_PETRIFY
item(#OBJECT_AMULETT3)\attri3 = 1 ;power level

item(#OBJECT_AMULETT4)\hash = "ITEM_Dragons_Eye_Medallion"
item(#OBJECT_AMULETT4)\type = #ITEMTYPE_NECKLACE
item(#OBJECT_AMULETT4)\use_type = #USE_EQUIP
item(#OBJECT_AMULETT4)\qualitaet = #QUALITY_LOW
item(#OBJECT_AMULETT4)\BaseValue = 200
item(#OBJECT_AMULETT4)\weight = 200
item(#OBJECT_AMULETT4)\MinLevel = 6

item(#OBJECT_AMULETT5)\hash = "ITEM_Amulet_of_Eternal_Cold"
item(#OBJECT_AMULETT5)\type = #ITEMTYPE_NECKLACE
item(#OBJECT_AMULETT5)\use_type = #USE_EQUIP
item(#OBJECT_AMULETT5)\qualitaet = #QUALITY_DURATION
item(#OBJECT_AMULETT5)\BaseValue = 400
item(#OBJECT_AMULETT5)\weight = 200
item(#OBJECT_AMULETT5)\MinLevel = 8
item(#OBJECT_AMULETT5)\attri1 = 0 ;endless duration
item(#OBJECT_AMULETT5)\attri2 = #SPELL_BREATH_OF_WINTER
item(#OBJECT_AMULETT5)\attri3 = 3 ;power level

item(#OBJECT_AMULETT6)\hash = "ITEM_Amulet_of_the_Demonlord"
item(#OBJECT_AMULETT6)\type = #ITEMTYPE_NECKLACE
item(#OBJECT_AMULETT6)\use_type = #USE_EQUIP
item(#OBJECT_AMULETT6)\qualitaet = #QUALITY_DURATION
item(#OBJECT_AMULETT6)\BaseValue = 400
item(#OBJECT_AMULETT6)\weight = 200
item(#OBJECT_AMULETT6)\MinLevel = 8
item(#OBJECT_AMULETT6)\attri1 = 0 ;endless duration
item(#OBJECT_AMULETT6)\attri2 = #SPELL_FIREAURA
item(#OBJECT_AMULETT6)\attri3 = 3 ;power level

item(#OBJECT_AMULETT1_ROT)\hash = "ITEM_Amulet_of_the_Dwarves"
item(#OBJECT_AMULETT1_ROT)\type = #ITEMTYPE_NECKLACE
item(#OBJECT_AMULETT1_ROT)\use_type = #USE_EQUIP
item(#OBJECT_AMULETT1_ROT)\qualitaet = #QUALITY_DURATION
item(#OBJECT_AMULETT1_ROT)\BaseValue = 250
item(#OBJECT_AMULETT1_ROT)\weight = 200
item(#OBJECT_AMULETT1_ROT)\MinLevel = 4
item(#OBJECT_AMULETT1_ROT)\attri1 = 0 ;endless duration
item(#OBJECT_AMULETT1_ROT)\attri2 = #SPELL_TRAP_ALERT
item(#OBJECT_AMULETT1_ROT)\attri3 = 5 ;power level

item(#OBJECT_AMULETT1_BLAU)\hash = "ITEM_Amulet_of_Luck"
item(#OBJECT_AMULETT1_BLAU)\type = #ITEMTYPE_NECKLACE
item(#OBJECT_AMULETT1_BLAU)\use_type = #USE_EQUIP
item(#OBJECT_AMULETT1_BLAU)\qualitaet = #QUALITY_LOW
item(#OBJECT_AMULETT1_BLAU)\BaseValue = 200
item(#OBJECT_AMULETT1_BLAU)\weight = 200
item(#OBJECT_AMULETT1_BLAU)\MinLevel = 3

item(#OBJECT_AMULETT1_VIOLETT)\hash = "ITEM_Amulet_of_Duality"
item(#OBJECT_AMULETT1_VIOLETT)\type = #ITEMTYPE_NECKLACE
item(#OBJECT_AMULETT1_VIOLETT)\use_type = #USE_EQUIP
item(#OBJECT_AMULETT1_VIOLETT)\qualitaet = #QUALITY_DURATION
item(#OBJECT_AMULETT1_VIOLETT)\BaseValue = 500
item(#OBJECT_AMULETT1_VIOLETT)\weight = 200
item(#OBJECT_AMULETT1_VIOLETT)\MinLevel = 11
item(#OBJECT_AMULETT1_VIOLETT)\attri1 = 1000 ;duration
item(#OBJECT_AMULETT1_VIOLETT)\attri2 = #SPELL_ILLUSION
item(#OBJECT_AMULETT1_VIOLETT)\attri3 = 1 ;power level

item(#OBJECT_AMULETT1_GRAU)\hash = "ITEM_Amulet_of_the_Fairies"
item(#OBJECT_AMULETT1_GRAU)\type = #ITEMTYPE_NECKLACE
item(#OBJECT_AMULETT1_GRAU)\use_type = #USE_EQUIP
item(#OBJECT_AMULETT1_GRAU)\qualitaet = #QUALITY_DURATION
item(#OBJECT_AMULETT1_GRAU)\BaseValue = 700
item(#OBJECT_AMULETT1_GRAU)\weight = 200
item(#OBJECT_AMULETT1_GRAU)\MinLevel = 14
item(#OBJECT_AMULETT1_GRAU)\attri1 = 500 ;duration
item(#OBJECT_AMULETT1_GRAU)\attri2 = #SPELL_INVISIBILITY
item(#OBJECT_AMULETT1_GRAU)\attri3 = 1 ;power level

item(#OBJECT_AMULETT1_GELB)\hash = "ITEM_Amulet_of_the_Four_Winds"
item(#OBJECT_AMULETT1_GELB)\type = #ITEMTYPE_NECKLACE
item(#OBJECT_AMULETT1_GELB)\use_type = #USE_EQUIP
item(#OBJECT_AMULETT1_GELB)\qualitaet = #QUALITY_LOW
item(#OBJECT_AMULETT1_GELB)\BaseValue = 200
item(#OBJECT_AMULETT1_GELB)\weight = 200
item(#OBJECT_AMULETT1_GELB)\MinLevel = 6

item(#OBJECT_AMULETT1_ORANGE)\hash = "ITEM_Amulet_of_the_Troglodytes"
item(#OBJECT_AMULETT1_ORANGE)\type = #ITEMTYPE_NECKLACE
item(#OBJECT_AMULETT1_ORANGE)\use_type = #USE_EQUIP
item(#OBJECT_AMULETT1_ORANGE)\qualitaet = #QUALITY_DURATION
item(#OBJECT_AMULETT1_ORANGE)\BaseValue = 200
item(#OBJECT_AMULETT1_ORANGE)\weight = 200
item(#OBJECT_AMULETT1_ORANGE)\MinLevel = 5
item(#OBJECT_AMULETT1_ORANGE)\attri1 = 0 ;endless duration
item(#OBJECT_AMULETT1_ORANGE)\attri2 = #SPELL_WALK_ON_WATER
item(#OBJECT_AMULETT1_ORANGE)\attri3 = 1 ;power level

item(#OBJECT_KETTE1)\hash = "ITEM_Necklace_of_Hydration"
item(#OBJECT_KETTE1)\type = #ITEMTYPE_NECKLACE
item(#OBJECT_KETTE1)\use_type = #USE_EQUIP
item(#OBJECT_KETTE1)\BaseValue = 250
item(#OBJECT_KETTE1)\weight = 200
item(#OBJECT_KETTE1)\MinLevel = 4

item(#OBJECT_KETTE2)\hash = "ITEM_Necklace_of_Slow_Digestion"
item(#OBJECT_KETTE2)\type = #ITEMTYPE_NECKLACE
item(#OBJECT_KETTE2)\use_type = #USE_EQUIP
item(#OBJECT_KETTE2)\BaseValue = 250
item(#OBJECT_KETTE2)\weight = 200
item(#OBJECT_KETTE2)\MinLevel = 4

item(#OBJECT_TALISMAN_OF_THE_SUN)\hash = "ITEM_Talisman_of_the_Sun"
item(#OBJECT_TALISMAN_OF_THE_SUN)\type = #ITEMTYPE_NECKLACE
item(#OBJECT_TALISMAN_OF_THE_SUN)\use_type = #USE_EQUIP
item(#OBJECT_TALISMAN_OF_THE_SUN)\BaseValue = 300
item(#OBJECT_TALISMAN_OF_THE_SUN)\weight = 200
item(#OBJECT_TALISMAN_OF_THE_SUN)\MinLevel = 10

; ------------------------------------------------------------------------------------------------------------------
;- STAFF OF THE LAST COVENANT

item(#OBJECT_STAFF_LAST_COVENANT_1)\hash = "ITEM_Staff_of_the_last_covenant"
item(#OBJECT_STAFF_LAST_COVENANT_1)\type = #ITEMTYPE_STAFFPIECE
item(#OBJECT_STAFF_LAST_COVENANT_1)\use_type = #USE_USE
item(#OBJECT_STAFF_LAST_COVENANT_1)\BaseValue = 5000
item(#OBJECT_STAFF_LAST_COVENANT_1)\weight = 200
item(#OBJECT_STAFF_LAST_COVENANT_1)\attri1 = 1

item(#OBJECT_STAFF_LAST_COVENANT_2)\hash = "ITEM_Staff_of_the_last_covenant"
item(#OBJECT_STAFF_LAST_COVENANT_2)\type = #ITEMTYPE_STAFFPIECE
item(#OBJECT_STAFF_LAST_COVENANT_2)\use_type = #USE_USE
item(#OBJECT_STAFF_LAST_COVENANT_2)\BaseValue = 5000
item(#OBJECT_STAFF_LAST_COVENANT_2)\weight = 200
item(#OBJECT_STAFF_LAST_COVENANT_2)\attri1 = 2

item(#OBJECT_STAFF_LAST_COVENANT_3)\hash = "ITEM_Staff_of_the_last_covenant"
item(#OBJECT_STAFF_LAST_COVENANT_3)\type = #ITEMTYPE_STAFFPIECE
item(#OBJECT_STAFF_LAST_COVENANT_3)\use_type = #USE_USE
item(#OBJECT_STAFF_LAST_COVENANT_3)\BaseValue = 5000
item(#OBJECT_STAFF_LAST_COVENANT_3)\weight = 200
item(#OBJECT_STAFF_LAST_COVENANT_3)\attri1 = 3

item(#OBJECT_STAFF_LAST_COVENANT_4)\hash = "ITEM_Staff_of_the_last_covenant"
item(#OBJECT_STAFF_LAST_COVENANT_4)\type = #ITEMTYPE_STAFFPIECE
item(#OBJECT_STAFF_LAST_COVENANT_4)\use_type = #USE_USE
item(#OBJECT_STAFF_LAST_COVENANT_4)\BaseValue = 5000
item(#OBJECT_STAFF_LAST_COVENANT_4)\weight = 200
item(#OBJECT_STAFF_LAST_COVENANT_4)\attri1 = 4

item(#OBJECT_STAFF_LAST_COVENANT_5)\hash = "ITEM_Staff_of_the_last_covenant"
item(#OBJECT_STAFF_LAST_COVENANT_5)\type = #ITEMTYPE_STAFFPIECE
item(#OBJECT_STAFF_LAST_COVENANT_5)\use_type = #USE_USE
item(#OBJECT_STAFF_LAST_COVENANT_5)\BaseValue = 5000
item(#OBJECT_STAFF_LAST_COVENANT_5)\weight = 200
item(#OBJECT_STAFF_LAST_COVENANT_5)\attri1 = 5

item(#OBJECT_STAFF_LAST_COVENANT_6)\hash = "ITEM_Staff_of_the_last_covenant"
item(#OBJECT_STAFF_LAST_COVENANT_6)\type = #ITEMTYPE_STAFFPIECE
item(#OBJECT_STAFF_LAST_COVENANT_6)\use_type = #USE_USE
item(#OBJECT_STAFF_LAST_COVENANT_6)\BaseValue = 5000
item(#OBJECT_STAFF_LAST_COVENANT_6)\weight = 200
item(#OBJECT_STAFF_LAST_COVENANT_6)\attri1 = 6

item(#OBJECT_STAFF_LAST_COVENANT_7)\hash = "ITEM_Staff_of_the_last_covenant"
item(#OBJECT_STAFF_LAST_COVENANT_7)\type = #ITEMTYPE_STAFFPIECE
item(#OBJECT_STAFF_LAST_COVENANT_7)\use_type = #USE_USE
item(#OBJECT_STAFF_LAST_COVENANT_7)\BaseValue = 5000
item(#OBJECT_STAFF_LAST_COVENANT_7)\weight = 200
item(#OBJECT_STAFF_LAST_COVENANT_7)\attri1 = 7

item(#OBJECT_STAFF_LAST_COVENANT_8)\hash = "ITEM_Staff_of_the_last_covenant"
item(#OBJECT_STAFF_LAST_COVENANT_8)\type = #ITEMTYPE_STAFFPIECE
item(#OBJECT_STAFF_LAST_COVENANT_8)\use_type = #USE_USE
item(#OBJECT_STAFF_LAST_COVENANT_8)\BaseValue = 5000
item(#OBJECT_STAFF_LAST_COVENANT_8)\weight = 200
item(#OBJECT_STAFF_LAST_COVENANT_8)\attri1 = 8

item(#OBJECT_STAFF_LAST_COVENANT_9)\hash = "ITEM_Staff_of_the_last_covenant"
item(#OBJECT_STAFF_LAST_COVENANT_9)\type = #ITEMTYPE_STAFFPIECE
item(#OBJECT_STAFF_LAST_COVENANT_9)\use_type = #USE_USE
item(#OBJECT_STAFF_LAST_COVENANT_9)\BaseValue = 5000
item(#OBJECT_STAFF_LAST_COVENANT_9)\weight = 200
item(#OBJECT_STAFF_LAST_COVENANT_9)\attri1 = 9

item(#OBJECT_BOOK_01)\hash = "ITEM_Book_of_Monsters"
item(#OBJECT_BOOK_01)\type = #ITEMTYPE_READING_BOOK
item(#OBJECT_BOOK_01)\use_type = #USE_READ_BOOK
item(#OBJECT_BOOK_01)\BaseValue = 50
item(#OBJECT_BOOK_01)\weight = 3 * 200
item(#OBJECT_BOOK_01)\attri1 = 1
item(#OBJECT_BOOK_01)\unique = #True

; ------------------------------------------------------------------------------------------------------------------
;- TIMETRAVEL ITEMS
item(#OBJECT_LASER_RIFLE)\hash = "ITEM_Laser_Rifle"
item(#OBJECT_LASER_RIFLE)\type = #ITEMTYPE_OTHER
item(#OBJECT_LASER_RIFLE)\use_type = #USE_USE
item(#OBJECT_LASER_RIFLE)\BaseValue = 0
item(#OBJECT_LASER_RIFLE)\weight = 3800
item(#OBJECT_LASER_RIFLE)\attri1 = 10
item(#OBJECT_LASER_RIFLE)\qualitaet = #QUALITY_CHARGED
item(#OBJECT_LASER_RIFLE)\MinLevel = 0    ;does not appear normally

item(#OBJECT_GRENADE)\hash = "ITEM_Grenade"
item(#OBJECT_GRENADE)\type = #ITEMTYPE_OTHER
item(#OBJECT_GRENADE)\use_type = #USE_USE
item(#OBJECT_GRENADE)\BaseValue = 0
item(#OBJECT_GRENADE)\weight = 700
item(#OBJECT_GRENADE)\MinLevel = 0    ;does not appear normally

item(#OBJECT_FORCE_SHIELD)\hash = "ITEM_Force_Shield"
item(#OBJECT_FORCE_SHIELD)\type = #ITEMTYPE_OTHER
item(#OBJECT_FORCE_SHIELD)\use_type = #USE_USE
item(#OBJECT_FORCE_SHIELD)\BaseValue = 0
item(#OBJECT_FORCE_SHIELD)\weight = 970
item(#OBJECT_FORCE_SHIELD)\attri1 = 4                     ;max charges
item(#OBJECT_FORCE_SHIELD)\qualitaet = #QUALITY_CHARGED   ;Charged item
item(#OBJECT_FORCE_SHIELD)\MinLevel = 0                   ;does not appear normally


  ;Initialize the random treasure tables, do last!
  InitializeRandomTreasureTables()

EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 2729
; FirstLine = 2683
; Folding = -
; EnableXP
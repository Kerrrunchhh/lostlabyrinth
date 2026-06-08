; --------------------------------------------------------------------------------------------
;
; itemtest.pbi - Contains procedures for using items
;
; --------------------------------------------------------------------------------------------

; --------------------------------------------------------------------------------------------
Procedure PlayerUnEquipItem(*Player.character_data, slot.w)
  
  Protected *Item.item_type = *Player\Inventory[slot]
  
  
  Protected itemID.w = *Item\ItemID
  If *Item\Equipped
    *Player\EndTurn = #True
    *Item\Equipped = #False

    If item(ItemID)\qualitaet = #QUALITY_DURATION
      TerminateEnchantment(item(ItemID)\attri2,ItemID)
    EndIf
    
    ;light sources
    If itemID = #OBJECT_FACKEL1 Or itemID = #OBJECT_FACKEL2
      *Player\light - 3*3
    ElseIf itemID = #OBJECT_LAMPE1  Or itemID = #OBJECT_LAMPE2
      *Player\light - 4*4
    ElseIf itemID = #OBJECT_CANDLE
      *Player\light - 2*2
      
    ElseIf item(itemID)\type = #ITEMTYPE_BOOTS
      ;boots
      Select itemID
        Case #OBJECT_STIEFEL_DUNKEL
          *Player\zugweitegegenstand = *Player\zugweitegegenstand - 3
        Case #OBJECT_SCHUHE1
          TerminateEnchantment(#SPELL_WALK_ON_WATER,#OBJECT_SCHUHE1)
        Case #OBJECT_SCHUHE3
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_FIRE, - *Item\PowerLevel * 10)
        Case #OBJECT_SCHUHE2
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_ICE, - *Item\PowerLevel * 10)
      EndSelect
      
    ElseIf item(itemID)\type = #ITEMTYPE_HELMET
      ;helmet
      Select itemID
        Case #OBJECT_FEDERHUT
          *Player\bogentreffergegenstand = *Player\bogentreffergegenstand - 10
        Case #OBJECT_GRUENERHELM
          *Player\lifepointgegenstand = *Player\lifepointgegenstand - 7
        Case #OBJECT_ZAUBERERHUT
          *Player\managegenstand = *Player\managegenstand - 7
        Case #OBJECT_KRONE1
          *Player\powergegenstand - *Item\PowerLevel
        Case #OBJECT_KRONE2
          *Player\staerkegegenstand = *Player\staerkegegenstand - *Item\PowerLevel
        Case #OBJECT_HELM_WEISS
          *Player\managegenstand - 4
        Case #OBJECT_ADVENTURER_HAT
          *Player\gluecksgegenstand - 1
          *Player\perceptiongegenstand - 1
        Case #OBJECT_TARNKAPPE
          *Player\perceptiongegenstand + 3
          TerminateEnchantment(#SPELL_INVISIBILITY,#OBJECT_TARNKAPPE)
          *Player\light + 2*2
      EndSelect
      
    ElseIf item(itemID)\type = #ITEMTYPE_WEAPON

      ;adjust fighting styles
      Protected oldStyle = *Player\Style
      ;ChangeFightingStyle() ensures to select only legal values
      ;if old value was still valid, it will be kept this way
      ChangeFightingStyle( 1, *Player )
      ChangeFightingStyle( -1, *Player )
      If *Player\Style <> oldStyle
        *Player\Style = #FIGHTSTYLE_NORMAL
      EndIf
      UpdateQuickbarSpells(*Player) ;for fighting styles

      ;weapon
      If *Item\Enchantments & #ENCHANT_LIGHT
        *Player\light - 3*4
      EndIf
      If *Item\Enchantments & #ENCHANT_FLAMEAURA
        TerminateEnchantment(#SPELL_FIREAURA, itemID)
      EndIf
      If *Item\Enchantments & #ENCHANT_FROSTAURA
        TerminateEnchantment(#SPELL_BREATH_OF_WINTER, itemID)
      EndIf
      If *Item\Enchantments & #ENCHANT_VAMPYRIC
        TerminateEnchantment(#SPELL_VAMPIRIC_AURA, itemID)
      EndIf
      If *Item\Enchantments & #ENCHANT_TRUESTRIKE
        TerminateEnchantment(#SPELL_TRUE_STRIKE, itemID)
      EndIf
      
    ElseIf item(itemID)\type = #ITEMTYPE_ARMOR
      ;- ARMOR: Body Armour
      Select itemID
        Case #OBJECT_UMHANG_VIOLETT ;ITEM_Robe_of_the_Sidhe
          *Player\powergegenstand - *Item\PowerLevel
        Case #OBJECT_UMHANG_BLAU ;ITEM_Robe_of_the_Mad_Magician
          *Player\lifepointgegenstand = *Player\lifepointgegenstand - 4
        Case #OBJECT_UMHANG2 ;ITEM_Robe_of_Shadows
          *Player\stealthgegenstand = *Player\stealthgegenstand - 2
        Case #OBJECT_UMHANG_ROT ;ITEM_Robe_of_Dragonscales
          *Player\staerkegegenstand - *Item\PowerLevel
        Case #OBJECT_UMHANG_GRAU ;ITEM_Robe_of_the_Fairies
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_MAGIC, -20)
        Case #OBJECT_UMHANG_HELLBLAU ;ITEM_Robe_of_Eternal_Frost
          TerminateEnchantment(#SPELL_BREATH_OF_WINTER,#OBJECT_UMHANG_HELLBLAU)
        Case #OBJECT_ARCHMAGE_ROBE ;ITEM_Robe_of_the_Archmagi
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_MAGIC, -20)
          *Player\managegenstand - 10
        Case #OBJECT_RUESTUNG_ROT
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_FIRE, -30)
        Case #OBJECT_RUESTUNG_BLAU
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_ICE, -30)
        Case #OBJECT_RUESTUNG_GOLD
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_POISON, -50)
      EndSelect
      
    ElseIf item(itemID)\type = #ITEMTYPE_GLOVE
      ;gloves
      Select itemID 
        Case #OBJECT_HANDSCHUHE3
          *Player\staerkegegenstand = *Player\staerkegegenstand - 2
        Case #OBJECT_GLOVES_OF_PICKPOCKET
          *Player\diebstahlgegenstand - 20
      EndSelect
      
    ElseIf item(itemID)\type = #ITEMTYPE_RING
      ;ring
      Select itemID
        Case #OBJECT_RING1
          *Player\managegenstand = *Player\managegenstand - 4
        Case #OBJECT_RING_BLAU
          *Player\powergegenstand - *Item\PowerLevel
        Case #OBJECT_RING_ROT
          *Player\perceptiongegenstand - *Item\PowerLevel
        Case #OBJECT_RING_GRUEN
          *Player\damagegegenstand - *Item\PowerLevel
        Case #OBJECT_TOTENKOPFRING
          *Player\staerkegegenstand - *Item\PowerLevel
        Case #OBJECT_RING_KLEIN1
          *Player\stealthgegenstand - *Item\PowerLevel
        Case #OBJECT_RING_KLEIN2
          *Player\bogentreffergegenstand - *Item\PowerLevel
        Case #OBJECT_RING_KLEIN3
          *Player\bogenschadengegenstand - *Item\PowerLevel
        Case #OBJECT_RING_KLEIN4
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_MAGIC, -*Item\PowerLevel * 10)
      EndSelect
      
    ElseIf item(itemID)\type = #ITEMTYPE_SHIELD
      Select itemID 
        Case #OBJECT_SCHILD_ROTBLAU
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_FIRE, -15)
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_ICE, -15)
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_LIGHTNING, -15)
        Case #OBJECT_SCHILD_GOLDROT
          TerminateEnchantment(#SPELL_WARD_AGAINST_MISSILES, #OBJECT_SCHILD_GOLDROT)
        Case #OBJECT_SCHILD_LOEWE_BLAUWEISS
          *Player\gluecksgegenstand - 2
      EndSelect
      
    ElseIf item(itemID)\type = #ITEMTYPE_NECKLACE
      ;amulet
      Select itemID
        Case #OBJECT_AMULETT2
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_LIGHTNING, - *Item\PowerLevel * 10)
        Case #OBJECT_AMULETT4
          *Player\powergegenstand - *Item\PowerLevel
        Case #OBJECT_AMULETT1_BLAU
          TerminateEnchantment(#SPELL_LUCK_SPELL,#OBJECT_AMULETT1_BLAU)
        Case #OBJECT_AMULETT1_GELB
          TerminateEnchantment(#SPELL_HELPFUL_WINDS,#OBJECT_AMULETT1_GELB)
        Case #OBJECT_TALISMAN_OF_THE_SUN
          TerminateEnchantment(#SPELL_SOUL_OF_FIRE, #OBJECT_TALISMAN_OF_THE_SUN)
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_ICE, 25)
      EndSelect
      
    ElseIf item(itemID)\type = #ITEMTYPE_MASK
      Select itemID
        Case #OBJECT_MASK_VISION
          TerminateEnchantment(#SPELL_VIEW_INVISIBLE,#OBJECT_MASK_VISION)
        Case #OBJECT_MASK_PURIFY
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_POISON, -30)
        Case #OBJECT_MASK_PERCEPTION
          *Player\perceptiongegenstand = *Player\perceptiongegenstand - *Item\PowerLevel
      EndSelect

    ElseIf item(itemID)\type = #ITEMTYPE_BELT
      ;girdle
      Select itemID
        Case #OBJECT_GUERTEL_DUNKEL
          *Player\stealthgegenstand = *Player\stealthgegenstand - 10
        Case #OBJECT_GUERTEL
          *Player\staerkegegenstand = *Player\staerkegegenstand - *Item\PowerLevel
      EndSelect
      
    ElseIf itemID = #OBJECT_BESEN
      ;flying broom
      TerminateEnchantment(#SPELL_FLY,#OBJECT_BESEN)
      
    ElseIf itemID = #OBJECT_BOOK_OF_SORCERY
      ;book of sorcery
      *Player\powergegenstand - 1
      
    EndIf
    
  EndIf ;equipped

  GenerateEffectList(*Player)
EndProcedure

;--------------------------------------------------------------------------------------------
;Equip an item from inventory specified by the inventory slot number, returns #True if it succeeded
Procedure PlayerEquipItem(*Player.character_data, Slot.w)
  
  Protected i.w
  Protected *Item.item_type = *Player\Inventory[slot]
  
  If slot < 1 Or slot > *Player\MaxInventory
    ProcedureReturn #False
  EndIf
  
  Protected item.w = *Item\ItemID
  Protected type.w = item(item)\type
  
  ; weapon/armor
  If type = #ITEMTYPE_WEAPON Or type = #ITEMTYPE_MASK Or ( type >= #ITEMTYPE_HELMET And type <= #ITEMTYPE_SHIELD )
    If *Item\Durability = 0
      ;broken items can not be used
      ProcedureReturn #False
    EndIf
  EndIf
  
  If Not *Item\Equipped
    
    If item = #OBJECT_FACKEL1 Or item = #OBJECT_FACKEL2
      ;torch
      If *Player\SkillsKnown[#SKILL_PAWS]
        message("MESSAGE_0803",#COLOR_RED)
        ProcedureReturn #False
      EndIf
      ; check number
      If *Item\Amount > 1
        If Not SplitItemStack(#True) ; reverse split
          message("MESSAGE_0945",#COLOR_RED)
          ;split failed -> abort
          ProcedureReturn #False
        EndIf
      EndIf
      If *Item\status > 0
        laby_screen()
        LabyPlaySound(#SOUND_FLAME)
        LabyDelay(Options\delay_animation)
        *Player\light + 3*3
        *Player\Inventory[slot]\status = *Player\Inventory[slot]\status - 1
        If *Player\Inventory[slot]\status < 1
          *Player\light + 4*4
          ProcedureReturn #False
        EndIf
        laby_screen()
        LabyDelay(Options\delay_animation*2)
      Else ;burnt torch -> do nothing
        ProcedureReturn #False
      EndIf
      
    ElseIf item = #OBJECT_LAMPE1  Or item = #OBJECT_LAMPE2
      ;lamp
      If *Player\SkillsKnown[#SKILL_PAWS]
        message("MESSAGE_0803",#COLOR_RED)
        ProcedureReturn #False
      EndIf
      ; check number
      If *Item\Amount > 1
        If Not SplitItemStack(#True) ; reverse split
          message("MESSAGE_0945",#COLOR_RED)
          ;split failed -> abort
          ProcedureReturn #False
        EndIf
      EndIf
      If *Item\status > 0
        laby_screen()
        LabyPlaySound(#SOUND_FLAME)
        LabyDelay(Options\delay_animation)
        *Player\light + 4*4
        *Item\status - 1
        If *Item\status < 1
          *Player\light - 4*4
          ProcedureReturn #False
        EndIf
        laby_screen()
        LabyDelay(Options\delay_animation*2)
      Else ;empty lamp ->do nothing
        ProcedureReturn #False
      EndIf
      
    ElseIf item = #OBJECT_CANDLE
      
      ;Candle
      If *Player\SkillsKnown[#SKILL_PAWS]
        message("MESSAGE_0803",#COLOR_RED)
        ProcedureReturn #False
      EndIf
      
      ; check number
      If *Item\Amount > 1
        If Not SplitItemStack(#True) ; reverse split
          message("MESSAGE_0945",#COLOR_RED)
          ;split failed -> abort
          ProcedureReturn #False
        EndIf
      EndIf
      
      ;Show the candle gettig lighted
      laby_screen()
      LabyPlaySound(#SOUND_FLAME)
      LabyDelay(Options\delay_animation)
      *Player\light + 2*2
      *Item\status - 1
      If *Item\status < 1
        *Player\light - 2*2
        RemoveInventoryItem(slot)
      EndIf
      laby_screen()
      LabyDelay(Options\delay_animation*2)
      
      
    ElseIf item(item)\type = #ITEMTYPE_BOOTS
      ;boots
      If *Player\SkillsKnown[#SKILL_VERUNSTALTET]
        message("MESSAGE_0872",#COLOR_RED)
        ProcedureReturn #False
      EndIf ;disfigured
      
      ; check number
      If *Item\Amount > 1
        If Not SplitItemStack(#True) ; reverse split
          message("MESSAGE_0945",#COLOR_RED)
          ;split failed -> abort
          ProcedureReturn #False
        EndIf
      EndIf
      ; remove aleady equipped item
      For i = 1 To *Player\MaxInventory 
        If Not *Player\Inventory[i]
          Continue
        EndIf
        
        If item(*Player\Inventory[i]\ItemID)\type = #ITEMTYPE_BOOTS And *Player\Inventory[i]\Equipped
          PlayerUnEquipItem(*Player, i)
          Break
        EndIf
      Next
      If item = #OBJECT_STIEFEL_DUNKEL
        *Player\zugweitegegenstand = *Player\zugweitegegenstand + 3
      ElseIf item = #OBJECT_SCHUHE1
        new_active_spell(#SPELL_WALK_ON_WATER,1,#ENDLESS,#OBJECT_SCHUHE1, *Player)
      ElseIf item = #OBJECT_SCHUHE3
        PlayerChangeResistance(*Player, #DAMAGE_TYPE_FIRE,  *Item\PowerLevel * 10)
      ElseIf item = #OBJECT_SCHUHE2
        PlayerChangeResistance(*Player, #DAMAGE_TYPE_ICE, *Item\PowerLevel * 10)
      EndIf
      
    ElseIf item(item)\type = #ITEMTYPE_HELMET
      ;helmet
      If *Player\SkillsKnown[#SKILL_VERUNSTALTET]
        message("MESSAGE_0872",#COLOR_RED)
        ProcedureReturn #False
      EndIf ;disfigured
      
      ; check number
      If *Item\Amount > 1
        If SplitItemStack(1) = 0 ; reverse split
          message("MESSAGE_0945",#COLOR_RED)
          ;split failed -> abort
          ProcedureReturn #False
        EndIf
      EndIf
      ; check, for aleady equipped item
      For i = 1 To *Player\MaxInventory 
        If Not *Player\Inventory[i]
          Continue
        EndIf
        
        If item(*Player\Inventory[i]\ItemID)\type = #ITEMTYPE_HELMET And *Player\Inventory[i]\Equipped
          PlayerUnEquipItem(*Player, i)
          Break
        EndIf
      Next
      
      *Item\Equipped = #True
      
      If item= #OBJECT_FEDERHUT
        *Player\bogentreffergegenstand = *Player\bogentreffergegenstand + 10
      ElseIf item = #OBJECT_GRUENERHELM
        *Player\lifepointgegenstand = *Player\lifepointgegenstand + 7
      ElseIf item = #OBJECT_ZAUBERERHUT
        *Player\managegenstand = *Player\managegenstand + 7
      ElseIf item = #OBJECT_KRONE1
        *Player\powergegenstand = *Player\powergegenstand + *Item\PowerLevel
      ElseIf item = #OBJECT_KRONE2
        *Player\staerkegegenstand = *Player\staerkegegenstand + *Item\PowerLevel
      ElseIf item = #OBJECT_HELM_WEISS
        *Player\managegenstand + 4
      ElseIf item = #OBJECT_ADVENTURER_HAT
        *Player\gluecksgegenstand + 1
        *Player\perceptiongegenstand + 1
      ElseIf item= #OBJECT_TARNKAPPE
        *Player\perceptiongegenstand - 3
        new_active_spell(#SPELL_INVISIBILITY,1,#ENDLESS,#OBJECT_TARNKAPPE, *Player)
        *Player\light - 2*2
      EndIf
      
    ElseIf item(item)\type = #ITEMTYPE_WEAPON
      ;Weapon
      If *Player\SkillsKnown[#SKILL_SCHWACHE_ARME] Or *Player\SkillsKnown[#SKILL_PAWS]
        message("MESSAGE_0873",#COLOR_RED)
        ProcedureReturn #False
      EndIf ;weak arms
      
      ; check number
      If *Item\Amount > 1
        If SplitItemStack(1) = 0 ; reverse split
          message("MESSAGE_0945",#COLOR_RED)
          ;split failed -> abort
          ProcedureReturn #False
        EndIf
      EndIf
      
      Protected waffe.b = 0
      Protected schild.b = 0
      Protected waffe2h.b = 0
      Protected waffe2.b = 0
      ; Haben wir schon eine Waffe in der Hand?
      For i = 1 To *Player\MaxInventory 
        If Not *Player\Inventory[i]
          Continue
        EndIf
        
        If item(*Player\Inventory[i]\ItemID)\type = #ITEMTYPE_WEAPON And *Player\Inventory[i]\Equipped
          If waffe = 0
            waffe = i
          Else
            waffe2 = i
          EndIf
          ; Haben wir schon eine 2H Waffe in der Hand?
          If Not *Player\SkillsKnown[#SKILL_MONKEY_GRIP] And item(*Player\Inventory[i]\ItemID)\attri4 = 2
            waffe2h = i
          EndIf
        EndIf
        If item(*Player\Inventory[i]\ItemID)\type = #ITEMTYPE_SHIELD And *Player\Inventory[i]\Equipped
          schild = i
        EndIf
      Next
      ; 2H weapons needs both hands free
      If item(*Item\ItemID)\attri4 = 2 And Not *Player\SkillsKnown[#SKILL_MONKEY_GRIP]
        If waffe > 0
          PlayerUnEquipItem(*Player,waffe)
        EndIf
        If waffe2 > 0
          PlayerUnEquipItem(*Player,waffe2)
        EndIf
        If schild > 0
          PlayerUnEquipItem(*Player,schild)
        EndIf
      Else ; we need one free hand
        If schild Or waffe2h Or waffe2 Or Not *Player\SkillsKnown[#SKILL_TWOHANDED_FIGHTING]
          If waffe > 0
            PlayerUnEquipItem(*Player,waffe)
          EndIf
        EndIf
      EndIf
      
      UpdateQuickbarSpells(*Player) ;for fighting styles
      
      ;Apply weapon enchantments
      If *Item\Enchantments & #ENCHANT_LIGHT
        *Player\light + 3*4
      EndIf
      
      If *Item\Enchantments & #ENCHANT_FLAMEAURA
        new_active_spell(#SPELL_FIREAURA, 2, #ENDLESS, item, *Player)
      EndIf
      
      If *Item\Enchantments & #ENCHANT_FROSTAURA
        new_active_spell(#SPELL_BREATH_OF_WINTER, 2, #ENDLESS, item, *Player)
      EndIf
      
      If *Item\Enchantments & #ENCHANT_VAMPYRIC
        new_active_spell(#SPELL_VAMPIRIC_AURA, 1, #ENDLESS, item, *Player)
      EndIf
      
      If *Item\Enchantments & #ENCHANT_TRUESTRIKE
        new_active_spell(#SPELL_TRUE_STRIKE, 1, #ENDLESS, item, *Player)
      EndIf
      

    ElseIf item(item)\type = #ITEMTYPE_BOW
      If *Player\SkillsKnown[#SKILL_PAWS]
         message("MESSAGE_0803",#COLOR_RED)
         ProcedureReturn #False
      EndIf
      If *Player\SkillsKnown[#SKILL_CLUMSY]
        message("MESSAGE_0874",#COLOR_RED)
        ProcedureReturn #False
      EndIf

      ; check number
      If *Item\Amount > 1
        If Not SplitItemStack(#True) ; reverse split
          message("MESSAGE_0945",#COLOR_RED)
          ;split failed -> abort
          ProcedureReturn #False
        EndIf
      EndIf
      ; remove aleady equipped item
      For i = 1 To *Player\MaxInventory 
        If Not *Player\Inventory[i]
          Continue
        EndIf
        
        If item(*Player\Inventory[i]\ItemID)\type = #ITEMTYPE_BOW And *Player\Inventory[i]\Equipped
          PlayerUnEquipItem(*Player,i)
          Break
        EndIf
      Next
      
      
    ElseIf item(item)\type = #ITEMTYPE_ARMOR
      ;cloak
      If *Player\SkillsKnown[#SKILL_VERUNSTALTET]
        message("MESSAGE_0872",#COLOR_RED)
        ProcedureReturn #False
      EndIf ;disfigured
      
      ; check number
      If *Item\Amount > 1
        If SplitItemStack(1) = 0 ; reverse split
          message("MESSAGE_0945",#COLOR_RED)
          ;split failed -> abort
          ProcedureReturn #False
        EndIf
      EndIf
      
      ; remove aleady equipped item
      For i = 1 To *Player\MaxInventory 
        If Not *Player\Inventory[i]
          Continue
        EndIf
        
        If item(*Player\Inventory[i]\ItemID)\type = #ITEMTYPE_ARMOR And *Player\Inventory[i]\Equipped
          PlayerUnEquipItem(*Player,i)
          Break
        EndIf
      Next
      Select item
       ;- ARMOR: Body Armour
        Case #OBJECT_UMHANG_VIOLETT ;ITEM_Robe_of_the_Sidhe
          *Player\powergegenstand + *Item\PowerLevel
        Case #OBJECT_UMHANG_BLAU ;ITEM_Robe_of_the_Mad_Magician
          *Player\lifepointgegenstand = *Player\lifepointgegenstand + 4
        Case #OBJECT_UMHANG2 ;ITEM_Robe_of_Shadows
          *Player\stealthgegenstand = *Player\stealthgegenstand + 2
        Case #OBJECT_UMHANG_ROT ;ITEM_Robe_of_Dragonscales
          *Player\staerkegegenstand + *Item\PowerLevel
        Case #OBJECT_UMHANG_GRAU ;ITEM_Robe_of_the_Fairies
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_MAGIC, 20)
        Case #OBJECT_UMHANG_HELLBLAU ;ITEM_Robe_of_Eternal_Frost
          new_active_spell(#SPELL_BREATH_OF_WINTER, 1, #ENDLESS, item, *Player)
        Case #OBJECT_ARCHMAGE_ROBE ;ITEM_Robe_of_the_Archmagi
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_MAGIC, 20)
          *Player\managegenstand + 10
        Case #OBJECT_RUESTUNG_ROT
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_FIRE, 30)
        Case #OBJECT_RUESTUNG_BLAU
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_ICE, 30)
        Case #OBJECT_RUESTUNG_GOLD
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_POISON, 50)
      EndSelect
      
    ElseIf item(item)\type = #ITEMTYPE_GLOVE
      ;gloves
      If *Player\SkillsKnown[#SKILL_VERUNSTALTET] Or *Player\SkillsKnown[#SKILL_PAWS]
        message("MESSAGE_0872",#COLOR_RED)
        ProcedureReturn #False
      EndIf ;disfigured
      
      ; check number
      If *Item\Amount > 1
        If Not SplitItemStack(#True) ; reverse split
          message("MESSAGE_0945",#COLOR_RED)
          ;split failed -> abort
          ProcedureReturn #False
        EndIf
      EndIf
      
      ; check, for aleady equipped item
      For i = 1 To *Player\MaxInventory 
        If Not *Player\Inventory[i]
          Continue
        EndIf
        
        If item(*Player\Inventory[i]\ItemID)\type = #ITEMTYPE_GLOVE And *Player\Inventory[i]\Equipped
          PlayerUnEquipItem(*Player,i)
          Break
        EndIf
      Next
      Select item 
        Case #OBJECT_HANDSCHUHE3
          *Player\staerkegegenstand + 2
        Case #OBJECT_GLOVES_OF_PICKPOCKET
          *Player\diebstahlgegenstand + 20
      EndSelect
      
    ElseIf item(item)\type = #ITEMTYPE_SHIELD
      ;shield
      If *Player\SkillsKnown[#SKILL_VERUNSTALTET]
        message("MESSAGE_0872",#COLOR_RED)
        ProcedureReturn #False
      EndIf ;disfigured
      
      ; check number
      If *Item\Amount > 1
        If Not SplitItemStack(#True) ; reverse split
          message("MESSAGE_0945",#COLOR_RED)
          ;split failed -> abort
          ProcedureReturn #False
        EndIf
      EndIf
      
      waffe.b = 0
      schild.b = 0
      waffe2h.b = 0
      waffe2.b = 0
      ; Haben wir schon eine Waffe in der Hand?
      For i = 1 To *Player\MaxInventory 
        If Not *Player\Inventory[i]
          Continue
        EndIf
        
        If item(*Player\Inventory[i]\ItemID)\type = #ITEMTYPE_WEAPON And *Player\Inventory[i]\Equipped
          If waffe = 0
            waffe = i
          Else
            waffe2 = i
          EndIf
          ; Haben wir schon eine 2H Waffe in der Hand?
          If Not *Player\SkillsKnown[#SKILL_MONKEY_GRIP] And item(*Player\Inventory[i]\ItemID)\attri4 = 2
            waffe2h = i
          EndIf
        EndIf
        If item(*Player\Inventory[i]\ItemID)\type = #ITEMTYPE_SHIELD And *Player\Inventory[i]\Equipped
          schild = i
        EndIf
      Next
      ;clear the shield-hand
      If schild > 0
        PlayerUnEquipItem(*Player,schild)
      EndIf
      If waffe2 > 0
        PlayerUnEquipItem(*Player,waffe2)
      EndIf
      If waffe2h > 0
        PlayerUnEquipItem(*Player,waffe2h)
      EndIf
      
      UpdateQuickbarSpells(*Player) ;for fighting styles

      
      ;Apply magic enchantment
      Select item
        Case #OBJECT_SCHILD_ROTBLAU
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_FIRE, 15)
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_ICE, 15)
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_LIGHTNING, 15)
        Case #OBJECT_SCHILD_GOLDROT
          new_active_spell(#SPELL_WARD_AGAINST_MISSILES, 6, #ENDLESS, #OBJECT_SCHILD_GOLDROT, *Player)
        Case #OBJECT_SCHILD_LOEWE_BLAUWEISS
          *Player\gluecksgegenstand + 2
      EndSelect
      
    ElseIf item(item)\type = #ITEMTYPE_RING
      ;ring
      If *Player\SkillsKnown[#SKILL_PAWS] Or *Player\SkillsKnown[#SKILL_NO_RINGS]
        message("MESSAGE_0805",#COLOR_RED)
        ProcedureReturn #False
      EndIf
      
      ; check number
      If *Item\Amount > 1
        If Not SplitItemStack(#True) ; reverse split
          message("MESSAGE_0945",#COLOR_RED)
          ;split failed -> abort
          ProcedureReturn #False
        EndIf
      EndIf
      
      ; remove aleady equipped item
      If Not *Player\SkillsKnown[#SKILL_RINGMEISTERUNG]
        For i = 1 To *Player\MaxInventory 
          If Not *Player\Inventory[i]
            Continue
          EndIf
          
          If item(*Player\Inventory[i]\ItemID)\type = #ITEMTYPE_RING And *Player\Inventory[i]\Equipped
            PlayerUnEquipItem(*Player,i)
            Break
          EndIf
        Next
      EndIf
      Select item
        Case #OBJECT_RING1
          *Player\managegenstand = *Player\managegenstand + 4
        Case #OBJECT_RING_BLAU
          *Player\powergegenstand = *Player\powergegenstand +*Item\PowerLevel
        Case #OBJECT_RING_ROT
          *Player\perceptiongegenstand = *Player\perceptiongegenstand +*Item\PowerLevel
        Case #OBJECT_RING_GRUEN
          *Player\damagegegenstand = *Player\damagegegenstand +*Item\PowerLevel
        Case #OBJECT_TOTENKOPFRING
          *Player\staerkegegenstand = *Player\staerkegegenstand +*Item\PowerLevel
        Case #OBJECT_RING_KLEIN1
          *Player\stealthgegenstand = *Player\stealthgegenstand +*Item\PowerLevel
        Case #OBJECT_RING_KLEIN2
          *Player\bogentreffergegenstand = *Player\bogentreffergegenstand +*Item\PowerLevel
        Case #OBJECT_RING_KLEIN3
          *Player\bogenschadengegenstand = *Player\bogenschadengegenstand +*Item\PowerLevel
        Case #OBJECT_RING_KLEIN4
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_MAGIC, *Item\PowerLevel * 10)
      EndSelect
      
    ElseIf item(item)\type = #ITEMTYPE_NECKLACE
      ;amulet
      If *Player\SkillsKnown[#SKILL_NO_AMULETS]
        message("MESSAGE_0804",#COLOR_RED)
        ProcedureReturn #False
      EndIf
      ; check number
      If *Item\Amount > 1
        If Not SplitItemStack(#True) ; reverse split
          message("MESSAGE_0945",#COLOR_RED)
          ;split failed -> abort
          ProcedureReturn #False
        EndIf
      EndIf
      ; check, for aleady equipped item
      For i = 1 To *Player\MaxInventory 
        If Not *Player\Inventory[i]
          Continue
        EndIf
        
        If item(*Player\Inventory[i]\ItemID)\type = #ITEMTYPE_NECKLACE And *Player\Inventory[i]\Equipped
          PlayerUnEquipItem(*Player,i)
          Break
        EndIf
      Next
      Select item
        Case #OBJECT_AMULETT2
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_LIGHTNING, *Item\PowerLevel * 10)
        Case #OBJECT_AMULETT4
          *Player\powergegenstand = *Player\powergegenstand +*Item\PowerLevel
        Case #OBJECT_AMULETT1_BLAU
          new_active_spell(#SPELL_LUCK_SPELL,*Player\Inventory[slot]\PowerLevel,#ENDLESS,#OBJECT_AMULETT1_BLAU, *Player)
        Case #OBJECT_AMULETT1_GELB
          new_active_spell(#SPELL_HELPFUL_WINDS,*Player\Inventory[slot]\PowerLevel,#ENDLESS,#OBJECT_AMULETT1_GELB, *Player)
        Case #OBJECT_TALISMAN_OF_THE_SUN
          new_active_spell(#SPELL_SOUL_OF_FIRE, 1, #ENDLESS, #OBJECT_TALISMAN_OF_THE_SUN, *Player)
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_ICE, -25)
      EndSelect
      
    ElseIf item(item)\type = #ITEMTYPE_MASK
      ;mask
      If *Player\SkillsKnown[#SKILL_VERUNSTALTET]
        message("MESSAGE_0872",#COLOR_RED)
        ProcedureReturn #False
      EndIf ;disfigured
      
      ; check number
      If *Player\Inventory[slot]\Amount > 1
        If Not SplitItemStack(#True) ; reverse split
          message("MESSAGE_0945",#COLOR_RED)
          ;split failed -> abort
          ProcedureReturn #False
        EndIf
      EndIf
      
      ; check, for aleady equipped item
      For i = 1 To *Player\MaxInventory 
        If Not *Player\Inventory[i]
          Continue
        EndIf
        
        If item(*Player\Inventory[i]\ItemID)\type = #ITEMTYPE_MASK And *Player\Inventory[i]\Equipped
          PlayerUnEquipItem(*Player,i)
          Break
        EndIf
      Next

      Select item
        Case #OBJECT_MASK_VISION
          new_active_spell(#SPELL_VIEW_INVISIBLE,1,#ENDLESS,#OBJECT_MASK_VISION, *Player)
        Case #OBJECT_MASK_PURIFY
          PlayerChangeResistance(*Player, #DAMAGE_TYPE_POISON, 30)
        Case #OBJECT_MASK_PERCEPTION
          *Player\perceptiongegenstand = *Player\perceptiongegenstand + *Item\PowerLevel
      EndSelect

    ElseIf item(item)\type = #ITEMTYPE_BELT
      ;girdle
      If *Player\SkillsKnown[#SKILL_VERUNSTALTET]
        message("MESSAGE_0872",#COLOR_RED)
        ProcedureReturn #False
      EndIf ;disfigured
      
      ; check number
      If *Player\Inventory[slot]\Amount > 1
        If Not SplitItemStack(#True) ; reverse split
          message("MESSAGE_0945",#COLOR_RED)
          ;split failed -> abort
          ProcedureReturn #False
        EndIf
      EndIf
      
      ; check, for aleady equipped item
      For i = 1 To *Player\MaxInventory 
        If Not *Player\Inventory[i]
          Continue
        EndIf
        
        If item(*Player\Inventory[i]\ItemID)\type = #ITEMTYPE_BELT And *Player\Inventory[i]\Equipped
          PlayerUnEquipItem(*Player,i)
          Break
        EndIf
      Next
      Select item
        Case #OBJECT_GUERTEL_DUNKEL
          *Player\stealthgegenstand = *Player\stealthgegenstand + 10
        Case #OBJECT_GUERTEL
          *Player\staerkegegenstand = *Player\staerkegegenstand + *Item\PowerLevel
      EndSelect

    ElseIf item(item)\type = #ITEMTYPE_AMMUNITION
      ; check, for aleady equipped item
      For i = 1 To *Player\MaxInventory 
        If Not *Player\Inventory[i]
          Continue
        EndIf
        
        If item(*Player\Inventory[i]\ItemID)\type = #ITEMTYPE_AMMUNITION And *Player\Inventory[i]\Equipped
          PlayerUnEquipItem(*Player,i)
        EndIf
      Next
      If *Player\SkillsKnown[#SKILL_CLUMSY]
        ProcedureReturn #False
      Else
        *Item\Equipped = #True
        ProcedureReturn #True
      EndIf
      

      
    ElseIf item = #OBJECT_BESEN
      ;flying broom
      If Not *Player\SkillsKnown[#SKILL_HEXEREI]
        ;only usable by witches
        message("MESSAGE_0864",#COLOR_RED)
        ProcedureReturn #False
      EndIf
      
      ; check number
      If *Item\Amount > 1
        If Not SplitItemStack(#True) ; reverse split
          message("MESSAGE_0945",#COLOR_RED)
          ;split failed -> abort
          ProcedureReturn #False
        EndIf
      EndIf
      
      ; check, for aleady equipped item
      For i = 1 To *Player\MaxInventory 
        If Not *Player\Inventory[i]
          Continue
        EndIf
        
        If *Player\Inventory[i]\ItemID = #OBJECT_BESEN And *Player\Inventory[i]\Equipped
          PlayerUnEquipItem(*Player,i)
          Break
        EndIf
      Next
      new_active_spell(#SPELL_FLY,1,#ENDLESS,#OBJECT_BESEN, *Player)
      
      ;Book of Sorcery
    ElseIf item = #OBJECT_BOOK_OF_SORCERY
      
      ;Not usable by no magic people
      If *Player\SkillsKnown[#SKILL_NO_MAGIC]
        ProcedureReturn #False
      EndIf
      
      ; check number
      If *Item\Amount > 1
        If Not SplitItemStack(#True) ; reverse split
          message("MESSAGE_0945",#COLOR_RED)
          ;split failed -> abort
          ProcedureReturn #False
        EndIf
      EndIf
      
      ; check, for aleady equipped item
      For i = 1 To *Player\MaxInventory 
        If Not *Player\Inventory[i]
          Continue
        EndIf
        
        If *Player\Inventory[i]\ItemID = #OBJECT_BOOK_OF_SORCERY And *Player\Inventory[i]\Equipped
          PlayerUnEquipItem(*Player,i)
          Break
        EndIf
      Next
      
      ;+1 Spell Power bonus
      *Player\powergegenstand + 1 
    EndIf
    
    LabyDelay(Options\delay_animation)
    *Player\EndTurn = #True
    *Item\Equipped = #True
  EndIf

  ;generic duration effect items
  If *Item\Equipped = #True And item(item)\qualitaet = #QUALITY_DURATION
    If *Player\SkillsKnown[#SKILL_VAMPIRISM] And item(item)\attri2 = #SPELL_REGENERATION
      message("MESSAGE_0127", #COLOR_RED)
    Else
      If item(item)\attri1 > 0 ;limited duration
        new_active_spell(item(item)\attri2,*Item\PowerLevel,*Item\status,item, *Player)
      Else ;endless duration
        new_active_spell(item(item)\attri2,*Item\PowerLevel,#ENDLESS,item, *Player)
      EndIf
    EndIf
  EndIf

  GenerateEffectList(*Player)
  ProcedureReturn #True
  
EndProcedure


; --------------------------------------------------------------------------------------------
Procedure PlayerUnOrEquipItem(*Player.character_data, slot.w)
  
  If Not *Player\Inventory[slot]\Equipped
    PlayerEquipItem(*Player,slot)
  Else
    PlayerUnEquipItem(*Player,slot)
  EndIf
  
EndProcedure


; --------------------------------------------------------------------------------------------
Procedure Destroy_Boulder(x.w, y.w, *Level.World)
  
  ; Stein
  If GetTileForeground(x,y,*Level) = #FIELD_ROCK
    LabyPlaySound(#SOUND_EARTH)
    If Not GetTileItem(x, y, *Level)
      TileSetItem(x, y, *Level, SpawnItem(get_chance(#CHANCE_BOULDER)))
    EndIf
    ClearTile(x, y, *Level)
  EndIf
  LabyDelay(Options\delay_animation)
  
EndProcedure


; --------------------------------------------------------------------------------------------
Procedure Destroy_Iceblock(x.w, y.w, *Level.World)
  
  If GetTileForeground(x,y,*Level) = #FIELD_ICE
    
    ;50% chance to leave water behind
    If Not TileIsWater(x.w, y.w, *Level.World) And get_chance(#CHANCE_COINTOSS)
      SetTile(x, y, *Level, 0, #FIELD_TRICKLE)
    Else
      SetTile(x, y, *Level, 0, 0)
    EndIf
    
    If IsOnScreen(x, y, *CurrentPlayer)
      los_matrix(-1,-1) ;clear los chache
      LabyPlaySound(#SOUND_GLASS)
      LabyDelay(Options\delay_animation)
    EndIf
  EndIf
  
EndProcedure


; --------------------------------------------------------------------------------------------
Procedure Dig_Treasure(x.w,y.w, *Level.World)
  
  If GetTileForeground(x,y,*Level) = #FIELD_HIDDEN_TREASURE2 Or GetTileForeground(x, y, *Level) = #FIELD_UNMARKED_GRAVE
    LabyPlaySound(#SOUND_EARTH)
    
    Protected item.w = GetTileStat2(x, y, *Level)
    Protected container.w = GetTileStat1(x, y, *Level)

    LOG_VERBOSE("dig:item:"+Str(item)+" = "+item(item)\hash)
    LOG_VERBOSE("dig:box:"+Str(container)+" = "+GetString(fields(#FIELD_GAMBLER)\hash + "_name" ))

    SetTile(x, y, *Level, *Level\FloorType, container, item)

    ScoreEvent(*CurrentPlayer, #SCORE_DIG_TREASURE)
    message("MESSAGE_0248",#COLOR_YELLOW)
    LabyDelay(Options\delay_animation)
  EndIf
  
EndProcedure


; --------------------------------------------------------------------------------------------
Procedure ActivateItem(*Player.character_data, ItemSlot.w, ActivateSecondary.b)
  Shared feld, spell_x, spell_y, xPos, yPos
  
  Protected *Item.item_type = *Player\Inventory[ItemSlot]
  Protected ItemID.w
  Protected *Level.World = PlayerGetInLevel(*Player)
  Protected i.w
  
  ;No item in this slot?
  If Not *Item
    ProcedureReturn
  EndIf
  
  ;make life easier
  ItemID = *Player\Inventory[ItemSlot]\ItemID
  feld = ItemSlot
  
  ;Activate the secondary attribute of the item?
  If ActivateSecondary
    
      ;Dimension gate: Teleport to anchor point
      If *Item\ItemID = #OBJECT_TUTANKHAMUM And Not *Player\SkillsKnown[#SKILL_NO_MAGIC_ITEMS]
        PlayerCastSpell(*Player, #SPELL_CREATE_ANCHOR, #True)
        laby_screen()
        *Player\EndTurn = #True
      EndIf

      Select item(*Item\ItemID)\type
          
        ;Mushroom: brew potion
        Case #ITEMTYPE_MUSHROOM
          *Player\EndTurn = #True
          alchemie(ItemSlot)
          
        ;Gem: Enchant weapon or Ammo
        Case #ITEMTYPE_EMERALD
          *Player\EndTurn = #True
          EnchantWeapon(*Player\SkillsKnown[#SKILL_SCHMIEDEKUNST], *Player\SkillsKnown[#SKILL_PFEILMACHER]) 
          
        ;Potion: Mix with another potion
        Case #ITEMTYPE_POTION        
          ;If *Player\SkillsKnown[#SKILL_ALCHEMIE]  ; mix potions
            MixPotion(ItemSlot)
          ;EndIf
          
        ;Scroll: Learn spell
        Case #ITEMTYPE_SCROLL
            ;Illiterate?
            If *Player\SkillsKnown[#SKILL_ILLITERATE]
              message("MESSAGE_0015",#COLOR_RED)
              ProcedureReturn
            EndIf
            
            If *Player\SkillsKnown[#SKILL_SCROLLORE]
              If spells(*Item\status)\level <= *Player\circle
                Protected can_learn.b = #True
                For i = 1 To #NR_OF_SPELLS
                  If *Player\SpellsKnown[i] & #L_MASQ = #L_SCROLL And
                    spells(i)\level = spells(*Item\status)\level
                    can_learn = #False
                    Break
                  EndIf
                Next
                If can_learn
                  ;reduced base chance: 20% instead of 50% (deactivated with grow reduction to 1%)
                  *Player\SpellsKnown[*Item\status] = (*Player\SpellsKnown[*Item\status] - 0 ) | #L_SCROLL
                  RemoveInventoryItem(feld)
                  message("MESSAGE_0483",#COLOR_PURPLE)
                  LabyPlaySound(#SOUND_PAGEFLIP2)
                Else
                  message("MESSAGE_0482",#COLOR_BLUE)
                EndIf
              EndIf
            EndIf
            
          ;Weapon: Throw
          Case #ITEMTYPE_WEAPON,#ITEMTYPE_AMMUNITION
            If (Not *Player\SkillsKnown[#SKILL_CLUMSY]) And Throwable(*Item)
              throw(ItemSlot)
            EndIf  
              
          ;Brew alcohol
          Case #ITEMTYPE_FOOD        
            If *Player\SkillsKnown[#SKILL_DRUNKEN_MASTER]
              BrewAlcohol(ItemSlot)
            EndIf
            
            
        EndSelect
        
    ProcedureReturn
  EndIf
  
  ;Sort by ITEMTYPE
  Select item(ItemID)\type
      
      ;Boots
    Case #ITEMTYPE_BOOTS
      PlayerUnOrEquipItem(*Player, feld)
      
      ;Helmet
    Case #ITEMTYPE_HELMET
      PlayerUnOrEquipItem(*Player, feld)
      
      ;Weapon
    Case #ITEMTYPE_WEAPON
      PlayerUnOrEquipItem(*Player, feld)
      
      ;Ammunition
    Case #ITEMTYPE_AMMUNITION
      If *Item\Equipped = 0
        If *Player\SkillsKnown[#SKILL_CLUMSY]
          message("MESSAGE_0874",#COLOR_RED)
        Else
          ;Already equipped an ammunition?
          For i = 1 To *Player\MaxInventory 
            If Not *Player\Inventory[i]
              Continue
            EndIf
            
            If item(*Player\Inventory[i]\ItemID)\type = #ITEMTYPE_AMMUNITION And *Player\Inventory[i]\Equipped
              *Player\Inventory[i]\Equipped = #False
              Break
            EndIf
          Next
          *Item\Equipped = #True
          LabyDelay(Options\delay_animation)
        EndIf
      Else
        *Item\Equipped = #False
        LabyDelay(Options\delay_animation)
      EndIf
      GenerateEffectList(*Player)

      ;Bow
    Case #ITEMTYPE_BOW
      PlayerUnOrEquipItem(*Player, feld)
      
      ;Armor
    Case #ITEMTYPE_ARMOR
      PlayerUnOrEquipItem(*Player, feld)
      
      ;Glove
    Case #ITEMTYPE_GLOVE
      PlayerUnOrEquipItem(*Player, feld)
      
      ;Shield
    Case #ITEMTYPE_SHIELD
      PlayerUnOrEquipItem(*Player, feld)
      
      ;Magic Staff
    Case #ITEMTYPE_BASTON
      Protected brechfaktor.w
      If *Item\PowerLevel = 1
        brechfaktor = 20
      EndIf
      If *Item\PowerLevel = 2
        brechfaktor = 10
      EndIf
      If *Item\PowerLevel = 3
        brechfaktor = 5
      EndIf
      
      If *Player\SkillsKnown[#SKILL_NO_MAGIC_ITEMS]
        message("MESSAGE_0801",#COLOR_RED)
        ProcedureReturn
      EndIf
      Protected factor = 3
      If *Player\SkillsKnown[#SKILL_THAUMATURGIE]
        factor = 5
      EndIf
      
      laby_screen()
      
      ;Cast the spell in the staff
      If PlayerCastSpell(*Player, item(ItemID)\attri1, 5 + *Item\PowerLevel*factor)
        If get_chance(#CHANCE_PERCENT) <= brechfaktor
          RemoveInventoryItem(feld)
          message("MESSAGE_0034",#COLOR_RED)
          LabyDelay(Options\delay_animation)
          LabyPlaySound(#SOUND_CRACK)
        EndIf  
      EndIf
      
      LabyDelay(Options\delay_animation)
      
    ;Magic potion
    Case #ITEMTYPE_POTION
      *Player\EndTurn = #True
      If (item(ItemID)\attri1 = #SPELL_WEAK_POISON Or item(ItemID)\attri1 = #SPELL_STRONG_POISON) And *Player\SkillsKnown[#SKILL_GIFTKENNTNIS]
        If PoisonWeapon()
          RemoveInventoryItem(feld)
        EndIf
      Else
        If *Player\SkillsKnown[#SKILL_NO_CONSUMPTION]
          message("MESSAGE_0802",#COLOR_RED)
          ProcedureReturn 0
        EndIf
        
        ;Gulp!
        LabyPlaySound(#SOUND_GULP)
        
        ;Hydrate a little
        DoPlayerDrink(*Player, 10 )
        
        ;Apply potion effect
        If Not item(ItemID)\attri1
          message("MESSAGE_0038",#COLOR_GREEN)
        Else
          If item(ItemID)\attri1 = #SPELL_CURE_POISON
            *Player\poison = 0
          EndIf
          PlayerCastSpell(*Player, item(ItemID)\attri1, 20, #True)
        EndIf          
        
        ;Remove potion from inventory
        RemoveInventoryItem(feld)
      EndIf
  
      ; Gem
    Case #ITEMTYPE_EMERALD
      If *Player\SkillsKnown[#SKILL_THAUMATURGIE]
        CraftWand(feld)
      Else
        message("MESSAGE_0328",#COLOR_RED)
      EndIf

      ;Mushroom
    Case #ITEMTYPE_MUSHROOM
      If Not *Player\SkillsKnown[#SKILL_NO_CONSUMPTION] And Not *Player\SkillsKnown[#SKILL_VAMPIRISM]
        
        ;Munch!
        LabyPlaySound(#SOUND_BITE)
        DoPlayerEat(*Player, 10)
        
        ;Apply any effect
        If item(ItemID)\attri1
          PlayerCastSpell(*Player, item(ItemID)\attri1, #True, #True)
        Else
          message("MESSAGE_0038",#COLOR_GREEN)          ;no effect
        EndIf
        
        *Player\EndTurn = #True
        RemoveInventoryItem(feld)
      EndIf    
      
    ; Ring
    Case #ITEMTYPE_RING
      If Not *Player\SkillsKnown[#SKILL_NO_RINGS]
        PlayerUnOrEquipItem(*Player, feld)
      EndIf
      
      
      ;Amulet
    Case #ITEMTYPE_NECKLACE
      If Not *Player\SkillsKnown[#SKILL_NO_AMULETS]
        PlayerUnOrEquipItem(*Player, feld)
      EndIf
      
      ;Maske
    Case #ITEMTYPE_MASK
      PlayerUnOrEquipItem(*Player, feld)
      
      ;Belt
    Case #ITEMTYPE_BELT
      PlayerUnOrEquipItem(*Player, feld)
      
      ;Food
    Case #ITEMTYPE_FOOD
      If Not *Player\SkillsKnown[#SKILL_VAMPIRISM] ;vapms don't need food, but also should not get drinks indirectly
        If ItemID = #OBJECT_HUMAN_MEAT And Not *Player\SkillsKnown[#SKILL_CANNIBAL]
          message("MESSAGE_0770",#COLOR_BLUE)
        
          ;No meat for veggies
        ElseIf item(ItemID)\attri3 And *Player\SkillsKnown[#SKILL_VEGETARIAN]
          message("MESSAGE_1030",#COLOR_BLUE)
        Else
        
          ;Vegetarians double the value of Tofu
          If *Player\SkillsKnown[#SKILL_VEGETARIAN] And ItemID = #OBJECT_TOFU
            DoPlayerEat( *Player, item(ItemID)\attri1 * 2 )
          Else
            DoPlayerEat( *Player, item(ItemID)\attri1 )
          EndIf
        
          DoPlayerDrink( *Player, item(ItemID)\attri2 )
        
          LabyPlaySound(#SOUND_BITE)
          RemoveInventoryItem(feld)
          *Player\EndTurn = #True
          LabyDelay(Options\delay_animation)
        EndIf
      EndIf
      
      ;Alcohol
    Case #ITEMTYPE_ALCOHOLIC
      DoPlayerDrink( *Player, item(ItemID)\attri2 )
      
      ; Drunk?
      *Player\betrunken + myRand(#RNG_MONSTER_DAMAGE, item(ItemID)\attri1 / 2) + item(ItemID)\attri1 / 2
      
      ;Drunken master?
      If *Player\SkillsKnown[#SKILL_DRUNKEN_MASTER]
        HealPlayer(*Player, get_chance(#CHANCE_HERBHEAL))
        message("MESSAGE_0039", #COLOR_GREEN)
        LabyPlaySound(#SOUND_SUCCESS)
      EndIf
      
      LabyPlaySound(#SOUND_GULP)
      RemoveInventoryItem(feld)
      *Player\EndTurn = #True
      LabyDelay(Options\delay_animation)
      
      ;Light source
    Case #ITEMTYPE_LIGHT  
      If Not *Player\SkillsKnown[#SKILL_PAWS]
        PlayerUnOrEquipItem(*Player, feld)
      EndIf
      
      ;Book
    Case #ITEMTYPE_READING_BOOK
      If *Player\SkillsKnown[#SKILL_ILLITERATE]
        message("MESSAGE_0015", #COLOR_RED)
      Else
        read_book(item(ItemID)\attri1)
        *Player\Inventory[feld]\Identified = #True
      EndIf
      
    Default
      
      ;Sort by ItemID
      Select ItemID
          
          ;Consumables
        Case #OBJECT_KRAEUTER, #OBJECT_HORN, #OBJECT_CRYSOLIT
          Protected amount.b
          
          ;Healing herb
          If ItemID = #OBJECT_KRAEUTER
            If *Player\SkillsKnown[#SKILL_NO_CONSUMPTION]
              message("MESSAGE_0802",#COLOR_RED)
              ProcedureReturn
            EndIf
            
            ;Not for vampires!
            If *Player\SkillsKnown[#SKILL_VAMPIRISM]
              message("MESSAGE_0987", #COLOR_RED)
              ProcedureReturn
            EndIf
            
            amount = get_chance(#CHANCE_HERBHEAL)
            
            ;First Aid skill doubles the effect of Healing Herbs
            If *Player\SkillsKnown[#SKILL_HEILKUNDE]
              amount * 2
            EndIf
            
            HealPlayer(*Player, amount)
            
            message("MESSAGE_0039", #COLOR_GREEN)
          EndIf
          
          ;Unicorn Horn
          If ItemID = #OBJECT_HORN
            amount = myRand(#RNG_PLAYER_DAMAGE,15)+5
            HealPlayer(*Player, amount)
            *Player\poison = 0
            message("MESSAGE_0039",#COLOR_BLUE)
          EndIf
          
          ;Crysolite
          If ItemID = #OBJECT_CRYSOLIT
            If *Player\SkillsKnown[#SKILL_NO_CONSUMPTION]
              message("MESSAGE_0802",#COLOR_RED)
              ProcedureReturn
            EndIf
            
            amount = get_chance(#CHANCE_CRYSOLITE)
            
            ;Leyline Contacts doubles effect of Crysolites
            If *Player\SkillsKnown[#SKILL_SORCERY]
              amount * 2
            EndIf
            
            *Player\mana = *Player\mana + amount
            message("MESSAGE_0043", #COLOR_BLUE)
            
            ;Limit to max mana
            If *Player\mana > PlayerGetMaxMana(*Player) Or #DEBUG_SWITCH_POWERMAGE
              *Player\mana = PlayerGetMaxMana(*Player)
            EndIf

            UpdateQuickbarSpells(*Player) ;grey or not
          EndIf
          
          LabyPlaySound(#SOUND_SUCCESS)
          *Player\EndTurn = #True
          RemoveInventoryItem(feld)  
          
          ;Waterskin
        Case #OBJECT_WASSERSCHLAUCH
          If *Item\status > 0 And *Player\Durst > 0
            *Item\status = *Item\status - 1
            Protected watervalue.w = item(ItemID)\attri2
            DoPlayerDrink(*Player, watervalue )
            LabyPlaySound(#SOUND_GULP)
            LabyDelay(Options\delay_animation)
            *Player\EndTurn = #True
          EndIf
          
          
          ;Blood
        Case #OBJECT_BLOOD
          ;Cannibals regain some hydration
          If *Player\SkillsKnown[#SKILL_CANNIBAL]
            DoPlayerDrink( *Player, item(ItemID)\attri1 )
            LabyPlaySound(#SOUND_GULP)
            RemoveInventoryItem(feld)
            LabyDelay(Options\delay_animation)
            *Player\EndTurn = #True
            
            ;Vampire also heals life
          ElseIf *Player\SkillsKnown[#SKILL_VAMPIRISM]            
            HealPlayer(*Player, 9 + get_chance(#CHANCE_HERBHEAL))
            DoPlayerDrink( *Player, item(ItemID)\attri1, #True )
            RemoveInventoryItem(feld)
            LabyPlaySound(#SOUND_GULP)
            message("MESSAGE_0039",#COLOR_GREEN)          
            *Player\EndTurn = #True
            
            ;Cannot use this!
          Else
            message("MESSAGE_0770",#COLOR_BLUE)
          EndIf
          
          
          ;Scroll
        Case #OBJECT_SCHRIFTROLLE        
          ;No magic items?
          If *Player\SkillsKnown[#SKILL_NO_MAGIC_ITEMS]
            message("MESSAGE_0801",#COLOR_RED)
            ProcedureReturn
          EndIf
          
          ;Illiterate?
          If *Player\SkillsKnown[#SKILL_ILLITERATE]
            message("MESSAGE_0015",#COLOR_RED)
            ProcedureReturn
          EndIf
          
          ;Cast the spell inside the scroll
          laby_screen()
          LabyDelay(Options\delay_animation)
          Protected power.w = Max( -(*Item\PowerLevel & 255), PlayerGetSpellPower(*Player, *Item\status) )
          If PlayerCastSpell(*Player, *Item\status, power)
            ;mark scroll type as known
            *Player\SpellsKnown[*Item\status] = *Player\SpellsKnown[*Item\status] | #L_SCROLLNAME 
            ;Identify similar scrolls
            For i = 1 To *Player\MaxInventory 
              If Not *Player\Inventory[i]
                Continue
              EndIf
              If item(*Player\Inventory[i]\ItemID)\type = #ITEMTYPE_SCROLL And *Player\Inventory[i]\Status = *Item\Status
                *Player\Inventory[i]\Identified = #True
              EndIf
            Next
            RemoveInventoryItem(feld)
          EndIf
          
          ;Silver+Golden Key
        Case #OBJECT_GOLDENER_SCHLUESSEL,#OBJECT_SILBERNER_SCHLUESSEL
          
          If Not *Player\SkillsKnown[#SKILL_PAWS]
            If select_field(#LOS_IMPASSABLE_TILE, 1, #SELECT_LOCK)
              
              *Player\EndTurn = #True
              
              ;Position of chest or door
              Protected stat1.w = GetTileStat1(xPos, yPos, *Level)
              Protected stat2.w = GetTileStat2(xPos, yPos, *Level)
              Protected success.w = #False
              
              Select GetTileForeground(xPos, yPos, *Level)
                Case #FIELD_DOOR2 
                  ; reinforced?
                  If stat1 = 1
                    message("MESSAGE_0524",#COLOR_WHITE)
                  Else
                    GetTile(xPos, yPos, *Level)\Foreground = #FIELD_OPEN_DOOR
                    los_matrix(-1,-1) ;clear los chache
                    success = #True
                    ScoreEvent(*Player, #SCORE_UNLOCK_DOOR)
                  EndIf
                    
                Case #FIELD_GREENCHEST1
                  If ItemID = #OBJECT_GOLDENER_SCHLUESSEL Or *Player\SkillsKnown[#SKILL_SCHLOESSER_OEFFNEN]
                    SetTile( xPos, yPos, *Level, 0, #FIELD_GREENCHEST2, stat1, stat2 )
                    success = #True
                    ScoreEvent(*Player, #SCORE_UNLOCK_CHEST)
                  Else
                    message("MESSAGE_0978",#COLOR_RED)
                  EndIf
                    
                Case #FIELD_BLUECHEST1
                  SetTile( xPos, yPos, *Level, 0, #FIELD_BLUECHEST2, stat1, stat2 )
                  success = #True
                  ScoreEvent(*Player, #SCORE_UNLOCK_CHEST)
              EndSelect
              
              If success
                LabyPlaySound(#SOUND_KEY)     
                RemoveInventoryItem(feld)
              EndIf
              
            Else ; blocked
              message("MESSAGE_0255",#COLOR_WHITE) 
            EndIf
              
            laby_screen()
          EndIf
          
          
          ;Head of the medusa
        Case #OBJECT_MEDUSAHAUPT
          If Not *Player\SkillsKnown[#SKILL_NO_MAGIC_ITEMS]
            If PlayerCastSpell(*Player, #SPELL_PETRIFY, #True)
              *Player\EndTurn = #True
              If get_chance(#CHANCE_BREAKITEM) <= 10
                message("MESSAGE_0033",#COLOR_RED)
                RemoveInventoryItem(feld)
              EndIf
            EndIf
          EndIf
          
          ;Ghost in a bottle (random summon)
        Case #OBJECT_ALPTRAEUME
          If Not *Player\SkillsKnown[#SKILL_NO_MAGIC_ITEMS]
            If PlayerCastSpell(*Player,*Item\status , *Item\PowerLevel )
              *Player\EndTurn = #True
              RemoveInventoryItem(feld)
            EndIf
          EndIf
          
          ;Genie in a bottle
        Case #OBJECT_WUNDERLAMPE
          If Not *Player\SkillsKnown[#SKILL_NO_MAGIC_ITEMS]
            If PlayerCastSpell(*Player, #SPELL_SUMMON_DJINNI, #True)
              RemoveInventoryItem(feld)
              *Player\EndTurn = #True
            EndIf
          EndIf
          
          ;Music Box (random bard song)
        Case #OBJECT_MUSIC_BOX
          If Not *Player\SkillsKnown[#SKILL_NO_MAGIC_ITEMS]
            If PlayerCastSpell(*Player,*Item\status , 1 )
              PlayerHasEnchantment(*Player, *Item\status, *Item\PowerLevel) ;set duration
              *Player\EndTurn = #True
              RemoveInventoryItem(feld)
            EndIf
          EndIf

          ;Map
          ;TODO: Unused!
        Case #OBJECT_KARTE
          If *Player\SkillsKnown[#SKILL_KARTOGRAPHIE]
            If PlayerGetVision(*Player) < 45
              message("MESSAGE_0946",#COLOR_WHITE)
            Else
              DisplayAutomap(2)
              If *Level\DungeonLevel > 11 And get_chance(#CHANCE_PERCENT) <= 10
                RemoveInventoryItem(feld)
                message("MESSAGE_0251",#COLOR_RED)
              EndIf
            EndIf
          EndIf
          ProcedureReturn
          
          
          ;Mirror or Crystal Ball
        Case #OBJECT_SPIEGEL, #OBJECT_KRISTALLKUGEL
          
          If *Player\SkillsKnown[#SKILL_NO_MAGIC_ITEMS]
            message("MESSAGE_0801",#COLOR_RED)
            ProcedureReturn
          EndIf
          
          If PlayerGetVision(*Player) < 45
            message("MESSAGE_0946",#COLOR_WHITE)
          Else
            If *Item\status > 0
              If PlayerCastSpell(*Player, #SPELL_STARSIGHT, #True)
                *Item\status = *Item\status - 1
                *Player\EndTurn = #True
              EndIf
            Else
              message("MESSAGE_0262",#COLOR_RED)
            EndIf
          EndIf
          
         
           ;Oil
        Case #OBJECT_OEL
          
          If Not *Player\SkillsKnown[#SKILL_PAWS]  ; In Lampe fuellen
            Protected stackplace.w = 0
            For i = 1 To *Player\MaxInventory 
              If Not *Player\Inventory[i]
                stackplace = 1 ;found empty slot to put lamp after filling 
                Break
              EndIf
              If *Player\Inventory[i]\ItemID = #OBJECT_LAMPE1 And *Player\Inventory[i]\status = item(#OBJECT_LAMPE1)\attri1
                stackplace = 1 ;found a full lamp to stack newly filled one 
                Break
              EndIf
            Next
            For i = 1 To *Player\MaxInventory 
              If *Player\Inventory[i] And *Player\Inventory[i]\ItemID = #OBJECT_LAMPE1 And *Player\Inventory[i]\status = 0
                ;found empty lamp that could be filled
                If *Player\Inventory[i]\Amount = 1 Or *Item\Amount = 1 Or stackplace = 1
                  LabyPlaySound(#SOUND_FILLUP)
                  RemoveInventoryItem(feld) ;remove oil
                  RemoveInventoryItem(i) ;remove empty lamp
                  AddBackpackItem(*Player, SpawnItem(#OBJECT_LAMPE1, 1),#ITEM_GET_SILENT)
                  *Player\EndTurn = #True
                  Break
                Else
                  ;no space in backpack to put full lamp
                EndIf
              EndIf
            Next
          EndIf
         
          ;Rope
        Case #OBJECT_SEIL, #OBJECT_SEIL_MAGISCH
          
          If Not *Player\SkillsKnown[#SKILL_PAWS]
            If ClimbDown(*Player) And ItemID = #OBJECT_SEIL
              RemoveInventoryItem(feld)
            EndIf
          EndIf
          
          ;Fishing Rod
        Case #OBJECT_ANGEL
          
          If Not *Player\SkillsKnown[#SKILL_PAWS]
            If select_field(#LOS_DIAGONAL, 2, #SELECT_WATER)
              
              ; Wasser?
              If GetTileForeground(xPos, yPos, *Level) = #FIELD_POND Or TileIsWater(xPos, yPos, *Level)
                
                ;only once per water tile
                If GetTileStat1(xPos, yPos, *Level) = 0
                  GetTile(xPos, yPos, *Level)\stat1 = 1
                  *Player\EndTurn = #True
                  
                  ;Base chance is 15% plus 1% per luck
                  Protected chance.w = 15 + PlayerGetLuck(*Player)
                  
                  ;Survivalist doubles chance
                  If *Player\SkillsKnown[#SKILL_UEBERLEBEN]
                    chance = chance * 2
                  EndIf
                  
                  ;Now fish!
                  If get_chance(#CHANCE_FISHING) < chance
                    i = Getbackpackspace()
                    If i
                      
                      ;95% chance to get fish, 5% to get a boot!
                      If get_chance(#CHANCE_FISHING) < 95
                        AddBackpackItem(*Player, SpawnItem(#OBJECT_FISCH,1),#ITEM_GET_SILENT )
                      Else
                        AddBackpackItem(*Player, SpawnItem(#OBJECT_STIEFEL1, 1, 0, 0, MyRand(#RNG_PLAYER_DAMAGE,item(#OBJECT_STIEFEL1)\MaxDurability)/2),#ITEM_GET_SILENT )
                      EndIf
                      message("MESSAGE_0496",#COLOR_WHITE)
                    EndIf
                  Else
                    message("MESSAGE_0495",#COLOR_WHITE)
                  EndIf

                  ;Reduce durability
                  *Item\Durability - 1 - (item(ItemID)\MaxDurability-*Item\Durability) / (PlayerGetDexterity(*Player)*2)
                  If *Item\Durability <= 0
                    RemoveInventoryItem(feld)
                    AddMessage(*Player, GetString( item(ItemID)\hash + "_name" ) + GetString("MESSAGE_0254"), #COLOR_RED)
                  EndIf

                Else
                  message("MESSAGE_0494",#COLOR_WHITE)
                EndIf
              Else
                message("MESSAGE_0497",#COLOR_RED)
              EndIf
              
            EndIf
          EndIf
          ProcedureReturn
          
          ;Libram of Thousand spells
        Case #OBJECT_BUCH
          
          If Not *Player\SkillsKnown[#SKILL_NO_MAGIC_ITEMS]
            ;Cannot read!
            If *Player\SkillsKnown[#SKILL_ILLITERATE]
              message("MESSAGE_0015", #COLOR_RED)
              ProcedureReturn 0
            EndIf
            
            If *Level\SpellBook > 0
              ; Neue Schriftrolle
              i = Getbackpackspace()
              If i
                AddBackpackItem(*Player, SpawnItem(#OBJECT_SCHRIFTROLLE),#ITEM_GET_SELFMADE)
                message("MESSAGE_1108",#COLOR_WHITE)
                *Player\EndTurn = #True
                *Level\SpellBook - 1
              EndIf
            Else
              AddMessage(*Player, ReplaceString(GetString("MESSAGE_0049"), "#", "1"), #COLOR_RED)
            EndIf
          EndIf
          
          ;Pick
        Case #OBJECT_SPITZHACKE
          
          If *Player\SkillsKnown[#SKILL_PAWS]
            message("MESSAGE_0803",#COLOR_RED)
            ProcedureReturn 0
          EndIf
          
          If select_field(#LOS_IMPASSABLE_TILE, 1, #SELECT_BOULDER)
            Protected testfeld.w = GetTileForeground(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
            
            ;Is this a valid tile?
            If testfeld = #FIELD_ICE Or testfeld = #FIELD_ROCK
              
              If testfeld = #FIELD_ROCK
                Destroy_Boulder(*Player\character_x + spell_x, *Player\character_y + spell_y,*Level)
                message("MESSAGE_0247",#COLOR_WHITE)
              Else
                Destroy_Iceblock(*Player\character_x + spell_x, *Player\character_y + spell_y,*Level)
              EndIf
              
              If Not *Player\SkillsKnown[#SKILL_SPELUNKER]
                ;Reduce durability (1-10 damage)
                DamagePlayerItem( *Player, *Item, myRand(#RNG_MONSTER_DAMAGE,10) )
                
                ;Remove destroyed tools
                If *Item\Durability <= 0
                  LabyPlaySound(#SOUND_CRACK)
                  RemoveInventoryItem(feld)
                EndIf
              EndIf
              
              *Player\EndTurn = #True
            EndIf
            
          Else
            message("MESSAGE_0233",#COLOR_RED)
          EndIf
          
          ;Shovel
        Case #OBJECT_SCHAUFEL
          
          If *Player\SkillsKnown[#SKILL_PAWS]
            message("MESSAGE_0803",#COLOR_RED)
            ProcedureReturn 0
          EndIf
          
          If select_field(#LOS_NORMAL, 1, #SELECT_DIG_SITE)
            ;Hidden treasure?
            testfeld = GetTileForeground(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
            If testfeld = #FIELD_HIDDEN_TREASURE2 Or testfeld = #FIELD_UNMARKED_GRAVE
              Dig_Treasure(*Player\character_x + spell_x, *Player\character_y + spell_y,*Level)
              
              If Not *Player\SkillsKnown[#SKILL_SCHATZJAEGER]
                ;Reduce durability (1-10 damage)
                DamagePlayerItem( *Player, *Item, myRand(#RNG_MONSTER_DAMAGE,10) )
                
                ;Remove destroyed tools
                If *Item\Durability <= 0
                  LabyPlaySound(#SOUND_CRACK)
                  RemoveInventoryItem(feld)
                EndIf
              EndIf
              
              *Player\EndTurn = #True
            EndIf
            
          EndIf
          
          ;Tools
        Case #OBJECT_DIETRICHE, #OBJECT_ZAUBEREI, #OBJECT_FALLENWERKZEUG
          
          If ItemID = #OBJECT_DIETRICHE
            i = PlayerCastSpell(*Player, #SPELL_OPEN, #True)
            Protected sound.i = #SOUND_CRACK
          EndIf
          If ItemID = #OBJECT_ZAUBEREI
            i = PlayerCastSpell(*Player, #SPELL_LIGHTNING_BOLT, #True)
            sound = #SOUND_GLASS
          EndIf
          If ItemID = #OBJECT_FALLENWERKZEUG
            i = PlayerCastSpell(*Player, #SPELL_DESTROY_TRAP, #True)
            sound = #SOUND_CRACK
          EndIf
          
          If i
            ;Reduce durability (1-10 damage)
            DamagePlayerItem( *Player, *Item, myRand(#RNG_MONSTER_DAMAGE,10) )
          
            ;Remove destroyed tools
            If *Item\Durability <= 0
              LabyPlaySound(sound)
              RemoveInventoryItem(feld)
            EndIf
          
            *Player\EndTurn = #True
          EndIf
          
          
          ;Futuristic items
        Case #OBJECT_LASER_RIFLE
          If select_field(#LOS_NORMAL | #LOS_NOTUNNEL)
            ;Attack LabyPlaySound
            LabyPlaySound(#SOUND_BOTCH)
            *Player\EndTurn = #True
            
            ;Animate shot
            For i = 0 To (iAbs(xPos-*Player\character_x) + iAbs(yPos-*Player\character_y)) * 2
              RenderScene()
              ClipSprite(#SPRITE_TILESET_PROJEKTILE, 0, 32*8, 32, 32)
              DisplayTransparentSprite(#SPRITE_TILESET_PROJEKTILE, 160 + 16*Sign(spell_x)*i, 160 + 16*Sign(spell_y)*i)
              EndScreenDelay(Options\delay_animation2*2)
            Next
            
            DamageTile(xPos, yPos, *Level, myRand(#RNG_PLAYER_DAMAGE,45)+30, #DAMAGE_TYPE_FIRE, #False)
          EndIf
          
          ;Cost 1 ammo
          *Item\Status - 1
          If *Item\Status <= 0
            RemoveInventoryItem(feld)
          EndIf
          
        Case #OBJECT_GRENADE
          If select_field(#LOS_NORMAL | #LOS_NOTUNNEL)
            
            ;Throw LabyPlaySound
            LabyPlaySound(#SOUND_MISSED)
            *Player\EndTurn = #True
            
            ;Animate the grenade
            For i = 0 To (Abs(xPos-*Player\character_x) + Abs(yPos-*Player\character_y)) * 2
              RenderScene()
              draw_item(#OBJECT_GRENADE, 0, 0, 224 + 16*Sign(spell_x)*i, 224 + 16*Sign(spell_y)*i)
              EndScreenDelay(Options\delay_animation2*4)
            Next
            
            ;Explode
            SpawnExplosion(*Player, xPos, yPos, myRand(#RNG_PLAYER_DAMAGE,80)+20)
            RemoveInventoryItem(feld)
          EndIf
          
        Case #OBJECT_FORCE_SHIELD
          
          ;Cast shield spell
          PlayerCastSpell(*Player, #SPELL_SHIELD, 25)
          *Player\EndTurn = #True
          
          ;Cost 1 charge
          *Item\Status - 1
          If *Item\Status <= 0
            RemoveInventoryItem(feld)
          EndIf
          
          ;Cauldron of Alchemy
        Case #OBJECT_KESSEL
          If Getbackpackspace() And *Player\SkillsKnown[#SKILL_NO_MAGIC_ITEMS] = 0
            If *Level\Cauldron
              ;Create potion
              AddBackpackItem(*Player,  SpawnItem( get_chance(#CHANCE_ALCHEMY) ),#ITEM_GET_SELFMADE )
              *Level\Cauldron - 1
            Else
              AddMessage(*Player, ReplaceString(GetString("MESSAGE_0049"), "#", "1"), #COLOR_RED)
            EndIf
          EndIf
          
          ;Lore book
        Case #OBJECT_BUCH3
          If Not *Player\SkillsKnown[#SKILL_NO_MAGIC_ITEMS]
            
            ;Can they read?
            If Not *Player\SkillsKnown[#SKILL_ILLITERATE]
              Protected explain.s = ""
              
              GenerateStatchecksum(*Player,#False)
              ;Learn something?
              Select(*Item\status)
                Case 1
                  If *Player\goblinlehre < #MAX_LORE
                    *Player\goblinlehre   + 1
                    explain = "MESSAGE_0618"
                  EndIf
                  
                Case 2
                  If *Player\spinnenlehre < #MAX_LORE
                    *Player\spinnenlehre  + 1
                    explain = "MESSAGE_0619"
                  EndIf
                  
                Case 3
                  If *Player\untotenlehre < #MAX_LORE
                    *Player\untotenlehre  + 1
                    explain = "MESSAGE_0620"
                  EndIf
                  
                Case 4
                  If *Player\tierkunde < #MAX_LORE
                    *Player\tierkunde     + 1
                    explain = "MESSAGE_0621"
                  EndIf
                  
                Case 5
                  If *Player\fallenlehre < #MAX_LORE
                    *Player\fallenlehre   + 1
                    explain = "MESSAGE_0622"
                  EndIf
                  
                Case 6
                  If *Player\giftlehre < #MAX_LORE
                    *Player\giftlehre     + 1
                    explain = "MESSAGE_0623"
                  EndIf
                  
                Case 7
                  If *Player\pflanzenlehre < #MAX_LORE
                    *Player\pflanzenlehre + 1
                    explain = "MESSAGE_0628"
                  EndIf
                  
                Case 8
                  If *Player\demonlore < #MAX_LORE
                    *Player\demonlore     + 1
                    explain = "MESSAGE_1057"
                  EndIf
              EndSelect
              
              ;Remove book if we managed to read it
              If explain
                GenerateStatchecksum(*Player,#True)
                message2("MESSAGE_0625", explain, #COLOR_PURPLE)
                RemoveInventoryItem(feld)
                *Player\EndTurn = #True
              Else
                message("MESSAGE_1056", #COLOR_RED)
              EndIf
              
            Else
              ;Cannot read!
              message("MESSAGE_0015", #COLOR_RED)
            EndIf
          EndIf
            
            ;Dimension gate
          Case #OBJECT_TUTANKHAMUM
            If Not *Player\SkillsKnown[#SKILL_NO_MAGIC_ITEMS]
              If *Item\status > 0
                PlayerCastSpell(*Player, #SPELL_CREATE_ANCHOR, #True)
                *Item\status = *Item\status - 1
              Else
                message("MESSAGE_0262",#COLOR_RED)
              EndIf
            EndIf
            
          ;Buy experience level
          Case #OBJECT_BEUTEL
            If GetPlayerGold(*Player) >= 5000
              PlayerLoseGold(*Player, 5000)
              GivePlayerLevelUp(*Player)
            EndIf

            ;Flying Broom
          Case #OBJECT_BESEN
            PlayerUnOrEquipItem(*Player, feld)
            
            ;Book of Sorcery
          Case #OBJECT_BOOK_OF_SORCERY
            
            ;Equip?
            If Not *Player\SkillsKnown[#SKILL_ILLITERATE]
              PlayerUnOrEquipItem(*Player, feld)
            Else
              ;Cannot read!
              message("MESSAGE_0015", #COLOR_RED)
            EndIf
            
            ;Hour Glass
          Case #OBJECT_STUNDENGLAS
            If Not *Player\SkillsKnown[#SKILL_NO_MAGIC_ITEMS]
              If *Item\status > 0
                *Item\status - 1
                DoPlayerTimeTravel(*Player)
              Else
                message("MESSAGE_0262",#COLOR_RED)
              EndIf
            EndIf
            
            ; Calligraphie Set
          Case #OBJECT_KALLIGRAFIE_SET
            
            If Not *Player\SkillsKnown[#SKILL_NO_MAGIC_ITEMS]
              If *Player\SkillsKnown[#SKILL_ILLITERATE]
                ;Cannot read or write!
                message("MESSAGE_0015", #COLOR_RED )
                ProcedureReturn
              EndIf
              
              Protected Target.w = select_inventory("MESSAGE_0875")
              Protected *Scroll.item_type = *Player\Inventory[Target]
              
              ;Make sure valid item was selected              
              If *Scroll And item(*Scroll\ItemID)\type = #ITEMTYPE_SCROLL
                ;Cost 1 charge
                *Item\Status - 1
                If *Item\Status <= 0
                  RemoveInventoryItem(feld)
                EndIf
                *Scroll\Amount + 1 ;we now have one more
                message("MESSAGE_0877",#COLOR_YELLOW)
              Else
                message("MESSAGE_0876",#COLOR_YELLOW)
              EndIf
              
            EndIf   

          Case #OBJECT_ANTIMAGIC_SPHERE
            If *Player\SkillsKnown[#SKILL_NO_MAGIC_ITEMS]
              message("MESSAGE_0801",#COLOR_RED)
              ProcedureReturn
            Else ;protection against magic
              RemoveInventoryItem(feld)
              PlayerCastSpell(*Player, item(ItemID)\attri2, item(ItemID)\attri3)  
              PlayerCastSpell(*Player, #SPELL_COUNTERSPELL, item(ItemID)\attri3)
              message("MESSAGE_0023",#COLOR_BLUE)
              ;sternchen(156,156,4)
              *Player\Mana = 0
              PlayerAddCurse(*Player, #CURSE_DER_HEKATE, item(ItemID)\attri3*spells(item(ItemID)\attri2)\duration)
              PlayerAddCurse(*Player, #CURSE_VEXX, item(ItemID)\attri3*spells(item(ItemID)\attri2)\duration)
            EndIf

          Default ;generic code purely data driven
            If item(ItemID)\qualitaet = #QUALITY_CHARGED   ;Charged item
              ;Cost 1 charge
              *Item\Status - 1
              If *Item\Status <= 0
                RemoveInventoryItem(feld)
              EndIf
              PlayerCastSpell(*Player, item(ItemID)\attri2, item(ItemID)\attri3)  
            EndIf
        EndSelect  
        
    EndSelect
    
  EndProcedure
  
; --------------------------------------------------------------------------
Procedure IsArmour(ItemID.w)
  
  Select item(ItemID)\type
    Case #ITEMTYPE_HELMET,#ITEMTYPE_BOOTS,#ITEMTYPE_GLOVE,#ITEMTYPE_SHIELD,#ITEMTYPE_ARMOR,#ITEMTYPE_MASK,#ITEMTYPE_BELT
      ProcedureReturn #True
    Default
      ProcedureReturn #False
  EndSelect
  
EndProcedure
; --------------------------------------------------------------------------
  
Procedure itemmenue(text1.s, text2.s, text3.s)
  
  Shared benutzen, feld, first_empty, bew_geg_pos
  Shared itemmenue_aktiv, aktuell, bewegen
  
  Protected ItemID.w = *CurrentPlayer\Inventory[feld]\ItemID
  Protected *Item.item_type = *CurrentPlayer\Inventory[feld]
  Protected i.w, x.w, y.w
  
  Dim text.s(7)
  
  ;only moving items within inventory allowed during charge
  If *CurrentPlayer\charge > 0 
    text(1) = ""
    text(2) = ""
    text(3) = ""
    text(4) = ""
  Else
    text(1) = text1
    text(2) = text2
    text(3) = text3
    
    ;Magic summoned items cannot be dropped
    If *Item\Duration = 0
      text(4) = GetString("MESSAGE_0649") ; drop item
    Else
      text(4) = ""
    EndIf
    
  EndIf
  
  If first_empty > 0 And *Item\Amount > 0
    text(5) = GetString("MESSAGE_0942") ; split stack
  Else
    text(5) = ""
  EndIf
  
  text(6) = GetString("MESSAGE_0943") ; move item within the inventory
  text(7) = GetString("MESSAGE_0704") ; destroy item
  
  If bewegen = 0
    
    If itemmenue_aktiv = 1
      ; #PB_Key_Up
      If LabyKeyPressed(#PB_Key_Up, 125)
        aktuell = aktuell - 1
        If aktuell < 1
          aktuell = 1
        EndIf
        ; #PB_Key_Down
      ElseIf LabyKeyPressed(#PB_Key_Down, 125)
        aktuell = aktuell + 1
        If aktuell > 7
          aktuell = 7
        EndIf
        ; #PB_Key_Right
      ElseIf LabyKeyPressed(#PB_Key_Right, 125)
        itemmenue_aktiv = 0
        aktuell = 1
        ; #PB_Key_Left
      ElseIf LabyKeyPressed(#PB_Key_Left, 125)
        itemmenue_aktiv = 0
        aktuell = 1
      EndIf
    EndIf
    
  EndIf ; bewegen
  
  ; number keys
  For i = 1 To 7
    If LabyKeyPressed(numkey(i))
      benutzen = i
    EndIf
  Next
  
  DisplayItemTooltip(*CurrentPlayer\Inventory[feld], 366, 212)
  
  x = 16
  y = 320
  
  For i = 1 To 7
    y = y + 15
    Protected temp_color.l = RGB(255,255,255)
    If (aktuell = i And itemmenue_aktiv = 1);draw cursor bar
      temp_color = RGB(1,255,1)
    EndIf
    If text(i) <> ""
      If MouseInput\x > (8) And MouseInput\x < (200) And MouseInput\y > (y) And MouseInput\y < (y+15) And bewegen = 0
        temp_color =  RGB(1,1,255)
        If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
          MouseInput\LeftButton_wait_release = 1
          benutzen = i
        EndIf
      EndIf
      MyDrawText(x, y, Str(i) + " " + text(i), temp_color)
      If (aktuell = i And itemmenue_aktiv = 1) 
        ; space or return activate
        If LabyKeyPressed(#PB_Key_Space) Or LabyKeyPressed(#PB_Key_Return)
          benutzen = i
        EndIf
      EndIf
    EndIf
  Next
  
  ;activate item menu (only affects up/down selection style)
  ;mouse and number keys will always work
  ; Return
  If itemmenue_aktiv = 0
    If LabyKeyPressed(#PB_Key_Return) Or LabyKeyPressed(#PB_Key_Space)
      itemmenue_aktiv = 1
      aktuell = 1
    EndIf
  EndIf
  
  Protected repairable.w = #False
  If IsArmour(ItemID) Or item(ItemID)\type = #ITEMTYPE_WEAPON
    If *CurrentPlayer\SkillsKnown[#SKILL_SCHMIEDEKUNST]
      repairable = #True
    EndIf
  EndIf
  ; repair
  If benutzen = 3 And repairable And *Item\Durability < item(ItemID)\MaxDurability
    Protected RepairCost.w = Max(1, (ItemGetValue(*Item,#False)-ItemGetValue(*Item,#True))/3 )
    If GetPlayerGold(*CurrentPlayer) >= RepairCost
      PlayerLoseGold(*CurrentPlayer, RepairCost)
      reparieren(feld)
      *CurrentPlayer\EndTurn = #True
    Else
      message("MESSAGE_1096", #COLOR_RED)
    EndIf
  EndIf
  
  If benutzen = 4  ; put down on the floor
    DropItem()
  EndIf
  
  ; split stack
  If benutzen = 5
    SplitItemStack()
    benutzen = 0
  EndIf
  
  ; keyboard/joystick item movement
  If benutzen = 6
    bew_geg_pos = feld
    itemmenue_aktiv = 0
    bewegen = 7
  EndIf
  
  ; destroy item
  If benutzen = 7
    zerstoeren(feld)
    itemmenue_aktiv = 0
    benutzen = 0
  EndIf
  
  ;Free resources
  FreeArray( text() )
  
EndProcedure

  ; --------------------------------------------------------------------------------------------
Procedure Throwable(*Item.item_type)
  
  If Not *Item
    ProcedureReturn #False
  EndIf
  
  If *Item\Duration
    ProcedureReturn #False
  EndIf
  
  ;Daggers, spears and axes can be thrown
  Select item(*Item\ItemID)\klasse
    Case #CLASS_DAGGER,#CLASS_AXE,#CLASS_POLEARM
      ProcedureReturn #True
  EndSelect 
        
  ;stones and steel balls can be thrown too
  If *Item\ItemID = #OBJECT_STEINE Or *Item\ItemID = #OBJECT_STAHLKUGELN
    ProcedureReturn #True
  EndIf
  
  ProcedureReturn #False

EndProcedure
  
  ; --------------------------------------------------------------------------------------------
  Procedure DrawItemMenu(*Player.character_data, ActivateItem.b)
    Shared benutzen, feld
    
    Protected *Item.item_type = *Player\Inventory[feld]
    Protected *Level.World = PlayerGetInLevel(*Player)
    Protected text1.s = ""
    Protected text2.s = ""
    Protected text3.s = ""
    
    ;Activate item?
    benutzen = ActivateItem
    
    ;Determine what kind of Use this item has
    Select item(*Item\ItemID)\use_type
        
      ;Drink item
      Case #USE_DRINK
        If Not *Player\SkillsKnown[#SKILL_NO_CONSUMPTION]
          text1 = GetString("MESSAGE_0549")
        EndIf
        
      ;Ignite or extinguish item
      Case #USE_IGNITE
        If Not *Item\Equipped
          text1 = GetString("MESSAGE_0527")
        Else
          text1 = GetString("MESSAGE_0528")
        EndIf
        
      ;Eat
      Case #USE_EAT
        If Not *Player\SkillsKnown[#SKILL_NO_CONSUMPTION]
          text1 = GetString("MESSAGE_0529")
        EndIf
        
      ;Equip or Unequip item  
      Case #USE_EQUIP
        If Not *Item\Equipped
          text1 = GetString("MESSAGE_0532")
        Else
          text1 = GetString("MESSAGE_0541")
        EndIf

      Case #USE_READ, #USE_READ_BOOK
        text1 = GetString("MESSAGE_0624")
        
      Case #USE_USE
        text1 = GetString("MESSAGE_0551")
        If *Item\ItemID = #OBJECT_KESSEL And *Level\Cauldron = 0
          text1 = ""
        EndIf
        If *Item\ItemID = #OBJECT_BUCH And *Level\SpellBook = 0
          text1 = ""
        EndIf
        
      Case #USE_SPECIAL
        Select *Item\ItemID
            
          ;Fish
          Case #OBJECT_ANGEL
            text1 = GetString("MESSAGE_0560")
            
          ;Climb
          Case #OBJECT_SEIL, #OBJECT_SEIL_MAGISCH  
            If Not *Player\creature_typ
              text1 = GetString("MESSAGE_0559")
            EndIf
            
          ;Dig
          Case #OBJECT_SCHAUFEL
            text1 = GetString("MESSAGE_0561")
            
          ;Time Travel
          Case #OBJECT_STUNDENGLAS
            text1 = GetString("MESSAGE_0866")
            
          ;Anchor Point
          Case #OBJECT_TUTANKHAMUM
            text1 = GetString("MESSAGE_0634")
            text2 = GetString("MESSAGE_0635")
            
          ;Buy experience level
          Case #OBJECT_BEUTEL
            text1 = GetString("MESSAGE_0606")
            
        EndSelect
        
      Case #USE_VIEW
        text1 = GetString("MESSAGE_0555")
        
      Case #USE_NONE
        text1 = ""
        text2 = ""
        
    EndSelect
    
    Protected repairable.w = #False
    
    If IsArmour(*Item\ItemID) Or item(*Item\ItemID)\type = #ITEMTYPE_WEAPON
      If *Player\SkillsKnown[#SKILL_SCHMIEDEKUNST]
        repairable = #True
      EndIf
    EndIf
    
   ; repair item entry
    If repairable And item(*Item\ItemID)\MaxDurability > *Item\Durability
      Protected RepairCost.w = Max(1, (ItemGetValue(*Item,#False)-ItemGetValue(*Item,#True))/3 )
      text3 = ReplaceString(GetString("MESSAGE_0563"), "#", Str(RepairCost))
    EndIf
        
    ;throw entry
    If Throwable(*Item) And (Not *Player\SkillsKnown[#SKILL_CLUMSY])
      text2 = GetString("MESSAGE_0542")
    EndIf 
    
    ;Apply poison
    If *Player\SkillsKnown[#SKILL_GIFTKENNTNIS] And item(*Item\ItemID)\type = #ITEMTYPE_POTION
      If (item(*Item\ItemID)\attri1 = #SPELL_WEAK_POISON Or item(*Item\ItemID)\attri1 = #SPELL_STRONG_POISON) And *Player\SkillsKnown[#SKILL_GIFTKENNTNIS]
        text1 = GetString("MESSAGE_0557")
      EndIf
    EndIf
    
    ;Mix potion?
    If item(*Item\ItemID)\type = #ITEMTYPE_POTION
      text2 = GetString("MESSAGE_0728")
    EndIf
            
    ;Learn spell from scroll
    If *Player\SkillsKnown[#SKILL_SCROLLORE] And *Item\ItemID = #OBJECT_SCHRIFTROLLE
      If spells(*Item\status)\level <= *Player\circle And Not PlayerCanCastSpell(*Player, *Item\Status)
        Protected can_learn.b = #True
        Protected i.i
        For i = 1 To #NR_OF_SPELLS
          If *Player\SpellsKnown[i] & #L_MASQ = #L_SCROLL And
            spells(i)\level = spells(*Item\status)\level
            can_learn = #False
            Break
          EndIf
        Next
        If can_learn
          text2 = GetString("MESSAGE_0552") ;learn
        EndIf
      EndIf
    EndIf
    
    ;Create potions from Mushrooms
    If *Player\SkillsKnown[#SKILL_ALCHEMIE] And item(*Item\ItemID)\type = #ITEMTYPE_MUSHROOM
      text2 = GetString("MESSAGE_0617")
    EndIf
        
    ;Create alcohol from fruit
    If *Player\SkillsKnown[#SKILL_DRUNKEN_MASTER] And item(*Item\ItemID)\type = #ITEMTYPE_FOOD
      text2 = GetString("MESSAGE_BREW_ALCOHOL")
    EndIf
    
    ;Craft items from gems
    If item(*Item\ItemID)\type = #ITEMTYPE_EMERALD
      If *Player\SkillsKnown[#SKILL_THAUMATURGIE]
        text1 = GetString("MESSAGE_0558")
      EndIf
      
      If *Player\SkillsKnown[#SKILL_SCHMIEDEKUNST] Or *Player\SkillsKnown[#SKILL_PFEILMACHER]
        text2 = GetString("MESSAGE_0564")
      EndIf
    EndIf
    
    ;Not everyone can drink blood
    If *Item\ItemID = #OBJECT_BLOOD And Not *Player\SkillsKnown[#SKILL_CANNIBAL] And Not *Player\SkillsKnown[#SKILL_VAMPIRISM]
      text1 = ""
    EndIf
    
    ;Only cannibals can eat human meat
    If *Item\ItemID = #OBJECT_HUMAN_MEAT And Not *Player\SkillsKnown[#SKILL_CANNIBAL]
      text1 = ""
    EndIf    

    ;Cannot use tools?
    If *Player\SkillsKnown[#SKILL_PAWS] And item(*Item\ItemID)\type = #ITEMTYPE_TOOL
      text1 = ""
    EndIf
    
    ;Cannot use misc magic items?
    If *Player\SkillsKnown[#SKILL_NO_MAGIC_ITEMS] And item(*Item\ItemID)\type = #ITEMTYPE_OTHER And item(*Item\ItemID)\magisch
      text1 = ""
      text2 = ""
    EndIf
    
    ;Draw item menu for item
    itemmenue(text1,text2,text3)
    
    ;Activate the item?
    If benutzen = 1 Or ActivateItem
      ActivateItem(*Player, feld, #False)
    EndIf
    
    ;Secondary Activate
    If benutzen = 2
      ActivateItem(*Player, feld, #True)
    EndIf
          
    ;Udjat Eye: Cannot be dropped
    If *Item\ItemID = #OBJECT_UDJAT And benutzen = 4
      message("MESSAGE_0281",#COLOR_RED)
      benutzen = 0
    EndIf  
  
  EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 2391
; FirstLine = 2374
; Folding = --
; EnableAsm
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
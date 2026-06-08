;
; ------------------------------------------------------------
;
;   activate_skills.pbi
;   Routines for the new active skill system
;
; ------------------------------------------------------------
;

; --------------------------------------------------------------------------
Procedure DescribeSkill( SkillID.w, hpos.w = 0 )  

  Protected hash$

  Select SkillID

    Case #SKILL_MONSTERKUNDE
      hash$ = "MESSAGE_0807"

    Case #SKILL_SCHLEICHEN
      hash$ = "MESSAGE_0071"

    Case #SKILL_BOGENSCHIESSEN
      hash$ = "MESSAGE_0886"

    Default
      hash$ = skills(SkillID)\hash + "_text" 

  EndSelect
  
  ;Clear area
  ClearMessageWindow()
  ;Draw description
  MyDrawText(hpos, 370, GetString(hash$), RGB(255, 255, 255), 350)
  
EndProcedure

; --------------------------------------------------------------------------
Procedure CraftScroll()
  Protected ValidSelection.b, ScrollCost.l, Finished.b, SpellID.w, SpellOffset.w
  Protected NewList SpellList.SpellEntry()
  Protected *SelectedEntry.SpellEntry
  
  something_changed = #True
  
  ;Build spell list
  For SpellID = 1 To #NR_OF_SPELLS
    ;Valid spell?
    If spells(SpellID)\Level < 1 Or spells(SpellID)\level > 15
      Continue
    EndIf
    
    ;Don't allow Spell Song scrolls
    If spells(SpellID)\school = #school_bard
      Continue
    EndIf
    
    ;Do we know this spell?
    If Not PlayerCanCastSpell(*CurrentPlayer, SpellID)
      Continue
    EndIf
    
    ;Add spell to the list
    AddElement(SpellList())
    SpellList()\SpellID = SpellID
    SpellList()\Name = GetString(spells(SpellID)\hash + "_name" )
    SpellList()\Level = spells(SpellID)\level
  Next

  ;Sort by name
  If *CurrentPlayer\sorting_style = 0
    SortStructuredList(SpellList(), #PB_Sort_Ascending, OffsetOf(SpellEntry\Name), #PB_String)
    
  ;Sort by spell level
  Else
    SortStructuredList(SpellList(), #PB_Sort_Ascending, OffsetOf(SpellEntry\Level), #PB_Byte)
  EndIf
  
  ;Select first element as default
  If ListSize(SpellList())
    FirstElement(SpellList())
    *SelectedEntry = SpellList()
  ;Else
    ;ProcedureReturn
  EndIf
    
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ;Use keyboard to select next spell (key DOWN)
    If LabyKeyPressed(#PB_Key_Down, 100) And ListSize(SpellList())
      ChangeCurrentElement(SpellList(), *SelectedEntry)
      If NextElement(SpellList())
        *SelectedEntry = SpellList()
        If SpellOffset < ListSize(SpellList()) - 18
          SpellOffset +1
        EndIf
      EndIf
      something_changed = #True
    EndIf
    
    ;Use keyboard to select previous spell (key UP)
    If LabyKeyPressed(#PB_Key_Up, 100) And ListSize(SpellList())
      ChangeCurrentElement(SpellList(), *SelectedEntry)
      PreviousElement(SpellList())
      If SpellList()
        *SelectedEntry = SpellList()
        If SpellOffset > 0
          SpellOffset -1
        EndIf
      EndIf
      something_changed = #True
    EndIf
    
    ; Right mouse button
    If MouseInput\RightButton And Not MouseInput\RightButton_wait_release
      MouseInput\RightButton_wait_release = #True
      Finished = #True
    EndIf
    
    If something_changed
      Protected x.w, y.w, NumberDrawn.b = 0, DownEnabled.b = #True
      
      ClearScreen(0)      
      draw_plain_frame(-1)
      MyDrawText(20, 20, GetString(skills(#SKILL_ARCANE_WRITINGS)\hash + "_name" ), RGB(255,0,255))
      
      x = 30
      y = 50

      ;Header
      MyDrawText(x, y, GetString("MESSAGE_0593"), RGB(255,255,255))
      MyDrawText(x + 250, y, GetString("MESSAGE_0085"), RGB(255,255,0))
      MyDrawText(x + 350, y, GetString("PLAYER_STAT_8"), RGB(0,0,255))
      MyDrawText(x + 450, y, GetString("MESSAGE_0103"), RGB(0,255,0))
      y + 20
      
      ;up/down buttons
      If SpellOffset >= ListSize(SpellList()) - 18
        DownEnabled = #False
      EndIf
      If DoButton(#BUTTON_DOWN, 575, 290, #PB_Key_PageDown, DownEnabled, "", 0, 0, 100) Or (MouseInput\z < 0 And DownEnabled)
        SpellOffset + 1
      EndIf
      
      If DoButton(#BUTTON_UP, 575, 240, #PB_Key_PageUp, SpellOffset ! 0, "", 0, 0, 100) Or (MouseInput\z > 0 And SpellOffset > 0)
        SpellOffset - 1
      EndIf
      
      ValidSelection = #False
      ;Draw each spell
      If ListSize(SpellList())
        
        If SpellOffset = 0
          FirstElement(SpellList())
        Else
          SelectElement(SpellList(), SpellOffset)      
        EndIf
        
        Repeat
          
          ;Default color is white
          Protected Color.l = RGB(255, 255, 255)
          
          ;Mouse over?
          If MouseInput\y > y And MouseInput\y < y + 16 And MouseInput\x > x And MouseInput\x < x + 200
            Color = RGB(255, 255, 0)
            If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
              MouseInput\LeftButton_wait_release = #True
              *SelectedEntry = SpellList()
            EndIf
          EndIf
          
          ;Is this the selected spell?
          If SpellList() = *SelectedEntry
            Color = RGB(0, 255, 0)
          EndIf
          
          ;Draw spell icon and name
          ScrollCost = SpellList()\Level * 15
          DrawSpellIcon(x, y, SpellList()\SpellID, 1)
          MyDrawText(x + 20, y, Str(SpellList()\Level), Color)
          MyDrawText(x + 40, y, SpellList()\name, Color)
          MyDrawText(x + 250, y, Str(ScrollCost), RGB(255,255,0))
          MyDrawText(x + 350, y, Str(GetSpellCost(*CurrentPlayer, SpellList()\SpellID)), RGB(0,0,255))
          MyDrawText(x + 450, y, Str(PlayerGetCastChance(*CurrentPlayer, SpellList()\SpellID)), RGB(0,255,0))
              
          ;Draw up to 18 spells
          NumberDrawn + 1
          If NumberDrawn > 18
            Break
          EndIf
          
          y + 20
        Until Not NextElement(SpellList())
        
        ;Can we craft this?
        ScrollCost = *SelectedEntry\Level*15 ;+ spells(*SelectedEntry\SpellID)\minValue
        If *SelectedEntry And GetPlayerGold(*CurrentPlayer) >= ScrollCost And GetBackpackspace() And *CurrentPlayer\Mana >= GetSpellCost(*CurrentPlayer, *SelectedEntry\SpellID)
          ValidSelection = #True
        EndIf
      EndIf
      
      
      ;Check cast limit
      ;Protected hasCastLimit.b = #False
      ;If IsValidCastLimit(akt_spieler, *SelectedEntry\SpellID, PlayerGetInLevel(akt_spieler))
      ;  hasCastLimit = #True
      ;Else
      ;  ValidSelection = #False
      ;EndIf
            
      ;OK button
      If *SelectedEntry And DoButton(#BUTTON_OK, 520, 390, #PB_Key_Return, ValidSelection)
        Finished = #True
        
        ;Pay the price
        *CurrentPlayer\EndTurn = #True
        PlayerLoseGold(*CurrentPlayer, ScrollCost)
        *CurrentPlayer\Mana - GetSpellCost(*CurrentPlayer, *SelectedEntry\SpellID)
        UpdateQuickbarSpells(*CurrentPlayer) ;grey or not
        
        Protected success.b = GetCastSuccess(*SelectedEntry\SpellID)
        
        ;See if it succeeded (special success = more powerful scrolls)
        If success
          
          Protected spellPower.w = 1 + (spells(*SelectedEntry\SpellID)\level / 2 + MyRand(#RNG_PLAYER_DAMAGE,spells(*SelectedEntry\SpellID)\level / 3)) * success
        
          ;Add scroll to inventory
          AddBackpackItem(*CurrentPlayer, SpawnItem(#OBJECT_SCHRIFTROLLE, 1, *SelectedEntry\SpellID, spellPower | 256), #ITEM_GET_SELFMADE) 
          LabyPlaySound(#SOUND_BUY)
          
        Else
          LabyPlaySound(#SOUND_BOTCH)
          message("MESSAGE_0758", #COLOR_RED)
        EndIf
        
      EndIf
      
      ;Abort button
      If DoButton(#BUTTON_ABORT, 520, 420, #PB_Key_Escape)
        Finished = #True
      EndIf
      
      ;Change sort mode button
      If *CurrentPlayer\sorting_style = 1
        If DoButton(#BUTTON_SORT_NAME, 575, 190, #PB_Key_S)
          *CurrentPlayer\sorting_style = 0
          SortStructuredList(SpellList(), #PB_Sort_Ascending, OffsetOf(SpellEntry\Name), #PB_String)
        EndIf
      Else
        If DoButton(#BUTTON_SORT_NUMBER, 575, 190, #PB_Key_S)
          *CurrentPlayer\sorting_style = 1
          SortStructuredList(SpellList(), #PB_Sort_Ascending, OffsetOf(SpellEntry\Level), #PB_Byte)
        EndIf
      EndIf
      
      ;Current gold and mana
      MyDrawText(520, 330, GetString("MESSAGE_0883") + Str(GetPlayerGold(*CurrentPlayer)), RGB(255,255,0), 100)
      MyDrawText(520, 370, GetString("MESSAGE_0879") + Str(*CurrentPlayer\Mana), RGB(0,0,255))
      
      end_screen()
    EndIf
    
  Until Finished
EndProcedure

; --------------------------------------------------------------------------
Procedure BribeMonster( *Monster.monster_type )
  Protected EnoughGold.b, BribeCost.l, Finished.b
  
  If *CurrentPlayer\SkillsKnown[#SKILL_FEILSCHEN]
    BribeCost = 2 * monster(*Monster\number)\minlevel
  Else
    BribeCost = 3 * monster(*Monster\number)\minlevel
  EndIf
  
  If BribeCost <= GetPlayerGold(*CurrentPlayer)
    EnoughGold = #True
  EndIf
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    If something_changed        
      ClearScreen(0)
      
      ; Rahmen zeichnen
      draw_plain_frame(-1)
      
      MyDrawText(190, 65, GetString("MESSAGE_0749"), RGB(255,255,255))
      MyDrawText(190, 80, GetString("MESSAGE_0101") + " " + Str(BribeCost) + " " + GetString("MESSAGE_0156"), RGB(255,255,255))
      
      DrawMonster(0, 0, 50+64, 70+64, *Monster)
      
      ;OK button
      If DoButton(#BUTTON_OK, 190, 150, #PB_Key_Return, EnoughGold)
        *CurrentPlayer\EndTurn = #True
        Finished = #True
        PlayerLoseGold(*CurrentPlayer, BribeCost)
        LabyPlaySound(#SOUND_BUY)
        
        ;Permanently charmed
        *Monster\status = #MONSTERSTATUS_FREUND
        *Monster\duration = 0
         ScoreEvent(*CurrentPlayer, #SCORE_MONSTER_CHARM)
      EndIf
      
      If DoButton(#BUTTON_ABORT, 290, 150, #PB_Key_Escape)
        Finished = #True
      EndIf
      
      end_screen()
    EndIf
    
  Until Finished
  
EndProcedure

; --------------------------------------------------------------------------
Procedure CraftWand( feld.w )
  Protected NewItemID.w
  
  LabyPlaySound(#SOUND_METAL)
  
  ;First remove gem
  RemoveInventoryItem(feld)
  
  ;Generate wand/staff
  NewItemID = get_chance(#CHANCE_THAMATURUGY)
  AddBackpackItem(*CurrentPlayer, SpawnItem(NewItemID), #ITEM_GET_SELFMADE )
  
  ;End turn
  *CurrentPlayer\EndTurn = #True
  ;AddMessage( skills(#SKILL_THAUMATURGIE)\name[language] + " (" + item(NewItemID)\name[language] + ")", #COLOR_PURPLE )
  
EndProcedure

; --------------------------------------------------------------------------

Procedure EnchantWeapon( AllowWeapon.b, AllowAmmunition.b )
  Protected ItemID.w
  Protected WeaponSlot.w = select_inventory("MESSAGE_0565")
  Protected Slot.w
  Protected Abort.b = #False, x.w,y.w,i.w
  
  Structure EnchantListType
    ItemID.w
    Enchantment.q
  EndStructure
  Protected NewList EnchantList.EnchantListType()
  
  Protected Enchantments.q
  Protected Selection.b, ValidItem.b, DoEnchant.w
  Protected WeaponType.b
  Protected EnchAmmu.b = #False
  
  ;Empty slot?
  If Not *CurrentPlayer\Inventory[WeaponSlot]
    message("MESSAGE_1049", #COLOR_RED)
    ProcedureReturn
  EndIf
  
  ;Get weapon type
  ItemID = *CurrentPlayer\Inventory[WeaponSlot]\ItemID
  WeaponType = item(ItemID)\type
  
  ;Use Crafting to enchant Bows or Melee weapons?
  If AllowWeapon And WeaponType = #ITEMTYPE_WEAPON
    ValidItem = #True
  EndIf
  
  ;Use Fletchery to enchant ranged weapons?
  If AllowAmmunition And WeaponType = #ITEMTYPE_AMMUNITION ;Or WeaponType = #ITEMTYPE_BOW)
    ValidItem = #True
    EnchAmmu = #True
  EndIf
  
  ;TODO: For now we do not allow players to enchant magical weapons
  If *CurrentPlayer\Inventory[WeaponSlot]\Enchantments > item(ItemID)\BaseEnchantments
    ValidItem = #False
  EndIf
  
  ;Make sure our selected item can be enchanted by us
  If Not ValidItem
    message("MESSAGE_1049", #COLOR_BLUE)
    ProcedureReturn
  EndIf
  
  ;Build the list of valid enchants
  For Slot = 1 To *CurrentPlayer\MaxInventory 
    If Not *CurrentPlayer\Inventory[Slot]
      Continue
    EndIf
    
    ItemID = *CurrentPlayer\Inventory[Slot]\ItemID
    If item(ItemID)\type = #ITEMTYPE_EMERALD
      Protected GemEffect.q = item(ItemID)\BaseEnchantments
      If EnchAmmu
        Select GemEffect
          Case #ENCHANT_FLAMEAURA
            GemEffect = #ENCHANT_EXPLODING
          Case #ENCHANT_LIGHT;,#ENCHANT_VAMPYRIC
            GemEffect = #ENCHANT_TRUESTRIKE
          Case #ENCHANT_FROSTAURA
            GemEffect = #ENCHANT_ICERAY
        EndSelect
      EndIf
      If Not *CurrentPlayer\Inventory[WeaponSlot]\Enchantments & GemEffect; And Not Enchantments & GemEffect
        AddElement(EnchantList())
        EnchantList()\ItemId = ItemID
        EnchantList()\Enchantment = GemEffect
        Enchantments = Enchantments | GemEffect
      EndIf
    EndIf
  Next
  
  ;No valid enchantments?
  If Not ListSize( EnchantList() )
    message("MESSAGE_1049", #COLOR_BLUE)
    ProcedureReturn
  EndIf
  
  something_changed = #True
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ; #PB_Key_Down
    If LabyKeyPressed(#PB_Key_Down, 100) Or MouseInput\z < 0
      If Selection < ListSize(EnchantList())-1
        Selection + 1
      EndIf
    EndIf
    
    ; #PB_Key_Up
    If LabyKeyPressed(#PB_Key_Up, 100) Or MouseInput\z > 0
      If Selection > 0
        Selection - 1
      EndIf
    EndIf
    
    ;Abort
    If MouseInput\RightButton
      MouseInput\RightButton_wait_release = #True
      Abort = #True
    EndIf
    
    If something_changed
      ClearScreen(0)
      draw_plain_frame(-1)
      MyDrawText(100+35, 40, GetString("MESSAGE_0564"), RGB(255,255,255))
      
      ; character icon
      DrawPlayer(*CurrentPlayer, 100, 60-35)
      
      ;Draw each valid enchantment
      y = 100
      x = 50
      ForEach EnchantList()
        Protected GemID.w = EnchantList()\ItemID
        
        ;Draw selection box?
        If ListIndex(EnchantList()) = Selection
          ;StartDrawing(ScreenOutput())
          ;DrawingMode(#PB_2DDrawing_Outlined)
          ;Box(x, y, 300, 32, RGB(255, 255, 0))
          ;StopDrawing()
          MyFrameBox(x, y, 300, 32, RGB(255,255,0))
        EndIf
        
        ;Mouse selection
        If MouseInput\x >= x And MouseInput\x < x+300 And MouseInput\y > y And MouseInput\y < y+32
          If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
            MouseInput\LeftButton_wait_release = #True
            Selection = ListIndex(EnchantList())
          EndIf
        EndIf
        
        ;Draw gem and enchantment description
        draw_item( GemID, 0, 0, x+64, y+64)
        y + 12
        MyFrontColor(RGB(255, 255, 0))
        MyDrawText( x+32, y, GetString(item(GemID)\hash + "_name") )
        Protected wdth.w = MyTextWidth(GetString(item(GemID)\hash + "_name"))
        Protected ench$ = GetEnchantmentDescription(EnchantList()\Enchantment,#True)
        MyDrawText( x+40+wdth, y, ench$ , RGB(80, 255, 80) )
        y + 20           
      Next
      
      ;Describe what the weapon already has
      DisplayItemTooltip(*CurrentPlayer\Inventory[WeaponSlot], 366, 212-50)
      
      ; Okay Button (#PB_Key_Return)
      If DoButton(#BUTTON_OK, 366, 430, #PB_Key_Return)
        DoEnchant = Selection + 1
      EndIf
      
      ; Back Button (#PB_Key_Escape)
      If DoButton(#BUTTON_ABORT, 535, 430, #PB_Key_Escape)
        Abort = #True
      EndIf
      
      ;All done
      end_screen()
    EndIf
    
  Until Abort Or DoEnchant
  
  ;Apply enchant?
  If DoEnchant
    SelectElement( EnchantList(), DoEnchant-1 )
    
    ;Cost 1 gem
    For i = 1 To *CurrentPlayer\MaxInventory 
      If Not *CurrentPlayer\Inventory[i]
        Continue
      EndIf
      
      If *CurrentPlayer\Inventory[i]\ItemID = EnchantList()\ItemID
        RemoveInventoryItem(i)
        Break
      EndIf
    Next
    
    ;Apply Magic!
    PlayerUnEquipItem(*CurrentPlayer,WeaponSlot)
    *CurrentPlayer\Inventory[WeaponSlot]\Enchantments | EnchantList()\Enchantment | #ENCHANT_MAGIC
    
    ;Tell them of the great success
    LabyPlaySound(#SOUND_JINGLE)
    *CurrentPlayer\EndTurn = #True
    message("MESSAGE_0567", #COLOR_PURPLE)
  EndIf
  
EndProcedure


; --------------------------------------------------------------------------

Procedure PoisonWeapon()
  Protected Success.b = #False
  Protected target.w = select_inventory("MESSAGE_0452")
  
  If target <> 0
    ;Weapon
    If item(*CurrentPlayer\Inventory[target]\ItemID)\type = #ITEMTYPE_WEAPON
      Success = 1
      
      ;Ammunition
    ElseIf item(*CurrentPlayer\Inventory[target]\ItemID)\type = #ITEMTYPE_AMMUNITION
      Success = 2
      
      ;Wrong item type!
    Else
      message("MESSAGE_0454",#COLOR_RED)
    EndIf
  EndIf
  
  ;Can't poison weapons that are already poisoned!
  If *CurrentPlayer\Inventory[target]\Enchantments & #ENCHANT_POISON
    Success = #False
    message("MESSAGE_1049", #COLOR_RED)
  EndIf
  
  ;Apply poison?
  If Success
    *CurrentPlayer\Inventory[target]\Enchantments | #ENCHANT_POISON
    ;*CurrentPlayer\Inventory[target]\PowerLevel = *CurrentPlayer\giftlehre*2 ;poison level
    If success = 1 ;weapon not ammunition 
      *CurrentPlayer\Inventory[target]\Status = #ENCHANT_POISON  ;mark as temporary poisoned
    EndIf
    ;Tell what happened
    LabyPlaySound(#SOUND_SUCCESS)
    message("MESSAGE_0453", #COLOR_GREEN)
    
    ;Increase poison lore?
    If *CurrentPlayer\giftlehre < #MAX_LORE
      Protected learnfactor.i = 1
      
      ;Fast learner skill doubles the chance of learning something
      If *CurrentPlayer\SkillsKnown[#SKILL_FAST_LEARNER]
        learnfactor = 2
      EndIf
      
      If get_chance(#CHANCE_LORE) < 10*learnfactor
        message2("MESSAGE_0625", "MESSAGE_0623", #COLOR_GREEN)
        GenerateStatchecksum(*CurrentPlayer,#False)
        *CurrentPlayer\giftlehre + 1
        GenerateStatchecksum(*CurrentPlayer,#True)
      EndIf
    EndIf
  EndIf
  ProcedureReturn Success
  
EndProcedure

; --------------------------------------------------------------------------

Procedure ClimbDown(*Player.character_data)
  Protected Success.b
  Protected *Level.World = PlayerGetInLevel(*Player)
  
  ;Climb down?
  If GetTileForeground(*Player\character_x, *Player\character_y, *Level) = #FIELD_SHAFT Or #DEBUG_SWITCH_EASYCLIMB = #True
    
    ;tell what happened
    LabyPlaySound(#SOUND_EARTH)
    message("MESSAGE_0005", #COLOR_BLUE)
    
    ;go down one level
    PlayerEnterLevel(*Player, *Level\Exit\x, *Level\Exit\y)
    *Player\EndTurn = #True
    Success = #True
    GenerateEffectList(*Player)
    
  Else
    ;Cant climb here!
    message("MESSAGE_1097", #COLOR_RED)
    Success = #False
  EndIf
  
  ProcedureReturn Success
  
EndProcedure

; --------------------------------------------------------------------------

Procedure MysticAttack(*Player.character_data)
  
  Shared spell_x, spell_y, blocked
  
  If select_field(#LOS_NORMAL | #LOS_NOTUNNEL, #PB_Any, #SELECT_MONSTER_DIRECT )
    blocked = 0
    los(1)            ; gibt blocked zurueck
    If blocked = 0
      If *Player\lifepoints > 1
        Protected *Monster.monster_type = GetTileMonster(*Player\character_x + spell_x, *Player\character_y + spell_y, PlayerGetInLevel(*Player))
        If *Monster
          *Player\EndTurn = #True
          
          ; Fleck fliegen lassen
          LabyPlaySound(#SOUND_EXORCISM)
          animate_projectile(2)
          
          ;Damage
          Protected DungeonLevel.w = PlayerGetInLevel(*Player)\DungeonLevel
          Protected damage.w = 3 + DungeonLevel/3 + myRand(#RNG_PLAYER_DAMAGE, (DungeonLevel*2)/3)
          DamageMonster(*Player, *Monster, damage, #DAMAGE_TYPE_BANISH, #ENCHANT_MAGIC)
          DamagePlayer( *Player, 1, #DAMAGE_TYPE_TRUE, #ROD_OTHER )
          Disrupt_Invisibility(*Player)
        Else
          message("MESSAGE_0246",#COLOR_WHITE)
        EndIf
      Else
        message("MESSAGE_0409",#COLOR_WHITE)
      EndIf
    EndIf
  EndIf
  
EndProcedure

; --------------------------------------------------------------------------
;Mix potion
Procedure MixPotion(feld.w)
  
  Protected NewPotionID.w, i.w, KeyboardIndex.w
  Protected welche.w
  
  Protected  potionA.w = *CurrentPlayer\Inventory[feld]\ItemID
  Protected  potionB.w
    
  Protected NewList PotionList.w()
  
  ;Scan for mixable potions
  For i = 1 To *CurrentPlayer\MaxInventory 
    If Not *CurrentPlayer\Inventory[i]
      Continue
    EndIf
    
    ;Is this a valid potion?
    PotionB = *CurrentPlayer\Inventory[i]\ItemID    
    If item(PotionB)\type = #ITEMTYPE_POTION
      If item(PotionB)\attri1 <> item(potionA)\attri1
        AddElement(PotionList())
        PotionList() = i
      EndIf
    EndIf
    
  Next i
  
  ;No potions to mix with?
  If Not ListSize(PotionList())
    message("MESSAGE_0727", #COLOR_RED)
    ProcedureReturn
  EndIf
  
  
  ;Select potion to mix with
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    If LabyKeyPressed(#PB_Key_Down, 75)
      KeyboardIndex + 1
      KeyboardIndex % ListSize( PotionList() )
    EndIf
    
    If LabyKeyPressed(#PB_Key_Up, 75)
      KeyboardIndex - 1
      If KeyboardIndex < 0
        KeyboardIndex = ListSize( PotionList() ) - 1
      EndIf
    EndIf
    
    If LabyKeyPressed(#PB_Key_Left, 75)
      KeyboardIndex - 11
      If KeyboardIndex < 0
        KeyboardIndex = ListSize( PotionList() ) - 1
      EndIf
    EndIf
    
    If LabyKeyPressed(#PB_Key_Right, 75)
      KeyboardIndex + 11
      KeyboardIndex % ListSize( PotionList() )
    EndIf
    
    If something_changed
      Protected x.w, y.w, PotionID.w
      ClearScreen(0)
      
      draw_item(PotionA, 0, 0, 90, 64)
      MyDrawText(64, 10, GetItemName(*CurrentPlayer\Inventory[feld]) + " +", RGB(255, 128, 0))      
      
      y = 50
      x = 64
      i = 0
      PotionB = 0
      ForEach PotionList()
        Protected Color.l
        
        If MouseInput\x > x And MouseInput\x < x + 175 And MouseInput\y > y And MouseInput\y < y + 32
          Color = RGB(0, 255, 0)
          PotionB = *CurrentPlayer\Inventory[PotionList()]\ItemID
          If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
            KeyboardIndex = i
            Break 2
          EndIf
        ElseIf KeyboardIndex = i
          Color = RGB(255, 255, 0)
          If Not PotionB
            PotionB = *CurrentPlayer\Inventory[PotionList()]\ItemID
          EndIf
        Else
          Color = RGB(255, 255, 255)
        EndIf
        
        ;Draw potion name and icon
        PotionID = *CurrentPlayer\Inventory[PotionList()]\ItemID
        draw_item(PotionID, 0, 0, x, y+64)
        If *CurrentPlayer\know_item[PotionID]
          If item(PotionID)\attri1
            MyDrawText(x-20, y + 10, GetString(spells(item(PotionID)\attri1)\hash + "_name" ), Color)
          Else
            MyDrawText(x-20, y + 10, GetString("MESSAGE_0722"), Color)
          EndIf
        Else
          MyDrawText(x-20, y + 10, GetString("MESSAGE_0553"), Color)
        EndIf
        
        y + 32
        i + 1
        
        ;New row?
        If i % 11 = 0
          x + 232
          y = 50
        EndIf
        
      Next
      
      If DoButton(#BUTTON_ABORT, 500, 440, #PB_Key_Escape)
        ProcedureReturn
      EndIf
      
      If DoButton(#BUTTON_OK, 400, 440, #PB_Key_Return)
        Break
      EndIf      
      
      ;calculate result
      y = 0
      i = (potionA + potionB) % ( ArraySize(RandomPotionItems()) - 1 )
      For x = 0 To ArraySize(RandomPotionItems())
        If RandomPotionItems(x)\ItemID = potionA Or RandomPotionItems(x)\ItemID = potionB
          Continue ;skip both source potions
        EndIf
        If y = i
          NewPotionID = RandomPotionItems(x)\ItemID
          Break
        EndIf
        y + 1
      Next x
      

      If *CurrentPlayer\SkillsKnown[#SKILL_ALCHEMIE]
        x = 20
        y = 420
                
        MyDrawText(x, y, GetString(skills(#SKILL_ALCHEMIE)\hash + "_name" ), RGB(255, 128, 0))
        
        y + 32
        draw_item(NewPotionID, 0, 0, x+64, y+64)
        If item(NewPotionID)\attri1
          If Item(NewPotionID)\attri1 = #SPELL_HEROISM Or Item(NewPotionID)\attri1 = #SPELL_DIVINITY
            MyDrawText(x+32, y, GetString("MESSAGE_0732"), RGB(255, 0, 0))
          Else
            MyDrawText(x+32, y, GetString(spells(item(NewPotionID)\attri1)\hash + "_name" ), RGB(128, 255, 0))
          EndIf
        Else
          MyDrawText(x+32, y, GetString("MESSAGE_0722"), RGB(128, 255, 0))
        EndIf
        
      EndIf
            
      end_screen()
    EndIf
  
  ForEver
  
  ;End turn
  *CurrentPlayer\EndTurn = #True
  
  ;Remove both mixed potions
  RemoveInventoryItem(feld)
  SelectElement(PotionList(), KeyboardIndex)
  RemoveInventoryItem(PotionList())
  
  ;Does it blow up? (15% chance for non-alchemists)
  If Item(NewPotionID)\attri1 = #SPELL_HEROISM Or Item(NewPotionID)\attri1 = #SPELL_DIVINITY Or
     (Not *CurrentPlayer\SkillsKnown[#SKILL_ALCHEMIE] And get_chance(#CHANCE_PERCENT) < 15)
    LabyPlaySound(#SOUND_CANNON)
    message("MESSAGE_0732", #COLOR_RED)
    DamagePlayer( *CurrentPlayer, 2, #DAMAGE_TYPE_FIRE, #ROD_EXPLOSION )
  Else
    LabyPlaySound(#SOUND_FILLUP)
    AddBackpackItem(*CurrentPlayer, SpawnItem(NewPotionID), #ITEM_GET_SELFMADE)
    ;AddMessage( GetString("MESSAGE_0733") + " (" + spells(item(NewPotionID)\attri1)\name[language] + ")", #COLOR_PURPLE )
  EndIf
  
EndProcedure


; --------------------------------------------------------------------------

Procedure alchemie(feld.w)
  
  Protected NewPotionID.w
  
  If *CurrentPlayer\SkillsKnown[#SKILL_ALCHEMIE]
    ;Remove mushroom
    RemoveInventoryItem(feld)
    
    ;Create potion
    NewPotionID = get_chance(#CHANCE_ALCHEMY)
    AddBackpackItem(*CurrentPlayer, SpawnItem(NewPotionID), #ITEM_GET_SELFMADE ) 
    
    ;End turn
    LabyPlaySound(#SOUND_FILLUP)
    ;If item(NewPotionID)\attri1
    ;  AddMessage( GetString("MESSAGE_0733") + " (" + spells(item(NewPotionID)\attri1)\name[language] + ")", #COLOR_PURPLE )    
    ;Else
    ;  AddMessage( GetString("MESSAGE_0733") + " (" + GetString("MESSAGE_0722") + ")", #COLOR_PURPLE )          
    ;EndIf
    *CurrentPlayer\EndTurn = #True
  EndIf
  
EndProcedure

; --------------------------------------------------------------------------

Procedure BrewAlcohol(slot.w)
  
  Protected ItemID.w
  
  If *CurrentPlayer\SkillsKnown[#SKILL_DRUNKEN_MASTER]

    
    Select *CurrentPlayer\Inventory[slot]
      ;Grapes or Cherries -> Wine
      Case #OBJECT_TRAUBEN, #OBJECT_KIRSCHEN
        ItemID = #OBJECT_WEIN
        
      ;Bread -> Beer
      Case #OBJECT_BROT
        ItemID = #OBJECT_BIER
        
      ;Honey -> Mead
      Case #OBJECT_HONIG
        ItemID = #OBJECT_HONIG
        
      ;Apple or Pear -> Cider
      Case #OBJECT_APFEL, #OBJECT_APFEL_GRUEN, #OBJECT_BIRNE
        ItemID = #OBJECT_CIDER
        
      Default
        ;Invalid item
        LabyPlaySound(#SOUND_ERROR)
        
    EndSelect
    
    If ItemID
      ;Remove food item
      RemoveInventoryItem(slot)
          
      ;Create alcohol
      AddBackpackItem(*CurrentPlayer, SpawnItem(ItemID), #ITEM_GET_SELFMADE) 
      
      ;End turn
      LabyPlaySound(#SOUND_FILLUP)
      *CurrentPlayer\EndTurn = #True
    EndIf

  EndIf
  
EndProcedure

; --------------------------------------------------------------------------

Procedure stealing()
  
  Shared spell_x, spell_y
  
  If select_field(#LOS_NORMAL, 1)
    Protected *Monster.monster_type = GetTileMonster(*CurrentPlayer\character_x+spell_x,*CurrentPlayer\character_y+spell_y, PlayerGetInLevel(*CurrentPlayer) )
    Protected mon_no.w
    
    If *Monster
      mon_no = *Monster\number
      
      ;Only steal from humanoid creatures (and only once)
      If (Not (*Monster\flags & #MONSTERFLAG_PICKPOCKET))  And
         (Not MonsterHasTrait(mon_no, #MONSTERABILITY_NO_PICKPOCKET)) And 
         MonsterHasType(mon_no, #TYPE_HUMAN)
        If Not GetBackpackspace()
          message("MESSAGE_0428", #COLOR_BLUE)
        Else
          If *Monster\status = #MONSTERSTATUS_ALERT
            message("MESSAGE_0522", #COLOR_BLUE)
          Else
            *CurrentPlayer\EndTurn = #True
  
            ;Calculate chance to steal
            Protected stehl.w = (PlayerGetDexterity(*CurrentPlayer) * 8) + (PlayerGetLuck(*CurrentPlayer) * 6)
            
            ;Blind monsters gives +50%
            If *Monster\status = #MONSTERSTATUS_BLIND
              stehl + 50
            EndIf
            
            ;Sleeping monsters gives +30%
            If *Monster\status = #MONSTERSTATUS_SCHLAEFT
              stehl = stehl + 30
            EndIf
            
            ;Equipment bonus to steal
            stehl + *CurrentPlayer\diebstahlgegenstand
            
            ;Max 90% total
            If stehl > 90
              stehl = 90
            EndIf
            
            ;Did we succeed?
            Protected obje.w
            If get_chance(#CHANCE_PERCENT) < stehl
              Protected TreasureLevel.w = monster(mon_no)\minlevel + PlayerGetLuck(*CurrentPlayer)
              Protected *Item.item_type
              
              ;Treasure depends on monster
              If MonsterHasTrait(mon_no, #MONSTERABILITY_HAT_MAG_SCHATZ) And get_chance(#CHANCE_TREASURE) < 80 + PlayerGetLuck(*CurrentPlayer)
                obje = GenerateMagicTreasure(TreasureLevel)
              ElseIf MonsterHasTrait(mon_no, #MONSTERABILITY_HAT_SCHATZ) And get_chance(#CHANCE_TREASURE) < 50 + PlayerGetLuck(*CurrentPlayer)
                obje = GenerateUncommonTreasure(TreasureLevel)
              Else
                obje = GenerateMundaneTreasure(TreasureLevel)
              EndIf
              *Item = SpawnItem(obje)
              AddBackpackItem(*CurrentPlayer, *Item, #ITEM_GET_STEAL)
              
             ;This monster cannot be stolen from again
             *Monster\flags = *Monster\flags | #MONSTERFLAG_PICKPOCKET
             
            Else
              message("MESSAGE_0261",#COLOR_BLUE)
              *Monster\status = #MONSTERSTATUS_ALERT
            EndIf
          EndIf ; alert?
        EndIf ;backpack full
      Else
        message("MESSAGE_0197",#COLOR_BLUE) ;monster can not be robbed
      EndIf
    EndIf
  EndIf  
  
EndProcedure

; --------------------------------------------------------------------------
Procedure ActivateSkill( SkillID.w )
  Protected target.w, newStyle.w = 0
  Shared xPos.w, yPos.w
  
  Select SkillID
      
      ;Climb
    Case #SKILL_KLETTERN
      ClimbDown(*CurrentPlayer)
      
      ;Mystic Attack
    Case #SKILL_MYSTISCHE_ATTACKE
      MysticAttack(*CurrentPlayer)
      
    Case #SKILL_ARCANE_SHOT
      FireRangedWeapon(*CurrentPlayer, 2)
      
      ;Crafting
    Case #SKILL_SCHMIEDEKUNST, #SKILL_PFEILMACHER
      EnchantWeapon(*CurrentPlayer\SkillsKnown[#SKILL_SCHMIEDEKUNST], *CurrentPlayer\SkillsKnown[#SKILL_PFEILMACHER]) 
      
      ;Poison Weapon
    Case #SKILL_GIFTKENNTNIS
      target = select_inventory("MESSAGE_0557")
      If target And *CurrentPlayer\Inventory[target]
        
        ;Make sure it was a valid poison that was selected
        If #False ; item(*CurrentPlayer\Inventory[target]\ItemID)\attri1 = #POTION_STRONG_POISON Or item(*CurrentPlayer\Inventory[target]\ItemID)\attri1 = #POTION_WEAK_POISON
          If PoisonWeapon()
            RemoveInventoryItem(target)
          EndIf
          
          ;Not poison!
        Else
          message("MESSAGE_1049", #COLOR_RED)          
        EndIf
      EndIf
      
    Case #SKILL_THAUMATURGIE
      target = select_inventory("MESSAGE_0604")
      If target And *CurrentPlayer\Inventory[target]
        
        ;Convert a gem into a wand/staff
        If item(*CurrentPlayer\Inventory[target]\ItemID)\type = #ITEMTYPE_EMERALD
          CraftWand(target)
          
          ;Not a gem!
        Else
          message("MESSAGE_0605", #COLOR_RED)          
        EndIf
        
      EndIf
      
      ;Alchemy
    Case #SKILL_ALCHEMIE
      target = select_inventory("MESSAGE_0569")
      If target And *CurrentPlayer\Inventory[target]
        Protected ItemID.w = *CurrentPlayer\Inventory[target]\ItemID
        
        ;Brew potion
        If item(ItemID)\type = #ITEMTYPE_MUSHROOM
          alchemie(target)
          
          ;Mix potion
        ElseIf item(ItemID)\type = #ITEMTYPE_POTION
          MixPotion(target)
          
          ;Wrong item type
        Else
          message("MESSAGE_1049", #COLOR_RED)
        EndIf
      EndIf
            
    ;Brew Alcohol
    Case #SKILL_DRUNKEN_MASTER
      target = select_inventory("MESSAGE_BREW_ALCOHOL")
      If target And *CurrentPlayer\Inventory[target]
        ItemID.w = *CurrentPlayer\Inventory[target]\ItemID
        
        ;Brew potion
        If item(ItemID)\type = #ITEMTYPE_ALCOHOLIC
          BrewAlcohol(target)
          
        ;Wrong item type
        Else
          message("MESSAGE_1049", #COLOR_RED)
        EndIf
      EndIf
      
      ;Pick Pockets
    Case #SKILL_PICK_POCKETS
      stealing()
      
      ;Combat techniques
    Case #SKILL_KAMPFTECHNIKEN
      ChangeFightingStyle( 1 )
      GenerateEffectList(*CurrentPlayer)
    Case #SKILL_FIGHTSTYLE_NORMAL To #SKILL_FIGHTSTYLE_DEFENSIVE ;some styles have no requirements
      newStyle = #FIGHTSTYLE_NORMAL + SkillId - #SKILL_FIGHTSTYLE_NORMAL 
    Case #SKILL_FIGHTSTYLE_SUNDER_HAMMER         ;Hammer
      If PlayerHasWeaponClass(*CurrentPlayer, #CLASS_HAMMER)
        newStyle = #FIGHTSTYLE_SUNDER_HAMMER
      EndIf
    Case #SKILL_FIGHTSTYLE_IMPALE_SPEAR          ;Spear
      If PlayerHasWeaponClass(*CurrentPlayer, #CLASS_POLEARM)
        newStyle = #FIGHTSTYLE_IMPALE_SPEAR
      EndIf
    Case #SKILL_FIGHTSTYLE_WHIRLING_BLADE        ;Longblade
      If PlayerHasWeaponClass(*CurrentPlayer, #CLASS_LONGBLADE)
        newStyle = #FIGHTSTYLE_WHIRLING_BLADE
      EndIf
    Case #SKILL_FIGHTSTYLE_STAFF_DEFENSE         ;Staff
      If PlayerHasWeaponClass(*CurrentPlayer, #CLASS_POLEARM)
        newStyle = #FIGHTSTYLE_STAFF_DEFENSE
      EndIf
    Case #SKILL_FIGHTSTYLE_SWIFTBLADE            ;Shortblade
      If PlayerHasWeaponClass(*CurrentPlayer, #CLASS_SHORTBLADE)
        newStyle = #FIGHTSTYLE_SWIFTBLADE
      EndIf
    Case #SKILL_FIGHTSTYLE_HIDDEN_BLADE          ;Dagger
      If PlayerHasWeaponClass(*CurrentPlayer, #CLASS_DAGGER)
        newStyle = #FIGHTSTYLE_HIDDEN_BLADE
      EndIf
    Case #SKILL_FIGHTSTYLE_SWEEPING_ATTACK       ;Polearm
      If PlayerHasWeaponClass(*CurrentPlayer, #CLASS_POLEARM)
        newStyle = #FIGHTSTYLE_SWEEPING_ATTACK
      EndIf
    Case #SKILL_FIGHTSTYLE_RECKLESS_ATTACK       ;Axe
      If PlayerHasWeaponClass(*CurrentPlayer, #CLASS_AXE)
        newStyle = #FIGHTSTYLE_RECKLESS_ATTACK
      EndIf

     
      ;Dismiss creature
    Case #SKILL_DISMISS
      KillPlayer(*CurrentPlayer)
      message("MESSAGE_0667", #COLOR_YELLOW)
      
      ;Increase spellweaving
    Case #SKILL_ZAUBERWEBEN_PLUS
      *CurrentPlayer\spellweaving + 1
      If *CurrentPlayer\spellweaving > 9
        *CurrentPlayer\spellweaving = 1
      EndIf
      GenerateEffectList(*CurrentPlayer)
      UpdateQuickbarSpells(*CurrentPlayer) ;grey or not
      
      ;Display text message for current spell weaving level
      ;AddMessage(skills(#SKILL_ZAUBERWEBEN)\name[language] + ": " + Str(*CurrentPlayer\spellweaving), #COLOR_ORANGE)

    Case #SKILL_ZAUBERWEBEN_MINUS
      *CurrentPlayer\spellweaving - 1
      If *CurrentPlayer\spellweaving = 0
        *CurrentPlayer\spellweaving = 9
      EndIf
      GenerateEffectList(*CurrentPlayer)
      UpdateQuickbarSpells(*CurrentPlayer) ;grey or not
     
    Case #SKILL_LEYKONTAKT
      PlayerCastSpell(*CurrentPlayer, #SPELL_LEYLINES, #True)

    Case #SKILL_HEILKUNDE
      PlayerCastSpell(*CurrentPlayer, #SPELL_FIRST_AID, #True)

      ;Diplomacy
    Case #SKILL_DIPLOMACY
      If select_field(#LOS_NORMAL, 1)
        Protected *Monster.monster_type = GetTileMonster(xPos, yPos, PlayerGetInLevel(*CurrentPlayer))
        If *Monster
          If (MonsterHasType(*Monster\number, #TYPE_HUMAN) Or MonsterHasType(*Monster\number, #TYPE_DRAGON) Or MonsterHasType(*Monster\number, #TYPE_DEMON) Or MonsterHasType(*Monster\number, #TYPE_ANGEL) Or MonsterHasType(*Monster\number, #TYPE_UNDEAD)) And *Monster\status <> #MONSTERSTATUS_FREUND
            BribeMonster(*Monster)
          Else
            message("MESSAGE_0750", #COLOR_RED)
          EndIf
        Else
          message("MESSAGE_0600", #COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SKILL_ARCANE_WRITINGS
      CraftScroll()
      
    Case #SKILL_SCHLEICHEN
      If Not *CurrentPlayer\schleichen And Not *CurrentPlayer\SkillsKnown[#SKILL_NO_SNEAK] And *CurrentPlayer\charge < 1
        *CurrentPlayer\schleichen = #True
        *CurrentPlayer\charge = 0
        If *CurrentPlayer\Speed > PlayerGetMaxSpeed(*CurrentPlayer)
          *CurrentPlayer\Speed = PlayerGetMaxSpeed(*CurrentPlayer)
        EndIf
      Else
        *CurrentPlayer\schleichen = #False
      EndIf
      GenerateEffectList(*CurrentPlayer)
      LabyDelay(Options\delay_animation)

    Case #SKILL_BOGENSCHIESSEN
      FireRangedWeapon(*CurrentPlayer, #True)

    Case #SKILL_MONSTERKUNDE
      ExamineTile()

    Case #SKILL_STURMANGRIFF
      If *CurrentPlayer\SkillsKnown[#SKILL_STURMANGRIFF]
        If *CurrentPlayer\charge > 0 ;end charge -> end the turn
          *CurrentPlayer\EndTurn = #True
        Else ; 0 = off  <-> -1 = on, but did not commit to a moving direction so can still be turned off again
          *CurrentPlayer\charge = - 1 - *CurrentPlayer\charge 
          *CurrentPlayer\schleichen = #False
          GenerateEffectList(*CurrentPlayer)
        EndIf
      EndIf

    Case #SKILL_VAMPIRISM
      PlayerCastSpell(*CurrentPlayer, #SPELL_BATSHAPE_VAMPIRE)
  EndSelect
  
  If newStyle
    If *CurrentPlayer\Style = newStyle
      *CurrentPlayer\Style = #FIGHTSTYLE_NORMAL
    Else
      *CurrentPlayer\Style = newStyle
    EndIf
    GenerateEffectList(*CurrentPlayer)
  EndIf
EndProcedure

; --------------------------------------------------------------------------
Procedure DoSkillSelectionScreen(*Player.character_data = #Null)
  Protected Abort.b
  Protected x.w, y.w, DragSkillID.w, UseSkill.w, ItemID.w, KeyboardSkill.w, i.w
  Protected NewList SkillList.w()
  Protected target.w

  Protected slotfillmode.b = #True
  If *Player = #Null
    *Player = *CurrentPlayer
    slotfillmode.b = #False
  EndIf

  ;Dismiss creature?
  If *Player\SkillsKnown[#SKILL_DISMISS]
    AddElement( SkillList() )
    SkillList() = #SKILL_DISMISS
  EndIf

  If *Player\SkillsKnown[#SKILL_STURMANGRIFF]
    AddElement( SkillList() )
    SkillList() = #SKILL_STURMANGRIFF
  EndIf

  ;ranged attack , emulating "F" key press via quickslot
  If Not *Player\SkillsKnown[#SKILL_CLUMSY]
    AddElement( SkillList() )
    SkillList() = #SKILL_BOGENSCHIESSEN
  EndIf

  ;Player has arcane shot
  If *Player\SkillsKnown[#SKILL_ARCANE_SHOT]
    AddElement( SkillList() )
    SkillList() = #SKILL_ARCANE_SHOT
  EndIf

  ;sneaking
  If Not *Player\SkillsKnown[#SKILL_NO_SNEAK]
    AddElement( SkillList() )
    SkillList() = #SKILL_SCHLEICHEN
  EndIf

  ;Player has mystic attack?
  If *Player\SkillsKnown[#SKILL_MYSTISCHE_ATTACKE]
    AddElement( SkillList() )
    SkillList() = #SKILL_MYSTISCHE_ATTACKE
  EndIf
  
  ;Player has Pick Pocket
  If *Player\SkillsKnown[#SKILL_PICK_POCKETS]
    AddElement( SkillList() )
    SkillList() = #SKILL_PICK_POCKETS
  EndIf
  
  ;Leylines
  If *Player\SkillsKnown[#SKILL_LEYKONTAKT]
    AddElement( SkillList() )
    SkillList() = #SKILL_LEYKONTAKT
  EndIf
  
  ;first aid
  If *Player\SkillsKnown[#SKILL_HEILKUNDE]
    AddElement( SkillList() )
    SkillList() = #SKILL_HEILKUNDE
  EndIf
  
  ;vampire natural batshape
  If *Player\SkillsKnown[#SKILL_VAMPIRISM]
    AddElement( SkillList() )
    SkillList() = #SKILL_VAMPIRISM
  EndIf
  
  ;Player has Spellweaving
  If *Player\SkillsKnown[#SKILL_ZAUBERWEBEN]
    AddElement( SkillList() )
    SkillList() = #SKILL_ZAUBERWEBEN_PLUS
    AddElement( SkillList() )
    SkillList() = #SKILL_ZAUBERWEBEN_MINUS
  EndIf
    
  ;Player has Drunken Master
  If *Player\SkillsKnown[#SKILL_DRUNKEN_MASTER]
    AddElement( SkillList() )
    SkillList() = #SKILL_DRUNKEN_MASTER
  EndIf
  
  ;Player has Diplomacy
  If *Player\SkillsKnown[#SKILL_DIPLOMACY]
    AddElement( SkillList() )
    SkillList() = #SKILL_DIPLOMACY
  EndIf
  
  ;Player has Fighting Styles
  If *Player\SkillsKnown[#SKILL_KAMPFTECHNIKEN]
    For i = #SKILL_FIGHTSTYLE_NORMAL To #SKILL_FIGHTSTYLE_RECKLESS_ATTACK
      AddElement( SkillList() )
      SkillList() = i
    Next i
  EndIf
  
  ;Player has climb skill?
  If *Player\SkillsKnown[#SKILL_KLETTERN] Or #DEBUG_SWITCH_EASYCLIMB
    AddElement( SkillList() )
    SkillList() = #SKILL_KLETTERN
  EndIf
  
  ;Arcane Writings
  If *Player\SkillsKnown[#SKILL_ARCANE_WRITINGS]
    AddElement( SkillList() )
    SkillList() = #SKILL_ARCANE_WRITINGS
  EndIf

  ;Player has Thamaturugy
  If *Player\SkillsKnown[#SKILL_THAUMATURGIE]
    AddElement( SkillList() )
    SkillList() = #SKILL_THAUMATURGIE
  EndIf
  
  ;Player has Crafting
  If *Player\SkillsKnown[#SKILL_SCHMIEDEKUNST]
    AddElement( SkillList() )
    SkillList() = #SKILL_SCHMIEDEKUNST
  EndIf
  
  ;Player has alchemy
  If *Player\SkillsKnown[#SKILL_ALCHEMIE]
    AddElement( SkillList() )
    SkillList() = #SKILL_ALCHEMIE
  EndIf
  
  ;Player has Fletchery
  If *Player\SkillsKnown[#SKILL_PFEILMACHER]
    AddElement( SkillList() )
    SkillList() = #SKILL_PFEILMACHER
  EndIf
  
  ;Player has Poison Weapon
  If *Player\SkillsKnown[#SKILL_GIFTKENNTNIS]
    AddElement( SkillList() )
    SkillList() = #SKILL_GIFTKENNTNIS
  EndIf

  ;anybody can look at things
  AddElement( SkillList() )
  SkillList() = #SKILL_MONSTERKUNDE

  ;Add cancel button
  ;AddElement( SkillList() )
  ;SkillList() = 0
  
  Protected skillcount.i = ListSize( SkillList() ) 
  Protected row_count.i = (skillcount + 2 ) / 3
  Protected column_count.i = Min( 3 , skillcount)

  ;calculate proper grid size (border frame is 17 pixels)
  Protected v_size = 10*32
  Protected h_size = 640 - 17

  Protected x_dist.i = h_size / column_count
  Protected y_dist.i = v_size / row_count
  Protected skillpos.i, act_pos.i = 0
  Protected skilldescribe.i = 0

  If slotfillmode
    ResetList(SkillList())
    For skillpos = 1 To skillcount
      NextElement(SkillList())
      SetQuickbarSlot(*Player, skillpos, #QUICKBAR_SKILL, SkillList())
    Next skillpos
    ProcedureReturn
  EndIf  

  something_changed = #True ;force initial screen drawing 
  
  Repeat

    If Not ReadInput() : Continue : EndIf

    ClearScreen(0)
    
    ; #abort button
    If DoButton(#BUTTON_ABORT, 640-120, 480-35, #PB_Key_Escape) Or (MouseInput\RightButton And Not MouseInput\RightButton_wait_release)
      MouseInput\RightButton_wait_release = #True
      ProcedureReturn
    EndIf
    
    If LabyKeyPressed(#PB_Key_Right,150)
      act_pos = ( act_pos + 1 ) % skillcount
      skilldescribe = act_pos
    EndIf
    If LabyKeyPressed(#PB_Key_Left,150)
      act_pos = ( act_pos - 1 + skillcount ) % skillcount
      skilldescribe = act_pos
    EndIf
    If LabyKeyPressed(#PB_Key_Down,150)
      act_pos = ( act_pos + column_count ) % skillcount
      skilldescribe = act_pos
    EndIf
    If LabyKeyPressed(#PB_Key_Up,150)
      act_pos = ( act_pos - column_count + skillcount ) % skillcount
      skilldescribe = act_pos
    EndIf

    If LabyKeyPressed(#PB_Key_Return)
      SelectElement(SkillList(), act_pos)
      UseSkill = SkillList()
      Break
    EndIf

    ; function keys
    If LabyKeyPressed(#PB_Key_LeftShift, -1) Or LabyKeyPressed(#PB_Key_RightShift, -1)
      ; With shift, we use f1-f10 For selection of quickspell row
      For i = 0 To 9
        If LabyKeyPressed(Fkey(i+1))
          ;Set new quickspell row
          *Player\QuickbarRow = (i) * 10
        EndIf
      Next i
    Else
      ;Assign quickbutton with 0-9 and F1-F10
      For i = 1 To 10
        If LabyKeyPressed(numkey(i)) Or LabyKeyPressed(Fkey(i))
          SelectElement(SkillList(), act_pos)
          If SkillList() <> 0
            SetQuickbarSlot(*Player, i, #QUICKBAR_SKILL, SkillList())
          EndIf
        EndIf
      Next
    EndIf
    
    If something_changed
      Protected mousemoved.i = #False
      If MouseInput\x_old <> MouseInput\x Or MouseInput\y_old <> MouseInput\y
        mousemoved = #True
      EndIf

      ;Drop skill on quickbar?
      If Not MouseInput\LeftButton And DragSkillID 
        MouseInput\LeftButton_wait_release = #True
        
        If MouseInput\x > 23 And MouseInput\y > 447 And MouseInput\x < 23+32*#MAX_QUICKBAR And MouseInput\y < 447+32
          x = 23
          
          ;Find out to which slot
          For i = 1 To #MAX_QUICKBAR
            If MouseInput\x > x And MouseInput\x < x+32
              SetQuickbarSlot(*Player, i, #QUICKBAR_SKILL, DragSkillID)
              Break
            EndIf
            x + 32
          Next
          DragSkillID = 0
        EndIf
      EndIf

      Protected s.f = 0.45 ;scalar to determine box size
      ;laby_rahmen(1,#False)
      RenderQuickbar(*Player, Bool(DragSkillID = 0))
      
      ResetList(SkillList())
      For skillpos = 0 To skillcount-1
        NextElement(SkillList())
        y = 20 + (  skillpos / column_count ) * y_dist + y_dist / 2
        x = (  skillpos % column_count ) * x_dist + x_dist / 2 
        If MouseInput\x > x - x_dist*s And MouseInput\x < x + x_dist*s And MouseInput\y > y - y_dist*s And MouseInput\y < y + y_dist*s
          ;mouse is over
          MyFrameBox(x - x_dist*s, y - 18, x_dist*2*s, 18*2, RGB(255,255,0))
          If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release And Not DragSkillID
            ;clicked on
            MouseInput\LeftButton_wait_release = #True
            DragSkillID = SkillList()
            ;Break 2
          EndIf
          ;Release skill on itself -> activate it
          If Not MouseInput\LeftButton And DragSkillID = SkillList()
            MouseInput\LeftButton_wait_release = #True
            UseSkill = DragSkillID
            DragSkillID = 0
          EndIf
          ;describe skill?          
          If mousemoved
            skilldescribe = skillpos
          EndIf
        EndIf
        If skillpos = act_pos
          ;text cursor
          MyFrameBox(x - x_dist*s + 1, y - 18 + 1, x_dist*2*s - 2 , 18*2 - 2, RGB(0,255,0))
        EndIf

        DrawSkillIcon(x-90, y -15, SkillList())
        MyDrawText(x-55, y-10 , GetString(skills(SkillList())\hash + "_name" ), RGB(255, 255, 255), x_dist-40, #False)
        If skillpos = skilldescribe
          DescribeSkill(SkillList(),18)
        EndIf  
      Next skillpos
      
      ;Drop skill in thin air?
      If Not MouseInput\LeftButton And DragSkillID
        DragSkillID = 0
      EndIf
      
      end_screen(0, 0, 0, DragSkillID)
    EndIf
    
  Until UseSkill
  
  ;Did we use a skill?
  If UseSkill
    ActivateSkill(UseSkill)
  EndIf
  
EndProcedure


; --------------------------------------------------------------------------

Procedure ChangeFightingStyle( style_diff.w, *Player.character_data = #Null)
  
  If *Player = #Null
    *Player = *CurrentPlayer
  EndIf
  
  *Player\style = *Player\style + style_diff
  
  If style_diff < 0
    If *Player\style < 0
      *Player\style = #MAX_FIGHTSTYLES
    EndIf
    If *Player\style = #FIGHTSTYLE_RECKLESS_ATTACK And Not PlayerHasWeaponClass(*Player, #CLASS_AXE)
      *Player\style = *Player\style - 1 
    EndIf 
    If *Player\style = #FIGHTSTYLE_SWEEPING_ATTACK And Not PlayerHasWeaponClass(*Player, #CLASS_POLEARM)
      *Player\style = *Player\style - 1
    EndIf
    If *Player\style = #FIGHTSTYLE_HIDDEN_BLADE And Not PlayerHasWeaponClass(*Player, #CLASS_DAGGER)
      *Player\style = *Player\style - 1
    EndIf
    If *Player\style = #FIGHTSTYLE_SWIFTBLADE And Not PlayerHasWeaponClass(*Player, #CLASS_SHORTBLADE)
      *Player\style = *Player\style - 1
    EndIf
    If *Player\style = #FIGHTSTYLE_STAFF_DEFENSE And Not PlayerHasWeaponClass(*Player, #CLASS_POLEARM)
      *Player\style = *Player\style - 1
    EndIf
    If *Player\style = #FIGHTSTYLE_WHIRLING_BLADE And Not PlayerHasWeaponClass(*Player, #CLASS_LONGBLADE)
      *Player\style = *Player\style - 1
    EndIf
    If *Player\style = #FIGHTSTYLE_IMPALE_SPEAR And Not PlayerHasWeaponClass(*Player, #CLASS_POLEARM)
      *Player\style = *Player\style - 1
    EndIf
    If *Player\style = #FIGHTSTYLE_SUNDER_HAMMER And Not PlayerHasWeaponClass(*Player, #CLASS_HAMMER)
      *Player\style = *Player\style - 1
    EndIf
  ElseIf style_diff > 0
    If *Player\style = #FIGHTSTYLE_SUNDER_HAMMER And Not PlayerHasWeaponClass(*Player, #CLASS_HAMMER)
      *Player\style = *Player\style + 1 
    EndIf 
    If *Player\style = #FIGHTSTYLE_IMPALE_SPEAR And Not PlayerHasWeaponClass(*Player, #CLASS_POLEARM)
      *Player\style = *Player\style + 1 
    EndIf 
    If *Player\style = #FIGHTSTYLE_WHIRLING_BLADE And Not PlayerHasWeaponClass(*Player, #CLASS_LONGBLADE)
      *Player\style = *Player\style + 1 
    EndIf 
    If *Player\style = #FIGHTSTYLE_STAFF_DEFENSE And Not PlayerHasWeaponClass(*Player, #CLASS_POLEARM)
      *Player\style = *Player\style + 1 
    EndIf 
    If *Player\style = #FIGHTSTYLE_SWIFTBLADE And Not PlayerHasWeaponClass(*Player, #CLASS_SHORTBLADE)
      *Player\style = *Player\style + 1 
    EndIf 
    If *Player\style = #FIGHTSTYLE_HIDDEN_BLADE And Not PlayerHasWeaponClass(*Player, #CLASS_DAGGER) 
      *Player\style = *Player\style + 1 
    EndIf 
    If *Player\style = #FIGHTSTYLE_SWEEPING_ATTACK And Not PlayerHasWeaponClass(*Player, #CLASS_POLEARM)
      *Player\style = *Player\style + 1 
    EndIf 
    If *Player\style = #FIGHTSTYLE_RECKLESS_ATTACK And Not PlayerHasWeaponClass(*Player, #CLASS_AXE)
      *Player\style = *Player\style + 1 
    EndIf 
    If *Player\style > #MAX_FIGHTSTYLES
      *Player\style = 0 
    EndIf
  EndIf
  
  ;Tell players what changed
  If style_diff
    Protected Message$
    Message$ = GetString(skills(#SKILL_KAMPFTECHNIKEN)\hash + "_name" ) + ": " + GetString(skills(#SKILL_FIGHTSTYLE_NORMAL+*Player\style)\hash + "_name" )
    AddMessage(*Player, Message$, #COLOR_ORANGE)
  EndIf
  
EndProcedure

; IDE Options = PureBasic 5.10 (Linux - x86)
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 615
; FirstLine = 600
; Folding = ---
; EnableXP
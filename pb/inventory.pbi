; --------------------------------------------------------------------------
Procedure SpawnItem( ItemID.w, Amount.w = -1, Status.w = 0, PowerLevel.w = -1, Durability = #PB_Default, Duration.w = 0, Enchantments.q = #PB_Default )
  Define *Item.item_type
  
  ;Allocate some memory for this item
  *Item = AllocateMemory(SizeOf(item_type))
  
  ;Dont spawn duplicate unique items. Spawn food instead if that happens
  If item(ItemID)\unique And FindMapElement( Game\UniqueItems(), item(ItemID)\hash )
    ItemID = GenerateRandomItem(#ITEMTYPE_FOOD, #False, #MAXLEVELS)
  EndIf
  
  ;Get default durability?
  If Durability = #PB_Default
    Durability = item(ItemID)\MaxDurability
  EndIf
  
  ;Get default enchantments?
  If Enchantments = #PB_Default
    Enchantments = item(ItemID)\BaseEnchantments
  EndIf
  
  If Amount = -1 ;set default amount to stacksize for ammunition, and to one else
    If item(ItemID)\type = #ITEMTYPE_AMMUNITION
      Amount = item(ItemID)\attri1
    Else
      Amount = 1
    EndIf
  EndIf

  ;Set base values
  *Item\ItemID = ItemID
  *Item\Amount = Amount
  *Item\Status = Status
  *Item\PowerLevel = PowerLevel
  *Item\Durability = Durability
  *Item\Enchantments = Enchantments
  *Item\Duration = Duration

  If Not *Item\Status And *Item\PowerLevel = -1
    
    ;Randomize spells in scrolls
    If ItemID = #OBJECT_SCHRIFTROLLE
      
      *Item\Status = get_chance(#CHANCE_SCROLL)  ;next random scroll
      
      ;Power level of scroll
      *Item\Powerlevel = 5 + MyRand(#RNG_PLAYER_DAMAGE,10)
      
      ;Randomize Lore Type in Lore books
    ElseIf ItemID = #OBJECT_BUCH3
      *Item\Status = MyRand(#CHANCE_PERCENT,7)+1
      
      ;Randomize summon creature contained in bottle
    ElseIf ItemID = #OBJECT_ALPTRAEUME
     *Item\Status = #SPELL_SUMMON_HOMUNKULUS+MyRand(#CHANCE_TREASURE,8)
     *Item\Powerlevel = 1 + MyRand(#CHANCE_TREASURE,11) 

      ;Randomize song contained in box
    ElseIf ItemID = #OBJECT_MUSIC_BOX
     Protected i.w,j.w
     j = MyRand(#CHANCE_TREASURE,11)
     For i = 1 To #NR_OF_SPELLS
       If spells(i)\school = #SCHOOL_BARD
         ;PrintN(Str(j)+" : "+spells(i)\hash)
         If j = 0
           *Item\Status = i
           Break
         EndIf
         j = j - 1
       EndIf
     Next i
     *Item\Powerlevel = Max(20,PowerLevel)

      ;Randomize quality
    ElseIf item(ItemID)\qualitaet = #QUALITY_LOW
      *Item\Powerlevel = get_chance(#CHANCE_POWERLEVEL)
    ElseIf item(ItemID)\qualitaet = #QUALITY_HIGH
      *Item\Powerlevel = 2*get_chance(#CHANCE_POWERLEVEL)
    ElseIf item(ItemID)\qualitaet = #QUALITY_DURATION
      *Item\Powerlevel =  item(ItemID)\attri3
    Else 
      *Item\Powerlevel = 0
    EndIf
    
    ;charges torch etc
    If item(ItemID)\qualitaet = #QUALITY_CHARGED Or item(ItemID)\qualitaet = #QUALITY_DURATION
      *Item\Status = item(ItemID)\attri1
    EndIf
    
  EndIf
  
  ; add to unique list
  If item(ItemID)\unique
    Protected Name$ = item(ItemID)\hash
    Game\UniqueItems(Name$) = ItemID
  EndIf
  
  ;Return the pointer to our new item
  ProcedureReturn *Item
EndProcedure

; --------------------------------------------------------------------------
;Returns the appropiate name for the specified item depending if it is identified or not
Procedure.s GetItemName(*Item.item_type, FullName.b = #False)
  
  ;Unidentified item
  If Not FullName And Not *Item\Identified
    Select item(*Item\ItemID)\type
        
      Case #ITEMTYPE_SCROLL
        ProcedureReturn GetString("MESSAGE_0584")
        
      Case #ITEMTYPE_MUSHROOM
        ProcedureReturn GetString("MESSAGE_0585") + " (" + GetString("MESSAGE_0553") +  ")" 
        
      Case #ITEMTYPE_POTION
        ProcedureReturn GetString("MESSAGE_0586")
        
      Case #ITEMTYPE_READING_BOOK
        ProcedureReturn GetString("MESSAGE_unknown_book")
        
      Default
        FullName = #True
        
    EndSelect
  Else
    FullName = #True
  EndIf
  
  ;We know full item name (identified)
  If FullName
    Select item(*Item\ItemID)\type
        
      Case #ITEMTYPE_MUSHROOM
        If item(*Item\ItemID)\attri1
          ProcedureReturn GetString("MESSAGE_0585") + " (" + GetString( spells(item(*Item\ItemID)\attri1)\hash + "_name" ) +  ")"    
        Else
          ProcedureReturn GetString("MESSAGE_0585") + " (" + GetString("MESSAGE_0722") +  ")"    
        EndIf
        
      Case #ITEMTYPE_POTION
        If item(*Item\ItemID)\attri1
          ProcedureReturn GetString("MESSAGE_0734") + " (" + GetString( spells(item(*Item\ItemID)\attri1)\hash + "_name" ) +  ")"    
        Else
          ProcedureReturn GetString("MESSAGE_0734") + " (" + GetString("MESSAGE_0722") +  ")"            
        EndIf
        
      Case #ITEMTYPE_SCROLL
        ProcedureReturn GetString("MESSAGE_0658") + " (" + GetString( spells(*Item\Status)\hash + "_name" ) +  ")"
        
      Default
        ProcedureReturn GetString( item(*Item\ItemID)\hash + "_name" )
    EndSelect
  EndIf
  
EndProcedure

; --------------------------------------------------------------------------
;Pick up item from the ground
Procedure objekt(x.w, y.w)
  
  Protected message.w = 0
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  Protected *Item.item_type = GetTileItem(x, y, *Level)
  Protected ItemID.w = *Item\ItemID
  
  ; moneybag
  If *Item\ItemID = #OBJECT_BEUTEL
    If Not PlayerGiveGold(*CurrentPlayer, *Item\Amount)
      ProcedureReturn #False; no room for gold
    Else
      TileRemoveItem(x, y, *Level) ;remove item
      ProcedureReturn #True ;done
    EndIf
    
  EndIf
  
  ;Make sure there is room in backpack
  ;If Not GetBackpackspace() 
  ;  message("MESSAGE_0428", #COLOR_GREY)
  ;EndIf 
  
  ;Now actually pick up the item! (do before displaying message since *Item may get identified)
  If AddBackpackItem(*CurrentPlayer, *Item, #ITEM_GET_LOOT)
    LabyPlaySound(#SOUND_SUCCESS)
  Else
    ProcedureReturn #False
  EndIf  
  
  ;Remove item from ground, but do not remove it from game!!
  TileSetItem(x, y, *Level, #Null)
  
  ;End turn
  If Not *CurrentPlayer\SkillsKnown[#SKILL_SWIFT]
    *CurrentPlayer\EndTurn = #True
  EndIf
  
  ;All good!
  ProcedureReturn #True
  
EndProcedure

; --------------------------------------------------------------------------
;Proper way to remove an item from game
Procedure RemoveItem( *Item.item_type )
  
  ;Nothing to remove?
  If *Item = #Null
    ProcedureReturn
  EndIf
  
  ;Remove item from unique list
  If item(*Item\ItemID)\unique
    DeleteMapElement( Game\UniqueItems(), item(*Item\ItemID)\hash )
  EndIf
  
  ;Free it from memory!
  FreeMemory(*Item)
  
EndProcedure

; --------------------------------------------------------------------------
;this is used to have quickbar items follow the item if it is moved around
Procedure ChangeQuickSlotItem(oldpos.w, newpos.w, *Player.character_data = #Null)
  Protected i.w
  If *Player = #Null
    *Player = *CurrentPlayer
  EndIf
  For i = 1 To #MAX_QUICKBAR * #MAX_QUICKBAR
    If (*Player\Quickbar[i]\Type = #QUICKBAR_ITEM) And *Player\Quickbar[i]\Content = oldpos
      If newpos = -2 ;delete quickbar entry
        *Player\Quickbar[i]\Type = #QUICKBAR_EMPTY
        *Player\Quickbar[i]\Content = 0
      Else
        *Player\Quickbar[i]\Content = newpos
      EndIf
      ;printN("slot: "+str(i))
      Break
    EndIf
  Next i
EndProcedure

; --------------------------------------------------------------------------
;Remove an item from inventory
Procedure RemoveInventoryItem( feld.w )
  Protected *Item.item_type = *CurrentPlayer\Inventory[feld]
  
  ;PrintN("curr.plr.:"+*CurrentPlayer\Name)
  ;PrintN("feld:"+Str(feld))
  
  ;Nothing to remove?
  If Not *Item
    ProcedureReturn
  EndIf
  
  ;Protected hfeld$ = item(*CurrentPlayer\Inventory[feld]\ItemID)\hash
  ;PrintN("feld:"+hfeld$)
  
  ;Display message if it was a summoned item
  If *Item\Duration <> 0
    AddMessage(*CurrentPlayer, GetString( item(*Item\ItemID)\hash + "_name" ) + GetString("MESSAGE_0257"), #COLOR_BLUE)
  EndIf

  If item(*Item\ItemID)\type = #ITEMTYPE_AMMUNITION ;remove one full stack
    *Item\Amount = 1 + *Item\Amount - item(*Item\ItemID)\attri1
  EndIf
  
  If *Item\Amount > 1
    *Item\Amount - 1
  Else
    If *Item\ItemID = #OBJECT_BEUTEL   ; Gold stolen?
      PlayerLoseGold(*CurrentPlayer, MyRand(#RNG_MONSTER_DAMAGE,PlayerGetInLevel(*CurrentPlayer)\DungeonLevel * 2) + 1)
    Else
      ;Unequip items before removing them
      If *Item\Equipped
        PlayerUnEquipItem(*CurrentPlayer, feld)
      EndIf
      ChangeQuickSlotItem(feld, -2) ;remove any quickbar entry that might point to this item
      ;PrintN("ItemP:"+Hex(*Item))
      RemoveItem(*Item)
      *CurrentPlayer\Inventory[feld] = #Null
    EndIf
  EndIf
  
EndProcedure
; --------------------------------------------------------------------------

Procedure StackItem(*ItemA.item_type, *ItemB.item_type)
  
  ;Dont stack null pointers or with itself
  If *ItemA = #Null Or *ItemB = #Null Or *ItemA = *ItemB
    ProcedureReturn #False
  EndIf
  
  ; Stack only identical items
  If *ItemA\ItemID = *ItemB\ItemID And *ItemA\Enchantments = *ItemB\Enchantments ;And Not *ItemA\Equipped; And Not *ItemB\Equipped 
    
    ;If one of the items is identified then we know both
    If (*ItemA\Identified Or *ItemB\Identified ) And ( *ItemA\status = *ItemB\status )
      *ItemA\Identified = #True
      *ItemB\Identified = #True
    EndIf
    
    ;Check if everything matches
    If *ItemA\PowerLevel = *ItemB\PowerLevel And item(*ItemA\ItemID)\Stackable And *ItemA\durability = *ItemB\durability And *ItemA\duration = *ItemB\duration
      
      If *ItemA\status = *ItemB\status; And Not *ItemB\Equipped 
        *ItemB\Amount + *ItemA\Amount
        RemoveItem(*ItemA)
        ProcedureReturn #True
      EndIf
      
    EndIf
  EndIf
  
  ProcedureReturn #False
  
EndProcedure
; --------------------------------------------------------------------------
;item to inventory message generation
Procedure AddBackpackItemMessage( *Item.item_type, message.b)
  Select message
    Case #ITEM_GET_LOOT
      nachricht2("MESSAGE_0006", *Item)
    Case #ITEM_GET_STEAL
      nachricht2("MESSAGE_0044", *Item)
    Case #ITEM_GET_SELFMADE
      nachricht2("MESSAGE_0270", *Item)
    Default
  EndSelect
EndProcedure

; --------------------------------------------------------------------------
;Add item to inventory
Procedure AddBackpackItem(*Player.character_data, *Item.item_type, message.b, Equip.b = #False)
  Protected j.w
  
  ;individual item knowledge
  If (item(*Item\ItemID)\type = #ITEMTYPE_POTION Or item(*Item\ItemID)\type = #ITEMTYPE_MUSHROOM Or item(*Item\ItemID)\type = #ITEMTYPE_READING_BOOK )
    If *Item\Identified
      *Player\know_item[*Item\ItemID] = #True ;item is identified,so we learn to recognise
    ElseIf *Player\know_item[*Item\ItemID] = #True
      *Item\Identified = #True ;known item type, so mark this instance as indentified
    EndIf
  EndIf
  
  If item(*Item\ItemID)\type = #ITEMTYPE_SCROLL And Not *Player\SkillsKnown[#SKILL_ILLITERATE]
    ;PrintN("scroll, spellNr.:"+str(*Item\Status)+" ID: "+Spells(*Item\Status)\hash+" known:"+str(*Player\SpellsKnown[*Item\Status]) )
    ;PrintN("Player:"+*Player\Name+" ListSize:"+str(ListSize(PlayerList())))
    If *Item\Identified
      *Player\SpellsKnown[*Item\Status] = *Player\SpellsKnown[*Item\Status] | #L_SCROLLNAME  ;learned this scroll type
    ElseIf *Player\SpellsKnown[*Item\Status] & #L_SCROLLNAME
      *Item\Identified = #True ;known scroll type, so mark this instance as indentified
    EndIf
  EndIf
  
  ; Item exists in the backpack? -> auto stacking
  If item(*Item\ItemID)\Stackable
    
    For j = 1 To *Player\MaxInventory
      
      If Not *Player\Inventory[j]
        Continue
      EndIf
      
      ;Stack items if possible
      If StackItem(*Item, *Player\Inventory[j])
        AddBackpackItemMessage( *Player\Inventory[j] , message)
        ProcedureReturn j
      EndIf
      
    Next
  EndIf
  
  ;Add item into a free slot (if there is room)
  j = GetBackpackspace(*Player)
  If j
    *Player\Inventory[j] = *Item
    
    ;Equip item as well?
    If Equip & #GETITEM_EQUIP
      PlayerEquipItem(*Player, j)
    EndIf
    
    If Equip & #GETITEM_QUICKSLOT
      ;printN("quickslotitem: "+GetItemName(*Item))
      Protected i.w
      For i = 1 To #MAX_QUICKBAR * #MAX_QUICKBAR
        If *Player\Quickbar[i]\Type = #QUICKBAR_EMPTY
          *Player\Quickbar[i]\Type = #QUICKBAR_ITEM
          *Player\Quickbar[i]\Content = j
          ;printN("slot: "+str(i))
          Break
        EndIf
      Next i
    EndIf

    AddBackpackItemMessage( *Item, message)
    ProcedureReturn j
  EndIf
  
  ;No room! Failed to add item
  If message <> #ITEM_GET_SILENT
    message("MESSAGE_0428",#COLOR_WHITE)
  EndIf
  ProcedureReturn #False  
  
EndProcedure

; --------------------------------------------------------------------------
; Get first free slot in inventory (or #False if it is full)
Procedure GetBackpackspace(*Player.character_data = #Null)
  
  ;Get default?
  If *Player = #Null
    *Player = *CurrentPlayer
  EndIf
  
  Protected Slot.w
  
  For Slot = 1 To *Player\MaxInventory
    If Not *Player\Inventory[Slot]
      ProcedureReturn Slot
    EndIf 
  Next
  
  ;No free space found!
  ProcedureReturn #False
  
EndProcedure

; --------------------------------------------------------------------------

Macro DrawInventoryCharacter()
  
  x = 16
  y = 0
    
   ;Draw the body
   ClipSprite(#SPRITE_TILESET_BODY, 0, 0, 165, 393)
   DisplayTransparentSprite(#SPRITE_TILESET_BODY, x+64, -8)

   ; Helm Slot
   Protected aktuell.b = 0
   If MouseInput\x > #POS_HELM_X And MouseInput\x < #POS_HELM_X + 32 And MouseInput\y > #POS_HELM_Y And MouseInput\y < #POS_HELM_Y + 32
      ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_HELM_X, #POS_HELM_Y)
      aktuell = 1
   Else
      ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_HELM_X, #POS_HELM_Y)
   EndIf
   
   Protected i.w
   For i = 1 To *CurrentPlayer\MaxInventory 
     If Not *CurrentPlayer\Inventory[i]
       Continue
     EndIf
     
      Protected ItemID.w = *CurrentPlayer\Inventory[i]\ItemID
      If item(ItemID)\type = #ITEMTYPE_HELMET And *CurrentPlayer\Inventory[i]\Equipped
         Protected sprite_x.w = ItemID
         Protected sprite_y.w = 0
         If sprite_x > 16
            Repeat
               sprite_y = sprite_y + 1
               sprite_x = sprite_x - 16
            Until sprite_x < 17
         EndIf
         ClipSprite(#SPRITE_TILESET_ITEMS, sprite_x * 32-32, sprite_y * 32, 32, 32)
         DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_HELM_X, #POS_HELM_Y)
         
         ;Click
         If bewegen = 0 And doppelklick = 0 And MouseInput\LeftButton=1 And aktuell = 1
            feld = 99
            bew_geg = ItemID
            bewegen = 2
            bew_geg_pos = i
            lastSelected = i
         EndIf
         
         ;Doppelclick
         If bewegen = 0  And doppelklick = 1 And lastSelected = i And aktuell = 1
            bewegen = 5
            bew_geg = ItemID
            bew_geg_pos = i
         EndIf   
         
         If MouseInput\LeftButton
            ; Moven?
            If bewegen = 0 And aktuell = 1 And (mmouse_xdif <  -1 Or mmouse_xdif >  1 Or mmouse_ydif <  -1 Or mmouse_ydif >  1)
               feld = 99
               bewegen = 2
               bew_geg = ItemID
               bew_geg_pos = i
            EndIf
         EndIf
      EndIf
   Next
   
   ; Mask
   aktuell = 0
   If MouseInput\x > #POS_MASKE_X And MouseInput\x < #POS_MASKE_X + 32 And MouseInput\y > #POS_MASKE_Y And MouseInput\y < #POS_MASKE_Y + 32
      ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_MASKE_X, #POS_MASKE_Y)
      aktuell = 1
   Else
      ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_MASKE_X, #POS_MASKE_Y)
   EndIf
   
   For i = 1 To *CurrentPlayer\MaxInventory 
     If Not *CurrentPlayer\Inventory[i]
       Continue
     EndIf
     
      ItemID = *CurrentPlayer\Inventory[i]\ItemID
      If item(ItemID)\type = #ITEMTYPE_MASK And *CurrentPlayer\Inventory[i]\Equipped
         sprite_x.w = ItemID
         sprite_y.w = 0
         If sprite_x > 16
            Repeat
               sprite_y = sprite_y + 1
               sprite_x = sprite_x - 16
            Until sprite_x < 17
         EndIf
         ClipSprite(#SPRITE_TILESET_ITEMS, sprite_x * 32-32, sprite_y * 32, 32, 32)
         DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_MASKE_X, #POS_MASKE_Y)
         
         
         ;Click
         If bewegen = 0 And doppelklick = 0 And MouseInput\LeftButton=1 And aktuell = 1
            feld = 99
            bew_geg = ItemID
            bewegen = 2
            bew_geg_pos = i
            lastSelected = i
         EndIf
	 
	       ;Doppelclick
         If bewegen = 0  And doppelklick = 1 And lastSelected = i And aktuell = 1
            bewegen = 5
            bew_geg = ItemID
            bew_geg_pos = i
         EndIf   
               
         
         If MouseInput\LeftButton
            ; Moven?
            If bewegen = 0 And aktuell = 1 And (mmouse_xdif <  -1 Or mmouse_xdif >  1 Or mmouse_ydif <  -1 Or mmouse_ydif >  1)
               feld = 99
               bewegen = 2
               bew_geg = ItemID
               bew_geg_pos = i
            EndIf
         EndIf
      EndIf
   Next
   
   ; Amulet
   aktuell = 0
   If MouseInput\x > #POS_AMULETT_X And MouseInput\x < #POS_AMULETT_X + 32 And MouseInput\y > #POS_AMULETT_Y And MouseInput\y < #POS_AMULETT_Y + 32
      ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_AMULETT_X, #POS_AMULETT_Y)
      aktuell = 1
   Else
      ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_AMULETT_X, #POS_AMULETT_Y)
   EndIf
   
   For i = 1 To *CurrentPlayer\MaxInventory 
     If Not *CurrentPlayer\Inventory[i]
       Continue
     EndIf
     
      ItemID = *CurrentPlayer\Inventory[i]\ItemID
      If item(*CurrentPlayer\Inventory[i]\ItemID)\type = #ITEMTYPE_NECKLACE And *CurrentPlayer\Inventory[i]\Equipped = 1
         sprite_x.w = *CurrentPlayer\Inventory[i]\ItemID
         sprite_y.w = 0
         If sprite_x > 16
            Repeat
               sprite_y = sprite_y + 1
               sprite_x = sprite_x - 16
            Until sprite_x < 17
         EndIf
         ClipSprite(#SPRITE_TILESET_ITEMS, sprite_x * 32-32, sprite_y * 32, 32, 32)
         DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_AMULETT_X, #POS_AMULETT_Y)
         
         ;Click
         If bewegen = 0 And doppelklick = 0 And MouseInput\LeftButton=1 And aktuell = 1
            feld = 99
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bewegen = 2
            bew_geg_pos = i
            lastSelected = i
         EndIf
            
         ;Doppelclick
         If bewegen = 0  And doppelklick = 1 And lastSelected = i And aktuell = 1
            bewegen = 5
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bew_geg_pos = i
         EndIf         

                  
         If MouseInput\LeftButton
            ; Moven?
            If bewegen = 0 And aktuell = 1 And (mmouse_xdif <  -1 Or mmouse_xdif >  1 Or mmouse_ydif <  -1 Or mmouse_ydif >  1)
               feld = 99
               bewegen = 2
               bew_geg = *CurrentPlayer\Inventory[i]\ItemID
               bew_geg_pos = i
            EndIf
         EndIf
      EndIf
   Next
   
   
   ;Gloves
   aktuell = 0
   If MouseInput\x > #POS_HANDSCHUH_X And MouseInput\x < #POS_HANDSCHUH_X + 32 And MouseInput\y > #POS_HANDSCHUH_Y And MouseInput\y < #POS_HANDSCHUH_Y + 32
      ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_HANDSCHUH_X, #POS_HANDSCHUH_Y)
      aktuell = 1
   Else
      ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_HANDSCHUH_X, #POS_HANDSCHUH_Y)
   EndIf
   
   For i = 1 To *CurrentPlayer\MaxInventory 
     If Not *CurrentPlayer\Inventory[i]
       Continue
     EndIf
     
      If item(*CurrentPlayer\Inventory[i]\ItemID)\type = #ITEMTYPE_GLOVE And *CurrentPlayer\Inventory[i]\Equipped = 1
         sprite_x.w = *CurrentPlayer\Inventory[i]\ItemID
         sprite_y.w = 0
         If sprite_x > 16
            Repeat
               sprite_y = sprite_y + 1
               sprite_x = sprite_x - 16
            Until sprite_x < 17
         EndIf
         ClipSprite(#SPRITE_TILESET_ITEMS, sprite_x * 32-32, sprite_y * 32, 32, 32)
         DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_HANDSCHUH_X, #POS_HANDSCHUH_Y)
          
         ;Click
         If bewegen = 0 And doppelklick = 0 And MouseInput\LeftButton=1 And aktuell = 1
            feld = 99
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bewegen = 2
            bew_geg_pos = i
            lastSelected = i
         EndIf
            
         ;Doppelclick
         If bewegen = 0  And doppelklick = 1 And lastSelected = i And aktuell = 1
            bewegen = 5
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bew_geg_pos = i

         EndIf   
            
         If MouseInput\LeftButton
            ; Moven?
            If bewegen = 0 And aktuell = 1 And (mmouse_xdif <  -1 Or mmouse_xdif >  1 Or mmouse_ydif <  -1 Or mmouse_ydif >  1)
               feld = 99
               bewegen = 2
               bew_geg = *CurrentPlayer\Inventory[i]\ItemID
               bew_geg_pos = i
            EndIf
         EndIf
      EndIf
   Next
   
   
   ;Main-Hand Weapon
   aktuell = 0
   Protected save_waffe.w = 0
   If MouseInput\x > #POS_WAFFE1_X And MouseInput\x < #POS_WAFFE1_X + 32 And MouseInput\y > #POS_WAFFE1_Y And MouseInput\y < #POS_WAFFE1_Y + 32
      ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_WAFFE1_X, #POS_WAFFE1_Y)
      aktuell = 1
   Else
      ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_WAFFE1_X, #POS_WAFFE1_Y)
   EndIf
   
   i = 1
   Repeat
     If Not *CurrentPlayer\Inventory[i]
       i + 1
       Continue
     EndIf
     
      If item(*CurrentPlayer\Inventory[i]\ItemID)\type = #ITEMTYPE_WEAPON And *CurrentPlayer\Inventory[i]\Equipped = 1
         save_waffe = i
         sprite_x.w = *CurrentPlayer\Inventory[i]\ItemID
         sprite_y.w = 0
         If sprite_x > 16
            Repeat
               sprite_y = sprite_y + 1
               sprite_x = sprite_x - 16
            Until sprite_x < 17
         EndIf
         ClipSprite(#SPRITE_TILESET_ITEMS, sprite_x * 32-32, sprite_y * 32, 32, 32)
         DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_WAFFE1_X, #POS_WAFFE1_Y)
         
         
         ;Click
         If bewegen = 0 And doppelklick = 0 And MouseInput\LeftButton=1 And aktuell = 1
            feld = 99
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bewegen = 2
            bew_geg_pos = i
            lastSelected = i
         EndIf
            
         ;Doppelclick
         If bewegen = 0  And doppelklick = 1 And lastSelected = i And aktuell = 1
            bewegen = 5
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bew_geg_pos = i
         EndIf
         
         If MouseInput\LeftButton
            ; Moven?
            If bewegen = 0 And aktuell = 1 And (mmouse_xdif <  -1 Or mmouse_xdif >  1 Or mmouse_ydif <  -1 Or mmouse_ydif >  1)
               feld = 99
               bewegen = 2
               bew_geg = *CurrentPlayer\Inventory[i]\ItemID
               bew_geg_pos = i
            EndIf
         EndIf
      EndIf
      i = i + 1
   Until i > *CurrentPlayer\MaxInventory  Or save_waffe > 0
   
   
   ;Off-Hand Weapon
   aktuell = 0
   If MouseInput\x > #POS_WAFFE2_X And MouseInput\x < #POS_WAFFE2_X + 32 And MouseInput\y > #POS_WAFFE2_Y And MouseInput\y < #POS_WAFFE2_Y + 32
      ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_WAFFE2_X, #POS_WAFFE2_Y)
      aktuell = 1
   Else
      ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_WAFFE2_X, #POS_WAFFE2_Y)
   EndIf
   
   If save_waffe > 0
      i = save_waffe + 1
      save_waffe = 0
      Repeat
        If Not *CurrentPlayer\Inventory[i]
          i + 1
       Continue
     EndIf
     
         If item(*CurrentPlayer\Inventory[i]\ItemID)\type = #ITEMTYPE_WEAPON And *CurrentPlayer\Inventory[i]\Equipped = 1
            save_WAFFE = i
            sprite_x.w = *CurrentPlayer\Inventory[i]\ItemID
            sprite_y.w = 0
            If sprite_x > 16
               Repeat
                  sprite_y = sprite_y + 1
                  sprite_x = sprite_x - 16
               Until sprite_x < 17
            EndIf
            ClipSprite(#SPRITE_TILESET_ITEMS, sprite_x * 32-32, sprite_y * 32, 32, 32)
            DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_WAFFE2_X, #POS_WAFFE2_Y)
            
            ;Click
            If bewegen = 0 And doppelklick = 0 And MouseInput\LeftButton=1 And aktuell = 1
               feld = 99
               bew_geg = *CurrentPlayer\Inventory[i]\ItemID
               bewegen = 2
               bew_geg_pos = i
               lastSelected = i
            EndIf
            
            ;Doppelclick
            If bewegen = 0  And doppelklick = 1 And lastSelected = i And aktuell = 1
               bewegen = 5
               bew_geg = *CurrentPlayer\Inventory[i]\ItemID
               bew_geg_pos = i
            EndIf   
            
            If MouseInput\LeftButton
               ; Moven?
               If bewegen = 0 And aktuell = 1 And (mmouse_xdif <  -1 Or mmouse_xdif >  1 Or mmouse_ydif <  -1 Or mmouse_ydif >  1)
                  feld = 99
                  bewegen = 2
                  bew_geg = *CurrentPlayer\Inventory[i]\ItemID
                  bew_geg_pos = i
               EndIf
            EndIf
         EndIf
         i = i + 1
      Until i > *CurrentPlayer\MaxInventory  Or save_waffe > 0
   EndIf 
   
   
   ;Shield
   aktuell = 0
   If MouseInput\x > #POS_SCHILD_X And MouseInput\x < #POS_SCHILD_X + 32 And MouseInput\y > #POS_SCHILD_Y And MouseInput\y < #POS_SCHILD_Y + 32
      ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_SCHILD_X, #POS_SCHILD_Y)
      aktuell = 1
   Else
      ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_SCHILD_X, #POS_SCHILD_Y)
   EndIf
   
   For i = 1 To *CurrentPlayer\MaxInventory 
     If Not *CurrentPlayer\Inventory[i]
       Continue
     EndIf
     
      If item(*CurrentPlayer\Inventory[i]\ItemID)\type = #ITEMTYPE_SHIELD And *CurrentPlayer\Inventory[i]\Equipped = 1
         sprite_x.w = *CurrentPlayer\Inventory[i]\ItemID
         sprite_y.w = 0
         If sprite_x > 16
            Repeat
               sprite_y = sprite_y + 1
               sprite_x = sprite_x - 16
            Until sprite_x < 17
         EndIf
         ClipSprite(#SPRITE_TILESET_ITEMS, sprite_x * 32-32, sprite_y * 32, 32, 32)
         DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_SCHILD_X, #POS_SCHILD_Y)
         
         ;Click
         If bewegen = 0 And doppelklick = 0 And MouseInput\LeftButton=1 And aktuell = 1
            feld = 99
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bewegen = 2
            bew_geg_pos = i
            lastSelected = i
         EndIf
         
         ;Doppelclick
         If bewegen = 0  And doppelklick = 1 And lastSelected = i And aktuell = 1
            bewegen = 5
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bew_geg_pos = i
         EndIf   
            
         If MouseInput\LeftButton
            ; Moven?
            If bewegen = 0 And aktuell = 1 And (mmouse_xdif <  -1 Or mmouse_xdif >  1 Or mmouse_ydif <  -1 Or mmouse_ydif >  1)
               feld = 99
               bewegen = 2
               bew_geg = *CurrentPlayer\Inventory[i]\ItemID
               bew_geg_pos = i
            EndIf
         EndIf
      EndIf
   Next
   
   
   ; Ring1
   aktuell = 0
   Protected save_ring.w = 0
   If MouseInput\x > #POS_RING1_X And MouseInput\x < #POS_RING1_X + 32 And MouseInput\y > #POS_RING1_Y And MouseInput\y < #POS_RING1_Y + 32
      ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_RING1_X, #POS_RING1_Y)
      aktuell = 1
   Else
      ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_RING1_X, #POS_RING1_Y)
   EndIf
   
   i = 1
   Repeat
     If Not *CurrentPlayer\Inventory[i]
       i + 1
       Continue
     EndIf
     
      If item(*CurrentPlayer\Inventory[i]\ItemID)\type = #ITEMTYPE_RING And *CurrentPlayer\Inventory[i]\Equipped = 1
         save_ring = i
         sprite_x.w = *CurrentPlayer\Inventory[i]\ItemID
         sprite_y.w = 0
         If sprite_x > 16
            Repeat
               sprite_y = sprite_y + 1
               sprite_x = sprite_x - 16
            Until sprite_x < 17
         EndIf
         ClipSprite(#SPRITE_TILESET_ITEMS, sprite_x * 32-32, sprite_y * 32, 32, 32)
         DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_RING1_X, #POS_RING1_Y)
         
         ;Click
         If bewegen = 0 And doppelklick = 0 And MouseInput\LeftButton=1 And aktuell = 1
            feld = 99
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bewegen = 2
            bew_geg_pos = i 
            lastSelected = i
         EndIf
         
         ;Doppelclick
         If bewegen = 0  And doppelklick = 1 And lastSelected = i And aktuell = 1
            bewegen = 5
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bew_geg_pos = i
         EndIf   
            
         If MouseInput\LeftButton
            ; Moven?
            If bewegen = 0 And aktuell = 1 And (mmouse_xdif <  -1 Or mmouse_xdif >  1 Or mmouse_ydif <  -1 Or mmouse_ydif >  1)
               feld = 99
               bewegen = 2
               bew_geg = *CurrentPlayer\Inventory[i]\ItemID
               bew_geg_pos = i
            EndIf
         EndIf
      EndIf
      i = i + 1
   Until i > *CurrentPlayer\MaxInventory  Or save_ring > 0
   
   
   ; Ring2
   aktuell = 0
   If MouseInput\x > #POS_RING2_X And MouseInput\x < #POS_RING2_X + 32 And MouseInput\y > #POS_RING2_Y And MouseInput\y < #POS_RING2_Y + 32
      ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_RING2_X, #POS_RING2_Y)
      aktuell = 1
   Else
      ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_RING2_X, #POS_RING2_Y)
   EndIf
   
   If save_ring > 0
      i = save_ring + 1
      save_ring = 0
      Repeat
          If Not *CurrentPlayer\Inventory[i]
           i + 1
           Continue
         EndIf
     
         If item(*CurrentPlayer\Inventory[i]\ItemID)\type = #ITEMTYPE_RING And *CurrentPlayer\Inventory[i]\Equipped = 1
            save_ring = i
            sprite_x.w = *CurrentPlayer\Inventory[i]\ItemID
            sprite_y.w = 0
            If sprite_x > 16
               Repeat
                  sprite_y = sprite_y + 1
                  sprite_x = sprite_x - 16
               Until sprite_x < 17
            EndIf
            ClipSprite(#SPRITE_TILESET_ITEMS, sprite_x * 32-32, sprite_y * 32, 32, 32)
            DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_RING2_X, #POS_RING2_Y)
            
            ;Click
            If bewegen = 0 And doppelklick = 0 And MouseInput\LeftButton=1 And aktuell = 1
               feld = 99
               bew_geg = *CurrentPlayer\Inventory[i]\ItemID
               bewegen = 2
               bew_geg_pos = i
               lastSelected = i

            EndIf
            
            ;Doppelclick
            If bewegen = 0  And doppelklick = 1 And lastSelected = i And aktuell = 1
               bewegen = 5
               bew_geg = *CurrentPlayer\Inventory[i]\ItemID
               bew_geg_pos = i
            EndIf   
            
            If MouseInput\LeftButton
               ; Moven?
               If bewegen = 0 And aktuell = 1 And (mmouse_xdif <  -1 Or mmouse_xdif >  1 Or mmouse_ydif <  -1 Or mmouse_ydif >  1)
                  feld = 99
                  bewegen = 2
                  bew_geg = *CurrentPlayer\Inventory[i]\ItemID
                  bew_geg_pos = i
               EndIf
            EndIf
         EndIf
         i = i + 1
      Until i > *CurrentPlayer\MaxInventory  Or save_ring > 0
   EndIf
   
   
   ; Ring3
   aktuell = 0
   If MouseInput\x > #POS_RING3_X And MouseInput\x < #POS_RING3_X + 32 And MouseInput\y > #POS_RING3_Y And MouseInput\y < #POS_RING3_Y + 32
      ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_RING3_X, #POS_RING3_Y)
      aktuell = 1
   Else
      ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_RING3_X, #POS_RING3_Y)
   EndIf
   
   If save_ring > 0
      i = save_ring + 1
      save_ring = 0
      Repeat
        If Not *CurrentPlayer\Inventory[i]
          i + 1
         Continue
       EndIf
     
         If item(*CurrentPlayer\Inventory[i]\ItemID)\type = #ITEMTYPE_RING And *CurrentPlayer\Inventory[i]\Equipped = 1
            save_ring = i
            sprite_x.w = *CurrentPlayer\Inventory[i]\ItemID
            sprite_y.w = 0
            If sprite_x > 16
               Repeat
                  sprite_y = sprite_y + 1
                  sprite_x = sprite_x - 16
               Until sprite_x < 17
            EndIf
            ClipSprite(#SPRITE_TILESET_ITEMS, sprite_x * 32-32, sprite_y * 32, 32, 32)
            DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_RING3_X, #POS_RING3_Y)
            
            ;Click
            If bewegen = 0 And doppelklick = 0 And MouseInput\LeftButton=1 And aktuell = 1
               feld = 99
               
               bew_geg = *CurrentPlayer\Inventory[i]\ItemID
               bewegen = 2
               bew_geg_pos = i   
               lastSelected = i
            EndIf
            
            ;Doppelclick
            If bewegen = 0  And doppelklick = 1 And lastSelected = i And aktuell = 1
               bewegen = 5
               bew_geg = *CurrentPlayer\Inventory[i]\ItemID
               bew_geg_pos = i
            EndIf   
            
            If MouseInput\LeftButton
               ; Moven?
               If bewegen = 0 And aktuell = 1 And (mmouse_xdif <  -1 Or mmouse_xdif >  1 Or mmouse_ydif <  -1 Or mmouse_ydif >  1)
                  feld = 99
                  bewegen = 2
                  bew_geg = *CurrentPlayer\Inventory[i]\ItemID
                  bew_geg_pos = i
               EndIf
            EndIf
         EndIf
         i = i + 1
      Until i > *CurrentPlayer\MaxInventory  Or save_ring > 0
   EndIf
   
   ;Armour
   aktuell = 0
   If MouseInput\x > #POS_RUESTUNG_X And MouseInput\x < #POS_RUESTUNG_X + 32 And MouseInput\y > #POS_RUESTUNG_Y And MouseInput\y < #POS_RUESTUNG_Y + 32
      ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_RUESTUNG_X, #POS_RUESTUNG_Y)
      aktuell = 1
   Else
      ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_RUESTUNG_X, #POS_RUESTUNG_Y)
   EndIf
   
   For i = 1 To *CurrentPlayer\MaxInventory 
     If Not *CurrentPlayer\Inventory[i]
       Continue
     EndIf
     
      If item(*CurrentPlayer\Inventory[i]\ItemID)\type = #ITEMTYPE_ARMOR And *CurrentPlayer\Inventory[i]\Equipped = 1
         sprite_x.w = *CurrentPlayer\Inventory[i]\ItemID
         sprite_y.w = 0
         If sprite_x > 16
            Repeat
               sprite_y = sprite_y + 1
               sprite_x = sprite_x - 16
            Until sprite_x < 17
         EndIf
         ClipSprite(#SPRITE_TILESET_ITEMS, sprite_x * 32-32, sprite_y * 32, 32, 32)
         DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_RUESTUNG_X, #POS_RUESTUNG_Y)
         
         ;Click
         If bewegen = 0 And doppelklick = 0 And MouseInput\LeftButton=1 And aktuell = 1
            feld = 99
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bewegen = 2
            bew_geg_pos = i
            lastSelected = i
         EndIf
            
         ;Doppelclick
         If bewegen = 0  And doppelklick = 1 And lastSelected = i And aktuell = 1
            bewegen = 5
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bew_geg_pos = i
         EndIf   
            
         If MouseInput\LeftButton
            ; Moven?
            If bewegen = 0 And aktuell = 1 And (mmouse_xdif <  -1 Or mmouse_xdif >  1 Or mmouse_ydif <  -1 Or mmouse_ydif >  1)
               feld = 99
               bewegen = 2
               bew_geg = *CurrentPlayer\Inventory[i]\ItemID
               bew_geg_pos = i
            EndIf
         EndIf
      EndIf
   Next
   
   
   ;Bow
   aktuell = 0
   If MouseInput\x > #POS_BOGEN_X And MouseInput\x < #POS_BOGEN_X + 32 And MouseInput\y > #POS_BOGEN_Y And MouseInput\y < #POS_BOGEN_Y + 32
      ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_BOGEN_X, #POS_BOGEN_Y)
      aktuell = 1
   Else
      ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_BOGEN_X, #POS_BOGEN_Y)
   EndIf
   
   For i = 1 To *CurrentPlayer\MaxInventory 
     If Not *CurrentPlayer\Inventory[i]
       Continue
     EndIf
     
      If item(*CurrentPlayer\Inventory[i]\ItemID)\type = #ITEMTYPE_BOW And *CurrentPlayer\Inventory[i]\Equipped = 1
         sprite_x.w = *CurrentPlayer\Inventory[i]\ItemID
         sprite_y.w = 0
         If sprite_x > 16
            Repeat
               sprite_y = sprite_y + 1
               sprite_x = sprite_x - 16
            Until sprite_x < 17
         EndIf
         ClipSprite(#SPRITE_TILESET_ITEMS, sprite_x * 32-32, sprite_y * 32, 32, 32)
         DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_BOGEN_X, #POS_BOGEN_Y)
         
         ;Click
         If bewegen = 0 And doppelklick = 0 And MouseInput\LeftButton=1 And aktuell = 1
            feld = 99
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bewegen = 2
            bew_geg_pos = i
            lastSelected = i

         EndIf
         
            ;Doppelclick
         If bewegen = 0  And doppelklick = 1 And lastSelected = i And aktuell = 1
            bewegen = 5
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bew_geg_pos = i
         EndIf   
            
         If MouseInput\LeftButton
            ; Moven?
            If bewegen = 0 And aktuell = 1 And (mmouse_xdif <  -1 Or mmouse_xdif >  1 Or mmouse_ydif <  -1 Or mmouse_ydif >  1)
               feld = 99
               bewegen = 2
               bew_geg = *CurrentPlayer\Inventory[i]\ItemID
               bew_geg_pos = i
            EndIf
         EndIf
      EndIf
   Next
   
   
   ;Ammo
   aktuell = 0
   If MouseInput\x > #POS_MUNITION_X And MouseInput\x < #POS_MUNITION_X + 32 And MouseInput\y > #POS_MUNITION_Y And MouseInput\y < #POS_MUNITION_Y + 32
      ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_MUNITION_X, #POS_MUNITION_Y)
      aktuell = 1
   Else
      ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_MUNITION_X, #POS_MUNITION_Y)
   EndIf
   
   For i = 1 To *CurrentPlayer\MaxInventory 
     If Not *CurrentPlayer\Inventory[i]
       Continue
     EndIf
     
      If item(*CurrentPlayer\Inventory[i]\ItemID)\type = #ITEMTYPE_AMMUNITION And *CurrentPlayer\Inventory[i]\Equipped = 1
         sprite_x.w = *CurrentPlayer\Inventory[i]\ItemID
         sprite_y.w = 0
         If sprite_x > 16
            Repeat
               sprite_y = sprite_y + 1
               sprite_x = sprite_x - 16
            Until sprite_x < 17
         EndIf
         ClipSprite(#SPRITE_TILESET_ITEMS, sprite_x * 32-32, sprite_y * 32, 32, 32)
         DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_MUNITION_X, #POS_MUNITION_Y)
         
         ;Click
         If bewegen = 0 And doppelklick = 0 And MouseInput\LeftButton=1 And aktuell = 1
            feld = 99
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bewegen = 2
            bew_geg_pos = i
            lastSelected = i

         EndIf
         
         ;Doppelclick
         If bewegen = 0  And doppelklick = 1 And lastSelected = i And aktuell = 1
            bewegen = 5
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bew_geg_pos = i
         EndIf   
            
         If MouseInput\LeftButton
            ; Moven?
            If bewegen = 0 And aktuell = 1 And (mmouse_xdif <  -1 Or mmouse_xdif >  1 Or mmouse_ydif <  -1 Or mmouse_ydif >  1)
               feld = 99
               bewegen = 2
               bew_geg = *CurrentPlayer\Inventory[i]\ItemID
               bew_geg_pos = i
            EndIf
         EndIf
      EndIf
   Next
   
   
   ;Belt
   aktuell = 0
   If MouseInput\x > #POS_GUERTEL_X And MouseInput\x < #POS_GUERTEL_X + 32 And MouseInput\y > #POS_GUERTEL_Y And MouseInput\y < #POS_GUERTEL_Y + 32
      ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_GUERTEL_X, #POS_GUERTEL_Y)
      aktuell = 1
   Else
      ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_GUERTEL_X, #POS_GUERTEL_Y)
   EndIf
   
   For i = 1 To *CurrentPlayer\MaxInventory
     
     If Not *CurrentPlayer\Inventory[i]
       Continue
     EndIf
     
      If item(*CurrentPlayer\Inventory[i]\ItemID)\type = #ITEMTYPE_BELT And *CurrentPlayer\Inventory[i]\Equipped = 1
         sprite_x.w = *CurrentPlayer\Inventory[i]\ItemID
         sprite_y.w = 0
         If sprite_x > 16
            Repeat
               sprite_y = sprite_y + 1
               sprite_x = sprite_x - 16
            Until sprite_x < 17
         EndIf
         ClipSprite(#SPRITE_TILESET_ITEMS, sprite_x * 32-32, sprite_y * 32, 32, 32)
         DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_GUERTEL_X, #POS_GUERTEL_Y)
         
         ;Click
         If bewegen = 0 And doppelklick = 0 And MouseInput\LeftButton=1 And aktuell = 1
            feld = 99
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bewegen = 2
            bew_geg_pos = i
            lastSelected = i
         EndIf
         
         ;Doppelclick
         If bewegen = 0  And doppelklick = 1 And lastSelected = i And aktuell = 1
            bewegen = 5
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bew_geg_pos = i
         EndIf   
            
         If MouseInput\LeftButton
            ; Moven?
            If bewegen = 0 And aktuell = 1 And (mmouse_xdif <  -1 Or mmouse_xdif >  1 Or mmouse_ydif <  -1 Or mmouse_ydif >  1)
               feld = 99
               bewegen = 2
               bew_geg = *CurrentPlayer\Inventory[i]\ItemID
               bew_geg_pos = i
            EndIf
         EndIf
      EndIf
   Next
   
   
   ;Shoes
   aktuell = 0
   If MouseInput\x > #POS_SCHUHE_X And MouseInput\x < #POS_SCHUHE_X + 32 And MouseInput\y > #POS_SCHUHE_Y And MouseInput\y < #POS_SCHUHE_Y + 32
      ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_SCHUHE_X, #POS_SCHUHE_Y)
      aktuell = 1
   Else
      ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_SCHUHE_X, #POS_SCHUHE_Y)
   EndIf
   
   For i = 1 To *CurrentPlayer\MaxInventory
     
       If Not *CurrentPlayer\Inventory[i]
         Continue
       EndIf
     
      If item(*CurrentPlayer\Inventory[i]\ItemID)\type = #ITEMTYPE_BOOTS And *CurrentPlayer\Inventory[i]\Equipped = 1
         sprite_x.w = *CurrentPlayer\Inventory[i]\ItemID
         sprite_y.w = 0
         If sprite_x > 16
            Repeat
               sprite_y = sprite_y + 1
               sprite_x = sprite_x - 16
            Until sprite_x < 17
         EndIf
         ClipSprite(#SPRITE_TILESET_ITEMS, sprite_x * 32-32, sprite_y * 32, 32, 32)
         DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_SCHUHE_X, #POS_SCHUHE_Y)
         
         ;Click
         If bewegen = 0 And doppelklick = 0 And MouseInput\LeftButton=1 And aktuell = 1
            feld = 99
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bewegen = 2
            bew_geg_pos = i
            lastSelected = i
         EndIf
         
         ;Doppelclick
         If bewegen = 0  And doppelklick = 1 And lastSelected = i And aktuell = 1
            bewegen = 5
            bew_geg = *CurrentPlayer\Inventory[i]\ItemID
            bew_geg_pos = i
         EndIf   
            
         If MouseInput\LeftButton
            ; Moven?
            If bewegen = 0 And aktuell = 1 And (mmouse_xdif <  -1 Or mmouse_xdif >  1 Or mmouse_ydif <  -1 Or mmouse_ydif >  1)
               feld = 99
               bewegen = 2
               bew_geg = *CurrentPlayer\Inventory[i]\ItemID
               bew_geg_pos = i
            EndIf
         EndIf
      EndIf
   Next
   
   
   ;staff of the last covenant
   For i = 1 To 9
     ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
     DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_STAFF_X, #POS_STAFF_Y+i*32)
     
     If Game\StaffPiecesFound & (1 << i)
       draw_item(#OBJECT_STAFF_LAST_COVENANT_1 + i-1, 0, 0, #POS_STAFF_X+64, #POS_STAFF_Y + i*32+64)
     EndIf
     
     ;If MouseInput\x > #POS_STAFF_X And MouseInput\x < #POS_STAFF_X+32 And
     ;   MouseInput\y > #POS_STAFF_Y+i*32 And MouseInput\y < #POS_STAFF_Y+i*32 + 32
     ;  ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
     ;  DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, #POS_STAFF_X, #POS_STAFF_Y+i*32)
     ;EndIf
   Next i
   
   If MouseInput\x > #POS_STAFF_X And MouseInput\x < #POS_STAFF_X+32 And
      MouseInput\y > #POS_STAFF_Y+1*32 And MouseInput\y < #POS_STAFF_Y+10*32
     ;Found all staff pieces?
     If Game\StaffPiecesFound = %1111111110
       MyFrameBox(#POS_STAFF_X-2, #POS_STAFF_Y+32-2,32+4,9*32+4,RGB(255,255,0),255,2)
       If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
         ForEach PlayerList()
           If PlayerList()\creature_typ = 0 And PlayerList()\Status = #PLAYERSTATUS_ALIVE
             PlayerWinGame(CreatureGetSummoner(*CurrentPlayer))
           EndIf
         Next
         GameState = #GAMESTATE_MAIN_MENU
         ProcedureReturn
       EndIf
     Else
       MyFrameBox(#POS_STAFF_X-2, #POS_STAFF_Y+32-2,32+4,9*32+4,RGB(100,100,100),255,2)
     EndIf
       
   EndIf
   
   ; exit button   
   If DoButton(#BUTTON_SMALL_ABORT, 350-32, 15, #PB_Key_Escape)
     get_out = #True
   EndIf

   ; Attributes Button
   If DoButton(#BUTTON_ATTRIBUTES, 350-72, 15, #PB_Key_D)
     If called = 1
       ProcedureReturn 0
     Else
       character_info(1)
     EndIf
   EndIf  
   
 EndMacro
 
; --------------------------------------------------------------------------

Procedure okaybox(feld)
  
  Protected x.w, y.w
  Protected xx.w = 90
  Protected yy.w = 250
  Protected xxx.w = 190
  Protected yyy.w = 250
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    If something_changed
      ClearScreen(0)
      laby_rahmen()
      DrawPlayerStatus(#True)
      show_buttons()
      
      ClipSprite(#SPRITE_TILESET_FSI1, 1, 1, 335, 335)
      DisplayTransparentSprite(#SPRITE_TILESET_FSI1, 16, 16)
      
      MyFrontColor(RGB(255,255,255))
      MyDrawText(60, 300,GetString("MESSAGE_0740"))
      MyDrawText(60, 315,GetString("MESSAGE_0741"))
      
      x = 90
      y = 170
      MyDrawText(x,y,GetString("MESSAGE_0705"))
      y = y + 15
      
      MyDrawText(x,y,GetString("MESSAGE_0704") + " (" + GetItemName(*CurrentPlayer\Inventory[feld]) + ")")
      
      ; Okay Button darstellen
      If DoButton(#BUTTON_OK, xx, yy, #PB_Key_Y)  
        ProcedureReturn #True
      EndIf
      
      ; Okay Button darstellen
      If DoButton(#BUTTON_ABORT, xxx, yyy, #PB_Key_N) Or LabyKeyPressed(#PB_Key_Escape)  
        ProcedureReturn #False
      EndIf
      
      end_screen()
    EndIf
    
  ForEver
  
EndProcedure

; --------------------------------------------------------------------------

Procedure zerstoeren(feld)
  
  If okaybox(feld)
    If Not *CurrentPlayer\Inventory[feld]\Equipped
      RemoveInventoryItem(feld)
    Else
      message("MESSAGE_1095", #COLOR_WHITE)
    EndIf
  EndIf
  
EndProcedure

; --------------------------------------------------------------------------
;Repair the specified item
Procedure reparieren(feld.w)
  
  *CurrentPlayer\Inventory[feld]\Durability = item(*CurrentPlayer\Inventory[feld]\ItemID)\MaxDurability
  *CurrentPlayer\Inventory[feld]\status = 0
  LabyPlaySound(#SOUND_METAL)
  
  ;End turn
  *CurrentPlayer\EndTurn = #True
  LabyDelay(Options\delay_animation)
  
EndProcedure

; --------------------------------------------------------------------------

Procedure MoveInventoryItem(a.w, b.w)
  
  If a = b Or a = 0 Or b = 0
    ProcedureReturn
  EndIf
  
  Protected *ItemA.item_type = *CurrentPlayer\Inventory[a]
  Protected *ItemB.item_type = *CurrentPlayer\Inventory[b]
  
  ; Stack identical items
  If StackItem (*ItemA, *ItemB)
    *CurrentPlayer\Inventory[a] = #Null
    ChangeQuickSlotItem(a, b)
  Else
    ;switch content of inventory slots
    Swap *CurrentPlayer\Inventory[a], *CurrentPlayer\Inventory[b]
    ChangeQuickSlotItem(a, -1)
    ChangeQuickSlotItem(b, a)
    ChangeQuickSlotItem(-1, b)
  EndIf
  
EndProcedure

; --------------------------------------------------------------------------
; Turns a enchantment bitfield into a list of enchantment descriptions
Procedure.s GetEnchantmentDescription( EnchantmentID.q, listmode.b = #False )
  Protected Result$ = ""
  
  ;Is it even magical?
  If EnchantmentID = 0
    ProcedureReturn ""
  EndIf

  If EnchantmentID & #ENCHANT_MAGIC
    Result$ + GetString("MESSAGE_1059") + ","
  EndIf
  
  If EnchantmentID & #ENCHANT_COLD
    Result$ + GetString("MESSAGE_1060") + ","
  EndIf
  
  If EnchantmentID & #ENCHANT_DEMONSLAYER
    Result$ + GetString("MESSAGE_1061") + ","
  EndIf
  
  If EnchantmentID & #ENCHANT_DRAGONSLAYER
    Result$ + GetString("MESSAGE_1062") + ","
  EndIf
  
  If EnchantmentID & #ENCHANT_EXPLODING
    Result$ + GetString("MESSAGE_1071") + ","
  EndIf
  
  If EnchantmentID & #ENCHANT_FIRE
    Result$ + GetString("MESSAGE_1063") + ","
  EndIf
  
  If EnchantmentID & #ENCHANT_FLAMEAURA
    Result$ + GetString("MESSAGE_1069") + ","
  EndIf
  
  If EnchantmentID & #ENCHANT_FROSTAURA
    Result$ + GetString("MESSAGE_1070") + ","
  EndIf
  
  If EnchantmentID & #ENCHANT_ICERAY
    Result$ + GetString("MESSAGE_1072") + ","
  EndIf
  
  If EnchantmentID & #ENCHANT_LIGHT
    Result$ + GetString("MESSAGE_1064") + ","
  EndIf
  
  If EnchantmentID & #ENCHANT_LIGHTNING
    Result$ + GetString("MESSAGE_1065") + ","
  EndIf
  
  If EnchantmentID & #ENCHANT_PIERCING
    Result$ + GetString("MESSAGE_1066") + ","
  EndIf
  
  If EnchantmentID & #ENCHANT_POISON
    Result$ + GetString("MESSAGE_1067") + ","
  EndIf
  
  If EnchantmentID & #ENCHANT_TRUESTRIKE
    Result$ + GetString("MESSAGE_1073") + ","
  EndIf
  
  If EnchantmentID & #ENCHANT_VAMPYRIC
    Result$ + GetString("MESSAGE_1068") + ","
  EndIf
  
  If listmode
    Result$ = RTrim(Result$,",")
  EndIf

  ;Return the enchantments
  ProcedureReturn Result$
  
EndProcedure

; --------------------------------------------------------------------------
;Retrieves the string name of the specified item type (e.g "Boots" for #ITEMTYPE_BOOTS)
Procedure.s GetItemType(itemType.b)
  Protected Type$
  
  Select itemType
    Case #ITEMTYPE_MUSHROOM
      Type$ = GetString("MESSAGE_0585")
      
    Case #ITEMTYPE_ARMOR
      Type$ = GetString("MESSAGE_ITEMTYPE_ARMOUR")
      
    Case #ITEMTYPE_WEAPON
      Type$ = GetString("MESSAGE_ITEMTYPE_WEAPON")
      
    Case #ITEMTYPE_FOOD, #ITEMTYPE_ALCOHOLIC
      Type$ = GetString("MESSAGE_ITEMTYPE_FOOD")
      
    Case #ITEMTYPE_POTION
      Type$ = GetString("MESSAGE_0734")
      
    Case #ITEMTYPE_LIGHT
      Type$ = GetString("MESSAGE_ITEMTYPE_LIGHT")
      
    Case #ITEMTYPE_SCROLL
      Type$ = GetString("ITEM_Scroll_name")
      
    Case #ITEMTYPE_AMMUNITION
      Type$ = GetString("MESSAGE_ITEMTYPE_AMMO")
      
    Case #ITEMTYPE_BASTON, #ITEMTYPE_STAFFPIECE
      Type$ = GetString("MESSAGE_ITEMTYPE_STAFF")
      
    Case #ITEMTYPE_BOW
      Type$ = GetString("MESSAGE_ITEMTYPE_RANGED")
      
    Case #ITEMTYPE_TOOL
      Type$ = GetString("MESSAGE_ITEMTYPE_TOOL")
      
    Case #ITEMTYPE_BELT
      Type$ = GetString("MESSAGE_ITEMTYPE_BELT")
      
    Case #ITEMTYPE_BOOK, #ITEMTYPE_READING_BOOK
      Type$ = GetString("MESSAGE_ITEMTYPE_BOOK")
      
    Case #ITEMTYPE_BOOTS
      Type$ = GetString("MESSAGE_ITEMTYPE_BOOTS")
      
    Case #ITEMTYPE_EMERALD
      Type$ = GetString("MESSAGE_ITEMTYPE_GEM")
      
    Case #ITEMTYPE_GLOVE
      Type$ = GetString("MESSAGE_ITEMTYPE_GLOVES")
      
    Case #ITEMTYPE_HELMET, #ITEMTYPE_MASK
      Type$ = GetString("MESSAGE_ITEMTYPE_HELM")
      
    Case #ITEMTYPE_NECKLACE
      Type$ = GetString("MESSAGE_ITEMTYPE_NECKLACE")
      
    Case #ITEMTYPE_RING
      Type$ = GetString("MESSAGE_ITEMTYPE_RING")
      
    Case #ITEMTYPE_SHIELD
      Type$ = GetString("MESSAGE_ITEMTYPE_SHIELD")
      
    Default
      Type$ = GetString("MESSAGE_1081")
      
  EndSelect
  
  ProcedureReturn Type$
  
EndProcedure


; --------------------------------------------------------------------------
Procedure DescribeItemSpell(*Item.item_type, SpellID.w, x.w, y,w, DescribeSchool.b = #True)
  
  MyFrontColor(RGB(200,200,200))

  If *Item\Identified
    
    If SpellID          
      DrawSpellIcon(x + SpriteWidth(#SPRITE_ITEM_TOOLTIP)-64, y, SpellID)
      y + 32
      MyDrawText(x, y, GetString(spells(spellID)\hash + "_text"), #PB_Default, SpriteWidth(#SPRITE_ITEM_TOOLTIP) - 32)          
    EndIf
    y + MyTextHeight(GetString(spells(spellID)\hash + "_text"), SpriteWidth(#SPRITE_ITEM_TOOLTIP) - 32)
    
    If DescribeSchool And spells(SpellID)\school > 0 
      Protected SchoolName$ = GetSchoolName(spells(SpellID)\school) + " " + Str(spells(SpellID)\level)
      MyDrawText(x, y, SchoolName$)
      DrawSpellSchoolIcon(spells(SpellID)\school, x+15 + MyTextWidth(SchoolName$), y, #False)
      y + 16
    EndIf
    
  Else
    MyDrawText(x, y, GetString("MESSAGE_0553"), #PB_Default, SpriteWidth(#SPRITE_ITEM_TOOLTIP) - 32)   
  EndIf
  
EndProcedure

; --------------------------------------------------------------------------
Procedure.s GetWeaponClassName(weaponClass.b)
  Select weaponClass
    Case #CLASS_AXE
      ProcedureReturn GetString("MESSAGE_WEAPON_CLASS_AXE")
      
    Case #CLASS_DAGGER
      ProcedureReturn GetString("MESSAGE_WEAPON_CLASS_DAGGER")
      
    Case #CLASS_HAMMER
      ProcedureReturn GetString("MESSAGE_WEAPON_CLASS_HAMMER")
      
    Case #CLASS_POLEARM
      ProcedureReturn GetString("MESSAGE_WEAPON_CLASS_POLEARM")
      
    Case #CLASS_LONGBLADE
      ProcedureReturn GetString("MESSAGE_WEAPON_CLASS_LONGBLADE")
      
    Case #CLASS_SHORTBLADE
      ProcedureReturn GetString("MESSAGE_WEAPON_CLASS_SHORTBLADE")
      
    Default
      ProcedureReturn GetString("MESSAGE_WEAPON_CLASS_EXOTIC")
  EndSelect
  
EndProcedure

; --------------------------------------------------------------------------

Procedure DisplayItemTooltip(*Item.item_type, sttx.w, stty.w)
  
  ;empty ->do nothing
  If Not *Item
    ProcedureReturn
  EndIf
  
  Protected x.w = sttx
  Protected y.w = stty
  Protected SpellID.w
  
  ;Display background
  DisplayTransparentSprite(#SPRITE_ITEM_TOOLTIP, x, y)
  x + 12
  y + 8
  
  ;Is it magical?
  Protected itemColor.l
  If item(*Item\ItemID)\magisch Or *Item\Enchantments
    itemColor = RGB(0,255,0)
  Else
    itemColor = RGB(255,255,255)
  EndIf
  
  ;Item name
  Protected Name$ = GetItemName(*Item)
  MyDrawText(x + SpriteWidth(#SPRITE_ITEM_TOOLTIP)/2 -10, y, Name$, itemColor, SpriteWidth(#SPRITE_ITEM_TOOLTIP) -20, #ALIGN_CENTER)
  y + 32
  
  ;Icon
  Protected spriteX = (*Item\ItemID-1) % 16
  Protected spriteY = (*Item\ItemID-1) / 16  
  ClipSprite(#SPRITE_TILESET_ITEMS, spriteX * 32, spriteY * 32, 32, 32)
  DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, x, y)  
  y + 8
  
  ;Item type
  Protected Type$ = GetItemType(item(*Item\ItemID)\type)
  If item(*Item\ItemID)\type = #ITEMTYPE_WEAPON
    Type$ + " (" + GetWeaponClassName(item(*Item\ItemID)\klasse) + ")"
  EndIf
  MyDrawText(sttx+SpriteWidth(#SPRITE_ITEM_TOOLTIP)-MyTextWidth(Type$)-16, y, Type$, RGB(255, 200, 200))
  y + 16
  
  ;Durability
  If item(*Item\ItemID)\MaxDurability
    MyDrawText(x, y, GetString("MESSAGE_1058") + ": " + *Item\Durability + "/" + item(*Item\ItemID)\MaxDurability, RGB(150,150,150))
    y + 16
  EndIf
    
  ;Duration
  If *Item\Duration
    MyDrawText(x, y, GetString("MESSAGE_0526") + *Item\Duration, RGB(150,150,150))
    y + 16
  EndIf
  
  y + 8
  
  ;Detailed description by item type
  Select item(*Item\ItemID)\type
      
    Case #ITEMTYPE_MUSHROOM
      ;Vampires cannot use mushrooms
      If *CurrentPlayer\SkillsKnown[#SKILL_VAMPIRISM]
        MyDrawText(x, y, GetString("MESSAGE_0124"), RGB(255,0,0), SpriteWidth(#SPRITE_ITEM_TOOLTIP) -20)
      Else
        DescribeItemSpell(*Item, item(*Item\ItemID)\attri1, x, y, #False)
      EndIf
      
    Case #ITEMTYPE_WEAPON, #ITEMTYPE_BOW, #ITEMTYPE_AMMUNITION
      Protected attack.w, damage.w, critical.w
      Protected damaged$
      
      ;Weapon base statistics
      damaged$ = #Null$
      If item(*Item\ItemID)\type = #ITEMTYPE_AMMUNITION
        attack  = item(*Item\ItemID)\attri2
        damage  = item(*Item\ItemID)\attri3
        critical = item(*Item\ItemID)\attri4
      Else
        attack  = item(*Item\ItemID)\attri1
        damage  = item(*Item\ItemID)\attri2
        critical = item(*Item\ItemID)\attri3
      EndIf
      
      ;How damaged is the weapon?
      If item(*Item\ItemID)\MaxDurability
        If *Item\Durability = 0
          damaged$ = GetString("MESSAGE_0537")
          attack = 0
          damage = 0
          critical = 0
        ElseIf *Item\Durability < item(*Item\ItemID)\MaxDurability/2
          damaged$ = GetString("MESSAGE_0536")
          attack / 2
          damage / 2
          critical / 2
        EndIf
      EndIf
      
      ;Damage description
      If damaged$
        MyDrawText(x, y, damaged$, RGB(255,0,0))                  
        y + 16
      EndIf
      
      ;Weapon stats
      MyDrawText(x, y, GetString("PLAYER_STAT_1") + " " + Str(attack*5) + "%", RGB(200,200,200))                  
      y + 16
      MyDrawText(x, y, GetString("MESSAGE_0088") + " " + damage, RGB(200,200,200))                  
      y + 16
      MyDrawText(x, y, GetString("MESSAGE_0612") + critical + "%", RGB(200,200,200))                  
      y + 16
      
      ;Enchanted weapon?
      If *Item\Enchantments
        Protected Enchants$ = GetEnchantmentDescription(*Item\Enchantments)
        Protected numberOfEncahnts.w = CountString(Enchants$, ",")
        Protected i.w
        
        For i = 1 To numberOfEncahnts
          MyDrawText(x, y, StringField(Enchants$, i, ","), RGB(120, 120, 255))
          y + 16
        Next i
      EndIf
      
      
    Case #ITEMTYPE_ARMOR, #ITEMTYPE_HELMET, #ITEMTYPE_SHIELD, #ITEMTYPE_GLOVE, #ITEMTYPE_BELT, #ITEMTYPE_BOOTS, #ITEMTYPE_MASK
      Protected min.w = item(*Item\ItemID)\attri2
      Protected max.w = item(*Item\ItemID)\attri3
      
      ;Damaged?
      If *Item\Durability = 0
        damaged$ = GetString("MESSAGE_0537")
        min = 0
        max = 0
      ElseIf *Item\Durability < item(*Item\ItemID)\MaxDurability/2
        damaged$ = GetString("MESSAGE_0536")
        min = min / 2
        max = max / 2
      EndIf
      
      ;Armor bonus      
      MyDrawText(x, y, GetString("MESSAGE_0535") + Str(min) + "/" + Str(max), RGB(200, 200, 200))
      y + 16
      
      ;Armor encumberance      
      Protected encumberance$
      If *CurrentPlayer\SkillsKnown[#SKILL_KAMPF_IN_RUESTUNG]
        encumberance$ = GetString("MESSAGE_0534") + "-0% (" + GetString(skills(#SKILL_KAMPF_IN_RUESTUNG)\hash + "_name" ) + ")"
      Else
        encumberance$ = GetString("MESSAGE_0534") + ""+Str(item(*Item\ItemID)\attri1*5) + "%"
      EndIf
      MyDrawText(x, y, encumberance$, RGB(200, 200, 200), SpriteWidth(#SPRITE_ITEM_TOOLTIP) -20)
      y + 16
      
    Case #ITEMTYPE_POTION
      DescribeItemSpell(*Item, item(*Item\ItemID)\attri1, x, y, #True)      
      
    Case #ITEMTYPE_SCROLL
      If Not *CurrentPlayer\SkillsKnown[#SKILL_ILLITERATE]
        
        ;Do you know this scroll?
        If *Item\Identified
          Protected Line$
          
          MyDrawText(x, y, GetString("MESSAGE_0658")+" ("+GetString("MESSAGE_0091")+" "+Str(*Item\PowerLevel & 255)+")", RGB(200, 200, 200))
          y + 16
          Line$ = GetString(spells(*Item\Status)\hash + "_name")
          If PlayerCanCastSpell(*CurrentPlayer, *Item\status)
            Line$ + "+"
          EndIf
          Line$ + " ("+Str(spells(*Item\status)\level)+")"          
          MyDrawText(x, y, Line$, RGB(200, 200, 200),SpriteWidth(#SPRITE_ITEM_TOOLTIP) -64)          
        EndIf
        
        If *Item\Status
          DescribeItemSpell(*Item, *Item\status, x, y, #True)
        EndIf
        
      Else
        ; illiterate
        MyDrawText(x, y, GetString("MESSAGE_0584"), RGB(255, 0, 0), SpriteWidth(#SPRITE_ITEM_TOOLTIP) -20)
        y + 16
        MyDrawText(x, y, GetString("MESSAGE_1001"), RGB(255, 0, 0), SpriteWidth(#SPRITE_ITEM_TOOLTIP) -20)
        y + 16
      EndIf
      
    Case #ITEMTYPE_LIGHT
      MyDrawText(x, y, GetString("MESSAGE_0526") + Str(*Item\status), RGB(200, 200, 200), SpriteWidth(#SPRITE_ITEM_TOOLTIP) -20)
      
    Case #ITEMTYPE_STAFFPIECE
      MyDrawText(x, y, GetString("MESSAGE_0771") + item(*Item\ItemID)\attri1, RGB(200, 200, 200), SpriteWidth(#SPRITE_ITEM_TOOLTIP) -20)
      
    Case #ITEMTYPE_ALCOHOLIC, #ITEMTYPE_FOOD
      Protected foodvalue.w = item(*Item\ItemID)\attri1
      Protected watervalue.w = item(*Item\ItemID)\attri2
      
      ;Vampires cannot drink or eat food
      If *CurrentPlayer\SkillsKnown[#SKILL_VAMPIRISM]
        MyDrawText(x, y, GetString("MESSAGE_0124"), RGB(255, 0, 0), SpriteWidth(#SPRITE_ITEM_TOOLTIP) -20)
        y + 16
      Else
        
        ;Describe food value
        If foodvalue > 0 And item(*Item\ItemID)\type <> #ITEMTYPE_ALCOHOLIC
          If *Item\ItemID = #OBJECT_TOFU And *CurrentPlayer\SkillsKnown[#SKILL_VEGETARIAN]
            MyDrawText(x, y, GetString("MESSAGE_0530") + Str(foodvalue*2) + " (" + GetString(skills(#SKILL_VEGETARIAN)\hash + "_name" ) + "!)", RGB(200, 200, 200), SpriteWidth(#SPRITE_ITEM_TOOLTIP) -20)
            y + 16
          ElseIf *CurrentPlayer\SkillsKnown[#SKILL_UEBERLEBEN]
            MyDrawText(x, y, GetString("MESSAGE_0530") + Str(foodvalue*2) + " (" + GetString(skills(#SKILL_UEBERLEBEN)\hash + "_name") + ")", RGB(200, 200, 200), SpriteWidth(#SPRITE_ITEM_TOOLTIP) -20)
            y + 16        
          Else
            MyDrawText(x, y, GetString("MESSAGE_0530") + foodvalue, RGB(200, 200, 200), SpriteWidth(#SPRITE_ITEM_TOOLTIP) -20)
            y + 16
          EndIf
        EndIf
        
        ;Describe water value
        If watervalue > 0
          If *CurrentPlayer\SkillsKnown[#SKILL_UEBERLEBEN]
            MyDrawText(x, y, GetString("MESSAGE_1031") + Str(watervalue*2) + " (" + GetString(skills(#SKILL_UEBERLEBEN)\hash + "_name") + ")", RGB(200, 200, 200), SpriteWidth(#SPRITE_ITEM_TOOLTIP) -20)
            y + 16        
          Else
            MyDrawText(x, y, GetString("MESSAGE_1031") + watervalue, RGB(200, 200, 200), SpriteWidth(#SPRITE_ITEM_TOOLTIP) -20)
            y + 16
          EndIf
        EndIf
        
      EndIf
      
    Case #ITEMTYPE_BASTON
      MyDrawText(x, y, GetString("WAND_QUALITY_"+Str(*Item\PowerLevel)) + GetString( spells(item(*Item\ItemID)\attri1)\hash + "_name" ), RGB(200, 200, 200), SpriteWidth(#SPRITE_ITEM_TOOLTIP) -20)
      y + 16
      DescribeItemSpell(*Item, item(*Item\ItemID)\attri1, x, y, #True)
      
    Case #ITEMTYPE_BOOK      
      ;Lorebook?
      If *Item\ItemID = #OBJECT_BUCH3
        Select(*Item\status)
          Case 1: MyDrawText(x, y, GetString("MESSAGE_0619"), RGB(200, 200, 200))
          Case 2: MyDrawText(x, y, GetString("MESSAGE_0620"), RGB(200, 200, 200))
          Case 3: MyDrawText(x, y, GetString("MESSAGE_0621"), RGB(200, 200, 200))
          Case 4: MyDrawText(x, y, GetString("MESSAGE_0622"), RGB(200, 200, 200))
          Case 5: MyDrawText(x, y, GetString("MESSAGE_0623"), RGB(200, 200, 200))
          Case 6: MyDrawText(x, y, GetString("MESSAGE_0628"), RGB(200, 200, 200))
          Case 8: MyDrawText(x, y, GetString("MESSAGE_1057"), RGB(200, 200, 200))
        EndSelect
        y + 16
      EndIf
            
  EndSelect
  
  ;Special case item descriptions, we must try to keep these to a minimum
  Select *Item\ItemID
      
    Case #OBJECT_KRAEUTER, #OBJECT_HORN
      
      ;Vampires cannot use herbs!
      If *CurrentPlayer\SkillsKnown[#SKILL_VAMPIRISM]
        MyDrawText(x, y, GetString("MESSAGE_0987"), RGB(255, 0, 0), SpriteWidth(#SPRITE_ITEM_TOOLTIP) -20)
        y + 16
      Else        
        ;First aid doubles effect
        If *CurrentPlayer\SkillsKnown[#SKILL_HEILKUNDE]
          MyDrawText(x, y, ReplaceString(GetString("MESSAGE_0531"), "1-6", "2-12") + " (" + GetString(skills(#SKILL_HEILKUNDE)\hash + "_name" ) + "!)", RGB(200, 200, 200), SpriteWidth(#SPRITE_ITEM_TOOLTIP)-32)
          y + 32
        Else
          MyDrawText(x, y, GetString("MESSAGE_0531"), RGB(200, 200, 200))
          y + 16
        EndIf  
      EndIf
            
    Case #OBJECT_WASSERSCHLAUCH
      Protected survival$
      watervalue = item(*Item\ItemID)\attri2
      
      If *CurrentPlayer\SkillsKnown[#SKILL_UEBERLEBEN]
        watervalue = watervalue * 2
        survival$ = " (" + GetString(skills(#SKILL_UEBERLEBEN)\hash + "_name" ) + ")"
      EndIf
      
      MyDrawText(x, y, Str(*Item\status) + ReplaceString(GetString("MESSAGE_0550"), "###", Str(watervalue)) + survival$, RGB(200, 200, 200),SpriteWidth(#SPRITE_ITEM_TOOLTIP) -20)
      y + 16
      
    Case #OBJECT_CRYSOLIT      
      ;Leyline Contacts doubles effect
      If *CurrentPlayer\SkillsKnown[#SKILL_SORCERY]
        MyDrawText(x, y, ReplaceString(GetString("MESSAGE_0610"), "1-6", "2-12") + "(" + GetString(skills(#SKILL_SORCERY)\hash + "_name" ) + "!)", RGB(200, 200, 200), SpriteWidth(#SPRITE_ITEM_TOOLTIP)-32)
        y + 32
      Else
        MyDrawText(x, y, GetString("MESSAGE_0610"), RGB(200, 200, 200), SpriteWidth(#SPRITE_ITEM_TOOLTIP)-32)
        y + 16
      EndIf
        
    Case #OBJECT_BEUTEL
      MyDrawText(x, y, Str(GetPlayerGold(*CurrentPlayer)) + GetString("MESSAGE_0008"), RGB(200, 200, 200))
      y + 16
    
    Case #OBJECT_MEDUSAHAUPT
      DescribeItemSpell(*Item, item(*Item\ItemID)\attri1, x, y, #False) 
      y + 16
      
    Case #OBJECT_BLOOD
      
      ;Vampires heal from blood
      If *CurrentPlayer\SkillsKnown[#SKILL_VAMPIRISM]
        MyDrawText(x, y, ReplaceString(GetString("MESSAGE_0531"), "1-6", "10-15"), RGB(200, 200, 200))
        y + 16
      EndIf
        
      ;regain some hydration
      foodvalue = item(*Item\ItemID)\attri1
      If *CurrentPlayer\SkillsKnown[#SKILL_UEBERLEBEN]
        foodvalue = foodvalue * 2
        survival$ = " (" + GetString(skills(#SKILL_UEBERLEBEN)\hash + "_name" ) + ")"
      EndIf
      If *CurrentPlayer\SkillsKnown[#SKILL_CANNIBAL] Or *CurrentPlayer\SkillsKnown[#SKILL_VAMPIRISM]
        MyDrawText(x, y, GetString("MESSAGE_0530") + Str(foodvalue) + survival$, RGB(200, 200, 200))
        y + 16
      EndIf
      
  EndSelect
  
  ;Misc description
  Protected Description$ = GetString(item(*Item\ItemID)\hash + "_text")
  If Description$ <> #Null$
    Select item(*Item\ItemID)\qualitaet
      Case #QUALITY_LOW,#QUALITY_HIGH
        Description$ = "+"+Str(*Item\Powerlevel)+Description$
      Case #QUALITY_CHARGED
        Description$ = Description$ +", " + GetString("MESSAGE_0548") + Str(*Item\status)
      Case #QUALITY_DURATION
        If item(*Item\ItemID)\attri1 > 0 ;non - endless duration
          Description$ = Description$ +", " + GetString("MESSAGE_0526") + Str(*Item\status)
        EndIf
      Default
        ;keep description as it is
    EndSelect
    MyDrawText(x, y, Description$, RGB(200, 200, 200), SpriteWidth(#SPRITE_ITEM_TOOLTIP)-32)
    y + 16
  ;ElseIf item(*Item\ItemID)\qualitaet = #QUALITY_CHARGED 
  EndIf
  
  ;Weight
  If *Item\ItemID = #OBJECT_BEUTEL
    MyDrawText(sttx + 12, stty + SpriteHeight(#SPRITE_ITEM_TOOLTIP)-32, GetString("MESSAGE_0597") + " " + Str((GetPlayerGold(*CurrentPlayer) * 3) / 1000) + "." + Str(((GetPlayerGold(*CurrentPlayer) * 3) % 1000) / 100) + " Kg", RGB(100, 100, 100))
  Else
    Protected weight.f = item(*Item\ItemID)\weight * *Item\Amount / 1000
    If *Item\ItemID = #OBJECT_WASSERSCHLAUCH
      weight = weight + 0.2 * *Item\status
    EndIf
    MyDrawText(sttx + 12, stty + SpriteHeight(#SPRITE_ITEM_TOOLTIP)-32, GetString("MESSAGE_0597") + " " + StrF(weight,2) + " Kg", RGB(100, 100, 100))
  EndIf
  
  ;Value
  If item(*Item\ItemID)\BaseValue And Not *Item\Duration
    MyDrawText(sttx + SpriteWidth(#SPRITE_ITEM_TOOLTIP) - 10 , stty + SpriteHeight(#SPRITE_ITEM_TOOLTIP)-32, GetString("MESSAGE_0101") + " " + Str(ItemGetValue(*Item)), RGB(255, 255, 0),0,#ALIGN_RIGHT)
  EndIf
  
EndProcedure

; --------------------------------------------------------------------------

Procedure SplitItemStack(reverse.b = 0)
  
  ;splits one item off a stack of items
  Shared feld, first_empty
  
  Protected *Source.item_type = *CurrentPlayer\Inventory[feld]
  Protected *Target.item_type
  Protected i.w

  Protected stack.w = 1
  ;ammunition only splits full stacks
  If item(*Source\ItemID)\Type = #ITEMTYPE_AMMUNITION
    stack = item(*Source\ItemID)\Attri1
  EndIf

  
  If first_empty > 0 And *Source\Amount > stack
    
    ;Clone item
    *Target = SpawnItem(*Source\ItemID, *Source\Amount, *Source\Status, *Source\PowerLevel, *Source\Durability, *Source\Duration, *Source\Enchantments)
    *CurrentPlayer\Inventory[first_empty] = *Target
    *Target\Identified = *Source\Identified
    
    ;Fix amounts
    If reverse
      *Source\Amount = stack
      *Target\Amount = *Target\Amount - stack
    Else
      *Source\Amount = *Source\Amount - stack
      *Target\Amount = stack
    EndIf
    
    ;Find next empty space
    Protected retval.w = first_empty
    first_empty = 0
    For i = 1 To *CurrentPlayer\MaxInventory
      If Not *CurrentPlayer\Inventory[i]
        first_empty = i
        Break
      EndIf
    Next
    
    ProcedureReturn retval
  EndIf
  
  ;Split failed
  ProcedureReturn 0
  
EndProcedure

; ------------------------------------------------------------------------------------

Procedure DropItem()
  
  Shared spell_x, spell_y, feld, blocked, xPos, yPos
  Protected *Item.item_type = *CurrentPlayer\Inventory[feld]
  Protected ablegen.l
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  
  ;Trying to drop a summoned item unsummons it instantly
  If *Item\Duration <> 0
    RemoveInventoryItem(feld)
    ProcedureReturn
  EndIf
  
  ;Unequip items before dropping them!
  If *Item\Equipped
    PlayerUnEquipItem(*CurrentPlayer, feld)
  EndIf
  
  If *Item\ItemID <> #OBJECT_UDJAT And *Item\ItemID <> #OBJECT_BUCH
    If select_field(#LOS_NORMAL, #PB_Any, #SELECT_ITEM_FREE)
      blocked = 0
      los(1)            ; gibt blocked zurueck
      If blocked = 0 And TileIsFreeForItem(xPos, yPos, *Level)
        ; Goldsack?
        If *Item\ItemID = #OBJECT_BEUTEL
          If *CurrentPlayer\creature_typ = 0
            ablegen = ( GetPlayerGold(*CurrentPlayer) + 3 ) / 4
          Else
            ablegen = GetPlayerGold(*CurrentPlayer) ;creatures drop all gold
          EndIf
          If ablegen > 30000
            ablegen = 30000
          EndIf
          TileSetItem(xPos, yPos, *Level, SpawnItem(#OBJECT_BEUTEL, ablegen))
          PlayerLoseGold(*CurrentPlayer, ablegen)
        Else
          TileSetItem(xPos, yPos, *Level, *Item)
          ChangeQuickSlotItem(feld, -2) ;remove any quickbar entry that might point to this item
          *CurrentPlayer\Inventory[feld] = #Null
        EndIf
        laby_screen()
        LabyDelay(Options\delay_animation)
        *CurrentPlayer\EndTurn = #True
      Else ; blocked
        message("MESSAGE_0233",#COLOR_RED)
      EndIf
    EndIf ;empty
  EndIf
  
EndProcedure

; ------------------------------------------------------------------------------------

Procedure throw(slot.w)
  
  Shared spell_x, spell_y, blocked, xPos, yPos
  Protected *ThrowItem.item_type = *CurrentPlayer\Inventory[slot]
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  Protected i.w, AmmoSlot.w = 0
  
  If *ThrowItem\Amount = 1
    PlayerUnEquipItem(*CurrentPlayer, slot)
  EndIf
  
  If select_field(#LOS_NORMAL | #LOS_NOTUNNEL)
    blocked = 0
    los(1)            ; gibt blocked zurueck
    If blocked
      message("MESSAGE_0233",#COLOR_RED)
      ProcedureReturn
    EndIf
    Protected *Monster.monster_type = GetTileMonster(*CurrentPlayer\character_x + spell_x, *CurrentPlayer\character_y + spell_y, *Level)
    If Not *Monster
      message("MESSAGE_0246",#COLOR_RED)
      ProcedureReturn
    EndIf
    *CurrentPlayer\EndTurn = #True
    LabyPlaySound(#SOUND_EVASION)
          
    Select item(*ThrowItem\ItemID)\klasse
      Case #CLASS_DAGGER ; Dagger ?
        animate_projectile(7)
      Case  #CLASS_AXE   ; Axe ?
        animate_projectile(8)
      Case #CLASS_POLEARM; Spear ?
        animate_projectile(9)
      Default
        If *ThrowItem\ItemID = #OBJECT_STEINE
          animate_projectile(11)
          AmmoSlot = slot
        ElseIf *ThrowItem\ItemID = #OBJECT_STAHLKUGELN
          animate_projectile(16)
          AmmoSlot = slot
        Else
          ProcedureReturn ;should not happen
        EndIf
    EndSelect
          
    With ranged_combat
    ranged_basic(*CurrentPlayer, @ranged_combat.ranged_combat_struct, 2)
    ranged_weapon(*CurrentPlayer, @ranged_combat.ranged_combat_struct, 2)
    If AmmoSlot > 0 ;stone throw
      ;Gain attack, damage and crit bonus from ammunition
      \attack = \attack + item(*ThrowItem\ItemID)\attri2
      \min_damage = \min_damage + item(*ThrowItem\ItemID)\attri3
      \max_damage = \max_damage + item(*ThrowItem\ItemID)\attri3
      \critical = \critical + item(*ThrowItem\ItemID)\attri4
      *CurrentPlayer\Inventory[AmmoSlot]\amount -1
      If *CurrentPlayer\Inventory[AmmoSlot]\amount < 1
        RemoveInventoryItem(AmmoSlot)
        message("MESSAGE_0263",#COLOR_WHITE)
      EndIf
    Else ;weapon throw
      ;Gain attack, damage and crit bonus from the thrown weapon
      \attack = \attack + item(*ThrowItem\ItemID)\attri1
      \min_damage = \min_damage + item(*ThrowItem\ItemID)\attri2
      \max_damage = \max_damage + item(*ThrowItem\ItemID)\attri2
      \critical = \critical + item(*ThrowItem\ItemID)\attri3
    EndIf
          
    ranged_final(*CurrentPlayer, @ranged_combat.ranged_combat_struct)
    ;this actually does the attack
    PlayerCheckRangedAttack(*CurrentPlayer, *monster, \attack, \critical, \min_damage, \max_damage, *ThrowItem\Enchantments )
    EndWith
          
    If AmmoSlot = 0 ;used a melee weapon
      ; Drop in the laby if there is space
      For i = 0 To 4
        If TileIsFreeForItem(xPos+neighbour(i)\x, yPos+neighbour(i)\y, *Level, #False)
          ;reduce duration
          DamagePlayerWeapons(*CurrentPlayer, *Monster\number, slot)
          Protected *Item.item_type = SpawnItem( *ThrowItem\ItemID, 1, *ThrowItem\Status, *ThrowItem\PowerLevel, *ThrowItem\Durability, *ThrowItem\Duration, *ThrowItem\Enchantments)
          TileSetItem(xPos+neighbour(i)\x, yPos+neighbour(i)\y, *Level, *Item)
          Break
        EndIf
      Next i
      ;remove weapon from inventory - if there was no room to place, it is gone!
      RemoveInventoryItem(slot)
    EndIf
    
    laby_screen()
    LabyDelay(Options\delay_animation)
  EndIf
  
EndProcedure

; ------------------------------------------------------------------------------------

Procedure draw_item_inventory(x.w, y.w, inv_pos.w, cursor_here.b, type.w, cleaner.b = #False)
  Protected xpos.w, ypos.w
  Protected mouse_over.b
  Protected sprite_x.w, sprite_y.w
  
  Select (type)
    Case 1: ; standard
      xpos = (inv_pos-1) % 8
      ypos = (inv_pos-1) / 8
    Case 2: ; trader (belt shown as 2 new lines under player inventory)
      If inv_pos > 44
        xpos = inv_pos - 45
        ypos = 6
      ElseIf inv_pos > 40 ; 2 lines with 5 slots each
        xpos = inv_pos-40
        ypos = 5
      Else
        xpos = (inv_pos-1) % 8
        ypos = (inv_pos-1) / 8
      EndIf
    Default ;ingnore position in inv and just draw at x,y
      xpos = 0
      ypos = 0
  EndSelect
  
  ; Ist die Maus hier ?
  Protected a.w = x + (xpos * 32)
  Protected b.w = a + 32
  Protected c.w = y + (ypos * 32)
  Protected d.w = c + 32
  If MouseInput\x > a And MouseInput\x < b And MouseInput\y > c And MouseInput\y < d
    mouse_over = #True
  Else
    mouse_over = #False
  EndIf
  
  If cleaner
    ClipSprite(#SPRITE_CLEANER, 0, 0, 31, 31)
    DisplayTransparentSprite(#SPRITE_CLEANER, x + (xpos * 32)+1, y + (ypos *32)+1)
  EndIf  
  
  ;Dont do the rest if there is no actual item in this slot
  If *CurrentPlayer\Inventory[inv_pos]
    Protected ItemID.w = *CurrentPlayer\Inventory[inv_pos]\ItemID
    
    ; if "used" show grey background
    If *CurrentPlayer\Inventory[inv_pos]\Equipped And Type >= 0
      ZoomSprite(#SPRITE_USED_FIELD, 30, 30)
      DisplayTransparentSprite(#SPRITE_USED_FIELD, x + (xpos * 32)+1, y + (ypos *32)+1)
    EndIf
    
    
    
    If ItemID > 0
      
      ; Torch ?
      If ItemID = #OBJECT_FACKEL1 And *CurrentPlayer\Inventory[inv_pos]\Equipped
        ItemID = #OBJECT_FACKEL2
      EndIf
      
      ; Lamp ?
      If ItemID = #OBJECT_LAMPE1 And *CurrentPlayer\Inventory[inv_pos]\Equipped
        ItemID = #OBJECT_LAMPE2
      EndIf
      
      ;Item is an identified scroll?
      If item(ItemID)\type = #ITEMTYPE_SCROLL And *CurrentPlayer\Inventory[inv_pos]\Identified And Not *CurrentPlayer\SkillsKnown[#SKILL_ILLITERATE]
        ItemID = #OBJECT_IDENTIFIED_SCROLL
      EndIf
      
      sprite_x = ItemID
      sprite_x - 1
      sprite_y = sprite_x / 16
      sprite_x = sprite_x % 16
      ClipSprite(#SPRITE_TILESET_ITEMS, sprite_x * 32, sprite_y * 32, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, x + (xpos * 32), y + (ypos *32) )
      
      ;Show spell icon for identifed scrolls
      If ItemID = #OBJECT_IDENTIFIED_SCROLL
        DrawSpellIcon(x + (xpos * 32) + 8, y + (ypos *32) + 8, *CurrentPlayer\Inventory[inv_pos]\Status, 1)
      EndIf
    EndIf
    
    ;Stacked?
    If *CurrentPlayer\Inventory[inv_pos]\Amount > 1
      MyFrontColor(RGB(255,255,255))
      CompilerIf #PB_Compiler_OS = #PB_OS_Linux
        MyDrawText(x + (xpos * 32) + 30, y + (ypos *32) + 17, Str(*CurrentPlayer\Inventory[inv_pos]\Amount), RGB(255,255,255), 0, #ALIGN_RIGHT )
      CompilerElse
        MyDrawText(x + (xpos * 32) + 30, y + (ypos *32) + 30 - NumberHeight, Str(*CurrentPlayer\Inventory[inv_pos]\Amount), RGB(255,255,255), 0, #ALIGN_RIGHT )
      CompilerEndIf
    EndIf
    
  EndIf
  
  ;Glow inner white if keyboard is here
  If cursor_here
    ClipSprite(#SPRITE_TILESET_LABYRINTH, 0, 32, 32, 32)
    DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, x + (xpos * 32), y + (ypos * 32) )
  EndIf
  
  ;Glow white if mouse over
  If mouse_over
    ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
    DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, x + (xpos * 32) , y + (ypos *32) )
  Else
    ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
    DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, x + (xpos * 32) , y + (ypos *32 ) )
  EndIf
  
  ProcedureReturn mouse_over
  
EndProcedure

; ------------------------------------------------------------------------------------

; Inventory screen
Procedure DoInventoryScreen(called.b = 0)
  
  Shared frame, feld, itemmenue_aktiv, first_empty
  Shared benutzen, bewegen, abbrechen
  Shared spell_x, spell_y, bew_geg_pos
  
  Static lastSelected.l
  
  Protected something_moved.b, mouse_over.b
  Protected pos.w, act_piece.w, do_it.b, y.w, x.w
  
  feld = *CurrentPlayer\inv_pos
  Protected sel_pos.w = *CurrentPlayer\inv_pos
  benutzen = 0
  bewegen = 0
  Protected bew_geg.w = 0    ; Gegenstand Nummer
  bew_geg_pos = 0   ; Position im Rucksack
  Protected mmouse_xdif.l
  Protected mmouse_ydif.l
  Protected get_out.w = 0
  abbrechen = 0
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    mmouse_xdif = MouseInput\x_old - MouseInput\x
    mmouse_ydif = MouseInput\y_old - MouseInput\y
    Protected doppelklick.b = doubleClick()
    
    ; #PB_Key_I or #PB_Key_Escape
    If LabyKeyPressed(#PB_Key_I) Or LabyKeyPressed(#PB_Key_Escape)
      get_out = 1
    EndIf
    
    
    If itemmenue_aktiv = 0
      
      ; #PB_Key_Up
      If LabyKeyPressed(#PB_Key_Up, 150)
        sel_pos - 8
        If sel_pos < 1
          sel_pos + 8
        EndIf
        feld = sel_pos
      EndIf
      
      ; #PB_Key_Down
      If LabyKeyPressed(#PB_Key_Down, 150)
        sel_pos + 8
        If sel_pos > *CurrentPlayer\MaxInventory
          sel_pos - 8
        EndIf
        feld = sel_pos
      EndIf
      
      ; #PB_Key_Right
      If LabyKeyPressed(#PB_Key_Right, 150)
        sel_pos + 1
        If sel_pos > *CurrentPlayer\MaxInventory
          sel_pos = *CurrentPlayer\MaxInventory
        EndIf
        feld = sel_pos
      EndIf
      
      ; #PB_Key_Left
      If LabyKeyPressed(#PB_Key_Left, 150)
        sel_pos - 1
        If sel_pos < 1
          sel_pos = 1
        EndIf
        feld = sel_pos
      EndIf
      
    EndIf
    
    
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      MouseInput\RightButton_wait_release = 1
      get_out = 1
    EndIf
    
    If something_changed Or something_moved
      ClearScreen(0)
      
      something_moved = #False
      ClipSprite(#SPRITE_CLEANER, 0, 0, 258, 220)
      DisplayTransparentSprite(#SPRITE_CLEANER, 366, 15)
      
      ; Display last few messages
 ;     DrawOldMessages()
      
      first_empty = 0
      For pos = 1 To *CurrentPlayer\MaxInventory
        
        ;remember, if and where there is an empty space
        If first_empty = 0 And Not *CurrentPlayer\Inventory[pos]
          first_empty = pos
        EndIf 
        
        Protected cursor_here.b = #False
        If pos = sel_pos
          cursor_here = #True
        EndIf
        
        ;Display items
        mouse_over = draw_item_inventory(374, 8, pos, cursor_here, 1)
        
        If mouse_over
          
          ;Release dragging item?
          If bew_geg And Not MouseInput\LeftButton
            If bew_geg_pos = pos
              feld = pos
              sel_pos = pos
            Else
              If bewegen = 2 
                PlayerUnEquipItem(*CurrentPlayer, feld)
              Else
                MoveInventoryItem(bew_geg_pos, pos)
                ;redraw the two slots
                draw_item_inventory(366, 15, pos, cursor_here, 1, #True)
                draw_item_inventory(366, 15, bew_geg_pos, #False, 1, #True)
              EndIf
              something_moved = #True
            EndIf
            
            bew_geg = 0
            bew_geg_pos = 0
          EndIf
          
          ; Click
          If bewegen = 0 And MouseInput\LeftButton And doppelklick = 0
            bewegen = 1
            If *CurrentPlayer\Inventory[pos]
              bew_geg = *CurrentPlayer\Inventory[pos]\ItemID
            EndIf
            bew_geg_pos = pos
            lastSelected = pos
          EndIf
          
          ;Double click
          If bewegen = 0 And doppelklick = 1 And lastSelected = pos
            feld = pos
            sel_pos = pos
            bew_geg_pos = pos
            
            MouseInput\LeftButton = 0
            If Not *CurrentPlayer\charge ; no item usage in charge mode
              do_it = 1
            Else
              nachricht7(GetString("MESSAGE_0775"),#COLOR_WHITE)
            EndIf
          EndIf
          
          ;Left click?
          If MouseInput\LeftButton And *CurrentPlayer\Inventory[pos]
            ; Moven?
            If bewegen = 0 And (mmouse_xdif <> 0 Or mmouse_ydif <> 0)
              feld = 99
              bewegen = 1
              bew_geg = *CurrentPlayer\Inventory[pos]\ItemID
              bew_geg_pos = pos
            EndIf
          EndIf
          
        EndIf
        
      Next
      
      DrawInventoryCharacter()
      
      ClipSprite(#SPRITE_RAHMEN_WAAGRECHT, 0, 1, 11*32, 15)
      DisplayTransparentSprite(#SPRITE_RAHMEN_WAAGRECHT, 0, 318)
      
      ClipSprite(#SPRITE_RAHMEN_MITTE, 0, 0, 17, 480)
      DisplayTransparentSprite(#SPRITE_RAHMEN_MITTE, 350, 0)
      
      
      If bewegen = 2 Or bewegen = 3; Item in Body or staff clicked?
        feld = bew_geg_pos
      EndIf
      
      ;Weight
      Protected weight.f = PlayerGetTotalInventoryWeight(*CurrentPlayer) / 1000
      MyDrawText( 32*11 -4, 300, GetString("MESSAGE_0597") + " " + StrF(weight, 2) + GetString("MESSAGE_0598"),RGB(255,255,255) ,0 , #ALIGN_RIGHT )

      y = 332
      ;y + 32
      
      ;Life
      MyDrawText( 240, y, GetString("MESSAGE_0878") + " " + Str(*CurrentPlayer\Lifepoints) + "/" + Str(PlayerGetMaxLife(*CurrentPlayer)),RGB(247,36,61) )
      y + 16
      
      ;Mana
      MyDrawText( 240, y, GetString("MESSAGE_0879") + " " + Str(*CurrentPlayer\Mana) + "/" + Str(PlayerGetMaxMana(*CurrentPlayer)),RGB(130,125,250) )
      y + 32
      
      ;Hunger
      MyDrawText( 240, y, GetString("MESSAGE_0090") + " " + Str(*CurrentPlayer\hunger),RGB(150,150,100) )
      y + 16
      
      ;Thirst
      MyDrawText( 240, y, GetString("MESSAGE_0089") + " " + Str(*CurrentPlayer\durst),RGB(0,0,255) )
      y + 16
      
      ; Wurde schon ein Feld angeklickt?
      If (feld > 0 And feld <= *CurrentPlayer\MaxInventory) Or do_it > 0
        If Not *CurrentPlayer\Inventory[feld] And itemmenue_aktiv = 1
          itemmenue_aktiv = 0
        EndIf
        
        If do_it > 0
          feld = bew_geg_pos
        EndIf
      EndIf
      
      ; function keys
      If LabyKeyPressed(#PB_Key_LeftShift,-1) Or LabyKeyPressed(#PB_Key_RightShift,-1)
        
        ; With shift, we use f1-f10 For selection of quickspell row
        For i = 0 To 9
          If LabyKeyPressed(Fkey(i+1))
            ;Set new quickspell row
            *CurrentPlayer\QuickbarRow = (i) * 10
          EndIf
        Next i
        
      Else
        ;Use F1 to F10 to assign items to quickslots
        For i = 1 To 10
          If LabyKeyPressed(Fkey(i))
            SetQuickbarSlot(*CurrentPlayer, i, #QUICKBAR_ITEM, sel_pos)
            Break
          EndIf
        Next i
      EndIf
      
      If bewegen = 7 ; keyboard/joystick item inventory movement
        MyFrontColor(RGB(255,255,255))
        MyDrawText(400,200,GetString("MESSAGE_0944"))
        DisplayItemTooltip(*CurrentPlayer\Inventory[bew_geg_pos],366,212)
        
        ; #PB_Key_Space
        If LabyKeyPressed(#PB_Key_Space) Or LabyKeyPressed(#PB_Key_Return) Or LabyKeyPressed(#PB_Key_6)
          something_moved = 1
        EndIf
        
        If something_moved
          MoveInventoryItem(bew_geg_pos, sel_pos)
          bewegen = 0
          itemmenue_aktiv = 0
          bew_geg = 0
          bew_geg_pos = 0
        EndIf
      ElseIf feld > 0 And feld <= *CurrentPlayer\MaxInventory
        If *CurrentPlayer\Inventory[feld] ; show item menue if non-empty slot
          DrawItemMenu(*CurrentPlayer, do_it)
        EndIf
      EndIf
      
      ;Item released?
      do_it = 0
      If Not MouseInput\LeftButton ;Mouse button released?
        ; Aus Inventory
        If bewegen = 1 
          
          ; Gegenstand benutzen!
          If MouseInput\x < 340 And MouseInput\y < 350 And *CurrentPlayer\charge < 1 ; nach Body
            *CurrentPlayer\EndTurn = #True
            do_it = 1
            PlayerEquipItem(*CurrentPlayer, bew_geg_pos)
            
            ;To quickbar?
          ElseIf MouseInput\x > 23 And MouseInput\y > 447 And MouseInput\x < 23+32*#MAX_QUICKBAR And MouseInput\y < 447+50
            Protected k.b
            x = 23
            
            ;Find out to which slot
            For k = 1 To #MAX_QUICKBAR
              If MouseInput\x > x And MouseInput\x < x+32
                SetQuickbarSlot(*CurrentPlayer, k, #QUICKBAR_ITEM, bew_geg_pos)
                Break
              EndIf
              x + 32
            Next
            
          EndIf
          
          bew_geg = 0
          bew_geg_pos = 0
          bewegen = 0
        EndIf
        
        ; Doppelklick zurueck
        If bewegen = 5
          do_it = 1
          bewegen = 0
        EndIf
        
        If bewegen = 6
          If *CurrentPlayer\staff_pieces[bew_geg_pos] = 1
            If AddBackpackItem(*CurrentPlayer, SpawnItem(#OBJECT_STAFF_LAST_COVENANT_1-1+bew_geg_pos,1),#ITEM_GET_SILENT) <= *CurrentPlayer\MaxInventory
              *CurrentPlayer\staff_pieces[bew_geg_pos] = 0
            EndIf
          EndIf
          bewegen = 0
        EndIf
        
        ; Aus Bodybild
        If bewegen = 2 
          ; Gegenstand entnutzen!
          If MouseInput\x > 350  Or MouseInput\y > 425; nach Inventory
            *CurrentPlayer\EndTurn = #True
            do_it = 1
          EndIf
          bewegen = 0
        EndIf
        
        If bewegen = 3
          If *CurrentPlayer\staff_pieces[bew_geg_pos] = 1
            If AddBackpackItem(*CurrentPlayer, SpawnItem(#OBJECT_STAFF_LAST_COVENANT_1-1+bew_geg_pos,1),#ITEM_GET_SILENT) <= *CurrentPlayer\MaxInventory
              *CurrentPlayer\staff_pieces[bew_geg_pos] = 0
            EndIf
          EndIf
          bewegen = 0
        EndIf
      EndIf
      
      If bewegen = 0 Or bewegen = 5 Or bewegen = 7
        Protected qslot.w = RenderQuickbar(*CurrentPlayer, #False)
        If qslot
          If *CurrentPlayer\Quickbar[*CurrentPlayer\QuickbarRow + qslot]\Type = #QUICKBAR_ITEM
            sel_pos = *CurrentPlayer\Quickbar[*CurrentPlayer\QuickbarRow + qslot]\Content
            feld = sel_pos
            itemmenue_aktiv = 1
          EndIf
        EndIf
        end_screen()
      Else
        RenderQuickbar(*CurrentPlayer, #False)
        end_screen(0, bew_geg)
      EndIf
      
      ; redraw screen after action
      If doppelklick
        something_changed = #True
      EndIf
      
    EndIf ; something_changed
    
    *CurrentPlayer\inv_pos = sel_pos
    
  Until abbrechen = 1 Or get_out = 1 Or *CurrentPlayer\EndTurn
  
  abbrechen = 0
  get_out = 0
EndProcedure

; --------------------------------------------------------------------------

Procedure DoPlayerDrink(*Player.character_data, value.w, blood.b = #False )
  
  ;Survival skill doubles value of drinking
  If *Player\SkillsKnown[#SKILL_UEBERLEBEN]
    value = value * 2
  EndIf
  
  ;Increase drink counter
  *Player\Statistics\ItemsDrunk + 1
  
  ;Now hydrate!
  If Not *Player\SkillsKnown[#SKILL_VAMPIRISM] Or blood
    *Player\Durst = Max( 0, *Player\Durst - value )
  EndIf
  
EndProcedure

; --------------------------------------------------------------------------

Procedure DoPlayerEat(*Player.character_data, value.w )
  
  ;Survival skill doubles value of nutrition
  If *Player\SkillsKnown[#SKILL_UEBERLEBEN]
    value = value * 2
  EndIf
  
  ;Increase eat counter
  *Player\Statistics\ItemsEaten + 1
  
  ;Now get some nutrition!
  *Player\Hunger = Max( 0, *Player\Hunger - value )
  
EndProcedure

; --------------------------------------------------------------------------
;Calculates and returns the value of the specified item
Procedure ItemGetValue( *Item.item_type, IncludeDurability.b = #True )
  
  Protected ActualValue.l, i.w, factor.i = 10
  
  ;Get base value
  ActualValue = item(*Item\ItemID)\BaseValue
  
  ;Increase value by 250 for each applied enchant (i.e do not include Base Enchantments!)
  If item(*Item\ItemID)\type = #ITEMTYPE_WEAPON Or item(*Item\ItemID)\type = #ITEMTYPE_BOW
    
    ; use weapon damage to calculate it's value
    If item(*Item\ItemID)\type = #ITEMTYPE_BOW
      ActualValue = item(*Item\ItemID)\attri2 * 35
    Else
      ActualValue = item(*Item\ItemID)\attri2 * 20
    EndIf
    
    ;Dont increase value for applied poison weapons
    If *Item\Status; = #ENCHANT_POISON
      factor = factor - enchantment_value(Str(#ENCHANT_POISON))
    EndIf
    
    If *Item\Enchantments
      For i = 0 To 32
        If *Item\Enchantments & (1<<i) ;And Not item(*Item\ItemID)\BaseEnchantments & (1<<i)
          factor = factor + enchantment_value(Str(1<<i))
        EndIf
      Next
    EndIf
    
    ActualValue = (ActualValue * factor) / 10

  EndIf
  
  ;Quality
  If (item(*Item\ItemID)\qualitaet = #QUALITY_LOW Or item(*Item\ItemID)\qualitaet = #QUALITY_HIGH) And item(*Item\ItemID)\type <> #ITEMTYPE_BASTON
    ActualValue * *Item\PowerLevel
  EndIf
  
  ;Reduce value for damaged items
  If IncludeDurability 
    If item(*Item\ItemID)\MaxDurability
      ActualValue - (ActualValue*(item(*Item\ItemID)\MaxDurability-*Item\Durability)/item(*Item\ItemID)\MaxDurability)
    EndIf
    If ( item(*Item\ItemID)\qualitaet = #QUALITY_CHARGED Or item(*Item\ItemID)\qualitaet = #QUALITY_DURATION ) And item(*Item\ItemID)\attri1 > 0
      ActualValue = ActualValue * *Item\status / item(*Item\ItemID)\attri1
      ;PrintN(GetItemName(*Item)+" status: "+str(*Item\status))
    EndIf
  EndIf
  
  ; Udjat Eye
  If *Item\ItemID = #OBJECT_UDJAT
    Select *Item\status
      Case 0: ActualValue = 50
      Case 1: item(*Item\ItemID)\BaseValue / 3
      Case 2: item(*Item\ItemID)\BaseValue / 2
    EndSelect
  EndIf
  
  ;Apply misc price adjustments
  Select item(*Item\ItemID)\type 
      
      ;Scrolls have value depending on spell contained
    Case #ITEMTYPE_SCROLL
      If *Item\Identified
        ActualValue = spells(*Item\Status)\level * 2 + (*Item\PowerLevel&255) * 5
      EndIf
      
      ; wand/staff
    Case #ITEMTYPE_BASTON
      If *Item\PowerLevel = 2
        ActualValue * 1.2           ;elder (+20% value)
      EndIf
      If *Item\PowerLevel = 3
        ActualValue * 1.5           ;ancient (+50% value)
      EndIf
      
      ;Unidentified Potion?
    Case #ITEMTYPE_POTION
      If *Item\Identified
        ActualValue = 15 + spells(item(*Item\ItemID)\attri1)\level * 5
      Else
        ActualValue = 15
      EndIf
      
      ; Unidentified mushroom?
    Case #ITEMTYPE_MUSHROOM
      If Not *Item\Identified
        ActualValue = 0
      EndIf

    Case #ITEMTYPE_AMMUNITION ;less than a full stack size ?
      If *Item\Amount < item(*Item\ItemID)\attri1
        ActualValue = 0
        ;PrintN(Str(*Item\Amount)+" < "+Str(item(*Item\ItemID)\attri1))
      EndIf
      
  EndSelect
  
  ;Return the full buy price of this item (minimum 0)
  ProcedureReturn max(0, ActualValue)
  
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 47
; FirstLine = 43
; Folding = -----
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
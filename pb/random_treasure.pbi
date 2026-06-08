;
; ------------------------------------------------------------
;
;   random_treasure.pbi
;   This file handles random treasures. It contains procedures for both generating random
;   treasure tables and for retrieving items from those treasure tables.
;
; ------------------------------------------------------------
;


;Private structures
Structure RandomItemStruct
  ItemID.w
  MinLevel.w
EndStructure

;The random tables are represented as arrays, these are resized automatically when needed
Global Dim RandomArmorItems.RandomItemStruct(0)
Global Dim RandomWeaponItems.RandomItemStruct(0)
Global Dim RandomStaffItems.RandomItemStruct(0)
Global Dim RandomAmmoItems.RandomItemStruct(0)
Global Dim RandomLightItems.RandomItemStruct(0)
Global Dim RandomRingItems.RandomItemStruct(0)
Global Dim RandomNecklaceItems.RandomItemStruct(0)
Global Dim RandomPotionItems.RandomItemStruct(0)
Global Dim RandomMushroomItems.RandomItemStruct(0)
Global Dim RandomFoodItems.RandomItemStruct(0)
Global Dim RandomGemItems.RandomItemStruct(0)
Global Dim RandomBowItems.RandomItemStruct(0)
Global Dim RandomMiscItems.RandomItemStruct(0)
Global Dim RandomToolItems.RandomItemStruct(0)
Global Dim RandomBookItems.RandomItemStruct(0)

; ---------------------------------------------------------------------------------------
;This appends a item to the end of an array and increases the array size if needed.
Procedure AddItemToList( Array ItemList.RandomItemStruct(1), ItemID.w )
  
  ;Increase array size by 1
  If ItemList(ArraySize(ItemList()))\ItemID <> #Null
    ReDim ItemList(ArraySize(ItemList()) + 1)
  EndIf
    
  ;Put element in array
  ItemList( ArraySize(ItemList()) )\ItemID = ItemID
  ItemList( ArraySize(ItemList()) )\MinLevel = item(ItemID)\minlevel
      
EndProcedure

; ---------------------------------------------------------------------------------------
;Initializes the random treasure tables
Procedure InitializeRandomTreasureTables()
  Protected ItemID.w, i.w
    
  ;Loop through each item and add them to a list
  For ItemID = 0 To #NR_OF_ITEMS
    
    ;Dont add items that are not initialized
    If Not item(itemID)\minlevel
      Continue
    EndIf
  
    Select item(itemID)\type
        
      Case #ITEMTYPE_AMMUNITION
        AddItemToList(RandomAmmoItems(), ItemID)        
        
      Case #ITEMTYPE_ARMOR, #ITEMTYPE_SHIELD, #ITEMTYPE_GLOVE, #ITEMTYPE_HELMET, #ITEMTYPE_BOOTS, #ITEMTYPE_MASK
        AddItemToList(RandomArmorItems(), ItemID)
        
      Case #ITEMTYPE_BASTON
        AddItemToList(RandomStaffItems(), ItemID)
        
      Case #ITEMTYPE_BOW
        AddItemToList(RandomBowItems(), ItemID)
        
      Case #ITEMTYPE_EMERALD
        AddItemToList(RandomGemItems(), ItemID)
  
      Case #ITEMTYPE_FOOD, #ITEMTYPE_ALCOHOLIC
        AddItemToList(RandomFoodItems(), ItemID)
  
      Case #ITEMTYPE_LIGHT
        AddItemToList(RandomLightItems(), ItemID)  

      Case #ITEMTYPE_MUSHROOM
        AddItemToList(RandomMushroomItems(), ItemID)
                
      Case #ITEMTYPE_NECKLACE
        AddItemToList(RandomNecklaceItems(), ItemID)                
        
      Case #ITEMTYPE_POTION
        AddItemToList(RandomPotionItems(), ItemID)
        
      Case #ITEMTYPE_RING
        AddItemToList(RandomRingItems(), ItemID)
                
      Case #ITEMTYPE_WEAPON
        AddItemToList(RandomWeaponItems(), ItemID)
                
      Case #ITEMTYPE_TOOL
        AddItemToList(RandomToolItems(), ItemID)
        
      Default
        AddItemToList(RandomMiscItems(), ItemID)
                
    EndSelect
        
  Next
  
  ;Now sort each list according to item level
  SortStructuredArray(RandomAmmoItems(), #PB_Sort_Ascending, OffsetOf(RandomItemStruct\MinLevel), #PB_Word)
  SortStructuredArray(RandomArmorItems(), #PB_Sort_Ascending, OffsetOf(RandomItemStruct\MinLevel), #PB_Word)
  SortStructuredArray(RandomWeaponItems(), #PB_Sort_Ascending, OffsetOf(RandomItemStruct\MinLevel), #PB_Word)
  SortStructuredArray(RandomStaffItems(), #PB_Sort_Ascending, OffsetOf(RandomItemStruct\MinLevel), #PB_Word)
  SortStructuredArray(RandomBowItems(), #PB_Sort_Ascending, OffsetOf(RandomItemStruct\MinLevel), #PB_Word)
  SortStructuredArray(RandomGemItems(), #PB_Sort_Ascending, OffsetOf(RandomItemStruct\MinLevel), #PB_Word)
  SortStructuredArray(RandomFoodItems(), #PB_Sort_Ascending, OffsetOf(RandomItemStruct\MinLevel), #PB_Word)
  SortStructuredArray(RandomMushroomItems(), #PB_Sort_Ascending, OffsetOf(RandomItemStruct\MinLevel), #PB_Word)
  SortStructuredArray(RandomNecklaceItems(), #PB_Sort_Ascending, OffsetOf(RandomItemStruct\MinLevel), #PB_Word)
  SortStructuredArray(RandomPotionItems(), #PB_Sort_Ascending, OffsetOf(RandomItemStruct\MinLevel), #PB_Word)
  SortStructuredArray(RandomRingItems(), #PB_Sort_Ascending, OffsetOf(RandomItemStruct\MinLevel), #PB_Word)
  SortStructuredArray(RandomToolItems(), #PB_Sort_Ascending, OffsetOf(RandomItemStruct\MinLevel), #PB_Word)
  SortStructuredArray(RandomMiscItems(), #PB_Sort_Ascending, OffsetOf(RandomItemStruct\MinLevel), #PB_Word)
    
  ;Debug: Print all item tables
  CompilerIf #DEBUG_SWITCH_WRITE_LISTS
    Protected FileID.i = CreateFile(#PB_Any, "itemlist.txt")
    
    
    Macro PrintTable(LISTNAME, ARY)
      WriteStringN(FileID, "----------------")
      WriteStringN(FileID, LISTNAME)
      WriteStringN(FileID, "----------------")
      For i = 0 To ArraySize( ARY() ) -1
        
        ItemID = ARY(i)
        
        If Translations(English)\hashmap(Item(ItemID)\hash) = ""
          Continue
        EndIf
        
        WriteStringN(FileID, "Name: " + Translations(English)\hashmap(Item(ItemID)\hash))
        WriteStringN(FileID, "Level: " + Str(Item(ItemID)\minlevel) )
        If Item(ItemID)\magisch
          WriteStringN(FileID, "Magical: Yes")
        Else
          WriteStringN(FileID, "Magical: No")
        EndIf
        WriteStringN(FileID, "BaseValue: " + Str(Item(ItemID)\BaseValue) )
        WriteStringN(FileID, "" )
      Next
    EndMacro
    
    ;Describe each table in order
    ;PrintTable( "RANDOM MELEE WEAPONS", RandomWeaponItems )
    ;PrintTable( "RANDOM ARMOR", RandomArmorItems )
    ;PrintTable( "RANDOM FOODSTUFFS", RandomFoodItems )
    ;PrintTable( "RANDOM POTIONS", RandomPotionItems )
    ;PrintTable( "RANDOM RINGS", RandomRingItems )
    ;PrintTable( "RANDOM AMULETS", RandomNecklaceItems )
    ;PrintTable( "RANDOM STAVES/WANDS", RandomStaffItems )
    ;PrintTable( "RANDOM MUSHROOMS", RandomMushroomItems )
    ;PrintTable( "RANDOM GEMS", RandomGemItems )
    ;PrintTable( "RANDOM RANGED WEAPONS", RandomBowItems )
    ;PrintTable( "RANDOM AMMO", RandomAmmoItems )
    ;PrintTable( "RANDOM TOOLS", RandomToolItems )
    ;PrintTable( "RANDOM OTHER STUFF", RandomMiscItems )
    
    ;Describe items that never spawn naturally
    WriteStringN(FileID, "----------------")
    WriteStringN(FileID, "ITEMS THAT DO NOT SPAWN IN RANDOM TABLES" )
    WriteStringN(FileID, "----------------")
    For ItemID = 0 To #NR_OF_ITEMS
      
      If Translations(English)\hashmap(Item(ItemID)\hash) = "" Or ITem(ItemID)\MinLevel <> 0
        Continue
      EndIf
      
      WriteStringN(FileID, "Name: " + Translations(English)\hashmap(Item(ItemID)\hash))
      WriteStringN(FileID, "Level: " + Str(Item(ItemID)\minlevel) )
      If Item(ItemID)\magisch
        WriteStringN(FileID, "Magical: Yes")
      Else
        WriteStringN(FileID, "Magical: No")
      EndIf
      WriteStringN(FileID, "BaseValue: " + Str(Item(ItemID)\BaseValue) )
      WriteStringN(FileID, "" )
    Next
    
    ;Now last list free item slots
    WriteStringN(FileID, "----------------")
    WriteStringN(FileID, "FREE ITEM SLOTS" )
    WriteStringN(FileID, "----------------")
    For ItemID = 1 To #NR_OF_ITEMS
      If Translations(English)\hashmap(Item(ItemID)\hash) = ""
        WriteStringN(FileID, Str(ItemID))
      EndIf
    Next
    
      
    ;all done!
    CloseFile(FileID)
  CompilerEndIf
    
EndProcedure

; ---------------------------------------------------------------------------------------
Procedure RandomItem( Array ItemList.RandomItemStruct(1), DungeonLevel.w, AllowMagic.b, ForceMagicMode.b = #False )
  Protected randomItemID.w
  
  Protected i.i,ItemID.i
  Protected magicCount.i = 0
  Protected mundaneCount.i = 0
  Protected maxindex.i = ArraySize(ItemList())
  
  For i = 0 To ArraySize(ItemList())
    If ItemList(i)\MinLevel > DungeonLevel
      maxindex = i - 1
      Break
    EndIf
    ItemID = ItemList(i)\ItemID
    If item(ItemID)\unique And FindMapElement(Game\UniqueItems(), item(ItemID)\hash)
      Continue ;skip unique items that already exist
    EndIf  
    If item(ItemList(i)\ItemID)\magisch
      magicCount + 1
    Else
      mundaneCount + 1
    EndIf
  Next i

  ;Found no valid item? Then simply return first item from list
  If maxindex < 1
    ProcedureReturn ItemList(0)\ItemID
  EndIf
  
  If (Not AllowMagic) And (mundaneCount = 0)
    ;switch on magic allowance if there IS no mundane item
    AllowMagic = #True
  EndIf
  
  If ForceMagicMode And AllowMagic And (magicCount = 0)
    ;there IS no item with magic status for this level
    ;so we invert the requirement to at least generate an item at all
    AllowMagic = #False
  EndIf
    
  If (Not AllowMagic) ;forced non magic item
    randomItemID = MyRand(#CHANCE_TREASURE,mundaneCount-1)
    For i = 0 To ArraySize(ItemList())
      ItemID = ItemList(i)\ItemID
      If Not item(ItemList(i)\ItemID)\magisch
        If item(ItemID)\unique And FindMapElement(Game\UniqueItems(),item(ItemID)\hash)
          Continue ;skip unique items that already exist
        EndIf  
        If randomItemID = 0
          ProcedureReturn ItemList(i)\ItemID
        EndIf
        randomItemID - 1
      EndIf
    Next i
  ElseIf ForceMagicMode ;forced magic item
    randomItemID = MyRand(#CHANCE_TREASURE,magicCount-1)
    For i = 0 To ArraySize(ItemList())
      ItemID = ItemList(i)\ItemID
      If item(ItemList(i)\ItemID)\magisch
        If item(ItemID)\unique And FindMapElement(Game\UniqueItems(),item(ItemID)\hash)
          Continue ;skip unique items that already exist
        EndIf  
        If randomItemID = 0
          ProcedureReturn ItemList(i)\ItemID
        EndIf
        randomItemID - 1
      EndIf
    Next i
  Else ;allow magic and mundane items
    randomItemID = MyRand(#CHANCE_TREASURE,magicCount+mundaneCount-1)
    For i = 0 To ArraySize(ItemList())
      ItemID = ItemList(i)\ItemID
      If item(ItemID)\unique And FindMapElement(Game\UniqueItems(),item(ItemID)\hash)
        Continue ;skip unique items that already exist
      EndIf  
      If randomItemID = 0
        ProcedureReturn ItemList(i)\ItemID
      EndIf
      randomItemID - 1
    Next i
  EndIf
    
  
    ;LOG_DEBUG("randomItem candicate: "+item(randomItemID)\hash)
      
EndProcedure


; --------------------------------------------------------------------------------
;Generates a random item of the specified type
Procedure GenerateRandomItem( ItemType.b, AllowMagical.b = #False, TreasureLevel.w = #PB_Default )
  Protected ItemID.w, Value.w

  
  ;Default treasure level?
  If TreasureLevel = #PB_Default
    Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)

    ;Get treasure level directly from dungeon level
    TreasureLevel = *Level\DungeonLevel
    
    ;Luck increases treasure level
    TreasureLevel + PlayerGetLuck(*CurrentPlayer)
  EndIf

  Repeat  
  ;Generate random mundane treasure
  Select ItemType
        
    ;Mushroom
    Case #ITEMTYPE_MUSHROOM
      ItemID = RandomItem(RandomMushroomItems(), TreasureLevel, AllowMagical)
    
    ;Magic Ring 
    Case #ITEMTYPE_RING
      ItemID = RandomItem(RandomRingItems(), TreasureLevel, AllowMagical)

    ;Magic Staff
    Case #ITEMTYPE_BASTON
      ItemID = RandomItem(RandomStaffItems(), TreasureLevel, AllowMagical)
      
    ;Magic Amulet
    Case #ITEMTYPE_NECKLACE
      ItemID = RandomItem(RandomNecklaceItems(), TreasureLevel, AllowMagical)
      
    ;Random armor piece
    Case #ITEMTYPE_ARMOR, #ITEMTYPE_SHIELD, #ITEMTYPE_GLOVE, #ITEMTYPE_HELMET, #ITEMTYPE_BOOTS, #ITEMTYPE_MASK
      
      ;Force either magic or no magic
      ItemID = RandomItem(RandomArmorItems(), TreasureLevel, AllowMagical,#True)
      
    ;Random weapon
    Case #ITEMTYPE_WEAPON
      
      ;Force either magic or no magic
      ItemID = RandomItem(RandomWeaponItems(), TreasureLevel, AllowMagical,#True)

      
    ;Random foodstuff
    Case #ITEMTYPE_FOOD, #ITEMTYPE_ALCOHOLIC
      ItemID = RandomFoodItems( MyRand(#CHANCE_TREASURE ,ArraySize(RandomFoodItems())) )\ItemID
      
    ;Random gem
    Case #ITEMTYPE_EMERALD
      ItemID = RandomItem(RandomGemItems(), TreasureLevel, AllowMagical)
      
    ;Random potion
    Case #ITEMTYPE_POTION
      ItemID = RandomItem(RandomPotionItems(), TreasureLevel, AllowMagical)
      
    ; Tools
    Case #ITEMTYPE_TOOL
      ItemID = RandomItem(RandomToolItems(), TreasureLevel, AllowMagical)
      
    ;Ammunition
    Case #ITEMTYPE_AMMUNITION
      ItemID = RandomItem(RandomAmmoItems(), TreasureLevel, AllowMagical)
      
    ;Scroll 
    Case #ITEMTYPE_SCROLL
      ItemID = #OBJECT_SCHRIFTROLLE
      
    ;Light source
    Case #ITEMTYPE_LIGHT
      ItemID = RandomItem(RandomLightItems(), TreasureLevel, AllowMagical)

    ;Ranged weapon
    Case #ITEMTYPE_BOW
      ItemID = RandomItem(RandomBowItems(), TreasureLevel, AllowMagical)
      
    ;Everything else
    Default

      ;Force either magic or no magic
      ItemID = RandomItem(RandomMiscItems(), TreasureLevel, AllowMagical,#True)
      
  EndSelect

  Until Not ( item(ItemID)\unique And FindMapElement( Game\UniqueItems(), item(ItemID)\hash ) )
  
  CompilerIf #DEBUG_SWITCH_DEVELOPER_MODE
    Protected Name$
    Select item(ItemID)\type
      Case #ITEMTYPE_POTION
        Name$ = "Potion (" + GetString( spells(item(ItemID)\attri1)\hash + "_name" ) + ")"
      Case #ITEMTYPE_MUSHROOM
        Name$ = "Mushroom (" + GetString( spells(item(ItemID)\attri1)\hash + "_name" ) + ")"
      Default
        Name$ = GetString(item(ItemID)\hash + "_name")
    EndSelect
    LOG_DEBUG("Random item: " + Name$ + " - ItemID " + Str(ItemID))  
  CompilerEndIf
  
  ;Finished
  ProcedureReturn ItemID
  
EndProcedure

; --------------------------------------------------------------------------------
;Generates a random magical items and returns it
Procedure GenerateMagicTreasure( TreasureLevel.w = #PB_Default )
  Protected ItemID.w
  
  ;Generate treasure
  Select get_chance(#CHANCE_TREASURE)
      
    ;Magic Ring (17%)
    Case 0 To 16
      ItemID = GenerateRandomItem(#ITEMTYPE_RING, #True, TreasureLevel)

    ;Magic Staff (15%)
    Case 17 To 31
      ItemID = GenerateRandomItem(#ITEMTYPE_BASTON, #True, TreasureLevel)
      
    ;Magic Amulet (11%)
    Case 32 To 42
      ItemID = GenerateRandomItem(#ITEMTYPE_NECKLACE, #True, TreasureLevel)

    ;Magic weapon (17%)
    Case 43 To 60
      ItemID = GenerateRandomItem(#ITEMTYPE_WEAPON, #True, TreasureLevel)

    ;Ranged weapon (8%)
    Case 61 To 68
      ItemID = GenerateRandomItem(#ITEMTYPE_BOW, #True, TreasureLevel)
      
    ;Magic armor (20%)
    Case 69 To 89
      ItemID = GenerateRandomItem(#ITEMTYPE_ARMOR, #True, TreasureLevel)
      
    ;Wondrous magical items (10%)
    Case 90 To 100
      ItemID = GenerateRandomItem(#ITEMTYPE_OTHER, #True, TreasureLevel)

  EndSelect

  
  ProcedureReturn ItemID
  
EndProcedure

; --------------------------------------------------------------------------------
;Generates a random uncommon treasure (hybrid between good mundane items and magic)
Procedure GenerateUncommonTreasure(TreasureLevel.w = #PB_Default)
    Protected ItemID.w = 0

  ;Generate random mundane treasure
  Select get_chance(#CHANCE_TREASURE) 
    ;Random armor piece (10%)
    Case 0 To 10
      ItemID = GenerateRandomItem(#ITEMTYPE_ARMOR, #True, TreasureLevel)
      
    ;Random weapon (10%)
    Case 11 To 20
      ItemID = GenerateRandomItem(#ITEMTYPE_WEAPON, #False, TreasureLevel)
      
    ;Random staff (5%)
    Case 11 To 25
      ItemID = GenerateRandomItem(#ITEMTYPE_BASTON, #True, TreasureLevel)
      
    ;Random gem (10%)
    Case 26 To 35
      ItemID = GenerateRandomItem(#ITEMTYPE_EMERALD, #True, TreasureLevel)
      
    ;Random potion (9%)
    Case 36 To 45
      ItemID = GenerateRandomItem(#ITEMTYPE_POTION, #False, TreasureLevel)
      
    ; Tools (5%)
    Case 46 To 50
      ItemID = GenerateRandomItem(#ITEMTYPE_TOOL, #False, TreasureLevel)
      
    ;Magic Weapon (4%)
    Case 51 To 55
      ItemID = GenerateRandomItem(#ITEMTYPE_WEAPON, #True, TreasureLevel)
      
    ;Gold key (12%)
    Case 56 To 67
      ItemID = #OBJECT_GOLDENER_SCHLUESSEL
      
    ;Wondrous magical items (4%)
    Case 68 To 71
      ItemID = GenerateRandomItem(#ITEMTYPE_OTHER, #True, TreasureLevel)
      
    ;Magic armor (5%)
    Case 72 To 76
      ItemID = GenerateRandomItem(#ITEMTYPE_ARMOR, #False, TreasureLevel)

    ;Magic Ranged weapon (4%)
    Case 77 To 80
      ItemID = GenerateRandomItem(#ITEMTYPE_BOW, #True, TreasureLevel)
      
    ;Ranged weapon (10%)
    Case 81 To 90
      ItemID = GenerateRandomItem(#ITEMTYPE_BOW, #False, TreasureLevel)
      
    ;Everything else (9%)
    Case 91 To 100
      ItemID = GenerateRandomItem(#ITEMTYPE_OTHER, #False, TreasureLevel)
      
  EndSelect
  

  ;Now return our result!
  ProcedureReturn ItemID
  
EndProcedure

; --------------------------------------------------------------------------------
;Generates a random mundane (non-magical) treasure item and returns it
Procedure GenerateMundaneTreasure(TreasureLevel.w = #PB_Default)
  Protected ItemID.w = 0

  
  ;Generate random mundane treasure
  Select get_chance(#CHANCE_TREASURE) 
      
    ;Random armor piece (7%)
    Case 0 To 6
      ItemID = GenerateRandomItem(#ITEMTYPE_ARMOR, #False, TreasureLevel)
      
    ;Random weapon (7%)
    Case 7 To 14
      ItemID = GenerateRandomItem(#ITEMTYPE_WEAPON, #False, TreasureLevel)
      
    ;Random foodstuff (12%)
    Case 15 To 27
      ItemID = GenerateRandomItem(#ITEMTYPE_FOOD, #False, TreasureLevel)
      
    ;Random gem (5%)
    Case 28 To 33
      ItemID = GenerateRandomItem(#ITEMTYPE_EMERALD, #False, TreasureLevel)
      
    ;Random potion (12%)
    Case 34 To 46
      ItemID = GenerateRandomItem(#ITEMTYPE_POTION, #False, TreasureLevel)
      
    ; Tools (5%)
    Case 47 To 52
      ItemID = GenerateRandomItem(#ITEMTYPE_TOOL, #False, TreasureLevel)
      
    ;Ammunition (4%)
    Case 53 To 57
      ItemID = GenerateRandomItem(#ITEMTYPE_AMMUNITION, #False, TreasureLevel)
      
    ;Keys (8%)
    Case 58 To 65
      If get_chance(#CHANCE_TREASURE) > 50
        ItemID = #OBJECT_SILBERNER_SCHLUESSEL
      Else
        ItemID = #OBJECT_GOLDENER_SCHLUESSEL
      EndIf
      
    ;Scroll (4%)
    Case 66 To 70
      ItemID = #OBJECT_SCHRIFTROLLE
      
    ;Light source (16%)
    Case 71 To 87
      ItemID = GenerateRandomItem(#ITEMTYPE_LIGHT, #False, TreasureLevel)

    ;Ranged weapon (4%)
    Case 88 To 91
      ItemID = GenerateRandomItem(#ITEMTYPE_BOW, #False, TreasureLevel)
      
    ;Everything else (8%)
    Case 92 To 100
      ItemID = GenerateRandomItem(#ITEMTYPE_OTHER, #False, TreasureLevel)
      
  EndSelect
  
  ;Now return our result!
  ProcedureReturn ItemID
  
EndProcedure
; IDE Options = PureBasic 5.22 LTS (Linux - x64)
; CursorPosition = 291
; FirstLine = 243
; Folding = --
; EnableXP
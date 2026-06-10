Procedure DrawInventoryItems(*Player.character_data, Xord.i, Yord.i, columnCount.i, pre_sel.w, quickmode.w = #False)
  Protected i_character.w, j_character.w
  Protected pos.w, Mouseover.w
  Protected item.w
  Protected selectpos.w = 0

  For i_character = 0 To columnCount-1
    For j_character = 0 To (*CurrentPlayer\MaxInventory -1 )/ columnCount
      pos = i_character + (columnCount * j_character) + 1
          
      ;Limit to inventory size
      If pos > *CurrentPlayer\MaxInventory
        Break
      EndIf
          
      ;Mouse over item?
      If (MouseInput\x > (Xord + i_character*32) And MouseInput\x < (Xord + (i_character+1) * 32)) And 
         (MouseInput\y > (Yord + j_character*32) And MouseInput\y < (Yord + (j_character+1) * 32))
        MouseOver = #True
        If quickmode
          selectpos = pos
        Else
          ;Select item?
          If MouseInput\LeftButton And MouseOver And Not MouseInput\LeftButton_wait_release
            MouseInput\LeftButton_wait_release = #True
            selectpos = pos
          EndIf
        EndIf
      Else
        MouseOver = #False
      EndIf
          
          
      ;Draw grid (do first)
      If MouseOver Or (pos = pre_sel)
        ClipSprite(#SPRITE_TILESET_LABYRINTH, 0, 32, 32, 32)
        DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, Xord + (i_character * 32) , Yord + (j_character *32) )
      Else
        ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
        DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, Xord + (i_character * 32) , Yord + (j_character *32) )
      EndIf
      
      ; draw item
      If *Player\Inventory[pos]
 
        item = *Player\Inventory[pos]\ItemID

        ; if "used" show grey background
        If *Player\Inventory[pos]\Equipped
          ZoomSprite(#SPRITE_USED_FIELD, 30, 30)
          DisplayTransparentSprite(#SPRITE_USED_FIELD, Xord + (i_character * 32)+1, Yord + (j_character * 32)+1)
          ;torch ?
          If item = #OBJECT_FACKEL1
            item = #OBJECT_FACKEL2
          EndIf
          ; Lamp ?
          If item = #OBJECT_LAMPE1
           item = #OBJECT_LAMPE2
          EndIf
        EndIf

        ;Item is a scroll?
        If item(*Player\Inventory[pos]\ItemID)\type = #ITEMTYPE_SCROLL And *Player\Inventory[pos]\Identified
          draw_item(#OBJECT_IDENTIFIED_SCROLL, i_character+2, j_character+2, Xord, Yord)
          DrawSpellIcon(Xord + (i_character * 32) + 8, Yord + (j_character * 32) + 8, *Player\Inventory[pos]\Status, #True)
        Else
          draw_item(item, i_character+2, j_character+2, Xord, Yord)
        EndIf
            
        ;Stack?
        If *Player\Inventory[pos]\Amount > 1
          CompilerIf #PB_Compiler_OS = #PB_OS_Linux
            MyDrawText(Xord + ((i_character * 32) + 30), Yord + ((j_character *32 ) + 17), Str(*Player\Inventory[pos]\Amount), RGB(255,255,255), 0, #ALIGN_RIGHT)
          CompilerElse
            MyDrawText(Xord + ((i_character * 32) + 30), Yord + ((j_character *32 ) + 30 - NumberHeight), Str(*Player\Inventory[pos]\Amount), RGB(255,255,255), 0, #ALIGN_RIGHT)
          CompilerEndIf
        EndIf
      EndIf
          
         
    Next j_character
  Next i_character

  ProcedureReturn selectpos

EndProcedure

Procedure DisplayMerchantScreen( index.w )
  
  SelectElement( Game\Merchants(), index )
  Protected *Merchant.MerchantData = Game\Merchants()
  
  Protected sel_x.w = 1
  Protected sel_y.w = 1
  Protected price_sell.w = 0
  Protected price_buy.w = 0
  Protected raus.b = #False
  Protected x.w,y.w, i_trader.w, j_trader.w, pos.w
  Protected face_x.w, face_y.w
  Protected sprite_x.w, sprite_y.w, i.w
  Protected Enabled.b
  
  Protected buyItemPos.w = 0
  Protected sellItemPos.w = -1
    
  Repeat
    If Not ReadInput() : Continue : EndIf
    Protected doubleclick.b = doubleClick()
    
    ; #PB_Key_Right
    If LabyKeyPressed(#PB_Key_Right, 100)
      sel_x + 1
      If sel_x > 10
        sel_x = 10
      EndIf
      If sel_y > 9 And sel_x > 8
        sel_y = 9
      EndIf
    EndIf
    
    ; #PB_Key_Left
    If LabyKeyPressed(#PB_Key_Left, 100)
      sel_x - 1
      If sel_x < 1
        sel_x = 1
      EndIf
    EndIf
    
    ; #PB_Key_Down
    If LabyKeyPressed(#PB_Key_Down, 100)
      sel_y + 1
      If sel_y > 10
        sel_y = 10
      EndIf
      If sel_y > 9 And sel_x > 8
        sel_x = 8
      EndIf
    EndIf
    
    ; #PB_Key_Up
    If LabyKeyPressed(#PB_Key_Up, 100)
      sel_y - 1
      If sel_y < 1
        sel_y = 1
      EndIf
    EndIf
    
    ;Abort with right click mouse
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      MouseInput\RightButton_wait_release = 1
      raus = 1
    EndIf
    
    price_sell = 0
    price_buy = 0
    
    If something_changed
      ClearScreen(0)
      
      ;Title
      draw_plain_frame(-1)
      MyDrawText(340, 25, GetString("MESSAGE_0066") + " (" + *CurrentPlayer\name + ")",RGB(255,255,255), 0, #ALIGN_CENTER)
      
      ; Merchant Items
      x = 25
      y = 80
      
      ;draw trader icon above the merchandise
      face_x = (*Merchant\face % 10) * 32
      face_y = (*Merchant\face / 10) * 32
      ClipSprite(#SPRITE_TILESET_LABYRINTH, face_x, face_y, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, x + 2 * 32, y - 35)
      For i_trader = 1 To 5
        For j_trader = 1 To 10
          Protected MouseOver.b
          
          pos = i_trader-1 + 5 * (j_trader-1)
          
          ;Mouse over item?
          If (MouseInput\x > (x + ((i_trader * 32) - 32)) And MouseInput\x < (x + (i_trader * 32)) And MouseInput\y > (y + ((j_trader * 32 ) - 32)) And MouseInput\y < (y + (j_trader * 32 )))
            MouseOver = #True
          Else
            MouseOver = #False
          EndIf

          ;Select item?
          If MouseInput\LeftButton And MouseOver And Not MouseInput\LeftButton_wait_release
            MouseInput\LeftButton_wait_release = #True
            sel_x = i_trader
            sel_y = j_trader
            buyItemPos = pos
            sellItemPos = -1
          ElseIf sel_x = i_trader And sel_y = j_trader
            sel_x = i_trader
            sel_y = j_trader
            buyItemPos = pos
            sellItemPos = -1
          EndIf          
          
          ; draw item
          If *Merchant\Inventory[pos]
            sprite_x = *Merchant\Inventory[pos]\ItemID - 1
            sprite_y = sprite_x / 16
            sprite_x = sprite_x % 16
            
            ;Item is a scroll?
            If item(*Merchant\Inventory[pos]\ItemID)\type = #ITEMTYPE_SCROLL
              draw_item(#OBJECT_IDENTIFIED_SCROLL, i_trader, j_trader, x+32, y+32)
              DrawSpellIcon(x + (i_trader * 32) - 24, y + (j_trader * 32) - 24, *Merchant\Inventory[pos]\Status, #True)
            Else
              draw_item(*Merchant\Inventory[pos]\ItemID, i_trader, j_trader, x+32, y+32)
              If *Merchant\Inventory[pos]\Amount > 1
                MyDrawText(x + (i_trader * 32) -2 ,  y + (j_trader * 32) - 15, Str(*Merchant\Inventory[pos]\Amount), RGB(255,255,255), 0, #ALIGN_RIGHT)
              EndIf
            EndIf
          EndIf
          
          ;Draw grid (do last)
          If MouseOver Or (sel_x = i_trader And sel_y = j_trader)
            ClipSprite(#SPRITE_TILESET_LABYRINTH, 0, 32, 32, 32)
            DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, x + ((i_trader * 32) - 32), y + ((j_trader *32 ) - 32))
          Else
            ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
            DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, x + ((i_trader * 32) - 32), y + ((j_trader *32 ) - 32))
          EndIf
          
          ;Describe item
          If sel_x = i_trader And sel_y = j_trader And buyItemPos <> -1 And *Merchant\Inventory[buyItemPos]
            Protected Color.l = RGB(150,150,150)
            DisplayItemTooltip(*Merchant\Inventory[buyItemPos], 320-SpriteWidth(#SPRITE_ITEM_TOOLTIP)/2, 200)
            
            ;Get item price
            price_buy = ItemGetValue(*Merchant\Inventory[buyItemPos])
            
            ;Haggle?
            If *CurrentPlayer\SkillsKnown[#SKILL_FEILSCHEN]
              price_buy = Max(1, (price_buy * 3) / 4)
            EndIf
            
            ;Too expensive?
            If price_buy > GetPlayerGold(*CurrentPlayer)
              Color = RGB(255, 0, 0)
            EndIf
            
            ;Describe total item cost
            Protected price$ = GetString("MESSAGE_0101") + " " + Str(price_buy) + GetString("MESSAGE_0008")
            MyColor = Color
            MyDrawText(320, 116, price$, Color, SpriteWidth(#SPRITE_ITEM_TOOLTIP), #ALIGN_CENTER)
          EndIf
          
        Next j_trader
      Next i_trader
      
      ; --------------------------------
      ; Character Items
      
      ; character icon above inventory items
      x = 455
      y = 76
      DrawPlayer(*CurrentPlayer, x + 2 * 32 , y - 35)
      pos = 0
      If sel_x > 5
        pos = sel_x - 5 + (sel_y -1)*5
        If *CurrentPlayer\Inventory[Pos]
          sellItemPos = pos
          buyItemPos = -1
        EndIf
      EndIf
      pos = DrawInventoryItems(*CurrentPlayer, x, y, 5, pos)
      If pos > 0
        sel_x = 6 + (pos-1) % 5
        sel_y = 1 + (pos-1) / 5
        buyItemPos = -1
        sellItemPos = pos
      EndIf

     ;Describe item
      If sellItemPos <> -1 And *CurrentPlayer\Inventory[sellItemPos]
        DisplayItemTooltip(*CurrentPlayer\Inventory[sellItemPos], 320-SpriteWidth(#SPRITE_ITEM_TOOLTIP)/2, 200)
            
        ;Get item price (sell at 50%)
        price_sell = ItemGetValue(*CurrentPlayer\Inventory[sellItemPos]) / 2
            
        ;Describe total item cost
        MyDrawText(320, 116, GetString("MESSAGE_0587") + Str(price_sell) + " " + GetString("MESSAGE_0008"), RGB(150,150,150), 0, #ALIGN_CENTER)
      EndIf
      
      
      ;Player gold
      MyDrawText(320, 40, GetString("MESSAGE_0883") + Str(GetPlayerGold(*CurrentPlayer)), RGB(255,255,1), 0, #ALIGN_CENTER) 
      
      ;Buy Item
      Enabled = Bool(buyItemPos <> -1 And *Merchant\Inventory[buyItemPos] And GetPlayerGold(*CurrentPlayer) >= price_buy)
      If DoButton(#BUTTON_RIGHT, #POS_TRADER_BUY_X, #POS_TRADER_BUY_Y, #PB_Key_Space, Enabled) Or
         (Enabled And (doubleclick Or LabyKeyPressed(#PB_Key_Return) ) )
        If Getbackpackspace()
          PlayerLoseGold(*CurrentPlayer, price_buy)
          LabyPlaySound(#SOUND_BUY)
          AddMessage(*CurrentPlayer, GetString("MESSAGE_0437") + GetItemName(*Merchant\Inventory[buyItemPos]), #COLOR_YELLOW)
          price_buy = 0
          
          ;Add item to player backpack and remove it from merchant inventory
          AddBackpackItem(*CurrentPlayer, *Merchant\Inventory[buyItemPos] , #ITEM_GET_SILENT)
          *Merchant\Inventory[buyItemPos] = #Null
        EndIf
        sellItemPos = -1
        buyItemPos = -1
      EndIf
      
      
      ;Sell Item
      Enabled = Bool(sellItemPos <> -1 And *CurrentPlayer\Inventory[sellItemPos])
      If DoButton(#BUTTON_LEFT, #POS_TRADER_SELL_X, #POS_TRADER_SELL_Y, #PB_Key_Space, Enabled) Or
         (Enabled And (doubleclick Or LabyKeyPressed(#PB_Key_Return) ) )
        Protected *SellItem.item_type = *CurrentPlayer\Inventory[sellItemPos]
        
        If PlayerHasCurse(*CurrentPlayer, #CURSE_DES_LEPRECHAUN)
          nachricht7(GetString("MESSAGE_0007") + GetItemName(*CurrentPlayer\Inventory[sellItemPos]), #COLOR_WHITE)
        Else
          If *SellItem And *SellItem\Duration = 0 And *SellItem\ItemID <> #OBJECT_BEUTEL
            
            Protected stack.w = 1
            ;ammunition is sold/bought in full stacks
            If item(*SellItem\ItemID)\Type = #ITEMTYPE_AMMUNITION
              stack = item(*SellItem\ItemID)\Attri1
            EndIf

            ;Add item to merchant inventory if we find room for it
            For i = 0 To #BACKPACK_LIMIT
              If Not *Merchant\Inventory[i]   ; empty merchant slot
                PlayerUnEquipItem(*CurrentPlayer, sellItemPos)
                PlayerGiveGold(*CurrentPlayer, price_sell)
                nachricht7(GetString("MESSAGE_0438") + GetItemName(*CurrentPlayer\Inventory[sellItemPos]), #COLOR_YELLOW)
                price_sell = 0
                
                ;Simple case: only 1 item (stack)
                If *SellItem\Amount <= stack
                  *Merchant\Inventory[i] = *SellItem
                  ChangeQuickSlotItem(sellItemPos, -2, *CurrentPlayer)
                  *CurrentPlayer\Inventory[sellItemPos] = #Null
                  
                ;Its a stack, reduce stack by 1 and spawn new item in merchant inventory
                Else
                  *Merchant\Inventory[i] = SpawnItem(*SellItem\ItemID, stack, *SellItem\Status, *SellItem\PowerLevel, *SellItem\Durability, 0, *SellItem\Enchantments)  
                  *SellItem\Amount - stack   
                EndIf
                
                ;Identify item exept mushrooms
                If item(*SellItem\ItemID)\type <> #ITEMTYPE_MUSHROOM
                  *SellItem\Identified = #True
                  *Merchant\Inventory[i]\Identified = #True
                EndIf

                Break
              EndIf
            Next
            
          EndIf
        EndIf
        sellItemPos = -1
        buyItemPos = -1
      EndIf
      
      ; exit button
      If DoButton(#BUTTON_SMALL_ABORT, #POS_TRADER_EXIT_X, #POS_TRADER_EXIT_Y, #PB_Key_Escape)
        raus = #True
      EndIf
      
      end_screen()
    EndIf ; something_changed
    
  Until raus = 1
EndProcedure



Procedure CreateMerchant( face.w, level.w, SmallTrader.b )
  
  ;Add new merchant to the end of the list
  LastElement( Game\Merchants() )
  Protected *Merchant.MerchantData = AddElement( Game\Merchants() )
  Protected Value.w, i.w

  rngswap(#RNG_MERCHANT,#CHANCE_TREASURE)

  ;Randomize face?
  If face = #PB_Any
    Select MyRand(#CHANCE_TREASURE,9)
      Case 0
        face = #FIELD_TRADER1
      Case 1
        face = #FIELD_TRADER5
      Case 2
        face = #FIELD_TRADER2
      Case 3
        face = #FIELD_TRADER2_2
      Case 4
        face = #FIELD_TRADER3
      Case 5
        face = #FIELD_TRADER6
      Case 6
        face = #FIELD_TRADER9
      Case 7
        face = #FIELD_TRADER10
      Case 8
        face = #FIELD_TRADER4
      Case 9
        face = #FIELD_TRADER4_4
    EndSelect
  EndIf
  *Merchant\face = face


  If SmallTrader
    
    LOG_DEBUG("Generate small trader level :" + Str(level))  

    Select MyRand(#CHANCE_TREASURE,13)
        
        ;Waterskin trader
      Case 0
        *Merchant\Inventory[0] = SpawnItem(#OBJECT_WASSERSCHLAUCH)
        *Merchant\Inventory[1] = SpawnItem(GenerateRandomItem(#ITEMTYPE_FOOD, #False, level))
        
        ;Torch Merchant
      Case 1
        *Merchant\Inventory[0] = SpawnItem(#OBJECT_FACKEL1)
        *Merchant\Inventory[1] = SpawnItem(#OBJECT_FACKEL1)
        
        ;Scroll trader
      Case 2
        *Merchant\Inventory[0] = SpawnItem(#OBJECT_SCHRIFTROLLE)
        *Merchant\Inventory[1] = SpawnItem(#OBJECT_SCHRIFTROLLE)
        
        ;Key merchant
      Case 3
        *Merchant\Inventory[0] = SpawnItem( #OBJECT_SILBERNER_SCHLUESSEL)
        *Merchant\Inventory[1] = SpawnItem( #OBJECT_GOLDENER_SCHLUESSEL)
        
        ;Tool merchant
      Case 4
        *Merchant\Inventory[0] = SpawnItem( GenerateRandomItem(#ITEMTYPE_TOOL, #True, level) )
        *Merchant\Inventory[1] = SpawnItem( GenerateRandomItem(#ITEMTYPE_TOOL, #True, level) )
        
        ;Potion trader
      Case 5
        *Merchant\Inventory[0] = SpawnItem( GenerateRandomItem(#ITEMTYPE_POTION, #True, 1) )
        *Merchant\Inventory[1] = SpawnItem( GenerateRandomItem(#ITEMTYPE_POTION, #True, 1) )
        
        ;Gem trader
      Case 6
        *Merchant\Inventory[0] = SpawnItem( GenerateRandomItem(#ITEMTYPE_EMERALD, #True, #MAXLEVELS) )
        *Merchant\Inventory[1] = SpawnItem( GenerateRandomItem(#ITEMTYPE_EMERALD, #True, #MAXLEVELS) )
        
        ;Leather armor trader
      Case 7
        *Merchant\Inventory[0] = SpawnItem(#OBJECT_LEDERRUESTUNG1)
        *Merchant\Inventory[1] = SpawnItem(#OBJECT_LEDERRUESTUNG2)
        
        ;Boot trader
      Case 8
        *Merchant\Inventory[0] = SpawnItem(#OBJECT_STIEFEL1)
        *Merchant\Inventory[1] = SpawnItem(#OBJECT_STIEFEL2)
        
        ;Apple trader
      Case 9
        *Merchant\Inventory[0] = SpawnItem(#OBJECT_APFEL)
        *Merchant\Inventory[1] = SpawnItem(#OBJECT_APFEL)
        
        ;Food merchant
      Case 10
        *Merchant\Inventory[0] = SpawnItem( GenerateRandomItem(#ITEMTYPE_FOOD, #False, #MAXLEVELS) )
        *Merchant\Inventory[1] = SpawnItem( GenerateRandomItem(#ITEMTYPE_FOOD, #False, #MAXLEVELS) )
        
        ;Sling trader
      Case 11
        *Merchant\Inventory[0] = SpawnItem(#OBJECT_STEINE)
        *Merchant\Inventory[1] = SpawnItem(#OBJECT_SCHLEUDER)
        
        ;Crossbow Trader
      Case 12
        *Merchant\Inventory[0] = SpawnItem(#OBJECT_ARMBRUST)
        *Merchant\Inventory[1] = SpawnItem(#OBJECT_PFEIL,item(#OBJECT_PFEIL)\attri1)
        
        ;Candle merchant
      Case 13
        *Merchant\Inventory[0] = SpawnItem(#OBJECT_CANDLE)
        *Merchant\Inventory[1] = SpawnItem(#OBJECT_CANDLE)
    EndSelect ; small trader
    
    
    ;Big merchant!
  Else
    LOG_DEBUG("Generate big trader level :" + Str(level))  
    ;Inventory depends on what we look like!
    Select face
        
      Case #FIELD_TRADER1
        *Merchant\Inventory[0] = SpawnItem(GenerateRandomItem(#ITEMTYPE_FOOD, #False, level))
        *Merchant\Inventory[1] = SpawnItem(GenerateRandomItem(#ITEMTYPE_FOOD, #False, level))
        *Merchant\Inventory[2] = SpawnItem(#OBJECT_FACKEL1)
        *Merchant\Inventory[3] = SpawnItem(#OBJECT_LAMPE1)
        *Merchant\Inventory[4] = SpawnItem(#OBJECT_OEL)
        ;*Merchant\Inventory[5] = SpawnItem(#OBJECT_WASSERSCHLAUCH)
        *Merchant\Inventory[5] = SpawnItem(RandomItem(RandomMiscItems(), level, #False))
        *Merchant\Inventory[6] = SpawnItem(#OBJECT_PFEIL,item(#OBJECT_PFEIL)\attri1)
        For i = 7 To 28
          *Merchant\Inventory[i] = SpawnItem(GenerateRandomItem(#ITEMTYPE_WEAPON, #False, level))
        Next
        For i = 29 To 39
          *Merchant\Inventory[i] = SpawnItem(GenerateRandomItem(#ITEMTYPE_ARMOR, #False, level))
        Next
        
      Case #FIELD_TRADER2, #FIELD_TRADER2_2:
        *Merchant\Inventory[0]= SpawnItem(GenerateRandomItem(#ITEMTYPE_FOOD, #False, level))
        *Merchant\Inventory[1]= SpawnItem(GenerateRandomItem(#ITEMTYPE_FOOD, #False, level))
        *Merchant\Inventory[2]= SpawnItem(#OBJECT_FACKEL1)
        *Merchant\Inventory[3] = SpawnItem(#OBJECT_LAMPE1)
        *Merchant\Inventory[4]= SpawnItem(#OBJECT_OEL)
        ;*Merchant\Inventory[5]= SpawnItem(#OBJECT_WASSERSCHLAUCH)
        *Merchant\Inventory[5] = SpawnItem(RandomItem(RandomMiscItems(), level, #False))
        Value = RandomItem(RandomAmmoItems(), level, #True)
        *Merchant\Inventory[6]= SpawnItem(Value,item(Value)\attri1)
        Value = RandomItem(RandomAmmoItems(), level, #True)
        *Merchant\Inventory[7]= SpawnItem(Value,item(Value)\attri1)
        *Merchant\Inventory[8]= SpawnItem(RandomItem(RandomToolItems(), level, #True))
        *Merchant\Inventory[9] = SpawnItem(RandomItem(RandomMiscItems(), level, #True))
        *Merchant\Inventory[10] = SpawnItem(RandomItem(RandomMiscItems(), level, #True))
        *Merchant\Inventory[11] = SpawnItem(RandomItem(RandomArmorItems(), level, #True))
        *Merchant\Inventory[12] = SpawnItem(RandomItem(RandomArmorItems(), level, #True))
        *Merchant\Inventory[13] = SpawnItem(RandomItem(RandomMiscItems(), level, #True))
        *Merchant\Inventory[14] = SpawnItem(RandomItem(RandomArmorItems(), level, #True))
        *Merchant\Inventory[15] = SpawnItem(RandomItem(RandomWeaponItems(), level, #True))
        *Merchant\Inventory[16] = SpawnItem(RandomItem(RandomWeaponItems(), level, #True))
        *Merchant\Inventory[17] = SpawnItem(RandomItem(RandomStaffItems(), level, #True))
        *Merchant\Inventory[18] = SpawnItem(RandomItem(RandomStaffItems(), level, #True))
        *Merchant\Inventory[19] = SpawnItem(RandomItem(RandomStaffItems(), level, #True))
        *Merchant\Inventory[20] = SpawnItem(RandomItem(RandomStaffItems(), level, #True))
        *Merchant\Inventory[21] = SpawnItem(GenerateRandomItem(#ITEMTYPE_EMERALD, #True, #MAXLEVELS))
        *Merchant\Inventory[22] = SpawnItem(GenerateRandomItem(#ITEMTYPE_EMERALD, #True, #MAXLEVELS))
        *Merchant\Inventory[23] = SpawnItem(GenerateRandomItem(#ITEMTYPE_EMERALD, #True, #MAXLEVELS))
        *Merchant\Inventory[24] = SpawnItem(GenerateRandomItem(#ITEMTYPE_EMERALD, #True, #MAXLEVELS))
        *Merchant\Inventory[25] = SpawnItem(RandomItem(RandomMiscItems(), level, #True))
        *Merchant\Inventory[26] = SpawnItem(RandomItem(RandomRingItems(), level, #True))
        *Merchant\Inventory[27] = SpawnItem(RandomItem(RandomRingItems(), level, #True))
        *Merchant\Inventory[28] = SpawnItem(RandomItem(RandomMiscItems(), level, #True))
        *Merchant\Inventory[29] = SpawnItem(RandomItem(RandomArmorItems(), level, #True))
        Value = RandomItem(RandomAmmoItems(), level, #True)
        *Merchant\Inventory[30]= SpawnItem(Value,item(Value)\attri1)
        For i = 31 To 39
          *Merchant\Inventory[i] = SpawnItem( GenerateRandomItem(#ITEMTYPE_POTION, #True, 1) )
        Next
        
      Case #FIELD_TRADER3
        *Merchant\Inventory[0] = SpawnItem(GenerateRandomItem(#ITEMTYPE_FOOD, #False, level))
        *Merchant\Inventory[1] = SpawnItem(GenerateRandomItem(#ITEMTYPE_FOOD, #False, level))
        *Merchant\Inventory[2] = SpawnItem(#OBJECT_FACKEL1)
        *Merchant\Inventory[3] = SpawnItem(#OBJECT_LAMPE1)
        *Merchant\Inventory[4] = SpawnItem(#OBJECT_OEL)
        ;*Merchant\Inventory[5] = SpawnItem(#OBJECT_WASSERSCHLAUCH)
        *Merchant\Inventory[5] = SpawnItem(RandomItem(RandomMiscItems(), level, #False))
        *Merchant\Inventory[6] = SpawnItem(#OBJECT_PFEIL,item(#OBJECT_PFEIL)\attri1)
        *Merchant\Inventory[7] = SpawnItem(RandomItem(RandomToolItems(), level, #True))
        *Merchant\Inventory[8] = SpawnItem(RandomItem(RandomMiscItems(), level, #True))
        For i = 9 To 12
          *Merchant\Inventory[i] = SpawnItem(RandomItem(RandomNecklaceItems(), level+2, #True))
        Next
        For i = 13 To 20
          *Merchant\Inventory[i] = SpawnItem(GenerateRandomItem(#ITEMTYPE_EMERALD, #True, #MAXLEVELS))
        Next
        *Merchant\Inventory[21] = SpawnItem(RandomItem(RandomArmorItems(), level, #True))
        *Merchant\Inventory[22] = SpawnItem(RandomItem(RandomArmorItems(), level, #True))
        For i = 23 To 39
          *Merchant\Inventory[i] = SpawnItem( GenerateRandomItem(#ITEMTYPE_POTION, #True, 1) )
        Next
        
      Case #FIELD_TRADER4, #FIELD_TRADER9:
        *Merchant\Inventory[0] = SpawnItem(GenerateRandomItem(#ITEMTYPE_FOOD, #False, level))
        *Merchant\Inventory[1] = SpawnItem(#OBJECT_HUEHNCHEN)
        *Merchant\Inventory[2] = SpawnItem(#OBJECT_FACKEL1)
        *Merchant\Inventory[3] = SpawnItem(#OBJECT_LAMPE1)
        *Merchant\Inventory[4] = SpawnItem(#OBJECT_OEL)
        ;*Merchant\Inventory[5] = SpawnItem(#OBJECT_WASSERSCHLAUCH)
        *Merchant\Inventory[5] = SpawnItem(RandomItem(RandomMiscItems(), level, #False))
        *Merchant\Inventory[6] = SpawnItem(#OBJECT_PFEIL,item(#OBJECT_PFEIL)\attri1)
        *Merchant\Inventory[7] = SpawnItem(RandomItem(RandomWeaponItems(), level, #True))
        *Merchant\Inventory[8] = SpawnItem(#OBJECT_SEIL)
;        *Merchant\Inventory[9] = SpawnItem(#OBJECT_SPIEGEL)
        *Merchant\Inventory[9] = SpawnItem(RandomItem(RandomMiscItems(), level, #True))
;        *Merchant\Inventory[10] = SpawnItem(#OBJECT_KRISTALLKUGEL)
        *Merchant\Inventory[10] = SpawnItem(GenerateMagicTreasure(level))
        *Merchant\Inventory[11] = SpawnItem(GenerateMagicTreasure(level))
        *Merchant\Inventory[12] = SpawnItem(#OBJECT_STAHLKUGELN)
        *Merchant\Inventory[13] = SpawnItem(#OBJECT_STEINE)
        *Merchant\Inventory[14] = SpawnItem(RandomItem(RandomRingItems(), level, #True))
        *Merchant\Inventory[15] = SpawnItem(RandomItem(RandomRingItems(), level, #True))
        *Merchant\Inventory[16] = SpawnItem(RandomItem(RandomRingItems(), level, #True))
        *Merchant\Inventory[17] = SpawnItem(RandomItem(RandomRingItems(), level, #True))
        *Merchant\Inventory[18] = SpawnItem(RandomItem(RandomRingItems(), level, #True))
        *Merchant\Inventory[19] = SpawnItem(RandomItem(RandomRingItems(), level, #True))
        *Merchant\Inventory[20] = SpawnItem(RandomItem(RandomWeaponItems(), level, #True))
        *Merchant\Inventory[21] = SpawnItem(RandomItem(RandomArmorItems(), level, #True))
        *Merchant\Inventory[22] = SpawnItem(RandomItem(RandomBowItems(), level, #True))
        Value = GenerateRandomItem(#ITEMTYPE_AMMUNITION, #False, level)
        *Merchant\Inventory[23]= SpawnItem(Value,item(Value)\attri1)
        *Merchant\Inventory[24] = SpawnItem(RandomItem(RandomArmorItems(), level, #True))
        *Merchant\Inventory[25] = SpawnItem(RandomItem(RandomWeaponItems(), level, #True))
        *Merchant\Inventory[26] = SpawnItem(RandomItem(RandomWeaponItems(), level, #True))
        *Merchant\Inventory[27] = SpawnItem(#OBJECT_SCHINKEN)
        *Merchant\Inventory[28] = SpawnItem(RandomItem(RandomArmorItems(), level, #True))
        *Merchant\Inventory[29] = SpawnItem(RandomItem(RandomWeaponItems(), level, #True))
        *Merchant\Inventory[30] = SpawnItem(RandomItem(RandomWeaponItems(), level, #True))
        For i = 31 To 39
          *Merchant\Inventory[i] = SpawnItem(#OBJECT_SCHRIFTROLLE)
        Next
        
      Case #FIELD_TRADER4_4, #FIELD_TRADER10:
        *Merchant\Inventory[0]  = SpawnItem(GenerateRandomItem(#ITEMTYPE_FOOD, #False, level))
        *Merchant\Inventory[1]  = SpawnItem(#OBJECT_SCHINKEN)
        *Merchant\Inventory[2]  = SpawnItem(#OBJECT_FACKEL1)
        *Merchant\Inventory[3]  = SpawnItem(#OBJECT_LAMPE1)
        *Merchant\Inventory[4]  = SpawnItem(#OBJECT_OEL)
        ;*Merchant\Inventory[5]  = SpawnItem(#OBJECT_WASSERSCHLAUCH)
        *Merchant\Inventory[5] = SpawnItem(RandomItem(RandomMiscItems(), level, #False))
        *Merchant\Inventory[6]  = SpawnItem(#OBJECT_PFEIL,item(#OBJECT_PFEIL)\attri1)
        *Merchant\Inventory[7]  = SpawnItem(RandomItem(RandomNecklaceItems(), level, #True))
        *Merchant\Inventory[8]  = SpawnItem(RandomItem(RandomNecklaceItems(), level, #True))
        *Merchant\Inventory[9]  = SpawnItem(#OBJECT_ANGEL)
        *Merchant\Inventory[10] = SpawnItem(#OBJECT_ZAUBEREI)
        *Merchant\Inventory[11] = SpawnItem(#OBJECT_FALLENWERKZEUG)
        *Merchant\Inventory[12] = SpawnItem(#OBJECT_GOLDENE_AXT)
        *Merchant\Inventory[13] = SpawnItem(#OBJECT_GOLDENER_HAMMER)
        *Merchant\Inventory[14] = SpawnItem(#OBJECT_ROTER_SPEER)
        *Merchant\Inventory[15] = SpawnItem(#OBJECT_GOLDENER_DREIZACK)
        *Merchant\Inventory[16] = SpawnItem(#OBJECT_BLUTIGE_AXT)
        *Merchant\Inventory[17] = SpawnItem(#OBJECT_GOLDENER_MORGENSTERN)
        *Merchant\Inventory[18] = SpawnItem(#OBJECT_STAHLHELM1)
        *Merchant\Inventory[19] = SpawnItem(#OBJECT_STAHLHELM2)
        *Merchant\Inventory[20] = SpawnItem(#OBJECT_DAGGER2)
        *Merchant\Inventory[21] = SpawnItem(#OBJECT_FLORETTE)
        *Merchant\Inventory[22] = SpawnItem(#OBJECT_DAGGER3)
        *Merchant\Inventory[23] = SpawnItem(#OBJECT_DAGGER4)
        *Merchant\Inventory[24] = SpawnItem(#OBJECT_KURZSCHWERT)
        *Merchant\Inventory[25] = SpawnItem(#OBJECT_FALCHION)
        *Merchant\Inventory[26] = SpawnItem(#OBJECT_DAGGER5)
        *Merchant\Inventory[27] = SpawnItem(#OBJECT_FALCHION2)
        *Merchant\Inventory[28] = SpawnItem(#OBJECT_BREITSCHWERT)
        *Merchant\Inventory[29] = SpawnItem(#OBJECT_BREITSCHWERT2)
        *Merchant\Inventory[30] = SpawnItem(#OBJECT_ZWEIHAENDER)
        *Merchant\Inventory[31] = SpawnItem(#OBJECT_ZWEIHAENDER2)
        *Merchant\Inventory[32] = SpawnItem(#OBJECT_STABAXT3)
        *Merchant\Inventory[33] = SpawnItem(#OBJECT_STABAXT4)
        *Merchant\Inventory[34] = SpawnItem(#OBJECT_SENSE1)
        *Merchant\Inventory[35] = SpawnItem(#OBJECT_SENSE2)
        For i = 36 To 39
          *Merchant\Inventory[i] = SpawnItem(#OBJECT_SCHRIFTROLLE)
        Next
        
      Case #FIELD_TRADER5
        For i = 0 To 10
          *Merchant\Inventory[i] = SpawnItem( GenerateRandomItem(#ITEMTYPE_POTION, #True, 1) )
        Next
        
        For i = 11 To 15
          *Merchant\Inventory[i] = SpawnItem(GenerateRandomItem(#ITEMTYPE_RING, #True, #MAXLEVELS))
        Next
        
        For i = 16 To 20
          *Merchant\Inventory[i] = SpawnItem(GenerateRandomItem(#ITEMTYPE_NECKLACE, #True, #MAXLEVELS))
        Next
        
        For i = 21 To 30
          *Merchant\Inventory[i] = SpawnItem(GenerateRandomItem(#ITEMTYPE_SCROLL, #False, #MAXLEVELS))
        Next
        
        For i = 31 To 35
          *Merchant\Inventory[i] = SpawnItem(GenerateRandomItem(#ITEMTYPE_EMERALD, #False, #MAXLEVELS))
        Next
        
        *Merchant\Inventory[36] = SpawnItem(GenerateMagicTreasure(level))
        *Merchant\Inventory[37] = SpawnItem(RandomItem(RandomMiscItems(), level, #True))
        
      Case #FIELD_TRADER6
        *Merchant\Inventory[0] = SpawnItem(GenerateRandomItem(#ITEMTYPE_FOOD, #False, #MAXLEVELS))
        *Merchant\Inventory[1] = SpawnItem(GenerateRandomItem(#ITEMTYPE_FOOD, #False, #MAXLEVELS))
        *Merchant\Inventory[2] = SpawnItem(GenerateRandomItem(#ITEMTYPE_FOOD, #False, #MAXLEVELS))
        *Merchant\Inventory[3] = SpawnItem(GenerateRandomItem(#ITEMTYPE_FOOD, #False, #MAXLEVELS))
        *Merchant\Inventory[4] = SpawnItem(GenerateRandomItem(#ITEMTYPE_FOOD, #False, #MAXLEVELS))
        
        *Merchant\Inventory[5] = SpawnItem(GenerateRandomItem(#ITEMTYPE_LIGHT, #False, #MAXLEVELS))
        *Merchant\Inventory[6] = SpawnItem(GenerateRandomItem(#ITEMTYPE_LIGHT, #False, #MAXLEVELS))
        
        *Merchant\Inventory[7] = SpawnItem(GenerateRandomItem(#ITEMTYPE_TOOL, #False, #MAXLEVELS))
        *Merchant\Inventory[8] = SpawnItem(GenerateRandomItem(#ITEMTYPE_TOOL, #False, #MAXLEVELS))
        
        *Merchant\Inventory[9] = SpawnItem(GenerateRandomItem(#ITEMTYPE_POTION, #False, #MAXLEVELS))
        *Merchant\Inventory[10] = SpawnItem(GenerateRandomItem(#ITEMTYPE_POTION, #False, #MAXLEVELS))
        *Merchant\Inventory[11] = SpawnItem(GenerateRandomItem(#ITEMTYPE_POTION, #False, #MAXLEVELS))
        
        For i = 12 To 26
          *Merchant\Inventory[i] = SpawnItem(GenerateRandomItem(#ITEMTYPE_WEAPON, #False, #MAXLEVELS))
        Next
        *Merchant\Inventory[27] = SpawnItem(GenerateRandomItem(#ITEMTYPE_WEAPON, #True, #MAXLEVELS))
        *Merchant\Inventory[28] = SpawnItem(GenerateRandomItem(#ITEMTYPE_WEAPON, #True, #MAXLEVELS))
        
        For i = 29 To 37
          *Merchant\Inventory[i] = SpawnItem(GenerateRandomItem(#ITEMTYPE_ARMOR, #False, #MAXLEVELS))
        Next
        *Merchant\Inventory[38] = SpawnItem(GenerateRandomItem(#ITEMTYPE_ARMOR, #True, #MAXLEVELS))
        *Merchant\Inventory[39] = SpawnItem(GenerateRandomItem(#ITEMTYPE_ARMOR, #True, #MAXLEVELS))
        
        *Merchant\Inventory[40] = SpawnItem(GenerateMagicTreasure(level))
        
        
    EndSelect
  EndIf
  
  ;Loop through and initialize every shop item
  For i = 0 To #BACKPACK_LIMIT
    If Not *Merchant\Inventory[i]
      Continue
    EndIf
    
    Protected ItemID.w = *Merchant\Inventory[i]\ItemID
    
    
    ;Replace waterskins with food items
    If (level < 20) And (ItemID = #OBJECT_WASSERSCHLAUCH)
      RemoveItem( *Merchant\Inventory[i] )
      *Merchant\Inventory[i] = SpawnItem(GenerateMundaneTreasure(level))
    EndIf
    
    ;Identify item
    *Merchant\Inventory[i]\Identified = #True
    
  Next

  rngswap(#RNG_MERCHANT,#CHANCE_TREASURE)
  
  ;Return index position of this merchant
  ProcedureReturn ListIndex( Game\Merchants() )
EndProcedure

Procedure DeleteMerchant( index.w ) ;only use for temporary merchants, else index numbers get messed up

  SelectElement( Game\Merchants(), index )
  Protected *Merchant.MerchantData = Game\Merchants()
  Protected i.w
  For i = 0 To #BACKPACK_LIMIT
    If Not *Merchant\Inventory[i]
      Continue
    Else
      RemoveItem( *Merchant\Inventory[i] )
    EndIf
  Next i
  DeleteElement(Game\Merchants())

EndProcedure


Procedure PlayerTrade(*PlayerA.character_data, *PlayerB.character_data)
  
  Protected sel_x.w = 6
  Protected sel_y.w = 1
  Protected doubleclick.w = 0
  Protected buy.w = -1
  Protected sell.w = 0
  Protected price_sell.w = 0
  Protected price_buy.w = 0
  Protected cursor_here.b = 0
  Protected obj_sell.w, obj_buy.w
  Protected raus.b = #False
  Protected x.w,y.w, i_trader.w, j_trader.w, pos.w
  Protected a.w,b.w,c.w,d.w, ii.w, i_character.w, j_character.w
  Protected tmptxt.s, temp_pos_x.w, face_x.w, face_y.w
  Protected sprite_x.w, sprite_y.w, i.w
  Protected *SaveCurrentPlayer.character_data = *CurrentPlayer
  
  obj_sell = 0
  obj_buy = -1
  sell = 0
  buy = -1
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    doubleclick = doubleClick()
    
    ; #PB_Key_Right
    If LabyKeyPressed(#PB_Key_Right, 100)
      sel_x + 1
      If sel_x > 10
        sel_x = 10
      EndIf
      If sel_y > 9
        If sel_x > 8 Or (sel_x > 3 And sel_x < 6)
          sel_y = 9
        EndIf
      EndIf
    EndIf
    
    ; #PB_Key_Left
    If LabyKeyPressed(#PB_Key_Left, 100)
      sel_x - 1
      If sel_x < 1
        sel_x = 1
      EndIf
      If sel_y > 9 And sel_x = 5
        sel_y = 9
      EndIf
    EndIf
    
    ; #PB_Key_Down
    If LabyKeyPressed(#PB_Key_Down, 100)
      sel_y + 1
      If sel_y > 10
        sel_y = 10
      EndIf
      If sel_y > 9 
        If sel_x > 8
          sel_x = 8
        ElseIf sel_x > 3 And sel_x < 6
          sel_x = 3
        EndIf
      EndIf
    EndIf
    
    ; #PB_Key_Up
    If LabyKeyPressed(#PB_Key_Up, 100)
      sel_y - 1
      If sel_y < 1
        sel_y = 1
      EndIf
    EndIf
    
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      MouseInput\RightButton_wait_release = 1
      raus = 1
    EndIf
    
    
    price_sell = 0
    price_buy = 0
    
    If something_changed
      
      ClearScreen(0)
      
      ;Title
      draw_plain_frame(-1)
      MyDrawText(340, 25, GetString("MESSAGE_0128") + *PlayerB\name + " <-> " + *PlayerA\name,RGB(255,255,255), 0, #ALIGN_CENTER)

      ; Character 1 Items
      ; character icon above inventory items
      x = 455
      y = 76
      DrawPlayer(*PlayerA, x + 2 * 32 , y - 35)
      pos = 0
      obj_sell = 0
      If sel_x > 5
        pos = sel_x - 5 + (sel_y -1)*5
        If *PlayerA\Inventory[Pos]
          sell = pos
          obj_sell = *PlayerA\Inventory[Pos]\ItemID
          buy = -1
          obj_buy = -1
        EndIf
      EndIf
      pos = DrawInventoryItems(*PlayerA, x, y, 5, pos)
      If pos > 0
        sel_x = 6 + (pos-1) % 5
        sel_y = 1 + (pos-1) / 5
        buy = -1
        sell = pos
        ;obj_sell = *PlayerA\Inventory[Pos]\ItemID
      EndIf

      ; Character 2 Items
      x = 25
      y = 80
      DrawPlayer(*PlayerB, x + 2 * 32 , y - 35)
      pos = 0
      obj_buy = 0
      If sel_x < 6
        pos = sel_x + (sel_y -1)*5
        If *PlayerB\Inventory[Pos]
          buy = pos
          obj_buy = *PlayerB\Inventory[Pos]\ItemID
          sell = -1
          obj_sell = -1
        EndIf
      EndIf
      pos = DrawInventoryItems(*PlayerB, x, y, 5, pos)
      If pos > 0
        sel_x = 1 + (pos-1) % 5
        sel_y = 1 + (pos-1) / 5
        sell = -1
        buy = pos
        ;obj_buy = *PlayerB\Inventory[Pos]\ItemID
      EndIf

      If LabyKeyPressed(#PB_Key_Space) Or LabyKeyPressed(#PB_Key_Return)
        If obj_sell > 0
          buy = -2
        ElseIf obj_buy > 0
          sell = -2
        EndIf
      EndIf
    

      *CurrentPlayer = *PlayerB
      Protected free_slot2.w = GetBackpackspace(*PlayerB)
        
      *CurrentPlayer = *PlayerA
      Protected free_slot1.w = GetBackpackspace(*PlayerA)
      

      ;display info for item player wants to sell
      Protected sell_enabled.b = #False
      If obj_sell > 0 And sell > 0 And *PlayerA\Inventory[sell]
        DisplayItemTooltip(*PlayerA\Inventory[sell], 320-SpriteWidth(#SPRITE_ITEM_TOOLTIP)/2, 200)
        If free_slot2: sell_enabled = #True: EndIf
      EndIf

      *CurrentPlayer = *PlayerB
      
      ;display info for item 
      Protected buy_enabled.b = #False
      If obj_buy > 0 And buy > 0 And *PlayerB\Inventory[buy]
        DisplayItemTooltip(*PlayerB\Inventory[buy], 320-SpriteWidth(#SPRITE_ITEM_TOOLTIP)/2, 200)
        If free_slot1: buy_enabled = #True: EndIf
      EndIf
      
     ;Do sell button
      Protected get_all.b
      get_all.b = #False
      If LabyKeyPressed(#PB_Key_LeftShift,#PB_Any) Or LabyKeyPressed(#PB_Key_RightShift,#PB_Any) Or LabyKeyPressed(#PB_Key_LeftControl,#PB_Any) Or LabyKeyPressed(#PB_Key_RightControl,#PB_Any)
        get_all = #True
      EndIf

      If DoButton(#BUTTON_LEFT, 640-7*32, #POS_TRADER_BUY_Y, #PB_Key_Return, sell_enabled) Or (sell_enabled And doubleclick)
        buy = -2
      EndIf
      If DoButton(#BUTTON_PAGE_LEFT, 640-7*32, #POS_TRADER_BUY_Y+32, 0, sell_enabled)
        buy = -2
        get_all = #True
      EndIf
      
      ;Do buy button
      If DoButton(#BUTTON_RIGHT, 6*32, #POS_TRADER_BUY_Y, #PB_Key_Return, buy_enabled) Or (buy_enabled And doubleclick)
        sell = -2
      EndIf      
      If DoButton(#BUTTON_PAGE_RIGHT, 6*32, #POS_TRADER_BUY_Y+32, 0, buy_enabled)
        sell = -2
        get_all = #True
      EndIf

      Protected gold.l
      Protected *Item.item_type 
      ;Buy Item
      If sell = -2 And buy_enabled
        If obj_buy = #OBJECT_BEUTEL ;move gold
 
          If get_all
            gold = GetPlayerGold(*PlayerB)
          Else
            gold = ( GetPlayerGold(*PlayerB) + 3 ) / 4 
          EndIf
          If gold
            PlayerLoseGold(*PlayerB, gold)
            PlayerGiveGold(*PlayerA, gold)
          EndIf
        Else
          LabyPlaySound(#SOUND_SELECT)

          Protected stack.w = 1

          ;ammunition is sold/bought in full stacks
          If item(*PlayerB\Inventory[buy]\ItemID)\Type = #ITEMTYPE_AMMUNITION
            stack = item(*PlayerB\Inventory[buy]\ItemID)\Attri1
          EndIf

          If get_all Or *PlayerB\Inventory[buy]\Amount <= stack
            ;move whole stack or there IS only 1 anyway
            ;Add item to player1 backpack and remove it from player2

             PlayerUnEquipItem(*CurrentPlayer, buy)
             AddBackpackItem(*PlayerA, *PlayerB\Inventory[buy], #ITEM_GET_SILENT)
             ChangeQuickSlotItem(buy, -2, *PlayerB)
             *PlayerB\Inventory[buy] = #Null
          Else
            With *PlayerB\Inventory[buy]
              *Item = SpawnItem(\ItemID, stack, \Status, \PowerLevel, \Durability, \Duration, \Enchantments)
              *Item\identified = \identified
            EndWith
            AddBackpackItem(*PlayerA, *Item , #ITEM_GET_SILENT)
            *CurrentPlayer = *PlayerB
            RemoveInventoryItem(buy)
          EndIf
        EndIf
        buy = 0
        obj_buy = -1
        sell = 0
      EndIf
      
      ;Sell Item
      If buy = -2 And sell_enabled
        If obj_sell = #OBJECT_BEUTEL ;move gold
          If get_all
            gold = GetPlayerGold(*PlayerA)
          Else
            gold = (GetPlayerGold(*PlayerA) + 3) / 4
          EndIf
          If gold
            PlayerLoseGold(*PlayerA, gold)
            PlayerGiveGold(*PlayerB, gold)
          EndIf
        Else
          LabyPlaySound(#SOUND_SELECT)

          stack.w = 1

          ;ammunition is sold/bought in full stacks
          If item(*PlayerA\Inventory[sell]\ItemID)\Type = #ITEMTYPE_AMMUNITION
            stack = item(*PlayerA\Inventory[sell]\ItemID)\Attri1
          EndIf

          If get_all Or *PlayerA\Inventory[sell]\Amount <= stack
            ;move whole stack or there IS only 1 anyway
            ;Add item to player2 backpack and remove it from player1
            PlayerUnEquipItem(*PlayerA, sell)
            AddBackpackItem(*PlayerB, *PlayerA\Inventory[sell] , #ITEM_GET_SILENT)
            ChangeQuickSlotItem(sell, -2, *PlayerA)
            *PlayerA\Inventory[sell] = #Null
          Else
            With *PlayerA\Inventory[sell]
              *Item = SpawnItem(\ItemID, stack, \Status, \PowerLevel, \Durability, \Duration, \Enchantments)
              *Item\identified = \identified
            EndWith
            AddBackpackItem(*PlayerB, *Item , #ITEM_GET_SILENT)
            *CurrentPlayer = *PlayerA
            RemoveInventoryItem(sell)
          EndIf
        EndIf
        buy = 0
        obj_sell = -1
        sell = 0
      EndIf
      
      *CurrentPlayer = *SaveCurrentPlayer

      ; exit button
      If DoButton(#BUTTON_SMALL_ABORT, #POS_TRADER_EXIT_X, #POS_TRADER_EXIT_Y, #PB_Key_Escape)
        raus = 1      
      EndIf
      
      end_screen()
    EndIf ; something_changed
    
  Until raus = 1
EndProcedure
; IDE Options = PureBasic 5.22 LTS (Linux - x64)
; CursorPosition = 49
; FirstLine = 47
; Folding = -
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
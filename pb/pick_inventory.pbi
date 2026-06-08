Procedure select_inventory(nachricht$)
  
  Protected sel_x.w = (*CurrentPlayer\inv_pos - 1) % 5 + 1
  Protected sel_y.w = (*CurrentPlayer\inv_pos - 1) / 5 + 1
  Protected sellobject.w, sellpos.w, all_done.b = #False
  Protected savepos.w = *CurrentPlayer\inv_pos
  Protected oldmouse.w = 0, newmouse.w = 0

  something_changed = #True

  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ; #PB_Key_Right
    If LabyKeyPressed(#PB_Key_Right,100)
      sel_x = sel_x + 1
      If sel_x > 5
        sel_x = 5
      EndIf
      savepos = -1
    EndIf
    
    ; #PB_Key_Left
    If LabyKeyPressed(#PB_Key_Left,100)
      sel_x = sel_x - 1
      If sel_x < 1
        sel_x = 1
      EndIf
      savepos = -1
    EndIf
    
    ; #PB_Key_Down
    If LabyKeyPressed(#PB_Key_Down,100)
      If sel_y * 5 < *CurrentPlayer\MaxInventory
        sel_y = sel_y + 1
      EndIf
      savepos = -1
    EndIf
    
    ; #PB_Key_Up
    If LabyKeyPressed(#PB_Key_Up,100)
      sel_y = sel_y - 1
      If sel_y < 1
        sel_y = 1
      EndIf
      savepos = -1
    EndIf

    If savepos = -1
      savepos = limit(sel_x + 5*(sel_y-1), 1, *CurrentPlayer\MaxInventory)
      sel_x = (savepos - 1) % 5 + 1
      sel_y = (savepos - 1) / 5 + 1
    EndIf
    
    ; #PB_Key_Return
    If LabyKeyPressed(#PB_Key_Return)
      sellpos = savepos
    EndIf
    
    ; #PB_Key_Escape
    If LabyKeyPressed(#PB_Key_Escape)
      all_done = 1
      sellpos = 0
    EndIf
    
    If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
      MouseInput\LeftButton_wait_release = 1
      sellpos = savepos
    EndIf
    
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      MouseInput\RightButton_wait_release = 1
      all_done = 1
      sellpos = 0
    EndIf
    
    If something_changed
      ClearScreen(0)
      
      draw_plain_frame(-1)
      
      MyDrawText(200+35,40,GetString(nachricht$),RGB(255,255,255))
      
      ; character icon above inventory items
      DrawPlayer(*CurrentPlayer, 200,60-35)
      
      newmouse = DrawInventoryItems(*CurrentPlayer, 350, 100, 5, savepos, #True)

      If newmouse <> oldmouse
        oldmouse = newmouse
        savepos = newmouse
      EndIf

      If *CurrentPlayer\Inventory[savepos]
        sellobject = *CurrentPlayer\Inventory[savepos]\ItemID
        *CurrentPlayer\inv_pos = savepos
      Else
        sellobject = 0
      EndIf

      If sellobject
        DisplayItemTooltip(*CurrentPlayer\Inventory[savepos],50,100)
      EndIf
      
      ; Wurde schon ein Feld angeklickt?
      If sellpos > 0 And *CurrentPlayer\Inventory[sellpos]
        all_done = 1
      EndIf
      
      end_screen()
    EndIf ; something_changed
    
  Until all_done
  
  ProcedureReturn sellpos
  
EndProcedure


Procedure altar()
  
  Protected Target.w = select_inventory("MESSAGE_0523")
  Protected MinValue.w 
  
  ;Need to sacrifice an item of at least value 7 gold per dungen level
  MinValue = PlayerGetInLevel(*CurrentPlayer)\DungeonLevel * 7
  
  ;Favoured of the Gods reduces value needed by 50%
  If *CurrentPlayer\SkillsKnown[#SKILL_FAVOURED_OF_THE_GODS]
    MinValue / 2
  EndIf
  
  ;Akolyth reduces value needed by 50%
  If *CurrentPlayer\SkillsKnown[#SKILL_AKOLYTH]
    MinValue / 2
  EndIf
  
  If Target <> 0
    LabyPlaySound(#SOUND_HOLY)
    
    ;Valuable enough?
    If ItemGetValue( *CurrentPlayer\Inventory[Target] ) >= MinValue
      RemoveInventoryItem(Target)
      message("MESSAGE_0012", #COLOR_TEAL)
      GivePlayerLevelUp(*CurrentPlayer)
      ProcedureReturn #True
    Else
      message("MESSAGE_0013",#COLOR_RED)
    EndIf
  EndIf
  
  ProcedureReturn #False
EndProcedure


Procedure vergolden()
  
  Protected Target.w = select_inventory("MESSAGE_0104")
  
  If Target > 0 And *CurrentPlayer\Inventory[Target]

    If *CurrentPlayer\Inventory[Target]\ItemID = #OBJECT_BEUTEL
      ProcedureReturn ;can't midas the purse
    EndIf

    PlayerFindGold(*CurrentPlayer, #False)
    PlayerUnEquipItem(*CurrentPlayer, Target)
    RemoveInventoryItem(Target)
    MyDrawText(200,400,nachricht6("MESSAGE_0105",Str(GetPlayerGold(*CurrentPlayer))),RGB(255,255,1))
  EndIf
  
EndProcedure

Procedure SacrificeItem( RequiredType.w, MinValue.w = 40 )
  Protected message$, mismatch$
  Protected ItemID.w, SelectedType.w
  Protected opfern.w 
  
  Select RequiredType
      
      ;Weaponry
    Case #ITEMTYPE_WEAPON 
      message$ = "MESSAGE_0954"
      mismatch$ = "MESSAGE_0955"
      
      ;Gemstones
    Case #ITEMTYPE_EMERALD
      message$ = "MESSAGE_0604"
      mismatch$ = "MESSAGE_0605"
      
      ;Assume any item
    Default
      message$ = "MESSAGE_0595"
      mismatch$ = ""
      
  EndSelect
  
  opfern = select_inventory(message$)
  
  ;Aborted?
  If Not *CurrentPlayer\Inventory[opfern]
    ProcedureReturn #False
  EndIf
  
  ;Correct item type?
  ItemID = *CurrentPlayer\Inventory[opfern]\ItemID
  SelectedType = item(ItemID)\type
  If SelectedType = #ITEMTYPE_BOW
    SelectedType = #ITEMTYPE_WEAPON
  EndIf

  ;specific error messages
  If mismatch$ <> "" And SelectedType <> RequiredType
    message(mismatch$, #COLOR_RED)
    ProcedureReturn #False
  EndIf 

  ;generic invalid target
  If (RequiredType <> #PB_Any And SelectedType <> RequiredType) Or *CurrentPlayer\Inventory[opfern]\Duration
    message("MESSAGE_1049", #COLOR_RED)
    ProcedureReturn #False
  EndIf
  
  ;Valuable enough?
  If (ItemID = #OBJECT_BEUTEL) And (mismatch$ = "") And (GetPlayerGold() >= MinValue)
    ProcedureReturn opfern
  EndIf

  If ItemGetValue(*CurrentPlayer\Inventory[opfern]) < MinValue
    message("MESSAGE_0596", #COLOR_YELLOW)
    ProcedureReturn #False
  EndIf
  
  
  ;Good to go!
  ProcedureReturn opfern
  
EndProcedure

; IDE Options = PureBasic 5.10 Beta 1 (Windows - x64)
; CursorPosition = 113
; FirstLine = 93
; Folding = -
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
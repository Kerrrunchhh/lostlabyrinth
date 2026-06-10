;
; ------------------------------------------------------------
;
;   quickbar.pbi
;   Procedures for handling the new quickbar system
;
; ------------------------------------------------------------
;
Procedure UpdateQuickbarSpells(*Player.character_data)

  Protected i.w
  Protected *Slot.QuickbarSlot
  Protected spells.i = #True
  If PlayerHasEnchantment(*Player, #SPELL_ETHERALNESS) Or *Player\SkillsKnown[#SKILL_NO_MAGIC]
    spells = #False
  EndIf  

  ;update quickbar slots display
  For i = 0 To (#MAX_QUICKBAR+1) * (#MAX_QUICKBAR+1) - 1
    *Slot = *Player\Quickbar[i]
    If *Slot\Type = #QUICKBAR_SPELL Or *Slot\Type = #QUICKBAR_SPELL_GREY
      If (spells  Or spells(*Slot\Content)\school = -1) And (*Player\Mana >= GetSpellCost(*Player, *Slot\Content)) And 
          IsValidCastLimit(*Player, *Slot\Content, PlayerGetInLevel(*Player))
        *Slot\Type = #QUICKBAR_SPELL
      Else
        *Slot\Type = #QUICKBAR_SPELL_GREY
      EndIf
    EndIf
    
    If  *Slot\Type = #QUICKBAR_SKILL Or *Slot\Type = #QUICKBAR_SKILL_GREY
      Select *Slot\Content
        Case #SKILL_FIGHTSTYLE_SUNDER_HAMMER         ;Hammer (1/2 attack, ignore armour)
          If PlayerHasWeaponClass(*Player, #CLASS_HAMMER)
            *Slot\Type = #QUICKBAR_SKILL
          Else
            *Slot\Type = #QUICKBAR_SKILL_GREY
          EndIf
        Case #SKILL_FIGHTSTYLE_IMPALE_SPEAR,#SKILL_FIGHTSTYLE_STAFF_DEFENSE,#SKILL_FIGHTSTYLE_SWEEPING_ATTACK
          If PlayerHasWeaponClass(*Player, #CLASS_POLEARM)
            *Slot\Type = #QUICKBAR_SKILL
          Else
            *Slot\Type = #QUICKBAR_SKILL_GREY
          EndIf
        Case #SKILL_FIGHTSTYLE_WHIRLING_BLADE        ;Sword (-25% damage, halves chance to miss)
          If PlayerHasWeaponClass(*Player, #CLASS_LONGBLADE)
            *Slot\Type = #QUICKBAR_SKILL
          Else
            *Slot\Type = #QUICKBAR_SKILL_GREY
          EndIf
        Case #SKILL_FIGHTSTYLE_SWIFTBLADE            ;short blade (-2 attack , +1 extra attack)
          If PlayerHasWeaponClass(*Player, #CLASS_SHORTBLADE)
            *Slot\Type = #QUICKBAR_SKILL
          Else
            *Slot\Type = #QUICKBAR_SKILL_GREY
          EndIf
        Case #SKILL_FIGHTSTYLE_HIDDEN_BLADE          ;Dagger (insta kill sleeping, 2x damage un-alerted)
          If PlayerHasWeaponClass(*Player, #CLASS_DAGGER)
            *Slot\Type = #QUICKBAR_SKILL
          Else
            *Slot\Type = #QUICKBAR_SKILL_GREY
          EndIf
        Case #SKILL_FIGHTSTYLE_RECKLESS_ATTACK       ;Axe (double chance to hit/ double chance getting hit)
          If PlayerHasWeaponClass(*Player, #CLASS_AXE)
            *Slot\Type = #QUICKBAR_SKILL
          Else
            *Slot\Type = #QUICKBAR_SKILL_GREY
          EndIf
      EndSelect
     EndIf     

  Next i

EndProcedure

; -------------------------------------------------------------------------------------------------------------------
Procedure SetQuickbarSlot( *Player.character_data, SlotNumber.b, Type.b, Content.w )
  Protected *Slot.QuickbarSlot = *Player\Quickbar[SlotNumber + *Player\QuickbarRow]
  Protected i.b

  ;some skills actually only trigger special spells
  If Type = #QUICKBAR_SKILL
    Select Content
      Case #SKILL_LEYKONTAKT
        Type = #QUICKBAR_SPELL
        Content = #SPELL_LEYLINES
      Case #SKILL_HEILKUNDE
        Type = #QUICKBAR_SPELL
        Content = #SPELL_FIRST_AID
      Case #SKILL_VAMPIRISM
        Type = #QUICKBAR_SPELL
        Content = #SPELL_BATSHAPE_VAMPIRE
    EndSelect
  EndIf

  ;assigning same thing to same slot to clear the slot
  If ( *Slot\Content = Content And *Slot\Type = Type )
    ;for throwables, 2nd assignment activates thow mode instead
    If *Slot\Type = #QUICKBAR_ITEM And Throwable(*Player\Inventory[Content])
      *Slot\Type = #QUICKBAR_THROW
    Else  
      *Slot\Type = #QUICKBAR_EMPTY
    EndIf
    ProcedureReturn
  EndIf
  
  ;3 state asignment for throwables
  If ( *Slot\Content = Content And *Slot\Type = #QUICKBAR_THROW And
       Type = #QUICKBAR_ITEM  And Throwable(*Player\Inventory[Content]) )
    *Slot\Type = #QUICKBAR_EMPTY
    ProcedureReturn
  EndIf

  
  If Type = #QUICKBAR_SPELL And ( *Player\Mana < GetSpellCost(*Player, Content) Or Not IsValidCastLimit(*Player, Content, PlayerGetInLevel(*Player)) )
    Type = #QUICKBAR_SPELL_GREY
  EndIf
  
  ;Remove so we do not get duplicates in quickslot bar first
  If Content <> #Null And Type <> #QUICKBAR_EMPTY
    For i = 1 To #MAX_QUICKBAR
      If *Player\Quickbar[i + *Player\QuickbarRow]\Content = Content And *Player\Quickbar[i + *Player\QuickbarRow]\Type = Type
        SetQuickbarSlot(*Player, i, #QUICKBAR_EMPTY, 0)
      EndIf
    Next
  EndIf
  
  ;Now set the value
  *Slot\Content = Content
  *Slot\Type = Type
  
EndProcedure

; -------------------------------------------------------------------------------------------------------------------

Procedure UseQuickbarSlot(*Player.character_data, SlotNumber.b, RightClick.b)
  Shared feld
  Protected *Slot.QuickbarSlot = *Player\Quickbar[SlotNumber + *Player\QuickbarRow]

  If PlayerHasEnchantment(*Player, #SPELL_ETHERALNESS)
    ProcedureReturn
  EndIf  

  ;during charge only look/lore and charge itself are allowed
  If *Player\charge 
    If *Slot\Type <> #QUICKBAR_SKILL Or ( *Slot\Content <> #SKILL_STURMANGRIFF And *Slot\Content <> #SKILL_MONSTERKUNDE )
      ProcedureReturn
    EndIf
  EndIf

  If RightClick
    If *Player\right_mouse_modus = SlotNumber + *Player\QuickbarRow
      *Player\right_mouse_modus = 0 ;deactivate again
    ElseIf *Slot\Type <> #QUICKBAR_EMPTY
      *Player\right_mouse_modus = SlotNumber + *Player\QuickbarRow ;assign this slot with right button
    EndIf
    ProcedureReturn
  EndIf

  Select *Slot\Type
      
    ;Cast spell
    Case #QUICKBAR_SPELL,#QUICKBAR_SPELL_GREY
      If Not *Player\SkillsKnown[#SKILL_NO_MAGIC] Or spells(*Slot\Content)\school < 0
        PlayerCastSpell(*Player, *Slot\Content)
      EndIf
    
    ;Use item
    Case #QUICKBAR_ITEM
      feld = *Slot\Content
      If *Player\Inventory[feld]
        ActivateItem(*Player, feld, 0)
        laby_screen()
        LabyDelay(Options\delay_animation/2)
      EndIf
      
      ;see if item still exists
      If Not *Player\Inventory[*Slot\Content]
        SetQuickbarSlot(*Player, SlotNumber, #QUICKBAR_EMPTY, 0)
      EndIf
      
    ;throw item
    Case #QUICKBAR_THROW
      feld = *Slot\Content
      If Throwable(*Player\Inventory[feld])
        Throw(feld)
      EndIf
      
      ;see if item still exists
      If Not *Player\Inventory[feld]
        SetQuickbarSlot(*Player, SlotNumber, #QUICKBAR_EMPTY, 0)
      EndIf
      
    ;Activate skill
    Case #QUICKBAR_SKILL
       ActivateSkill(*Slot\Content)
    
  EndSelect
  
EndProcedure
  

; -------------------------------------------------------------------------------------------------------------------
Procedure DrawQuickbarSlot( x.w, y.w, *Player.character_data, SlotNumber.b, AllowActivate.b = #True )
  Protected *Slot.QuickbarSlot = *Player\Quickbar[SlotNumber + *Player\QuickbarRow]
  Protected MouseOver.b
  
  ;check if mouse is over this slot
  If MouseInput\x > x And MouseInput\x < x+32 And MouseInput\y > y And MouseInput\y < y+32
    MouseOver = #True
  EndIf
  
  Select *Slot\Type
      
    Case #QUICKBAR_SPELL,#QUICKBAR_SPELL_GREY
      If *Slot\Type = #QUICKBAR_SPELL_GREY
        DrawSpellIcon(x, y, *Slot\Content, 2)
      Else
        DrawSpellIcon(x, y, *Slot\Content, 0)
      EndIf
      
      If MouseOver And AllowActivate
        DescribeSpell(*Player, 365, 80, *Slot\Content, 260)
      EndIf
      
    Case #QUICKBAR_ITEM,#QUICKBAR_THROW
      Protected *Item.item_type = *Player\Inventory[*Slot\Content]
      draw_item_inventory(x, y, *Slot\Content, #False, 0)
      If *Slot\Type = #QUICKBAR_THROW ;draw archery arrow in transparent yellow
        ClipSprite(#SPRITE_TILESET_SKILLS, 1*34, 2*34, 32, 32)
        DisplayTransparentSprite(#SPRITE_TILESET_SKILLS, x, y, 128, RGB(255,255,0))
      EndIf
      
      If MouseOver And AllowActivate
        DisplayItemTooltip(*Item, 366, 212)
      EndIf
      
    Case #QUICKBAR_SKILL,#QUICKBAR_SKILL_GREY
      If *Slot\Type = #QUICKBAR_SKILL_GREY
        DrawSkillIcon(x, y, *Slot\Content, #True)
      Else
        DrawSkillIcon(x, y, *Slot\Content)
      EndIf
      
      If MouseOver And AllowActivate
        DescribeSkill(*Slot\Content)
      EndIf

      
  EndSelect
  
  ;Draw slot borders and empty slots
  If MouseOver
    ;Glow white if mouse over
    ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
  Else
    ;No mouse over
    ClipSprite(#SPRITE_TILESET_ITEMS, 480, 64, 32, 32)
  EndIf
  DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, x , y)

  ;selected slot for right mouse
  If SlotNumber + *Player\QuickbarRow = *Player\right_mouse_modus
    ClipSprite(#SPRITE_TILESET_ITEMS, 160, 672, 32, 32)
    DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, x , y)
  EndIf  
  
  ;Draw slot number
  Select *Slot\Type
    Case #QUICKBAR_EMPTY
      ;draw nothing
    Case #QUICKBAR_SKILL_GREY,#QUICKBAR_SPELL_GREY
      ;MyBox(x, y+1, MyTextWidth(Str(SlotNumber)), NumberHeight-1, RGB(64, 64, 64) )
      ;MyFrontColor(RGB(128, 128, 128))
      ;MyDrawText(x, y, Str(SlotNumber))
      ;no number either - but fat red X instead..
      ;ClipSprite(#SPRITE_TILESET_LABYRINTH, 1*32,24*32, 32, 32)
      ;DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, x, y)
    Default
      DisplayRGBFilter(x, y+1, MyTextWidth(Str(SlotNumber)), NumberHeight-1, 0, 0, 100)
      MyFrontColor(RGB(255, 255, 255))
      MyDrawText(x, y, Str(SlotNumber))
  EndSelect

  ProcedureReturn MouseOver
EndProcedure


; -------------------------------------------------------------------------------------------------------------------
Procedure RenderQuickbar( *Player.character_data, AllowActivate.b = #True )
  Protected i.b
  Protected x.w = 15
  Protected y.w = 447
  Protected SlotClicked.b, SlotRightClicked.b
  
  ;Quickbar number (F1 to F10)
  ;MyDrawText(x + 32*#MAX_QUICKBAR - 16, y-16, Str(1+*Player\QuickbarRow/10), RGB(255, 128, 0))
  ClipSprite(#SPRITE_NUMBERS, 4 * ((*CurrentPlayer\QuickbarRow/10 +1)%10), 7, 5, 7)
  DisplayTransparentSprite(#SPRITE_NUMBERS, x-5 , y)
  DisplayTransparentSprite(#SPRITE_NUMBERS, x + 320 , y)
  
  ;Draw each quickbar slot
  For i = 1 To #MAX_QUICKBAR      
    If DrawQuickbarSlot(x, y, *Player, i, AllowActivate) And *Player\Quickbar[i + *Player\QuickbarRow]\Type <> #QUICKBAR_EMPTY 
      If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
        MouseInput\LeftButton_wait_release = #True
        SlotClicked = i
      EndIf
      If Not SlotClicked And MouseInput\RightButton And Not MouseInput\RightButton_wait_release
        MouseInput\RightButton_wait_release = #True
        SlotRightClicked = i
      EndIf      
    EndIf
    
    x + 32
  Next
      
  ;Slot clicked?
  If AllowActivate
    If SlotClicked
      UseQuickbarSlot(*Player, SlotClicked, #False)
    ElseIf SlotRightClicked
      UseQuickbarSlot(*Player, SlotRightClicked, #True)
    EndIf
  EndIf

  ;Do mini buttons to change quickbars
  If DoButton(#BUTTON_MINILEFT, 0, 455, #PB_Key_F11) Or LabyKeyPressed(#PB_Key_Minus)
   *CurrentPlayer\QuickbarRow -10
   If *CurrentPlayer\QuickbarRow < 0
     *CurrentPlayer\QuickbarRow = 90
   EndIf
  EndIf
  If DoButton(#BUTTON_MINIRIGHT, 15+#MAX_QUICKBAR*32, 455, #PB_Key_F12) Or LabyKeyPressed(#PB_Key_Equals)
    *CurrentPlayer\QuickbarRow +10
    If *CurrentPlayer\QuickbarRow > 90
      *CurrentPlayer\QuickbarRow = 0
    EndIf
  EndIf

  ProcedureReturn SlotClicked
EndProcedure

; -----------------------------------------------------------------------------
Procedure CheckQuickbarHotkeys( *Player.character_data )
  Protected j.b, ShiftKeyPressed.b
  
  ;Are any of the Shift key pressed?
  If LabyKeyPressed(#PB_Key_LeftShift, -1) Or LabyKeyPressed(#PB_Key_RightShift, -1)
    ShiftKeyPressed = #True
  EndIf
  
  ; function keys
  If ShiftKeyPressed

    ; With shift, we use f1-f10 For selection of quickspell row
    For j = 0 To 9
      If LabyKeyPressed(Fkey(j+1))
        ;Set new quickspell row
        *CurrentPlayer\QuickbarRow = (j) * 10
        ProcedureReturn #False
      EndIf
    Next j

  Else
  
    ;Use F1 to F10 to use to quickslots
    For j = 1 To 10
      If LabyKeyPressed(Fkey(j))
        UseQuickbarSlot(*Player, j, #False)
        ProcedureReturn #True
      EndIf
    Next j
  
  EndIf

  If *CurrentPlayer\SkillsKnown[#SKILL_ZAUBERWEBEN]
    For j = 1 To 9
      If LabyKeyPressed(numpadkey(j))
        *CurrentPlayer\spellweaving = j
        GenerateEffectList(*Player)
        UpdateQuickbarSpells(*Player) ;grey or not
      EndIf
    Next j
  EndIf

  For j = 1 To 10
    ;check buttons from 0 to 9
    If LabyKeyPressed(numkey(j))
      UseQuickbarSlot(*Player, j, ShiftKeyPressed)
      ProcedureReturn #True
    EndIf
  Next j

  
  ProcedureReturn #False
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 332
; FirstLine = 299
; Folding = --
; EnableXP
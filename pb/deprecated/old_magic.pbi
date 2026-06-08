
; ------------------------------------------------------------------------------------------
;Cast a spell selected from the spell list
Procedure cast_it()
  
  Shared akt_zauber, akt_zauber_offset, item_spell
  Protected SpellID.w = zauberliste(akt_zauber + akt_zauber_offset)
  
  PlayerCastSpell(SpellID, item_spell, akt_spieler)
EndProcedure



; ------------------------------------------------------------------------------------------
; Zaubermenue

Procedure cast_spell()
  
  Shared anz_zauber, akt_zauber, frame, spell_x, spell_y, blocked
  Shared yplus, mauszauber, mausbesch, akt_zauber_offset, aktion
  Shared akt_zauber_offset2, joystick_used, min_icon_pos, icon_pos
  Protected i.w, raus.w, j.w, mzauber.w, DragSpellID.w, SpellID.w
  Protected over_upbutton.b, over_exitbutton.b, over_sortbutton.b, over_downbutton.b, over_pageupbutton.b, over_pagedownbutton.b
  Protected Dim school_names.s(#MAX_ICON)
  
  If spieler(akt_spieler)\charge > 0 ;no spellcasting while in charge
    ProcedureReturn 0
  EndIf
  erstelle_liste()

;  akt_zauber = spieler(akt_spieler)\pos_zaubermenue
  
  For i = 0 To #MAX_ICON - 1
    school_names(i) = "nil"
  Next
  school_names(#MAX_ICON) = "" ;all spells
  school_numbers(#MAX_ICON) = 0
  school_clip_icon_pos(#MAX_ICON) = 1*19
  i = #MAX_ICON -1
  school_names(i) = "selected" ;favoured spells
  school_numbers(i) = 999
  school_clip_icon_pos(i) =  17*19
  
  If Not spieler(akt_spieler)\SkillsKnown[#SKILL_KEINE_BASISMAGIE]
    i - 1
    school_names(i) = "basic"
    school_numbers(i) = #SCHOOL_BASIC
    school_clip_icon_pos(i) =  3*19
  EndIf
  If spieler(akt_spieler)\SkillsKnown[#SKILL_WEISSE_MAGIE]
    i - 1
    school_names(i) = "white"
    school_numbers(i) = #SCHOOL_WHITE
    school_clip_icon_pos(i) = 13*19
  EndIf
  If spieler(akt_spieler)\SkillsKnown[#SKILL_SCROLLORE]
    i - 1
    school_names(i) = "scroll"
    school_numbers(i) = #SCHOOL_SCROLL
    school_clip_icon_pos(i) = 15*19
  EndIf
  If spieler(akt_spieler)\SkillsKnown[#SKILL_STERNENMAGIE]
    i - 1
    school_names(i) = "stars"
    school_numbers(i) =#SCHOOL_STAR
    school_clip_icon_pos(i) = 10*19
  EndIf
  If spieler(akt_spieler)\SkillsKnown[#SKILL_ILLUSIONSMAGIE]
    i - 1
    school_names(i) = "illusion"
    school_numbers(i) = #SCHOOL_ILLUSION
    school_clip_icon_pos(i) =  9*19
  EndIf
  If spieler(akt_spieler)\SkillsKnown[#SKILL_WARLOCK]
    i - 1
    school_names(i) = "warlock"
    school_numbers(i) = #SCHOOL_WARLOCK
    school_clip_icon_pos(i) = 11*19
  EndIf
  If spieler(akt_spieler)\SkillsKnown[#SKILL_SCHWARZE_MAGIE]
    i - 1
    school_names(i) = "black"
    school_numbers(i) = #SCHOOL_BLACK
    school_clip_icon_pos(i) =  4*19
  EndIf
  If spieler(akt_spieler)\SkillsKnown[#SKILL_FEUERMAGIE] Or spieler(akt_spieler)\SkillsKnown[#SKILL_ELEMENTARMAGIE]
    i - 1
    school_names(i) = "fire"
    school_numbers(i) = #SCHOOL_FIRE
    school_clip_icon_pos(i) =  7*19
  EndIf
  If spieler(akt_spieler)\SkillsKnown[#SKILL_WASSERMAGIE] Or spieler(akt_spieler)\SkillsKnown[#SKILL_ELEMENTARMAGIE]
    i - 1
    school_names(i) = "water"
    school_numbers(i) = #SCHOOL_WATER
    school_clip_icon_pos(i) = 12*19
  EndIf
  If spieler(akt_spieler)\SkillsKnown[#SKILL_ERDMAGIE] Or spieler(akt_spieler)\SkillsKnown[#SKILL_ELEMENTARMAGIE]
    i - 1
    school_names(i) = "earth"
    school_numbers(i) = #SCHOOL_EARTH
    school_clip_icon_pos(i) =  6*19
  EndIf
  If spieler(akt_spieler)\SkillsKnown[#SKILL_LUFTMAGIE] Or spieler(akt_spieler)\SkillsKnown[#SKILL_ELEMENTARMAGIE]
    i - 1
    school_names(i) = "air"
    school_numbers(i) = #SCHOOL_AIR
    school_clip_icon_pos(i) =  0*19
  EndIf
  If spieler(akt_spieler)\SkillsKnown[#SKILL_DRUIDENMAGIE]
    i - 1
    school_names(i) = "druid"
    school_numbers(i) = #SCHOOL_DRUID
    school_clip_icon_pos(i) =  5*19
  EndIf
  If spieler(akt_spieler)\SkillsKnown[#SKILL_HEXEREI]
    i - 1
    school_names(i) = "whichcraft"
    school_numbers(i) = #SCHOOL_WITCH
    school_clip_icon_pos(i) = 14*19
  EndIf
  If spieler(akt_spieler)\SkillsKnown[#SKILL_HOHE_MAGIE]
    i - 1
    school_names(i) = "high"
    school_numbers(i) = #SCHOOL_HIGH
    school_clip_icon_pos(i) =  8*19
  EndIf
  If spieler(akt_spieler)\SkillsKnown[#SKILL_ZAUBERLIEDER]
    i - 1
    school_names(i) = "bard"
    school_numbers(i) = #SCHOOL_BARD
    school_clip_icon_pos(i) =  2*19
  EndIf
  If spieler(akt_spieler)\SkillsKnown[#SKILL_BESCHWOERER]
    i - 1
    school_names(i) = "conjurer"
    school_numbers(i) = #SCHOOL_SUMMON
    school_clip_icon_pos(i) = 16*19
  EndIf
  If spieler(akt_spieler)\SkillsKnown[#SKILL_TIME_MAGIC]
    i - 1
    school_names(i) = "time"
    school_numbers(i) = #SCHOOL_TIME
    school_clip_icon_pos(i) = 19*19
  EndIf
  If spieler(akt_spieler)\SkillsKnown[#SKILL_FREIE_MAGIE]
    i - 1
    school_names(i) = "free"
    school_numbers(i) =#SCHOOL_FREE
    school_clip_icon_pos(i) =  18*19
  EndIf
  
  min_icon_pos = i
  Protected release = 0
  mausbesch = 0
  
  For i = min_icon_pos To #MAX_ICON
    If spieler(akt_spieler)\schule = school_numbers(i)
      icon_pos = i
    EndIf
  Next
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ;Check if we change spell school (but not while dragging a spell)
    If Not DragSpellID
      schulenicons_check()
    EndIf
    
    ; #PB_Key_S
    If LabyKeyPressed(#PB_Key_S)
      spieler(akt_spieler)\sorting_style = spieler(akt_spieler)\sorting_style ! 1
      SortSpellList()
      mausbesch = 0
    EndIf
    
    ; #PB_Key_Down
    If LabyKeyPressed(#PB_Key_Down, 80)
      If akt_zauber < anz_zauber - 1
        akt_zauber = akt_zauber + 1
        mausbesch = 0
      EndIf
    EndIf
    
    ; #PB_Key_Up
    If LabyKeyPressed(#PB_Key_Up, 80)
      If akt_zauber > 0
        akt_zauber = akt_zauber - 1
        mausbesch = 0
      EndIf
    EndIf
    
    ; #PB_Key_PageDown
    If LabyKeyPressed(#PB_Key_PageDown)
      icon_pos - 1
      release = 1
      If icon_pos < min_icon_pos
        icon_pos = #MAX_ICON
      EndIf
      spieler(akt_spieler)\schule = school_numbers(icon_pos)
      erstelle_liste(1)
      mausbesch = 0
    EndIf
    
    ; #PB_Key_PageUp
    If LabyKeyPressed(#PB_Key_PageUp)
      icon_pos + 1
      release = 1
      If icon_pos > #MAX_ICON
        icon_pos = min_icon_pos
      EndIf
      spieler(akt_spieler)\schule = school_numbers(icon_pos)
      erstelle_liste(1)
      mausbesch = 0
    EndIf
    
    ; #PB_Key_F
    If LabyKeyPressed(#PB_Key_F)
      Protected whichspell.w = zauberliste(akt_zauber + akt_zauber_offset)
      If whichspell > 0
        learned(akt_spieler,whichspell) = learned(akt_spieler,whichspell) ! #L_FAVOURITE
      EndIf
    EndIf
    
    ; #PB_Key_Escape
    If LabyKeyPressed(#PB_Key_Escape)
      raus = 3
    EndIf
    
    ; #PB_Key_Return
    If LabyKeyPressed(#PB_Key_Return)
      raus = 1
    EndIf
    
    ; set quickspells with 0-9
    If zauberliste(akt_zauber+akt_zauber_offset) > 0
      For j = 0 To 9    ;buttons 0 to 9
        If LabyKeyPressed(#PB_Key_1 + j)
          ;Set new quickspell
          SetQuickbarSlot( akt_spieler, j+1, #QUICKBAR_SPELL, zauberliste(akt_zauber+akt_zauber_offset) )
          Break
        EndIf
      Next
    EndIf
    ; function keys
    If LabyKeyPressed(#PB_Key_LeftShift, -1) Or LabyKeyPressed(#PB_Key_RightShift, -1)
      ; With shift, we use f1-f10 For selection of quickspell row
      For j = 0 To 9
        If LabyKeyPressed(#PB_Key_F1 + j)
          ;Set new quickspell row
          spieler(akt_spieler)\QuickbarRow = (j) * 10
          Break
        EndIf
      Next j
    Else
      ;Use F1 to F10 to assign spells to quickslots
      For j = 0 To 9
        If LabyKeyPressed(#PB_Key_F1 + j)
          SetQuickbarSlot( akt_spieler, j+1, #QUICKBAR_SPELL, zauberliste(akt_zauber+akt_zauber_offset) )
          Break
        EndIf
      Next j
    EndIf
    
    ;Mouse scrolling
    If MouseInput\z < 0
      akt_zauber = Min( anz_zauber-1, akt_zauber + 1)
    ElseIf MouseInput\z > 0
      akt_zauber = Max( 0, akt_zauber - 1)
    EndIf
    
    If MouseInput\x >= #POS_BUTTON_SPELLIST_HOCH_X And MouseInput\x <= #POS_BUTTON_SPELLIST_HOCH_X + 32 And MouseInput\y >= #POS_BUTTON_SPELLIST_HOCH_Y-64 And MouseInput\y <= #POS_BUTTON_SPELLIST_HOCH_Y + 32-64
      over_pageupbutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        akt_zauber = akt_zauber - 10
        If akt_zauber < 1
          akt_zauber = 1
        EndIf
      EndIf
    Else
      over_pageupbutton = 0
    EndIf
    
    If MouseInput\x >= #POS_BUTTON_SPELLIST_HOCH_X And MouseInput\x <= #POS_BUTTON_SPELLIST_HOCH_X + 32 And MouseInput\y >= #POS_BUTTON_SPELLIST_HOCH_Y-32 And MouseInput\y <= #POS_BUTTON_SPELLIST_HOCH_Y + 32-32
      over_upbutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        If akt_zauber > 0
          akt_zauber = akt_zauber - 1
        EndIf
      EndIf
    Else
      over_upbutton = 0
    EndIf
    
    If MouseInput\x > #POS_BUTTON_SPELLIST_RUNTER_X And MouseInput\x < #POS_BUTTON_SPELLIST_RUNTER_X + 32 And MouseInput\y > #POS_BUTTON_SPELLIST_RUNTER_Y-32 And MouseInput\y < #POS_BUTTON_SPELLIST_RUNTER_Y + 32-32
      over_downbutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        If akt_zauber < anz_zauber - 1
          akt_zauber = akt_zauber + 1
        EndIf
      EndIf
    Else
      over_downbutton = 0
    EndIf
    
    If MouseInput\x > #POS_BUTTON_SPELLIST_RUNTER_X And MouseInput\x < #POS_BUTTON_SPELLIST_RUNTER_X + 32 And MouseInput\y > #POS_BUTTON_SPELLIST_RUNTER_Y And MouseInput\y < #POS_BUTTON_SPELLIST_RUNTER_Y + 32
      over_pagedownbutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        akt_zauber = akt_zauber + 10
        If akt_zauber > anz_zauber - 1
          akt_zauber = anz_zauber - 1
        EndIf
      EndIf
    Else
      over_pagedownbutton = 0
    EndIf
    
    If MouseInput\x >= #POS_BUTTON_ESC_x And MouseInput\x <= #POS_BUTTON_ESC_x + 32 And MouseInput\y >= #POS_BUTTON_ESC_y And MouseInput\y <= #POS_BUTTON_ESC_y + 32
      over_exitbutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        raus = 3
      EndIf
    Else
      over_exitbutton = 0
    EndIf
    
    ;Change sort spell list between circle level and by name
    If MouseInput\x >= #POS_BUTTON_sort_x And MouseInput\x <= #POS_BUTTON_sort_x + 32 And MouseInput\y >= #POS_BUTTON_sort_y And MouseInput\y <= #POS_BUTTON_sort_y + 32
      over_sortbutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        spieler(akt_spieler)\sorting_style = spieler(akt_spieler)\sorting_style ! 1
        SortSpellList()
      EndIf
    Else
      over_sortbutton = 0
    EndIf
    
    ;Right click = abort
    If MouseInput\RightButton And Not MouseInput\RightButton_wait_release
      MouseInput\RightButton_wait_release = #True
      raus = 3
    EndIf
    
    If MouseInput\LeftButton
      If Not DragSpellID And Not MouseInput\LeftButton_wait_release
        
        ;Drag spell
        If MouseInput\x > 400
          DragSpellID = mzauber
          
          ;Select favourite spell
        ElseIf MouseInput\x > 400 - 18 And MouseInput\x < 400 - 6
          MouseInput\LeftButton_wait_release = #True
          If mauszauber > 0
            learned(akt_spieler, mzauber) = learned(akt_spieler, mzauber) ! #L_FAVOURITE
          EndIf
        EndIf
      EndIf
      
      ;Release drag
    ElseIf DragSpellID And Not MouseInput\LeftButton_wait_release
      MouseInput\LeftButton_wait_release = #True
      
      ;Cast spell?
      If MouseInput\x > 400 And DragSpellID = mzauber
        raus = 2
        
        ;Place spell on quickbar?
      ElseIf MouseInput\x > 23 And MouseInput\y > 431 And MouseInput\x < 23+32*#MAX_QUICKBAR And MouseInput\y < 431+32
        Protected s.b
        Protected x.w = 23
        
        ;Find out to which slot
        For s = 1 To #MAX_QUICKBAR
          If MouseInput\x > x And MouseInput\x < x+32
            SetQuickbarSlot(akt_spieler, s, #QUICKBAR_SPELL, DragSpellID)
            Break
          EndIf
          x + 32
        Next
      EndIf      
      
      ;Disable drag mode
      DragSpellID = #Null
      mzauber = #Null
    EndIf
    
    
    Protected oldmauszauber.w = mauszauber
    Protected y.w = 52
    
    mauszauber = 0
    
    If MouseInput\x > 365 And MouseInput\x < 574
      For i = 1 To #anzz
        If MouseInput\y >= y And MouseInput\y <= y + yplus
          mauszauber = i
          mzauber = zauberliste(i + akt_zauber)
          If mauszauber <> oldmauszauber
            mausbesch = 1
          EndIf
        EndIf
        y = y + yplus + 8
      Next
    EndIf
    
    If something_changed
      ClearScreen(0)
      
      If DragSpellID
        RenderScene()
        RenderGUI(#False, #True)
      Else
        RenderScene()
        RenderGUI(#True, #True)
      EndIf
      
      spells_border()
      
      ; Up
      If over_pageupbutton
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 12*32, 62, 32, 32)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 10*32, 62, 32, 32)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_BUTTON_SPELLIST_HOCH_X, #POS_BUTTON_SPELLIST_HOCH_Y-64)
      
      If over_upbutton
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 6*32, 0, 32, 32)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 4*32, 0, 32, 32)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_BUTTON_SPELLIST_HOCH_X, #POS_BUTTON_SPELLIST_HOCH_Y-32)
      
      ; Down
      If over_downbutton
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 7*32, 0, 32, 32)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 5*32, 0, 32, 32)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_BUTTON_SPELLIST_RUNTER_X, #POS_BUTTON_SPELLIST_RUNTER_Y-32)
      
      If over_pagedownbutton
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 13*32, 62, 32, 32)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 11*32, 62, 32, 32)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_BUTTON_SPELLIST_RUNTER_X, #POS_BUTTON_SPELLIST_RUNTER_Y-4)
      
      ; exit button
      If over_exitbutton
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 3*32, 32, 32, 32)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 2*32, 32, 32, 32)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_BUTTON_ESC_x, #POS_BUTTON_ESC_y)
      
      ; sorting style button
      If over_sortbutton
        ClipSprite(#SPRITE_TILESET_BUTTONS5, (5+spieler(akt_spieler)\sorting_style*2)*32, 32, 31, 31)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS5, (4+spieler(akt_spieler)\sorting_style*2)*32, 32, 31, 31)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_BUTTON_sort_x, #POS_BUTTON_sort_y)
      
      end_screen(0, 0, DragSpellID )        
      
    EndIf ; something_changed
    
  Until raus > 0 Or aktion
  
  ; casted with keyboard
  If raus = 1
    cast_it()
  EndIf
  
  ; casted with mouse
  If raus = 2
    If mausbesch
      zauberliste(akt_zauber + akt_zauber_offset) = zauberliste(akt_zauber + akt_zauber_offset + mauszauber - 14)
    EndIf
    cast_it()
  EndIf
  
;  spieler (akt_spieler)\pos_zaubermenue = akt_zauber
  
EndProcedure

; -------------------------------------------------------------------------------

Procedure spells_border()
  
  Shared anz_zauber, akt_zauber, yplus, yplus2, mauszauber, mausbesch, akt_zauber_offset
  Protected x.w, y.w, besch.w, mzauber.w, i.w, j.w
    
  ; Remove leftovers of labyrinth
  ClipSprite(#SPRITE_CLEANER, 0, 0, 260, 464)
  DisplaySprite(#SPRITE_CLEANER, 365, 0)
  ClipSprite(#SPRITE_CLEANER, 0, 0, 335, 15)
  DisplaySprite(#SPRITE_CLEANER, 15, 365)
  
  ClearMessageWindow()
  
  ; Display spell
  x = 400
  y = 52
  besch = 0
  mzauber = -1
  For i = 1 To #anzz
    Protected temp_color.l = RGB(255,255,255)  ; white
    If i = (#anzz+2)/2
      temp_color = RGB(1,255,1)  ; green
    EndIf
    If i = mauszauber
      temp_color = RGB(1,1,255)  ; blue
      mzauber = zauberliste(i + akt_zauber)
    EndIf
    
    ;Is this spell hotkeyed?
    Protected merker.b = 0
    If zauberliste(i + akt_zauber) > 0
      For j = 1 To #MAX_QUICKBAR
        If spieler(akt_spieler)\Quickbar[j]\Type = #QUICKBAR_SPELL And spieler(akt_spieler)\Quickbar[j]\Content = zauberliste(i + akt_zauber)          
          merker = j
        EndIf
      Next
    EndIf
    
    ;Spell name
    wr_txt(i + akt_zauber,merker,x + 16, y,temp_color)
    

    ;Favourite spell?
    If zauberliste(i + akt_zauber) > 0
      Protected SpellID.w =  zauberliste(i + akt_zauber)
      If learned(akt_spieler, SpellID) & #L_FAVOURITE
        ClipSprite(#SPRITE_ICONS, 326+18, 52, 10, 8)
      Else
        ClipSprite(#SPRITE_ICONS, 326, 52, 10, 8)
      EndIf
      DisplayTransparentSprite(#SPRITE_ICONS, x-17,y+(yplus/2)-4)
     EndIf
    
    y = y + yplus + 8
    If y > 400
      Break
    EndIf
  Next
  
  ; Describe actual spell
  If mausbesch = 0
    besch = zauberliste(akt_zauber + akt_zauber_offset)
  Else
    besch = mzauber
  EndIf
  If besch > 0
    DescribeSpell(0, 0, besch, 351)
  EndIf
  
  
  ; LP/MP
  Protected tempstr_lp.s = Str(spieler(akt_spieler)\Lifepoints) + "/" + Str(PlayerGetMaxLife(akt_spieler))
  Protected tempstr_mp.s = Str(spieler(akt_spieler)\Mana) + "/" + Str(PlayerGetMaxMana(akt_spieler))
  Protected width_lp.w, width_mp.w
  
  StartDrawing(ScreenOutput())
  DrawingFont(FontID(0))
  width_lp = 520-TextWidth(tempstr_lp)
  width_mp = 640-17-TextWidth(tempstr_mp)
  StopDrawing()
  
  MyDrawText(410,450,message_text(878,language),RGB(247,36,61))
  MyDrawText(width_lp,450,tempstr_lp,RGB(247,36,61))
  MyDrawText(530,450,message_text(879,language),RGB(130,125,250))
  MyDrawText(width_mp,450,tempstr_mp,RGB(130,125,250))
  
  Protected SchoolN.w = schulenicons()
  Protected schoolname.s
  
  Select SchoolN
    Case 0: schoolname = ""
    Case 1: schoolname = " (" + GetString(885)+")"
    Case 999: schoolname = " (" + GetString(774)+")"
    Default : schoolname = " (" + skills(SchoolToSkill(SchoolN))\name[language]+")"
  EndSelect
  MyDrawText(370,18,GetString(100)+schoolname,RGB(255,255,255))
  
  If spieler(akt_spieler)\SkillsKnown[#SKILL_ZAUBERWEBEN]
    If besch > 0
      spellweaving(spells(besch)\weavable)
    Else
      spellweaving(0)
    EndIf
  EndIf
  
EndProcedure


; ------------------------------------------------------------------------------------------

Procedure schulenicons_check()
  
  Shared icon_pos, min_icon_pos
  
  #ZS_ICON_X = 350
  #ZS_ICON_Y = 375-17
  #ZS_OFFS_X = 0
  #ZS_OFFS_Y = -17
  
  Protected x.w = #ZS_ICON_X
  Protected y.w = #ZS_ICON_Y
  Protected schooln.w, i.w
  
  For i = min_icon_pos To #MAX_ICON
    If MouseInput\x >= x And MouseInput\x <= x+16 And MouseInput\y >= y And MouseInput\y <= y+16
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        spieler(akt_spieler)\schule = school_numbers(i)
        schooln = school_numbers(i)
        icon_pos = i
        erstelle_liste(1)
      EndIf
    EndIf
    x + #ZS_OFFS_X
    y + #ZS_OFFS_Y
  Next
  
  ProcedureReturn schooln
  
EndProcedure

; ------------------------------------------------------------------------------------------

Procedure schulenicons()
  
  Shared icon_pos, min_icon_pos
  
  #ZS_ICON_X = 350
  #ZS_ICON_Y = 375-17
  #ZS_OFFS_X = 0
  #ZS_OFFS_Y = -17
  
  Protected x.w = #ZS_ICON_X
  Protected y.w = #ZS_ICON_Y
  
  Protected clip_x.w
  Protected clip_y.w
  Protected i.w, schooln.w
  
  For i = min_icon_pos To #MAX_ICON
    If i = icon_pos
      schooln = school_numbers(i)
      clip_y = 17
    Else
      clip_y = 0
    EndIf
    If MouseInput\x >= x And MouseInput\x <= x+16 And MouseInput\y >= y And MouseInput\y <= y+16
      clip_y = 33
    EndIf
    clip_x = school_clip_icon_pos(i)
    ClipSprite(#SPRITE_ICONS, clip_x, clip_y, 15, 15)
    DisplayTransparentSprite(#SPRITE_ICONS, x, y)
    x + #ZS_OFFS_X
    y + #ZS_OFFS_Y
  Next
  
  ProcedureReturn schooln
  
EndProcedure

; -------------------------------------------------------------------------------

Procedure erstelle_liste(reset_pos.b = 0)
  
  Shared anz_zauber, akt_zauber_offset2, akt_zauber
  Protected SpellID.w, nehmen.b
  Protected lmasq.w
  
  ; Liste der besessenen Zauber erstellen
  liste_leeren()
  
  anz_zauber = 1
  For SpellID = 1 To #NR_OF_SPELLS
    nehmen = PlayerCanCastSpell(SpellID)
    
    lmasq = learned(akt_spieler, SpellID) & #L_MASQ
    If (spieler(akt_spieler)\schule = #SCHOOL_SCROLL And lmasq = #L_SCROLL) Or (spieler(akt_spieler)\schule = #SCHOOL_FREE And lmasq = #L_FREE) Or (spieler(akt_spieler)\schule = #SCHOOL_SUMMON And spells(SpellID)\summoning > 0) Or (spieler(akt_spieler)\schule = 999 And learned(akt_spieler, SpellID) & #L_FAVOURITE)
      ;Nothing  
    Else
      If spieler(akt_spieler)\schule <> #SCHOOL_ALL And spells(SpellID)\school <> spieler(akt_spieler)\schule
        Continue
      EndIf
    EndIf
    
    If nehmen
      zauberliste(anz_zauber+akt_zauber_offset2) = SpellID
      anz_zauber + 1
    EndIf
  Next
  
  SortSpellList()
  
  zauberliste(anz_zauber+akt_zauber_offset2) = -2 ; cancel entry
  
  If reset_pos
    akt_zauber = max (0,anz_zauber-13)
;    spieler(akt_spieler)\pos_zaubermenue = akt_zauber
  EndIf
  
EndProcedure

; -------------------------------------------------------------------------------

Procedure SortSpellList()
  
  Shared anz_zauber, akt_zauber_offset2
  Protected i.w, j.w
  
  ;sort by level using quicksort :)
  If spieler(akt_spieler)\sorting_style = 1
    QuickSortArrayStructure( zauberliste(), @spells(), #PB_Word, SizeOf(spell), OffsetOf(spell\level), akt_zauber_offset2, akt_zauber_offset2+anz_zauber-1)
    
    ; sort by name using index sort
  Else
    For i = akt_zauber_offset2 To akt_zauber_offset2+anz_zauber-1
      For j = akt_zauber_offset2 To akt_zauber_offset2+anz_zauber-1
        If spells(zauberliste(i))\name[language] <  spells(zauberliste(j))\name[language]
          Swap zauberliste(i), zauberliste(j)
        EndIf
      Next
    Next
  EndIf
  
EndProcedure

; -------------------------------------------------------------------------------

Procedure liste_leeren()
  
  Dim zauberliste.w(#NR_OF_SPELLS)
  
EndProcedure

; -------------------------------------------------------------------------------

Procedure wr_txt(what,nr1,x,y,temp_color)
  Protected q1.s = ""
  
  Protected SpellID.w = zauberliste(what)
  
  If Not SpellID
    ProcedureReturn
  EndIf
  
  If nr1 > 0
    q1 = "(" + Str(nr1) + ")"
  EndIf
  
  If  SpellID = -2 ; cancel
    MyDrawText(x,y,message_text(650,language),temp_color)
  Else
    DrawSpellIcon(x, y, SpellID, #True)
    MyDrawText(x + 16, y, spells(SpellID)\name[language]+" "+q1,temp_color)
  EndIf
  
EndProcedure

; IDE Options = PureBasic 4.61 Beta 1 (Windows - x64)
; CursorPosition = 163
; FirstLine = 161
; Folding = --
; EnableXP
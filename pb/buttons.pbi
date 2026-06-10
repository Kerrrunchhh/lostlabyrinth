Global Dim ButtonList.ButtonStructure(#NR_OF_BUTTONS)

; ---------------------------------------------------------------------------------------
;Initializes a GUI button
;ButtonID: Unique identifier for this button
;SpriteID: The sprite this button uses
;ClipX: X position on the sprite
;ClipY: Y position on the sprite
;Width: Button width
;Height: Button height
;HoverX: X position on sprite on mouse over
;HoverY: Y position on sprite on mouse over
Procedure CreateButton( ButtonID.w, SpriteID.i, ClipX.w, ClipY.w, Width.w, Height.w, HoverX.w = #PB_Default, HoverY.w = #PB_Default)
  
  ;Get defaults
  If HoverX = #PB_Default
    HoverX = ClipX
  EndIf
  
  If HoverY = #PB_Default
    HoverY = ClipY
  EndIf
  
  ;Load button into memory
  With ButtonList(ButtonID)
    \SpriteID = SpriteID
    \ClipX = ClipX
    \ClipY = ClipY
    \Width = Width
    \Height = Height
    \HoverX = HoverX
    \HoverY = HoverY
  EndWith
EndProcedure

; ---------------------------------------------------------------------------------------
;Initialize buttons
CreateButton(#BUTTON_HIGHSCORE,     #SPRITE_TILESET_BUTTONS, 136, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_CREDITS,       #SPRITE_TILESET_BUTTONS, 102, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_EXIT,          #SPRITE_TILESET_BUTTONS, 170, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_AUTOMAP,       #SPRITE_TILESET_BUTTONS, 544, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_SKIP,          #SPRITE_TILESET_BUTTONS, 578, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_OPTIONS,       #SPRITE_TILESET_BUTTONS, 510, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_SPELLS,        #SPRITE_TILESET_BUTTONS, 408, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_BOW,           #SPRITE_TILESET_BUTTONS, 442, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_ATTRIBUTES,    #SPRITE_TILESET_BUTTONS, 476, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_SKILLS,        #SPRITE_TILESET_BUTTONS, 0,   43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_INVENTORY,     #SPRITE_TILESET_BUTTONS, 374, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_LIST_SPELLS,   #SPRITE_TILESET_BUTTONS, 340, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_HELP,          #SPRITE_TILESET_BUTTONS, 204, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_EXAMINE,       #SPRITE_TILESET_BUTTONS, 238, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_SNEAK,         #SPRITE_TILESET_BUTTONS, 272, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_EMPTY,         #SPRITE_TILESET_BUTTONS, 850, 43, 34, 42, #PB_Default, 1)


CreateButton(#BUTTON_ENGLISH,       #SPRITE_TILESET_BUTTONS, 34, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_GERMAN,        #SPRITE_TILESET_BUTTONS, 68, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_SPANISH,       #SPRITE_TILESET_BUTTONS, 612, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_NORWEGIAN,     #SPRITE_TILESET_BUTTONS, 714, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_HUNGARIAN,     #SPRITE_TILESET_BUTTONS, 680, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_POLISH,        #SPRITE_TILESET_BUTTONS, 884, 43, 34, 42, #PB_Default, 1)
CreateButton(#BUTTON_FRENCH,        #SPRITE_TILESET_BUTTONS, 918, 43, 34, 42, #PB_Default, 1)

CreateButton(#BUTTON_LEFT,          #SPRITE_TILESET_BUTTONS5, 32, 0, 32, 31, 3*32)
CreateButton(#BUTTON_RIGHT,         #SPRITE_TILESET_BUTTONS5, 0,  0, 32, 31, 2*32)

CreateButton(#BUTTON_OK,            #SPRITE_TILESET_BUTTONS2, 0, 31, 87, 32, #PB_Default, 0)

CreateButton(#BUTTON_ABORT,         #SPRITE_TILESET_BUTTONS3, 0,  31, 87, 32, #PB_Default, 0)
CreateButton(#BUTTON_ROTATE,        #SPRITE_TILESET_BUTTONS3, 88, 31, 87, 32, #PB_Default, 0)
CreateButton(#BUTTON_BLANK ,        #SPRITE_TILESET_BUTTONS3, 262, 31, 87, 32, #PB_Default, 0)

CreateButton(#BUTTON_DELETE,        #SPRITE_TILESET_BUTTONS4, 1, 32, 45, 29, #PB_Default, 1)
CreateButton(#BUTTON_MINIRIGHT,     #SPRITE_TILESET_BUTTONS4, 45, 4*31, 16, 16, #PB_Default, 4*31 + 16)
CreateButton(#BUTTON_MINILEFT,      #SPRITE_TILESET_BUTTONS4, 45 + 16, 4*31, 16, 16, #PB_Default, 4*31 + 16)
CreateButton(#BUTTON_LOAD_TEMPLATE, #SPRITE_TILESET_BUTTONS4, 48, 94, 45, 29, #PB_Default, 63)
CreateButton(#BUTTON_SAVE_TEMPLATE, #SPRITE_TILESET_BUTTONS4, 48, 32, 45, 29, #PB_Default, 1)

CreateButton(#BUTTON_UP,            #SPRITE_TILESET_BUTTONS5, 4*32, 0, 31, 31, 6*32)
CreateButton(#BUTTON_DOWN,          #SPRITE_TILESET_BUTTONS5, 5*32, 0, 31, 31, 7*32)
CreateButton(#BUTTON_PAGE_UP,       #SPRITE_TILESET_BUTTONS5, 10*32, 2*32, 31, 31, 12*32)
CreateButton(#BUTTON_PAGE_DOWN,     #SPRITE_TILESET_BUTTONS5, 11*32, 2*32, 31, 31, 13*32)
CreateButton(#BUTTON_PAGE_LEFT,     #SPRITE_TILESET_BUTTONS5, 7*32, 2*32, 31, 31, 9*32)
CreateButton(#BUTTON_PAGE_RIGHT,    #SPRITE_TILESET_BUTTONS5, 6*32, 2*32, 31, 31, 8*32)
CreateButton(#BUTTON_SORT_NAME,     #SPRITE_TILESET_BUTTONS5, 4*32, 1*32, 31, 31, 5*32)
CreateButton(#BUTTON_SORT_NUMBER,   #SPRITE_TILESET_BUTTONS5, 6*32, 1*32, 31, 31, 7*32)
CreateButton(#BUTTON_SMALL_ABORT,   #SPRITE_TILESET_BUTTONS5, 2*32, 1*32, 31, 31, 3*32)
CreateButton(#BUTTON_MAPMODE_SEEN,  #SPRITE_TILESET_BUTTONS5, 0*32, 2*32, 31, 31, 1*32)
CreateButton(#BUTTON_MAPMODE_WALKED,#SPRITE_TILESET_BUTTONS5, 2*32, 2*32, 31, 31, 3*32)
CreateButton(#BUTTON_MAP,           #SPRITE_TILESET_BUTTONS5, 4*32, 2*32, 31, 31, 5*32)
CreateButton(#BUTTON_CENTER,        #SPRITE_TILESET_BUTTONS5, 0*32, 1*32, 31, 31, 1*32)
  

; ---------------------------------------------------------------------------------------
;Draws the specified button (and any optional tooltip). Returns #True if button is pressed
Procedure DoButton( ButtonID.w, x.w, y.w, Hotkey.w, Enabled.b = #True, Tooltip$ = "", Tooltip_x.w = 430, Tooltip_y.w = 330,  KeyRepeat.w = 0 )

  Protected SpriteID.i
  Protected ClipX.w, ClipY.w
  Protected MouseOver.b = #False
  Static firstcall.b = #True
  Static KeyRepeatTimer.i = 0
  
  If firstcall ;initialising timer properly ;PB can only initialise with constants :(
    KeyRepeatTimer = ElapsedMilliseconds() - 1
    firstcall = #False
  EndIf
  
  ;Normal button state
  SpriteID = ButtonList(ButtonID)\SpriteID
  ClipX = ButtonList(ButtonID)\ClipX
  ClipY = ButtonList(ButtonID)\ClipY
  
  ;Is button enabled?
  If Enabled
    
    ;Is the mouse over this button?
    If MouseInput\x > x And MouseInput\x < x+ButtonList(ButtonID)\Width And MouseInput\y > y And MouseInput\y < y+ButtonList(ButtonID)\Height
      MouseOver = #True
    EndIf
    
    If KeyboardPushed(Hotkey)
      MouseOver = #True
    EndIf
    
    ;Do we need mouse over version of this sprite?
    If MouseOver
      ClipX = ButtonList(ButtonID)\HoverX
      ClipY = ButtonList(ButtonID)\HoverY
      
      ;Display tooltip text?
      If Tooltip$ <> ""
        ClipSprite(#SPRITE_CLEANER, 0, 0, 224, 15)
        DisplayTransparentSprite(#SPRITE_CLEANER, Tooltip_x-30, Tooltip_y)
        MyDrawText(Tooltip_x, Tooltip_y, GetString(Tooltip$), RGB(170,170,170)) 
      EndIf
    EndIf
 

  Else
    ;Grey button if it is not enabled
    SpriteID = GetGrayscaleSprite(SpriteID)
  EndIf
    
  ;Draw the button
  ClipSprite(SpriteID, ClipX, ClipY, ButtonList(ButtonID)\Width, ButtonList(ButtonID)\Height)
  DisplayTransparentSprite(SpriteID, x, y)
  
  ;Display tooltip?
  If KeyboardPushed(#PB_Key_Home) Or KeyboardPushed(#PB_Key_LeftAlt) Or KeyboardPushed(#PB_Key_RightAlt)
    AddElement(TooltipList())
    With TooltipList()
      \Pos\x = x + 5
      \Pos\y = y + 5
      \KeyCode = HotKey
    EndWith
  EndIf
  
  ;Button clicked with mouse?
  If MouseInput\LeftButton And MouseOver
    If MouseInput\LeftButton_wait_release
      If KeyRepeat > 0 And ElapsedMilliseconds() - KeyRepeatTimer > 0
        KeyRepeatTimer = ElapsedMilliseconds() + KeyRepeat
        LabyPlaySound(#SOUND_BUTTON)
        ProcedureReturn #True
      EndIf
    Else
      If KeyRepeat > 0
        KeyRepeatTimer = ElapsedMilliseconds() + KeyRepeat * 2.5 ;initial key delay is longer
      EndIf
      MouseInput\LeftButton_wait_release = #True
      LabyPlaySound(#SOUND_BUTTON)
      ProcedureReturn #True
    EndIf
  EndIf

  ;Hotkey pressed?
  If Hotkey And Enabled And LabyKeyPressed(Hotkey, KeyRepeat)
    LabyPlaySound(#SOUND_BUTTON)
    ProcedureReturn #True
  EndIf
  
  ;Finished
  ProcedureReturn #False
EndProcedure
; ---------------------------------------------------------------------------------------
;Draws a button with text. Returns #True if button is pressed
Procedure DoTextButton( Text$, x.w, y.w, Hotkey.w, Enabled.b = #True, Centered.b = #False, Hotkey2.w = 0 )
  Protected SpriteID.i
  Protected ClipX.w, ClipY.w
  Protected MouseOver.b = #False
  Protected ButtonID = #BUTTON_BLANK

  MyFrontColor(RGB(255,255,255))
  ;MyFont = TinyFont
  Protected TextWidth.i = MyTextWidth(Text$)
  Protected extraX.i = 0
  If TextWidth > 68 ;bigger button needed
    extraX = TextWidth - 68
  EndIf

  If Centered
    x = x - (ButtonList(ButtonID)\Width + extraX) / 2
  EndIf
  
  ;Normal button state
  SpriteID = ButtonList(ButtonID)\SpriteID
  ClipX = ButtonList(ButtonID)\ClipX
  ClipY = ButtonList(ButtonID)\ClipY
  
  ;Is button enabled?
  If Enabled
    
    ;Is the mouse over this button?
    If MouseInput\x > x And MouseInput\x < x+ButtonList(ButtonID)\Width+extraX And MouseInput\y > y And MouseInput\y < y+ButtonList(ButtonID)\Height
      MouseOver = #True
    EndIf
    
    If KeyboardPushed(Hotkey)
      MouseOver = #True
    EndIf
    
    ;Do we need mouse over version of this sprite?
    If MouseOver
      ClipX = ButtonList(ButtonID)\HoverX
      ClipY = ButtonList(ButtonID)\HoverY
    EndIf
 

  Else
    ;Grey button if it is not enabled
    SpriteID = GetGrayscaleSprite(SpriteID)
  EndIf
    
  ;Draw the button
  ClipSprite(SpriteID, ClipX, ClipY, ButtonList(ButtonID)\Width, ButtonList(ButtonID)\Height)
  DisplayTransparentSprite(SpriteID, x, y)
  If extraX ;make button wider if needed
    ClipSprite(SpriteID, ClipX+6, ClipY, ButtonList(ButtonID)\Width-6, ButtonList(ButtonID)\Height)
    If extraX > 68 ;for extra-extra large texts
      DisplayTransparentSprite(SpriteID, x + 68 , y)
    EndIf
    DisplayTransparentSprite(SpriteID, x + 6 + extraX, y)
  EndIf

  If Centered
    ;draw text centered in button
    MyDrawText( x + (ButtonList(ButtonID)\Width + extraX - TextWidth ) / 2 ,y+8,Text$)
  Else
    MyDrawText( x + 8 ,y+8,Text$)
  EndIf
  ;MyFont = SmallFont ;set back to default

  ;Display tooltip?
  If KeyboardPushed(#PB_Key_Home) Or KeyboardPushed(#PB_Key_LeftAlt) Or KeyboardPushed(#PB_Key_RightAlt)
    AddElement(TooltipList())
    With TooltipList()
      \Pos\x = x + 5
      \Pos\y = y + 5
      \KeyCode = HotKey
    EndWith
  EndIf
  
  ;Button clicked with mouse?
  If MouseInput\LeftButton And MouseOver
    If Not MouseInput\LeftButton_wait_release
      MouseInput\LeftButton_wait_release = #True
      ProcedureReturn #True
    EndIf
  EndIf

  ;Hotkey pressed?
  If enabled
    If Hotkey And LabyKeyPressed(Hotkey)
      ProcedureReturn #True
    EndIf
    If Hotkey2 And LabyKeyPressed(Hotkey2)
      ProcedureReturn #True
    EndIf
  EndIf
  
  ;Finished
  ProcedureReturn #False
EndProcedure

; ---------------------------------------------------------------------------------------

Procedure ReadHotkeys()
  
  Shared zw_bild

  ; #PB_KEY_R
  If LabyKeyPressed(#PB_Key_R)
    zw_bild = 2
  EndIf
  
  ; #PB_KEY_B
  If LabyKeyPressed(#PB_Key_B)
    zw_bild = 2
  EndIf
  
  ; Spell Button
  ; #PB_KEY_Z
  If LabyKeyPressed(#PB_Key_Z)
    zw_bild = 3
  EndIf
  
  ; #PB_KEY_Y
  If LabyKeyPressed(#PB_Key_Y)
    zw_bild = 3
  EndIf
  
  ; Options Button
  ; #PB_KEY_O
  If LabyKeyPressed(#PB_Key_O)
    zw_bild = 5
  EndIf
  
  ; Old Messages
  ; #PB_KEY_Q
  If LabyKeyPressed(#PB_Key_Q)
    If KeyboardPushed(#PB_Key_LeftShift) Or KeyboardPushed(#PB_Key_RightShift)
      ;shift+q = quicksave
      quicksave()
    Else
      zw_bild = 13
    EndIf
  EndIf
  
  ; Mystic Attack
  ; #PB_KEY_A
  If LabyKeyPressed(#PB_Key_A)
    zw_bild = 11
  EndIf
  
  ; Fire Ranged Attack
  ; #PB_KEY_LEFTCONTROL
  If LabyKeyPressed(#PB_Key_LeftControl)
    zw_bild = 14
  EndIf

EndProcedure

; ---------------------------------------------------------------------------------------

Procedure keyboard_buttons() ;keyboard only buttons mode
  
  Shared zw_bild

  Protected spells.i = #True
  If PlayerHasEnchantment(*CurrentPlayer, #SPELL_ETHERALNESS) Or *CurrentPlayer\SkillsKnown[#SKILL_NO_MAGIC]
    spells = #False
  EndIf  
  
  ; Rules Button (#PB_KEY_H)
  If LabyKeyPressed(#PB_Key_H)
    zw_bild = 1
  EndIf
  
  ; Look Button (#PB_KEY_L)
  If LabyKeyPressed(#PB_Key_L)
    zw_bild = 7
  EndIf
  
  ; Sneak Button (#PB_KEY_S)
  If LabyKeyPressed(#PB_Key_S)
    zw_bild = 8
  EndIf
  
  ; Skill Button (#PB_KEY_K)
  If LabyKeyPressed(#PB_Key_K)
    zw_bild = 4
  EndIf
  
  ; Spellcompendium Button (#PB_KEY_G)
  If LabyKeyPressed(#PB_Key_G)
    zw_bild = 10
  EndIf
  
  ; Inventory Button (#PB_KEY_I)
  If LabyKeyPressed(#PB_Key_I)
    zw_bild = 2
  EndIf
  
  ; Attributes Button (#PB_KEY_D)
  If LabyKeyPressed(#PB_Key_D)
    zw_bild = 6
  EndIf
  
  ; Bow Button (#PB_KEY_F)
  If LabyKeyPressed(#PB_Key_F) And Not *CurrentPlayer\SkillsKnown[#SKILL_CLUMSY]
    zw_bild = 9
  EndIf
  
  ; Spell Button (#PB_KEY_C)
  If LabyKeyPressed(#PB_Key_C) And spells
    zw_bild = 3
  EndIf
  
  ; Options Button (#PB_KEY_escape)
  If LabyKeyPressed(#PB_Key_Escape)
    zw_bild = 5
  EndIf
  
  ; Skip Button (#PB_KEY_X)
  If LabyKeyPressed(#PB_Key_X)
    *CurrentPlayer\EndTurn = #True
    AddMessage(*CurrentPlayer, GetString("MESSAGE_0947"), #COLOR_WHITE)
  EndIf
  
  ; Automap Button (#PB_KEY_M)
  If LabyKeyPressed(#PB_Key_M)
    zw_bild = 12
  EndIf
  
  ; Old Messages
  If MouseInput\x > 16 And MouseInput\x < 350 And MouseInput\y > 367 And MouseInput\y < 367+100-32
    If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
      MouseInput\LeftButton_wait_release = #True
      zw_bild = 13
    EndIf
    
    DisplayTransparentSprite(#SPRITE_MESSAGE_HISTORY, 0, 367)
    
  EndIf
  
EndProcedure

Procedure show_buttons()
  
  Shared zw_bild
  Protected spells.i = #True
  Protected actions.i = #True
  Protected bow.i = #True
  If PlayerHasEnchantment(*CurrentPlayer, #SPELL_ETHERALNESS)
    spells = #False
    actions = #False
    bow = #False
  EndIf  
  If *CurrentPlayer\SkillsKnown[#SKILL_NO_MAGIC]
    spells = #False
  EndIf  
  If *CurrentPlayer\SkillsKnown[#SKILL_CLUMSY]
    bow = #False
  EndIf  

  Protected x.w = 378
  Protected y.w = 373
  
  ;Draw button background first
  ClipSprite(#SPRITE_TILESET_BUTTONS_BACK, 0, 0, 256, 96)
  DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS_BACK, x-12, y-5)
  
  ; Rules Button (#PB_KEY_H)
  If DoButton(#BUTTON_HELP, x+38, y-2, #PB_Key_H, #True, "MESSAGE_0572")
    zw_bild = 1
  EndIf
  
  ; Look Button (#PB_KEY_L)
  If DoButton(#BUTTON_EXAMINE, x+78, y-2, #PB_Key_L, #True, "MESSAGE_0573")
    zw_bild = 7
  EndIf
  
  ; Sneak Button (#PB_KEY_S)
  If DoButton(#BUTTON_SNEAK, x+118, y-2, #PB_Key_S, #True, "MESSAGE_0574")
    zw_bild = 8
  EndIf
  
  ; Skill Button (#PB_KEY_K)
  If DoButton(#BUTTON_SKILLS, x+157, y-2, #PB_Key_K, actions, "MESSAGE_0575")
    zw_bild = 4
  EndIf
  
  ; Spellcompendium Button (#PB_KEY_G)
  If DoButton(#BUTTON_LIST_SPELLS, x+196, y-2, #PB_Key_G, #True, "MESSAGE_0576")
    zw_bild = 10
  EndIf
  
  ; Inventory Button (#PB_KEY_I)
  If DoButton(#BUTTON_INVENTORY, x+38, y+47, #PB_Key_I, actions, "MESSAGE_0577")
    zw_bild = 2
  EndIf
  
  ; Attributes Button (#PB_KEY_D)
  If DoButton(#BUTTON_ATTRIBUTES, x+78, y+46, #PB_Key_D, #True, "MESSAGE_0578")
    zw_bild = 6
  EndIf
  
  ; Bow Button (#PB_KEY_F)
  If DoButton(#BUTTON_BOW, x+117, y+46, #PB_Key_F, bow , "MESSAGE_0579")
    zw_bild = 9
  EndIf
  
  ; Spell Button (#PB_KEY_C)
  If DoButton(#BUTTON_SPELLS, x+157, y+46, #PB_Key_C, spells , "MESSAGE_0580")
    zw_bild = 3
  EndIf
  
  ; Options Button (#PB_KEY_escape)
  If DoButton(#BUTTON_OPTIONS, x+196, y+46, #PB_Key_Escape, #True, "MESSAGE_0581")
    zw_bild = 5
  EndIf
  
  ; Skip Button (#PB_KEY_X)
  If DoButton(#BUTTON_SKIP, x-2, y-2, #PB_Key_X, #True, "MESSAGE_0582")
    *CurrentPlayer\EndTurn = #True
    AddMessage(*CurrentPlayer, GetString("MESSAGE_0947"), #COLOR_WHITE)
  EndIf
  
  ; Automap Button (#PB_KEY_M)
  If DoButton(#BUTTON_AUTOMAP, x-2, y+47, #PB_Key_M, #True, "MESSAGE_0518")
    zw_bild = 12
  EndIf
  
  ; Old Messages
  If MouseInput\x > 16 And MouseInput\x < 350 And MouseInput\y > 367 And MouseInput\y < 367+100-32
    If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
      MouseInput\LeftButton_wait_release = #True
      zw_bild = 13
    EndIf
    
    DisplayTransparentSprite(#SPRITE_MESSAGE_HISTORY, 0, 367)
    
  EndIf
  
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 103
; FirstLine = 87
; Folding = --
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
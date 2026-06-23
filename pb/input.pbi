; ---------------------------------------------------------------------------------
; input.pbi - Contains routines for initializing and reading different input types
; such as keyboard, mouse, joystick, etc.
; ---------------------------------------------------------------------------------

Global Dim jb.w(12)
Global jax.w                            ;Joystick
Global jay.w

; ---------------------------------------------------------------------------------
;Returns #True if the keyboard button specified by Key is pressed
;If KeyRepeat is 0 then button there is no repeat - button needs to be released
;before it can be used again. Negative number means it ignores key release and triggers
;as long as the button is held down. Positive number means ms delay between each trigger.
Procedure LabyKeyPressed( Key.w, KeyRepeat.w = 0 )
  Protected KeyDown.b = #False
  Protected KeyWait.b = #False
  Static KeyRepeatTimer.i
  Static firstCall.b = #True
  If firstCall ;work around stupid PB initialisation for static variables
    firstCall = #False
    KeyRepeatTimer = ElapsedMilliseconds() + KeyRepeat * 2.5 ;initial key delay
  EndIf
  
  ;scale the given value with the value from options
  KeyRepeat = (KeyRepeat * Options\key_repeat) / 100

  If FindMapElement(KeyWaitRelease(), Str(Key))
    KeyWait = #True
  EndIf

  ;Wait for key release?
  If KeyRepeat <> #PB_Any And (KeyRepeat = 0 Or KeyRepeatTimer - ElapsedMilliseconds() > 0) And KeyWait
    ProcedureReturn #False
  EndIf
  
  ;Determine if button was pressed
  KeyDown = KeyboardPushed(Key)
  
  ;Wait for release before this button can be activated again?
  If KeyDown
    
    ;Repeat every KeyRepeat milliseconds
    If KeyRepeat > 0
      KeyWaitRelease(Str(Key)) = Key
      If KeyWait
        KeyRepeatTimer = ElapsedMilliseconds() + KeyRepeat
      Else
        KeyRepeatTimer = ElapsedMilliseconds() + KeyRepeat * 2.5 ;initial key delay is longer
      EndIf
      
      ;Key must be released first before it can be repeated
    ElseIf KeyRepeat = 0
      KeyWaitRelease(Str(Key)) = Key
    EndIf    
  EndIf
  
  ;Numpad Enter is an alias for normal Enter key
  If Key = #PB_Key_Return And Not KeyDown
    ProcedureReturn LabyKeyPressed(#PB_Key_PadEnter, KeyRepeat)
  EndIf
  
  ProcedureReturn KeyDown
EndProcedure

;---------------------------------------------------------------------------------

Procedure read_keyboard()
  Protected keyboard_changed.b = #False
  
  ;Use PureBasic Keyboard library to detemine if a key state has changed
  ExamineKeyboard()    
    
  ;Check which keys have been released
  ForEach KeyWaitRelease()
    If Not KeyboardPushed( KeyWaitRelease() )
      keyboard_changed = #True
      DeleteMapElement(KeyWaitRelease())
    EndIf
  Next
    
  ;Check if any key has been pressed or released
  If KeyboardPushed(#PB_Key_All) Or KeyboardReleased(#PB_Key_All)
    keyboard_changed = #True
  EndIf
        
  ;wait for release manually in mainloop as it works differently here
  If main_wait_release
    If (Not LabyKeyPressed(#PB_Key_Right, #PB_Any) ) And 
       (Not LabyKeyPressed(#PB_Key_Left, #PB_Any) ) And 
       (Not LabyKeyPressed(#PB_Key_Up, #PB_Any) ) And
       (Not LabyKeyPressed(#PB_Key_Down, #PB_Any) )
      main_wait_release = #False
      keyboard_changed = #True
    EndIf
  EndIf
  
  ProcedureReturn keyboard_changed
EndProcedure


;---------------------------------------------------------------------------------

Procedure read_joystick()
  Protected joystick_changed.b = #False
  Protected i.w
  
  If Options\JoystickEnabled
    ExamineJoystick(0)
    jax = JoystickAxisX(0)
    jay = JoystickAxisY(0)
    For i = 1 To 12
      jb(i) = JoystickButton(0, i)
    Next
  EndIf
  
  ProcedureReturn joystick_changed
EndProcedure

;---------------------------------------------------------------------------------
;Read mouse input
Procedure read_mouse()
  Protected mouse_changed.b = #False
  Static released.b = 0
  
  If MouseInput\Enabled
    
    
    MouseInput\x_old = MouseInput\x
    MouseInput\y_old = MouseInput\y
    MouseInput\LeftButton_old = MouseInput\LeftButton
    MouseInput\RightButton_old = MouseInput\RightButton

    If IsWindow(MainWindowID) And Options\VideoMode = #VIDEO_WINDOWED
      ; Windowed mode: window == screen size (640x480), WindowMouse coords need no scaling
      CompilerIf #PB_Compiler_OS = #PB_OS_Linux
        Static ungrab_counter.i = 0
        ungrab_counter + 1
        If ungrab_counter % 120 = 1
          ReleaseMouse(1) ; prevent SDL2 from re-capturing mouse in windowed mode
        EndIf
      CompilerEndIf
      MouseInput\x = WindowMouseX(MainWindowID)
      MouseInput\y = WindowMouseY(MainWindowID)
      If MouseInput\x = -1 Or MouseInput\y = -1 ; mouse outside window
        MouseInput\x = MouseInput\x_old
        MouseInput\y = MouseInput\y_old
      EndIf

    CompilerIf #PB_Compiler_OS = #PB_OS_Linux
    ElseIf IsWindow(MainWindowID) And Options\VideoMode = #VIDEO_FULLSCREEN
      ; Linux fullscreen uses a stretched borderless window larger than 640x480.
      ; WindowMouse gives raw window pixels; divide by scale factor to get screen coords.
      ExamineMouse()
      Static fs_ungrab.i = 0
      fs_ungrab + 1
      If fs_ungrab % 120 = 1
        ReleaseMouse(1)
      EndIf
      Define linWinW.i = WindowWidth(MainWindowID)
      Define linWinH.i = WindowHeight(MainWindowID)
      Define linRawX.i = WindowMouseX(MainWindowID)
      If linRawX >= 0 And linWinW > 0
        MouseInput\x = linRawX * 640 / linWinW
        MouseInput\y = WindowMouseY(MainWindowID) * 480 / linWinH
      Else
        MouseInput\x = MouseInput\x_old
        MouseInput\y = MouseInput\y_old
      EndIf
    CompilerEndIf

    Else
      ExamineMouse()
      MouseInput\x = MouseX()
      MouseInput\y = MouseY()
      If MouseInput\x < 1 Or MouseInput\x > 638 Or MouseInput\y < 1 Or MouseInput\y > 478 ;on border pixels
        If released = 2  ;ready to release
          ReleaseMouse(1) ;release mouse
          released = 1  ;freshly released
          LOG_VERBOSE("mouse release:"+Str(released))
        EndIf
      Else
        If released = 3 ;freshly grabbed
          released = 2 ;ready to release
          LOG_VERBOSE("mouse release:"+Str(released))
        EndIf
      EndIf
    EndIf

    ExamineMouse()
    MouseInput\z = MouseWheel()

    MouseInput\LeftButton  = MouseButton(#PB_MouseButton_Left)
    MouseInput\RightButton  = MouseButton(#PB_MouseButton_Right)
    
    ;Update some mouse states
    If (MouseInput\x_old <> MouseInput\x) Or (MouseInput\y_old <> MouseInput\y) Or
       (MouseInput\LeftButton <> MouseInput\LeftButton_old) Or
       (MouseInput\RightButton <> MouseInput\RightButton_old) Or 
       (MouseInput\z <> MouseInput\z_old)
      mouse_changed = #True
    EndIf
    
    If MouseInput\LeftButton_wait_release And Not MouseInput\LeftButton
      MouseInput\LeftButton_wait_release = #False
    EndIf
    
    If MouseInput\RightButton_wait_release And Not MouseInput\RightButton
      MouseInput\RightButton_wait_release = #False
    EndIf
  EndIf
  
  ProcedureReturn mouse_changed
  
EndProcedure

; ---------------------------------------------------------------------------------
Procedure ReadInput()
  
  Protected joystick_changed.b, keyboard_changed.b, mouse_changed.b
  Protected x.w, y.w, wx.w, wy.w, ww.w, wh.w, i.w
  
  ;Handle window events
  If IsWindow(MainWindowID)
    Repeat 
      
      Protected event.i = WindowEvent()
      Select  event
        Case #Null
          Break       ;No event
          
        Case #PB_Event_Repaint, #PB_Event_RestoreWindow
          something_changed = #True
          
        Case #PB_Event_CloseWindow
          GameState = #GAMESTATE_EXIT
          
        Case #PB_Event_ActivateWindow
          something_changed = #True
        Default
          ;Protected type.i = eventtype()
          ;If (event <> -1) Or (type <> 0)
          ;  PrintN(" event number: "+Str(event)+" type:"+Str(type) )
          ;EndIf
      EndSelect
      
    ForEver
  Else
    CompilerIf #PB_Compiler_OS = #PB_OS_Linux 
      If Options\SaveCpuCycles
        FlipBuffers() ;without that, mouse/keyboard events don't happen
        FlipBuffers() ;but because we didn't actually draw anything, we switch back to old buffer again :/
      EndIf
    CompilerEndIf
  EndIf

  ;Throttle input delay?
  If Options\SaveCpuCycles
    LabyDelay(25)     ;about 40 times per second
  EndIf
  
  joystick_changed = read_joystick()
  mouse_changed = read_mouse()
  keyboard_changed = read_keyboard()

  ;Has something changed since last update?
  If mouse_changed Or keyboard_changed Or joystick_changed Or Not Options\SaveCpuCycles
    something_changed = #True
  EndIf
  
  ProcedureReturn something_changed
EndProcedure

;---------------------------------------------------------------------------------
;Returns #True if mouse button 1 was double-clicked
Procedure doubleClick(eventclick.w = #False)
  Protected DoubleClick.b
  Static Clicks.w = -1, timer.i, time.i
  
  If Clicks = -1
    time = ElapsedMilliseconds()
    Clicks = 0
  EndIf
  
  If eventclick
    Clicks = 2
    time = ElapsedMilliseconds()+500
    ProcedureReturn #True
  EndIf

  timer = time-ElapsedMilliseconds()
  If timer <0
    timer = 0
    Clicks = 0
  EndIf
  
  If MouseInput\LeftButton
    If Clicks = 0
      Clicks + 1
      time = ElapsedMilliseconds()+500
    ElseIf MouseInput\LeftButton_old = 0
      Clicks + 1
      If KeyboardPushed(#PB_Key_LeftShift) Or KeyboardPushed(#PB_Key_RightShift) Or KeyboardPushed(#PB_Key_LeftControl) Or KeyboardPushed(#PB_Key_RightControl)
        Clicks + 1 ;emulate double click if shift or ctrl is pressed (workaround for linux windowed)
      EndIf
    EndIf
  EndIf
  
  If Clicks > 1
    Clicks = 0
    DoubleClick = #True
    time = ElapsedMilliseconds()
    something_changed = #True
  Else
    DoubleClick = #False
  EndIf
  ;MouseInput\LeftButton_old=MouseInput\LeftButton
  
  ProcedureReturn DoubleClick
  
EndProcedure


;---------------------------------------------------------------------------------
Procedure.s KeyboardReadKey(AllowSpace.b)
  Protected i.w, KeyDown.w, ShiftKey.b = #False
  
  ;Check any of the number keys
  For i = 0 To 9
    If LabyKeyPressed(numkey(i), 200)
      KeyDown = numkey(i)
      Break
    EndIf
  Next i
  
  ;Check letters (QWERTY keyboard has Q to M through the entire alphabet)
  CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    For i = #PB_Key_Q To #PB_Key_M
      If LabyKeyPressed(i, 200)
        KeyDown = i
        Break
      EndIf
    Next i
  CompilerElse
    For i = #PB_Key_A To #PB_Key_Z
      If LabyKeyPressed(i, 200)
        KeyDown = i
        Break
      EndIf
    Next i
  CompilerEndIf
  
  
  ;Check Space and Add
  If LabyKeyPressed(#PB_Key_Space, 150)
    KeyDown = #PB_Key_Space
  EndIf
  If LabyKeyPressed(#PB_Key_Add, 150)
    KeyDown = #PB_Key_Add
  EndIf
  
  
  ;Check if any of the shift keys are down
  If KeyboardPushed(#PB_Key_LeftShift) Or KeyboardPushed(#PB_Key_RightShift) Or KeyboardPushed(#PB_Key_LeftControl) Or KeyboardPushed(#PB_Key_RightControl)
  ;If LabyKeyPressed(#PB_Key_LeftShift,#PB_Any) Or LabyKeyPressed(#PB_Key_RightShift,#PB_Any) Or LabyKeyPressed(#PB_Key_LeftControl,#PB_Any) Or LabyKeyPressed(#PB_Key_RightControl,#PB_Any)
  ;If LabyKeyPressed(#PB_Key_LeftShift) Or LabyKeyPressed(#PB_Key_RightShift)
    ShiftKey = #True
  EndIf
  
  ;No key found?
  If Not KeyDown
    ProcedureReturn ""
  EndIf
  
  ;Translate from key to character
  Select KeyDown
      
      ;It is a number key
    Case #PB_Key_0 : ProcedureReturn "0"
    Case #PB_Key_1 : 
      If ShiftKey
        ProcedureReturn "!"
      Else
        ProcedureReturn "1"
      EndIf
    Case #PB_Key_2 : ProcedureReturn "2"
    Case #PB_Key_3 : ProcedureReturn "3"
    Case #PB_Key_4 : ProcedureReturn "4"
    Case #PB_Key_5 : ProcedureReturn "5"
    Case #PB_Key_6 : ProcedureReturn "6"
    Case #PB_Key_7 : ProcedureReturn "7"
    Case #PB_Key_8 : ProcedureReturn "8"
    Case #PB_Key_9 : ProcedureReturn "9"
      
      ;Special case, we allow question mark and plus as well
    Case #PB_Key_Add
      If ShiftKey
        ProcedureReturn "?"
      Else
        ProcedureReturn "+"
      EndIf
      
      ;Space key
    Case #PB_Key_Space
      If AllowSpace
        ProcedureReturn " "
      Else
        ProcedureReturn "_"
      EndIf
      
      ;It is a letter key
    Default
      Protected Letter$
      
      Select KeyDown
        Case #PB_Key_A : Letter$ = "a"
        Case #PB_Key_B : Letter$ = "b"
        Case #PB_Key_C : Letter$ = "c"
        Case #PB_Key_D : Letter$ = "d"
        Case #PB_Key_E : Letter$ = "e"
        Case #PB_Key_F : Letter$ = "f"
        Case #PB_Key_G : Letter$ = "g"
        Case #PB_Key_H : Letter$ = "h"
        Case #PB_Key_I : Letter$ = "i"
        Case #PB_Key_J : Letter$ = "j"
        Case #PB_Key_K : Letter$ = "k"
        Case #PB_Key_L : Letter$ = "l"
        Case #PB_Key_M : Letter$ = "m"
        Case #PB_Key_N : Letter$ = "n"
        Case #PB_Key_O : Letter$ = "o"
        Case #PB_Key_P : Letter$ = "p"
        Case #PB_Key_Q : Letter$ = "q"
        Case #PB_Key_R : Letter$ = "r"
        Case #PB_Key_S : Letter$ = "s"
        Case #PB_Key_T : Letter$ = "t"
        Case #PB_Key_U : Letter$ = "u"
        Case #PB_Key_V : Letter$ = "v"
        Case #PB_Key_W : Letter$ = "w"
        Case #PB_Key_X : Letter$ = "x"
        Case #PB_Key_Y : Letter$ = "y"
        Case #PB_Key_Z : Letter$ = "z"
        Default        : ProcedureReturn ""
      EndSelect
      
      If ShiftKey
        Letter$ = UCase(Letter$)
      EndIf
      
      ProcedureReturn Letter$
      
  EndSelect
  
  ;Nothing has been pressed
  ProcedureReturn ""
  
EndProcedure

;---------------------------------------------------------------------------------
Procedure.s keyboard_string(Text$, allow_space.b = #False)
  Protected Letter$
  
  ;Backspace or Delete removes 1 letter
  If LabyKeyPressed(#PB_Key_Back, 75) Or LabyKeyPressed(#PB_Key_Delete, 75)
    Text$ = Left(Text$, Len(Text$)-1)
  EndIf
  
  ;Read the next letter
  Letter$ = KeyboardReadKey(allow_space)
  
  ;Do we allow spaces?
  If Not allow_space And Letter$ = " "
    Letter$ = "_"
  EndIf
  
  ;Add the new letter to the string
  If Letter$ <> ""
    Text$ + Letter$
  EndIf
  
  ProcedureReturn Text$
  
EndProcedure


Procedure.s DoInputField(x.i, y.i, Input.s, Width.i, Enabled.b, Multiline.a = 1)
  
  Protected Cursor$ = "", i.w
  Static BlinkingCursor.i
  
  ;Are we typing now?
  If Enabled
    
    ;Read new input value
    Input = keyboard_string(Input, #True)
    If Len(Input) > 25*Multiline
      Input = Mid(Input, 1, 25*Multiline)
    EndIf
    
    ;Do cursor
    Cursor$ = "|"
  EndIf
  
  ;Background box
  ClipSprite(#SPRITE_EDIT, 0, 0, Width, 15)
  For i = 1 To Multiline
    DisplayTransparentSprite(#SPRITE_EDIT, x, y+ 15*(i-1))
  Next i
  
  ;Write current text
  MyDrawText(x, y-1, Input+Cursor$, RGB(255,255,255), Width)
  
  ProcedureReturn Input
  
EndProcedure


Procedure.s KeyToString(KeyCode.w)
  Select KeyCode
    Case #PB_Key_A : ProcedureReturn "A"
    Case #PB_Key_B : ProcedureReturn "B"
    Case #PB_Key_C : ProcedureReturn "C"
    Case #PB_Key_D : ProcedureReturn "D"
    Case #PB_Key_E : ProcedureReturn "E"
    Case #PB_Key_F : ProcedureReturn "F"
    Case #PB_Key_G : ProcedureReturn "G"
    Case #PB_Key_H : ProcedureReturn "H"
    Case #PB_Key_I : ProcedureReturn "I"
    Case #PB_Key_J : ProcedureReturn "J"
    Case #PB_Key_K : ProcedureReturn "K"
    Case #PB_Key_L : ProcedureReturn "L"
    Case #PB_Key_M : ProcedureReturn "M"
    Case #PB_Key_N : ProcedureReturn "N"
    Case #PB_Key_O : ProcedureReturn "O"
    Case #PB_Key_P : ProcedureReturn "P"
    Case #PB_Key_Q : ProcedureReturn "Q"
    Case #PB_Key_R : ProcedureReturn "R"
    Case #PB_Key_S : ProcedureReturn "S"
    Case #PB_Key_T : ProcedureReturn "T"
    Case #PB_Key_U : ProcedureReturn "U"
    Case #PB_Key_V : ProcedureReturn "V"
    Case #PB_Key_W : ProcedureReturn "W"
    Case #PB_Key_X : ProcedureReturn "X"
    Case #PB_Key_Y : ProcedureReturn "Y"
    Case #PB_Key_Z : ProcedureReturn "Z"
    Case #PB_Key_0 : ProcedureReturn "0"
    Case #PB_Key_1 : ProcedureReturn "1"
    Case #PB_Key_2 : ProcedureReturn "2"
    Case #PB_Key_3 : ProcedureReturn "3"
    Case #PB_Key_4 : ProcedureReturn "4"
    Case #PB_Key_5 : ProcedureReturn "5"
    Case #PB_Key_6 : ProcedureReturn "6"
    Case #PB_Key_7 : ProcedureReturn "7"
    Case #PB_Key_8 : ProcedureReturn "8"
    Case #PB_Key_9 : ProcedureReturn "9"
    Case #PB_Key_F1 : ProcedureReturn "F1"
    Case #PB_Key_F2 : ProcedureReturn "F2"
    Case #PB_Key_F3 : ProcedureReturn "F3"
    Case #PB_Key_F4 : ProcedureReturn "F4"
    Case #PB_Key_F5 : ProcedureReturn "F5"
    Case #PB_Key_F6 : ProcedureReturn "F6"
    Case #PB_Key_F7 : ProcedureReturn "F7"
    Case #PB_Key_F8 : ProcedureReturn "F8"
    Case #PB_Key_F9 : ProcedureReturn "F9"
    Case #PB_Key_F10 : ProcedureReturn "F10"
    Case #PB_Key_F11 : ProcedureReturn "F11"
    Case #PB_Key_F12 : ProcedureReturn "F12"
    Case #PB_Key_Pad0 : ProcedureReturn "Pad0"
    Case #PB_Key_Pad1 : ProcedureReturn "Pad1"
    Case #PB_Key_Pad2 : ProcedureReturn "Pad2"
    Case #PB_Key_Pad3 : ProcedureReturn "Pad3"
    Case #PB_Key_Pad4 : ProcedureReturn "Pad4"
    Case #PB_Key_Pad5 : ProcedureReturn "Pad5"
    Case #PB_Key_Pad6 : ProcedureReturn "Pad6"
    Case #PB_Key_Pad7 : ProcedureReturn "Pad7"
    Case #PB_Key_Pad8 : ProcedureReturn "Pad8"
    Case #PB_Key_Pad9 : ProcedureReturn "Pad9"
    Case #PB_Key_Add : ProcedureReturn "Add"
    Case #PB_Key_All : ProcedureReturn "All"
    Case #PB_Key_Apostrophe : ProcedureReturn "Apostrophe"
    Case #PB_Key_Back : ProcedureReturn "Back"
    Case #PB_Key_BackSlash : ProcedureReturn "BackSlash"
    Case #PB_Key_Capital : ProcedureReturn "Capital"
    Case #PB_Key_Comma : ProcedureReturn "Comma"
    Case #PB_Key_Decimal : ProcedureReturn "Decimal"
    Case #PB_Key_Delete : ProcedureReturn "Delete"
    Case #PB_Key_Divide : ProcedureReturn "Divide"
    Case #PB_Key_Down : ProcedureReturn "Down"
    Case #PB_Key_End : ProcedureReturn "End"
    Case #PB_Key_Equals : ProcedureReturn "Equals"
    Case #PB_Key_Escape : ProcedureReturn "Escape"
    Case #PB_Key_Grave : ProcedureReturn "Grave"
    Case #PB_Key_Home : ProcedureReturn "Home"
    Case #PB_Key_Insert : ProcedureReturn "Insert"
    Case #PB_Key_Left : ProcedureReturn "Left"
    Case #PB_Key_LeftAlt : ProcedureReturn "LeftAlt"
    Case #PB_Key_LeftBracket : ProcedureReturn "LeftBracket"
    Case #PB_Key_LeftControl : ProcedureReturn "LeftControl"
    Case #PB_Key_LeftShift : ProcedureReturn "LeftShift"
    Case #PB_Key_Minus : ProcedureReturn "Minus"
    Case #PB_Key_Multiply : ProcedureReturn "Multiply"
    Case #PB_Key_NumLock : ProcedureReturn "NumLock"
    Case #PB_Key_PadComma : ProcedureReturn "PadComma"
    Case #PB_Key_PadEnter : ProcedureReturn "PadEnter"
    Case #PB_Key_PageDown : ProcedureReturn "PageDown"
    Case #PB_Key_PageUp : ProcedureReturn "PageUp"
    Case #PB_Key_Pause : ProcedureReturn "Pause"
    Case #PB_Key_Period : ProcedureReturn "Period"
    Case #PB_Key_Return : ProcedureReturn "Return"
    Case #PB_Key_Right : ProcedureReturn "Right"
    Case #PB_Key_RightAlt : ProcedureReturn "RightAlt"
    Case #PB_Key_RightBracket : ProcedureReturn "RightBracket"
    Case #PB_Key_RightControl : ProcedureReturn "RightControl"
    Case #PB_Key_RightShift : ProcedureReturn "RightShift"
    Case #PB_Key_Scroll : ProcedureReturn "Scroll"
    Case #PB_Key_SemiColon : ProcedureReturn "SemiColon"
    Case #PB_Key_Slash : ProcedureReturn "Slash"
    Case #PB_Key_Space : ProcedureReturn "Space"
    Case #PB_Key_Subtract : ProcedureReturn "Subtract"
    Case #PB_Key_Tab : ProcedureReturn "Tab"
    Default : ProcedureReturn "chr("+Str(KeyCode)+")"
  EndSelect
EndProcedure

Procedure.w StringToKey(KeyString$)
  
  Select LCase(KeyString$)
    Case "0" : ProcedureReturn #PB_Key_0
    Case "1" : ProcedureReturn #PB_Key_1
    Case "2" : ProcedureReturn #PB_Key_2
    Case "3" : ProcedureReturn #PB_Key_3
    Case "4" : ProcedureReturn #PB_Key_4
    Case "5" : ProcedureReturn #PB_Key_5
    Case "6" : ProcedureReturn #PB_Key_6
    Case "7" : ProcedureReturn #PB_Key_7
    Case "8" : ProcedureReturn #PB_Key_8
    Case "9" : ProcedureReturn #PB_Key_9
    Case "a" : ProcedureReturn #PB_Key_A
    Case "add" : ProcedureReturn #PB_Key_Add
    Case "all" : ProcedureReturn #PB_Key_All
    Case "apostrophe" : ProcedureReturn #PB_Key_Apostrophe
    Case "b" : ProcedureReturn #PB_Key_B
    Case "back" : ProcedureReturn #PB_Key_Back
    Case "backslash" : ProcedureReturn #PB_Key_BackSlash
    Case "c" : ProcedureReturn #PB_Key_C
    Case "capital" : ProcedureReturn #PB_Key_Capital
    Case "comma" : ProcedureReturn #PB_Key_Comma
    Case "d" : ProcedureReturn #PB_Key_D
    Case "decimal" : ProcedureReturn #PB_Key_Decimal
    Case "delete" : ProcedureReturn #PB_Key_Delete
    Case "divide" : ProcedureReturn #PB_Key_Divide
    Case "down" : ProcedureReturn #PB_Key_Down
    Case "e" : ProcedureReturn #PB_Key_E
    Case "end" : ProcedureReturn #PB_Key_End
    Case "equals" : ProcedureReturn #PB_Key_Equals
    Case "escape" : ProcedureReturn #PB_Key_Escape
    Case "f" : ProcedureReturn #PB_Key_F
    Case "f1" : ProcedureReturn #PB_Key_F1
    Case "f10" : ProcedureReturn #PB_Key_F10
    Case "f11" : ProcedureReturn #PB_Key_F11
    Case "f12" : ProcedureReturn #PB_Key_F12
    Case "f2" : ProcedureReturn #PB_Key_F2
    Case "f3" : ProcedureReturn #PB_Key_F3
    Case "f4" : ProcedureReturn #PB_Key_F4
    Case "f5" : ProcedureReturn #PB_Key_F5
    Case "f6" : ProcedureReturn #PB_Key_F6
    Case "f7" : ProcedureReturn #PB_Key_F7
    Case "f8" : ProcedureReturn #PB_Key_F8
    Case "f9" : ProcedureReturn #PB_Key_F9
    Case "g" : ProcedureReturn #PB_Key_G
    Case "grave" : ProcedureReturn #PB_Key_Grave
    Case "h" : ProcedureReturn #PB_Key_H
    Case "home" : ProcedureReturn #PB_Key_Home
    Case "i" : ProcedureReturn #PB_Key_I
    Case "insert" : ProcedureReturn #PB_Key_Insert
    Case "j" : ProcedureReturn #PB_Key_J
    Case "k" : ProcedureReturn #PB_Key_K
    Case "l" : ProcedureReturn #PB_Key_L
    Case "left" : ProcedureReturn #PB_Key_Left
    Case "leftalt" : ProcedureReturn #PB_Key_LeftAlt
    Case "leftbracket" : ProcedureReturn #PB_Key_LeftBracket
    Case "leftcontrol" : ProcedureReturn #PB_Key_LeftControl
    Case "leftshift" : ProcedureReturn #PB_Key_LeftShift
    Case "m" : ProcedureReturn #PB_Key_M
    Case "minus" : ProcedureReturn #PB_Key_Minus
    Case "multiply" : ProcedureReturn #PB_Key_Multiply
    Case "n" : ProcedureReturn #PB_Key_N
    Case "numlock" : ProcedureReturn #PB_Key_NumLock
    Case "o" : ProcedureReturn #PB_Key_O
    Case "p" : ProcedureReturn #PB_Key_P
    Case "pad0" : ProcedureReturn #PB_Key_Pad0
    Case "pad1" : ProcedureReturn #PB_Key_Pad1
    Case "pad2" : ProcedureReturn #PB_Key_Pad2
    Case "pad3" : ProcedureReturn #PB_Key_Pad3
    Case "pad4" : ProcedureReturn #PB_Key_Pad4
    Case "pad5" : ProcedureReturn #PB_Key_Pad5
    Case "pad6" : ProcedureReturn #PB_Key_Pad6
    Case "pad7" : ProcedureReturn #PB_Key_Pad7
    Case "pad8" : ProcedureReturn #PB_Key_Pad8
    Case "pad9" : ProcedureReturn #PB_Key_Pad9
    Case "padcomma" : ProcedureReturn #PB_Key_PadComma
    Case "padenter" : ProcedureReturn #PB_Key_PadEnter
    Case "pagedown" : ProcedureReturn #PB_Key_PageDown
    Case "pageup" : ProcedureReturn #PB_Key_PageUp
    Case "pause" : ProcedureReturn #PB_Key_Pause
    Case "period" : ProcedureReturn #PB_Key_Period
    Case "q" : ProcedureReturn #PB_Key_Q
    Case "r" : ProcedureReturn #PB_Key_R
    Case "return" : ProcedureReturn #PB_Key_Return
    Case "right" : ProcedureReturn #PB_Key_Right
    Case "rightalt" : ProcedureReturn #PB_Key_RightAlt
    Case "rightbracket" : ProcedureReturn #PB_Key_RightBracket
    Case "rightcontrol" : ProcedureReturn #PB_Key_RightControl
    Case "rightshift" : ProcedureReturn #PB_Key_RightShift
    Case "s" : ProcedureReturn #PB_Key_S
    Case "scroll" : ProcedureReturn #PB_Key_Scroll
    Case "semicolon" : ProcedureReturn #PB_Key_SemiColon
    Case "slash" : ProcedureReturn #PB_Key_Slash
    Case "space" : ProcedureReturn #PB_Key_Space
    Case "subtract" : ProcedureReturn #PB_Key_Subtract
    Case "t" : ProcedureReturn #PB_Key_T
    Case "tab" : ProcedureReturn #PB_Key_Tab
    Case "u" : ProcedureReturn #PB_Key_U
    Case "up" : ProcedureReturn #PB_Key_Up
    Case "v" : ProcedureReturn #PB_Key_V
    Case "w" : ProcedureReturn #PB_Key_W
    Case "x" : ProcedureReturn #PB_Key_X
    Case "y" : ProcedureReturn #PB_Key_Y
    Case "z" : ProcedureReturn #PB_Key_Z
    Default : ProcedureReturn -1
  EndSelect
  
EndProcedure

; ---------------------------------------------------------------------------------
Procedure InitializeInput()
  LOG_INFO("Initializing input...")
      
  ;Initialize the keyboard
  InitKeyboard()
  KeyboardMode(#PB_Keyboard_International)    ;This is required so that keyboards work properly on linux (arrows are dead else)
                                              ;does also fuck-up F11,F12 and some other keys :(                                        
  ;Initialize the mouse
  If InitMouse()
    MouseInput\Enabled = #True
    MouseLocate(320, 240)
    CompilerIf #PB_Compiler_OS = #PB_OS_Linux
      If IsWindow(MainWindowID)
        ReleaseMouse(1) ; SDL may implicitly grab mouse; release it for windowed mode
      EndIf
    CompilerEndIf
  Else
    MouseInput\Enabled = #False
    LOG_WARNING("Unable to initialize mouse input device")
  EndIf
  
  ;Initializing joystick
  If Options\JoystickEnabled
    If Not InitJoystick()
      LOG_WARNING("Unable to initialize joystick input device")
    EndIf
  EndIf
  
  ;Do first Input read so all states are properly set
  ReadInput() 
  
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 596
; FirstLine = 583
; Folding = ---
; EnableXP
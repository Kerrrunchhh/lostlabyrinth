; Options
; -------------------------------------------------------------------------------

Procedure new_settings()
  Shared klicking, knopf5
  
  With Options
    \language$ = "english"
    language = 0
    Protected i.i
    For i = 0 To ArraySize( Translations() )
      If Translations(i)\ID$ = "english"
        language = i ; found position of english
        Break
      EndIf
    Next i
    \delay_animation = 200
    \delay_animation2 = 20
    \MinFrameTime = #MinFrameTime
    \key_repeat = 90
    \JoystickEnabled = #False
    \VideoMode = #VIDEO_WINDOWED
    \SoundVolume = 100
    \MusicVolume = 42
    klicking = #True
    \auto_toggle = #False
    knopf5 = #False
    \GraphicalLifeMana = #True
    \stepcounter = 5
    \stepred = 2
    \VersionCheck = #True
    \HideChecksumWarning = #False
    \UploadErrorReport = #True
    \display_book = #True
    \SaveCpuCycles = #False
    \MulticoreEnabled = #False
    \show_tutorials = #True
    \load_modded_maps = #True
    \FlashScreenOnDamage = 0
    \LoggerLevel = #LOGGING_LEVEL_INFO
    \quicksave_slots$ = ".........."
    \HighQuality = #PB_Sprite_BilinearFiltering
    \HungerScale = 100
    \ThirstScale = 100
    \MonsterHpScale = 100
    \MonsterResistenceScale = 100
    \MonsterDamageScale = 100
    \MonsterAttackScale = 100
    \MonsterDodgeScale = 100
    \TrapDamageScale = 100
    \AmbushRateScale = 100
    \GoldGainScale = 100
  EndWith

EndProcedure

; -------------------------------------------------------------------------------

Procedure save_settings()
  
  Shared klicking, knopf5
  
  If CreatePreferences(LABY_ENVIRONMENT_PATH$ + "/settings.txt")
    PreferenceComment("Lost Labyrinth Settings File")
    ;PreferenceComment("This in only a prototype!!!")
    ;PreferenceComment("After saving in the game the actual settings file will be here:")
    ;PreferenceComment("Users Homedirectory + '/.lostlaby/settings.txt'")
    PreferenceComment("")
    
    WritePreferenceString("ApplicationName", "Lost Labyrinth")
    WritePreferenceString("settings_version", #SETTINGS_VERSION)
    
    PreferenceComment("")
    PreferenceComment("language: english, german, spanish, norwegian, russian")
    PreferenceComment("          hungarian, polish, french, chinese, japanese")
    WritePreferenceString("language", Translations(language)\ID$)
    
    PreferenceComment("")
    PreferenceComment("Options\delay_animation: One time animation (ms)")
    WritePreferenceLong("Options\delay_animation", Options\delay_animation)
    
    PreferenceComment("")
    PreferenceComment("Options\delay_animation2: Animation from Fx (ms)")
    WritePreferenceLong("Options\delay_animation2", Options\delay_animation2)
    
    PreferenceComment("")
    PreferenceComment("Options\MinFrameTime: workaround for Linux animation lag")
    WritePreferenceLong("Options\MinFrameTime", Options\MinFrameTime)
    
    PreferenceComment("")
    PreferenceComment("key_repeat: in milliseconds")
    WritePreferenceLong("key_repeat", Options\key_repeat)
    
    PreferenceComment("")
    PreferenceComment("joystick: 1=yes, 0=no")
    WritePreferenceLong("joystick", Options\JoystickEnabled)
    
    PreferenceComment("")
    PreferenceComment("video mode: 2=widescreen 1=fullscreen, 0=windowed")
    WritePreferenceLong("video", Options\VideoMode)
    
    PreferenceComment("")
    PreferenceComment("LabyPlaySound: 100=max.volume, 0=off")
    WritePreferenceLong("LabyPlaySound", Options\SoundVolume)
    
    PreferenceComment("")
    PreferenceComment("music: 100=max.volume, 0=off")
    WritePreferenceLong("music", Options\MusicVolume)
    
    PreferenceComment("")
    PreferenceComment("klicking: 1=yes, 0=no")
    WritePreferenceLong("klicking", klicking)
    
    PreferenceComment("")
    PreferenceComment("auto-toggle: 1=yes, 0=no")
    WritePreferenceLong("auto-toggle", Options\auto_toggle)
    
    PreferenceComment("")
    PreferenceComment("button5: 1=yes, 0=no")
    WritePreferenceLong("button5", knopf5)
    
    PreferenceComment("")
    PreferenceComment("jars: 1=yes, 0=no")
    WritePreferenceLong("jars", Options\GraphicalLifeMana)
    
    PreferenceComment("")
    PreferenceComment("stepcounter: show extra stepcounter below this number")
    WritePreferenceLong("stepcounter", Options\stepcounter)
    
    PreferenceComment("")
    PreferenceComment("stepred: show extra stepcounter in red below this number")
    WritePreferenceLong("stepred", Options\stepred)
    
    PreferenceComment("")
    PreferenceComment("new version check: 1=yes, 0=no")
    WritePreferenceLong("versioncheck", Options\VersionCheck)
    
    PreferenceComment("")
    PreferenceComment("hide warning if monster checksum has failed: 1=yes, 0=no")
    WritePreferenceLong("hide_checksum_warning", Options\HideChecksumWarning)
    
    PreferenceComment("")
    PreferenceComment("upload error reports to improve bugfixing: 1=yes, 0=no")
    WritePreferenceLong("upload_error_report", Options\UploadErrorReport)
    
    PreferenceComment("")
    PreferenceComment("display book: 1=yes, 0=no")
    WritePreferenceLong("display_book", Options\display_book)
    
    PreferenceComment("")
    PreferenceComment("save CPU cycles: 1=minimze CPU usage, 0=maximize performance")
    WritePreferenceLong ("save_cpu_cycles", Options\SaveCpuCycles)
    
    PreferenceComment("")
    PreferenceComment("show tutorials: 1=yes, 0=no")
    WritePreferenceLong("show_tutorials", Options\show_tutorials)
    
    PreferenceComment("")
    PreferenceComment("load modded maps: 1=yes, 0=no")
    WritePreferenceLong("load_modded_maps", Options\load_modded_maps)
    
    PreferenceComment("")
    PreferenceComment("screen blinks red when injured: 2=never 1=when heavily injured, 0=always (default)")
    WritePreferenceLong("flash_screen_on_injury", Options\FlashScreenOnDamage)
    
    CompilerIf #PB_Compiler_Thread
      PreferenceComment("")
      PreferenceComment("enable multicore optimization (experimental): 1=yes, 0=no")
      WritePreferenceLong("multicore_optimization", Options\MulticoreEnabled)
    CompilerEndIf

    PreferenceComment("")
    PreferenceComment("logger level: 5=verbose 4=debug 3=info 2=warning 1=errors, 0=disabled")
    WritePreferenceInteger("logging_level", Options\LoggerLevel)
    
    PreferenceComment("")
    PreferenceComment("quicksave slots: q=selected  .=not selected")
    WritePreferenceString("quicksave_slots", Options\quicksave_slots$)
    
    PreferenceComment("")
    PreferenceComment("graphics filtering: 0=no filtering  1=bilinear filtering")
    WritePreferenceInteger("graphics_quality", Options\HighQuality)

    PreferenceComment("")
    PreferenceComment("Hunger grow rate in %. Values below 100 disable highscore upload.")
    WritePreferenceInteger("hunger_scale", Options\HungerScale)
    
    PreferenceComment("")
    PreferenceComment("Thirst grow rate in %. Values below 100 disable highscore upload.")
    WritePreferenceInteger("thirst_scale", Options\ThirstScale)
    
    PreferenceComment("")
    PreferenceComment("Effective Monster HP scaling in%. Values below 100 disable highscore upload.")
    WritePreferenceInteger("MonsterHp_scale", Options\MonsterHpScale)
    
    PreferenceComment("")
    PreferenceComment("Effective Monster resistence scaling in %. Values below 100 disable highscore upload.")
    WritePreferenceInteger("MonsterResistence_scale", Options\MonsterResistenceScale)
    
    PreferenceComment("")
    PreferenceComment("Effective Monster damage scaling in%. Values below 100 disable highscore upload.")
    WritePreferenceInteger("MonsterDamage_scale", Options\MonsterDamageScale)
    
    PreferenceComment("")
    PreferenceComment("Effective Monster attack scaling in%. Values below 100 disable highscore upload.")
    WritePreferenceInteger("MonsterAttack_scale", Options\MonsterAttackScale)
    
    PreferenceComment("")
    PreferenceComment("Effective Monster dodge scaling in%. Values below 100 disable highscore upload.")
    WritePreferenceInteger("MonsterDodge_scale", Options\MonsterDodgeScale)
    
    PreferenceComment("")
    PreferenceComment("Trap damage scaling in%. Values below 100 disable highscore upload.")
    WritePreferenceInteger("TrapDamage_scale", Options\TrapDamageScale)
    
    PreferenceComment("")
    PreferenceComment("Ambush rate scaling in%. Values below 100 disable highscore upload.")
    WritePreferenceInteger("AmbushRate_scale", Options\AmbushRateScale)
    
    PreferenceComment("")
    PreferenceComment("Gold tile amount scaling in%. Values above 100 disable highscore upload.")
    WritePreferenceInteger("GoldGain_scale", Options\GoldGainScale)
    
    ClosePreferences()
    ProcedureReturn #True
  Else
    ProcedureReturn #False
  EndIf
  
EndProcedure

; -------------------------------------------------------------------------------

Procedure load_settings()
  Shared klicking, knopf5
  Protected settings_version.s
  
  LOG_INFO("Loading settings...")
  
  If Not OpenPreferences(LABY_ENVIRONMENT_PATH$ + "/settings.txt")
    LOG_WARNING("could not open settings : "+LABY_ENVIRONMENT_PATH$ + "/settings.txt")
    If OpenPreferences("./settings.txt")
      LOG_INFO("using local default template: ./settings.txt")
    Else
      LOG_WARNING("could not open settings : ./settings.txt")
    EndIf
  EndIf
  settings_version  = ReadPreferenceString("settings_version", "1.00")
  
  If settings_version <> #SETTINGS_VERSION
    new_settings() ;set default values
    save_settings();save those
  Else
    
    Options\language$  = ReadPreferenceString("language","english")
    language = -1
    Protected i.i
    For i = 0 To ArraySize( Translations() )
      If language = -1 And Translations(i)\ID$ = "english"
        language = i ;default to english in case no match is found
      EndIf
      If Translations(i)\ID$ = Options\language$
        language = i
        Break
      EndIf
    Next i
    If language = -1
      language = 0
    EndIf
    
    With Options
      \delay_animation       = ReadPreferenceLong("Options\delay_animation", 200)
      \delay_animation = Limit(Options\delay_animation,#GAMESPEED_WAIT_VERY_FAST,#GAMESPEED_WAIT_VERY_SLOW)
      \delay_animation2      = ReadPreferenceLong("Options\delay_animation2", 20)
      \delay_animation2 = Limit(Options\delay_animation2,#GAMESPEED_ANIMATION_VERY_FAST,#GAMESPEED_ANIMATION_VERY_SLOW)
      \MinFrameTime          = ReadPreferenceLong("Options\MinFrameTime", #MinFrameTime)
      \key_repeat            = ReadPreferenceLong("key_repeat", 90)
      \key_repeat = Limit(Options\key_repeat,10,300)
      \JoystickEnabled       = ReadPreferenceLong("joystick", #False)
      \VideoMode             = ReadPreferenceLong("video", #VIDEO_WINDOWED)
      \SoundVolume           = ReadPreferenceLong("LabyPlaySound", 100)
      \MusicVolume           = ReadPreferenceLong("music", 35)
      ;LOG_INFO("music vol.: "+Str(Options\MusicVolume))
      klicking                      = ReadPreferenceLong("klicking", #True)
      \auto_toggle           = ReadPreferenceLong("auto-toggle", #False)
      knopf5                        = ReadPreferenceLong("button5", #False)
      \GraphicalLifeMana     = ReadPreferenceLong("jars", #True)
      \stepcounter           = ReadPreferenceLong("stepcounter", 0)
      \stepred               = ReadPreferenceLong("stepred", 2)
      \VersionCheck          = ReadPreferenceLong("versioncheck", #True)
      \HideChecksumWarning   = ReadPreferenceLong("hide_checksum_warning", #False)
      \UploadErrorReport     = ReadPreferenceLong("upload_error_report", #True)
      \display_book          = ReadPreferenceLong("display_book", #True)
      \SaveCpuCycles         = ReadPreferenceLong("save_cpu_cycles", #True)
      \MulticoreEnabled      = ReadPreferenceLong("multicore_optimization", #False)
      \show_tutorials        = ReadPreferenceLong("show_tutorials", #True)
      \load_modded_maps      = ReadPreferenceLong("load_modded_maps", #True)
      \FlashScreenOnDamage   = ReadPreferenceLong("flash_screen_on_injury", 0)
      \LoggerLevel           = ReadPreferenceLong("logging_level", #LOGGING_LEVEL_INFO)
      \quicksave_slots$      = ReadPreferenceString("quicksave_slots","..........")
      \HighQuality           = ReadPreferenceLong("graphics_quality", #PB_Sprite_BilinearFiltering)
      \HungerScale = ReadPreferenceInteger("hunger_scale", 100)
      If \HungerScale < 100: file_integrity = #False: EndIf
      \ThirstScale = ReadPreferenceInteger("thirst_scale", 100)
      If \ThirstScale < 100: file_integrity = #False: EndIf
      \MonsterHpScale = ReadPreferenceInteger("MonsterHp_scale", 100)
      If \MonsterHpScale < 100: file_integrity = #False: EndIf
      \MonsterResistenceScale = ReadPreferenceInteger("MonsterResistence_scale", 100)
      If \MonsterResistenceScale < 100: file_integrity = #False: EndIf
      \MonsterDamageScale = ReadPreferenceInteger("MonsterDamage_scale", 100)
      If \MonsterDamageScale < 100: file_integrity = #False: EndIf
      \MonsterAttackScale = ReadPreferenceInteger("MonsterAttack_scale", 100)
      If \MonsterAttackScale < 100: file_integrity = #False: EndIf
      \MonsterDodgeScale = ReadPreferenceInteger("MonsterDodge_scale", 100)
      If \MonsterDodgeScale < 100: file_integrity = #False: EndIf
      \TrapDamageScale = ReadPreferenceInteger("TrapDamage_scale", 100)
      If \TrapDamageScale < 100: file_integrity = #False: EndIf
      \AmbushRateScale = ReadPreferenceInteger("AmbushRate_scale", 100)
      If \AmbushRateScale < 100: file_integrity = #False: EndIf
      \GoldGainScale = ReadPreferenceInteger("GoldGain_scale", 100)
      If \GoldGainScale > 100: file_integrity = #False: EndIf
      If \GoldGainScale < 1: \GoldGainScale = 1: EndIf

    EndWith
  EndIf
  ClosePreferences()
  
  ;limit loglevel for non-developers else they get secret information from it
  CompilerIf Not #DEBUG_SWITCH_DEVELOPER_MODE
    If Options\LoggerLevel > #LOGGING_LEVEL_INFO
      Options\LoggerLevel = #LOGGING_LEVEL_INFO
    EndIf
  CompilerEndIf
  
  ;Override default logging settings
  LoggerSettings\LogLevel = Options\LoggerLevel
  
  ;Safe guard for multithreading
  CompilerIf #PB_Compiler_Thread = #False
    If Options\MulticoreEnabled
      LOG_WARNING("Multicore optimization is not supported by this version of Lost Labyrinth... (Option has been disabled)")
      Options\MulticoreEnabled = #False
    EndIf
  CompilerEndIf
  
EndProcedure

#OPTION_BUTTON_HEIGHT = 50
#OPTION_BUTTON_WIDTH = 250

Enumeration
  #OPTION_MODE_GENERAL
  #OPTION_MODE_GAMEPLAY
  #OPTION_MODE_SOUND
  #OPTION_MODE_GRAPHICS
  #OPTION_MODE_DEVELOPMENT
EndEnumeration

; -------------------------------------------------------------------------------
Procedure DoOptionsButton( x.w, y.w, Text$, Value$, Selected.b, compare.b )
  Protected MouseOver.b
    
  ;Mouse over?
  If MouseInput\x > x And MouseInput\x < x + #OPTION_BUTTON_WIDTH And MouseInput\y > y And MouseInput\y < y + #OPTION_BUTTON_HEIGHT
    MouseOver = #True    
  EndIf
  
  MyFrontColor(RGB(255, 255, 0))
  Protected Hsize.w = MyTextWidth(Value$)
  MyFrontColor(RGB(255, 255, 255))
  Protected Vsize.w = MyTextHeight(Text$,#OPTION_BUTTON_WIDTH - Hsize - 10)
  
  
  MyDrawText(x, y + (#OPTION_BUTTON_HEIGHT - Vsize) / 2, Text$, RGB(255,255,255), #OPTION_BUTTON_WIDTH - Hsize - 10)
  MyDrawText(x + #OPTION_BUTTON_WIDTH - Hsize - 5, y + 15, Value$, RGB(255, 255, 0))
  
  If MouseOver
   
    ;Draw outline
    MyFrameBox(x, y, #OPTION_BUTTON_WIDTH, #OPTION_BUTTON_HEIGHT, RGB(255,255,0))
    
    ;Button clicked?
    If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
      MouseInput\LeftButton_wait_release = #True
      LabyPlaySound(#SOUND_SELECT)
      ProcedureReturn #True
    EndIf
    
  EndIf

  If Selected = compare ;damn basic can't do boolean expression outside IF
   
    ;Draw outline
    ;StartDrawing(ScreenOutput())
    ;DrawingMode(#PB_2DDrawing_Outlined)
    ;Box(x-1, y-1, #OPTION_BUTTON_WIDTH+2, #OPTION_BUTTON_HEIGHT+2, RGB(0, 255, 0))
    ;StopDrawing()
    MyFrameBox(x-1, y-1, #OPTION_BUTTON_WIDTH+2, #OPTION_BUTTON_HEIGHT+2, RGB(0,255,0))
    
    ;return key to activate keyboard selected button
    If LabyKeyPressed(#PB_Key_Return)
      LabyPlaySound(#SOUND_SELECT)
      LOG_DEBUG("Options Button return key")
      ProcedureReturn #True
    EndIf
    
  EndIf

  
  ;Was not selected
  ProcedureReturn #False
  
EndProcedure

; -------------------------------------------------------------------------------
Procedure DoOptionsSlider(x.w, y.w, Value.w, Min.w, Max.w, Selected.b, compare.b)
  Value - Min
  Protected Percent.f = (100.0/(Max-Min)) * Value
  
  ;Add some offset
  y + #OPTION_BUTTON_HEIGHT/2
  
  ;Draw the slider
  ClipSprite(#SPRITE_SLIDER, 0, 0, 200, 20)
  DisplayTransparentSprite(#SPRITE_SLIDER, x, y)
  
  ;Mouse over?
  If MouseInput\x > x-5 And MouseInput\x < x + 205 And MouseInput\y > y And MouseInput\y < y + 20
    If MouseInput\LeftButton
      Percent = (100.0 / 200.0) * (MouseInput\x-x)
    EndIf
  EndIf

  If Selected = compare
   
    ;Draw outline
    ;StartDrawing(ScreenOutput())
    ;DrawingMode(#PB_2DDrawing_Outlined)
    ;Box(x-1, y-1, #OPTION_BUTTON_WIDTH+2, 22, RGB(0, 255, 0))
    ;StopDrawing()
    MyFrameBox(x-1, y-1, #OPTION_BUTTON_WIDTH+2, 22, RGB(0,255,0))
    
    ;keyboard left/right ro move slider
    If LabyKeyPressed(#PB_Key_Left,150)
      Percent - 2.5
      If Percent < 0: Percent = 0: EndIf
    EndIf
    If LabyKeyPressed(#PB_Key_Right,150)
      Percent + 2.5
      If Percent > 100: Percent = 100: EndIf
    EndIf
    
  EndIf

  ;Draw the slider knob
  ClipSprite(#SPRITE_SLIDER, 200, 0, 32, 20)
  DisplayTransparentSprite(#SPRITE_SLIDER, x+(200.0/100.0)*Percent - 10, y)
  
  ;Clip to valid value
  Value = ((Max-Min)/100.0) * Percent + Min
  Value = Limit(Value, Min, Max)
  
  ;Textual description
  MyDrawText(x + 220, y, Str(Value), RGB(255, 255, 255))

  ProcedureReturn Value
EndProcedure

; ----------------------------------------------------------------
Macro OptionKeyboard(maxoption)
  ;keyboard left/right ro move slider
  If LabyKeyPressed(#PB_Key_Up,150)
    Selected - 1
    If Selected < 0: Selected = maxoption: EndIf
  EndIf
  If LabyKeyPressed(#PB_Key_Down,150)
    Selected + 1
    If Selected > maxoption: Selected = 0: EndIf
  EndIf
EndMacro
; -------------------------------------------------------------------------------
Procedure DisplayGeneralOptions()
  Protected x.w, y.w, Value$, Selected2.w
  Static Selected.w = 0

  CompilerIf #PB_Compiler_Thread
    If GameState = #GAMESTATE_PLAYING
      OptionKeyboard(9)
      Selected2 = Selected
    Else
      OptionKeyboard(7)
      Select Selected
        Case 0: Selected2 = 1
        Case 1: Selected2 = 2
        Case 2: Selected2 = 3
        Case 3: Selected2 = 5
        Case 4: Selected2 = 6
        Case 5: Selected2 = 7
        Case 6: Selected2 = 8
        Case 7: Selected2 = 9
      EndSelect
    EndIf
  CompilerElse
    If GameState = #GAMESTATE_PLAYING
      OptionKeyboard(8)
      Selected2 = Selected
    Else
      OptionKeyboard(6)
      Select Selected
        Case 0: Selected2 = 1
        Case 1: Selected2 = 2
        Case 2: Selected2 = 3
        Case 3: Selected2 = 5
        Case 4: Selected2 = 6
        Case 5: Selected2 = 7
        Case 6: Selected2 = 8
      EndSelect
    EndIf
  CompilerEndIf
  
  

  ;Do each option button
  x = 20
  y = 70

  ;Save Game
  If GameState = #GAMESTATE_PLAYING
    ClipSprite(#SPRITE_ELEMENTS, 32*2, 0, 32, 32)
    DisplayTransparentSprite(#SPRITE_ELEMENTS, x + #OPTION_BUTTON_WIDTH + 10, y+10)
    
    If Game\permadeath
      If DoOptionsButton(x, y, GetString("MESSAGE_QUICKSAVE"), "", Selected2, 0 )
        quicksave()
        ProcedureReturn 0
      EndIf
    Else
      If DoOptionsButton(x, y, GetString("MESSAGE_0974"), "", Selected2, 0 )
        DoLoadSaveScreen(#True)
        ProcedureReturn 0
      EndIf
    EndIf
    y + #OPTION_BUTTON_HEIGHT
  EndIf
  
  ;Load game
  ClipSprite(#SPRITE_ELEMENTS, 32*3, 0, 32, 32)
  DisplayTransparentSprite(#SPRITE_ELEMENTS, x + #OPTION_BUTTON_WIDTH + 10, y+10)
    
  If DoOptionsButton(x, y, GetString("MESSAGE_0405"), "", Selected2, 1 )
    Protected didload.w = DoLoadSaveScreen(#False)
    ProcedureReturn didload
  EndIf
  y + #OPTION_BUTTON_HEIGHT
  
  ;Check for new version
  If Options\VersionCheck
    Value$ = GetString("MESSAGE_0958")
    ClipSprite(#SPRITE_ELEMENTS, 32*7, 0, 32, 32)
  Else
    Value$ = GetString("MESSAGE_0959")
    ClipSprite(#SPRITE_ELEMENTS, 32*4, 0, 32, 32)
  EndIf
  DisplayTransparentSprite(#SPRITE_ELEMENTS, x + #OPTION_BUTTON_WIDTH + 10, y+10)

  If DoOptionsButton(x, y, GetString("MESSAGE_1051"), Value$, Selected2, 2 )
    Options\VersionCheck ! 1
  EndIf
  y + #OPTION_BUTTON_HEIGHT
  
  ;Upload error reports
  If Options\UploadErrorReport
    Value$ = GetString("MESSAGE_0958")
    ClipSprite(#SPRITE_ELEMENTS, 32*2, 64, 32, 32)
  Else
    Value$ = GetString("MESSAGE_0959")
    ClipSprite(#SPRITE_ELEMENTS, 32*3, 64, 32, 32)
  EndIf
  
  DisplayTransparentSprite(#SPRITE_ELEMENTS, x + #OPTION_BUTTON_WIDTH + 10, y+10)

  If DoOptionsButton(x, y, GetString("MESSAGE_0759"), Value$, Selected2, 3 )
    Options\UploadErrorReport ! 1
  EndIf
  y + #OPTION_BUTTON_HEIGHT
  
  ;Main menu
  If GameState = #GAMESTATE_PLAYING
    If DoOptionsButton(x, y, GetString("MESSAGE_0960"), "", Selected2, 4 )
      ResetGameData()
      GameState = #GAMESTATE_MAIN_MENU
    EndIf
    y + #OPTION_BUTTON_HEIGHT
  EndIf
    
  ;Exit game
  If DoOptionsButton(x, y, GetString("MESSAGE_0961"), "", Selected2, 5 )
    If GameState = #GAMESTATE_PLAYING And Game\permadeath
      quicksave()
    EndIf
    GameState = #GAMESTATE_EXIT
  EndIf
  
  ClipSprite(#SPRITE_TILESET_BUTTONS, 170, 84, 34, 42)
  DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS, x + #OPTION_BUTTON_WIDTH + 10, y+5)
  
  x + #OPTION_BUTTON_WIDTH + 60
  y = 70
  
  
  ;CPU saving mode
  If Options\SaveCpuCycles
    Value$ = GetString("MESSAGE_0958")
    ClipSprite(#SPRITE_ELEMENTS, 0, 64, 32, 32)
  Else
    Value$ = GetString("MESSAGE_0959")
    ClipSprite(#SPRITE_ELEMENTS, 32, 64, 32, 32)
  EndIf
  
  DisplayTransparentSprite(#SPRITE_ELEMENTS, x + #OPTION_BUTTON_WIDTH + 5, y+10)
  
  If DoOptionsButton(x, y, GetString("MESSAGE_0850"), Value$, Selected2, 6 )
    Options\SaveCpuCycles ! 1
  EndIf
  y + #OPTION_BUTTON_HEIGHT  
  
  ;Room editor  
  If DoOptionsButton(x, y, GetString("MESSAGE_1101"), "",  Selected2, 7)
    OpenMapEditor()
  EndIf
  
  ClipSprite(#SPRITE_TILESET_BUTTONS5, 12*32, 3*32, 32, 32)
  DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, x + #OPTION_BUTTON_WIDTH + 10, y+5)
  y + #OPTION_BUTTON_HEIGHT
  
  ;Use modded maps
  If Options\load_modded_maps
    Value$ = GetString("MESSAGE_0958")
    ClipSprite(#SPRITE_ELEMENTS, 32*7, 2*32, 32, 32)
  Else
    Value$ = GetString("MESSAGE_0959")
    ClipSprite(#SPRITE_ELEMENTS, 32*8, 2*32, 32, 32)
  EndIf
  If DoOptionsButton(x, y, GetString("MESSAGE_0301"), Value$, Selected2, 8 )  
      Options\load_modded_maps ! 1
  EndIf
  
  DisplayTransparentSprite(#SPRITE_ELEMENTS, x + #OPTION_BUTTON_WIDTH + 10, y+5)
  y + #OPTION_BUTTON_HEIGHT

  ;Multicore enabled  
  CompilerIf #PB_Compiler_Thread
    If Options\MulticoreEnabled
      Value$ = GetString("MESSAGE_0958")
    Else
      Value$ = GetString("MESSAGE_0959")
    EndIf
    
    If DoOptionsButton(x, y, GetString("MESSAGE_1117") + " (Experimental)", Value$, Selected2, 9 )    
      CompilerIf #PB_Compiler_Thread
        Options\MulticoreEnabled ! 1
      CompilerElse
        AddMessage("Multicore not supported!", #COLOR_RED)
      CompilerEndIf
    EndIf
    y + #OPTION_BUTTON_HEIGHT
  CompilerEndIf

EndProcedure

; -------------------------------------------------------------------------------
Procedure DisplayGamePlayOptions()
  Protected x.w, y.w, Value$
  Static Selected.w = 0
  
  OptionKeyboard(5)

  ;Do each option button
  x = 20
  y = 55
  
  ;Wait Delay
  ClipSprite(#SPRITE_ELEMENTS, 4*32, 2*32, 32, 32)
  DisplayTransparentSprite(#SPRITE_ELEMENTS, x+200, y+16)
  MyDrawText(x, y + #OPTION_BUTTON_HEIGHT/2, GetString("MESSAGE_0776"), RGB(255, 255, 255))
  Options\delay_animation = #GAMESPEED_WAIT_VERY_SLOW - DoOptionsSlider(x + 232, y, #GAMESPEED_WAIT_VERY_SLOW-Options\delay_animation, #GAMESPEED_WAIT_VERY_FAST, #GAMESPEED_WAIT_VERY_SLOW, Selected, 0 )
  ClipSprite(#SPRITE_ELEMENTS, 5*32, 2*32, 32, 32)
  DisplayTransparentSprite(#SPRITE_ELEMENTS, x+480, y+16)
  y + #OPTION_BUTTON_HEIGHT

  ;Animation Delay
  ClipSprite(#SPRITE_ELEMENTS, 4*32, 2*32, 32, 32)
  DisplayTransparentSprite(#SPRITE_ELEMENTS, x+200, y+16)
  MyDrawText(x, y + #OPTION_BUTTON_HEIGHT/2, GetString("MESSAGE_0777"), RGB(255, 255, 255))
  Options\delay_animation2 = #GAMESPEED_ANIMATION_VERY_SLOW-DoOptionsSlider(x + 232, y, #GAMESPEED_ANIMATION_VERY_SLOW-Options\delay_animation2, #GAMESPEED_ANIMATION_VERY_FAST, #GAMESPEED_ANIMATION_VERY_SLOW, Selected, 1 )
  ClipSprite(#SPRITE_ELEMENTS, 5*32, 2*32, 32, 32)
  DisplayTransparentSprite(#SPRITE_ELEMENTS, x+480, y+16)
  y + #OPTION_BUTTON_HEIGHT
  
  ;Autopickup
  If Options\auto_toggle
    Value$ = GetString("MESSAGE_0958")
  Else
    Value$ = GetString("MESSAGE_0959")
  EndIf
  
  If DoOptionsButton(x, y, GetString("MESSAGE_0967"), Value$, Selected, 2 )
    Options\auto_toggle ! 1
  EndIf
  y + #OPTION_BUTTON_HEIGHT

  ;Language button
  ;ClipSprite(#SPRITE_ELEMENTS, 32*language, 32, 32, 30)
  DisplayTransparentSprite(Translations(language)\flag, x + #OPTION_BUTTON_WIDTH + 10, y+10)
  
  If DoOptionsButton(x, y, GetString("MESSAGE_1104"), Translations(language)\selfname$ , Selected, 3 )
    LanguageSelectionScreen()
    If GameState = #GAMESTATE_PLAYING
      GenerateEffectList(*CurrentPlayer)
    EndIf
  EndIf
  y + #OPTION_BUTTON_HEIGHT
 
  ;Book button
  ClipSprite(#SPRITE_ELEMENTS, 32*6, 0, 32, 32)
  DisplayTransparentSprite(#SPRITE_ELEMENTS, x + #OPTION_BUTTON_WIDTH + 10, y+10)

  If Options\display_book
    Value$ = GetString("MESSAGE_0958")
  Else
    Value$ = GetString("MESSAGE_0959")
  EndIf
  
  If DoOptionsButton(x, y, GetString("MESSAGE_1044"), Value$, Selected, 4 )
    Options\display_book ! 1
  EndIf
  y + #OPTION_BUTTON_HEIGHT
 
  ;Tutorials button
  ClipSprite(#SPRITE_ELEMENTS, 32*6, 2*32, 32, 32)
  DisplayTransparentSprite(#SPRITE_ELEMENTS, x + #OPTION_BUTTON_WIDTH + 10, y+10)

  If Options\show_tutorials
    Value$ = GetString("MESSAGE_0958")
  Else
    Value$ = GetString("MESSAGE_0959")
  EndIf
  
  If DoOptionsButton(x, y, GetString("MESSAGE_1135"), Value$, Selected, 5 )
    Options\show_tutorials ! 1
  EndIf
  y + #OPTION_BUTTON_HEIGHT
  
EndProcedure

; -------------------------------------------------------------------------------

Procedure DisplayGraphicsOptions()
  Protected x.w, y.w, Value$
  Static Selected.w = 0
  
  If GameState = #GAMESTATE_PLAYING
    OptionKeyboard(6)
  Else
    OptionKeyboard(5)
  EndIf

  ;Do each option button
  x = 20
  y = 70
  
  ;Windowed mode
  Select Options\VideoMode
    Case #VIDEO_WINDOWED
      Value$ = GetString("MESSAGE_0964")
    Case #VIDEO_FULLSCREEN
      Value$ = GetString("MESSAGE_0962")
    Case #VIDEO_WIDESCREEN
      Value$ = GetString("MESSAGE_0849")
  EndSelect
  
  If DoOptionsButton(x, y, Value$, "", Selected, 0 )
    CompilerIf #PB_Compiler_OS = #PB_OS_Windows     ;Windows supports 3 types
      Options\VideoMode + 1
      If Options\VideoMode > #VIDEO_WIDESCREEN
        Options\VideoMode = #VIDEO_WINDOWED
      EndIf
    CompilerElse                                    ;Linux only two
      If Options\VideoMode = #VIDEO_FULLSCREEN
        Options\VideoMode = #VIDEO_WINDOWED
      Else
        Options\VideoMode = #VIDEO_FULLSCREEN
      EndIf
    CompilerEndIf
  EndIf
  y + #OPTION_BUTTON_HEIGHT
  
  ;Graphical HP and Mana
  If Options\GraphicalLifeMana
    ClipSprite(#SPRITE_ELEMENTS, 32*9, 0, 32, 32)
    Value$ = GetString("MESSAGE_0958")
  Else
    ClipSprite(#SPRITE_ELEMENTS, 32*9, 32, 32, 32)
    Value$ = GetString("MESSAGE_0959")
  EndIf
  DisplayTransparentSprite(#SPRITE_ELEMENTS, x + #OPTION_BUTTON_WIDTH + 10, y+10)

  If DoOptionsButton(x, y, GetString("MESSAGE_0972"), Value$, Selected, 1 )
    Options\GraphicalLifeMana ! 1
  EndIf
  y + #OPTION_BUTTON_HEIGHT
  
  ;Stepcounter
  If DoOptionsButton(x, y, GetString("MESSAGE_0556") + " "+Str(Options\stepcounter), "", Selected, 2 )
    Options\stepcounter + 1
    If Options\stepcounter > 12
      Options\stepcounter = 0
    EndIf
  EndIf  
  y + #OPTION_BUTTON_HEIGHT
  
  ;Stepcounter becomes red
  If DoOptionsButton(x, y, GetString("MESSAGE_0796") + " "+Str(Options\stepred), "", Selected, 3 )
    Options\stepred + 1
    If Options\stepred > 6
      Options\stepred = 0
    EndIf
  EndIf  
  y + #OPTION_BUTTON_HEIGHT
  
    
  ;Flashing screen on damage button
  ClipSprite(#SPRITE_ELEMENTS, 32*9, 2*32, 32, 32)
  DisplayTransparentSprite(#SPRITE_ELEMENTS, x + #OPTION_BUTTON_WIDTH + 10, y+10)
  
  Select Options\FlashScreenOnDamage
      
    ;Always flash when damaged
    Case 0
      Value$ = GetString("MESSAGE_0641")
      
    ;Only when ciritcally injured
    Case 1
      Value$ = GetString("MESSAGE_0642")
      
    ;Never flash
    Case 2
      Value$ = GetString("MESSAGE_0643")
      
  EndSelect
    

  If DoOptionsButton(x, y, GetString("MESSAGE_0640")+" "+Value$, "", Selected, 4 )
    Options\FlashScreenOnDamage + 1
    If Options\FlashScreenOnDamage > 2
      Options\FlashScreenOnDamage = 0
     EndIf
  EndIf
  
  x + #OPTION_BUTTON_WIDTH + 60
  y = 70
 
 
  ;Graphics sprite quality
  If Options\HighQuality
    Value$ = GetString("MESSAGE_0958")
  Else
    Value$ = GetString("MESSAGE_0959")
  EndIf
  
  If DoOptionsButton(x, y, GetString("OPTION_High_Quality_Graphics"), Value$, Selected, 5 )
    If Options\HighQuality
      Options\HighQuality = #PB_Sprite_NoFiltering
    Else
      Options\HighQuality = #PB_Sprite_BilinearFiltering
    EndIf
    SpriteQuality(Options\HighQuality)
  EndIf  
  y + #OPTION_BUTTON_HEIGHT
  
  
  ;Player mouse cursor
  If GameState = #GAMESTATE_PLAYING
    
    If DoOptionsButton(x, y, GetString("MESSAGE_0975") + ": ", Str(*CurrentPlayer\mousepointer), Selected, 6 )
      *CurrentPlayer\mousepointer + 1
      If *CurrentPlayer\mousepointer > 12
        *CurrentPlayer\mousepointer = 1
      EndIf
    EndIf
    y + #OPTION_BUTTON_HEIGHT
    
  EndIf

EndProcedure

; -------------------------------------------------------------------------------

Procedure DisplayAudioOptions()
  Protected x.w, y.w, Value$
  Static Selected.w = 0
  Static OldSoundVolume.b = -1, OldMusicVolume.b = -1

  OptionKeyboard(1)
  
  ;dirty fix for purebasic bug
  If OldSoundVolume = -1
    OldSoundVolume = Options\SoundVolume
  EndIf
  
  If OldMusicVolume = -1
    OldMusicVolume = Options\MusicVolume
  EndIf
  
  ;Do each option button
  x = 20
  y = 70
  
  ;LabyPlaySound Effect Volume
  MyDrawText(x, y + #OPTION_BUTTON_HEIGHT/2, GetString("MESSAGE_0968"), RGB(255, 255, 255))
  Options\SoundVolume = DoOptionsSlider(x + 200, y, Options\SoundVolume, 0, 100, Selected, 0 )
  y + #OPTION_BUTTON_HEIGHT
  
  If OldSoundVolume <> Options\SoundVolume And Not MouseInput\LeftButton
    OldSoundVolume = -1
    If Options\SoundVolume = 0
      StopSound(#PB_Any)
    EndIf
  EndIf
  
  ;Music Volume
  MyDrawText(x, y + #OPTION_BUTTON_HEIGHT/2, GetString("MESSAGE_0969"), RGB(255, 255, 255))
  Options\MusicVolume = DoOptionsSlider(x + 200, y, Options\MusicVolume, 0, 100, Selected, 1 )
  y + #OPTION_BUTTON_HEIGHT
  
  If OldMusicVolume <> Options\MusicVolume And Not MouseInput\LeftButton
    OldMusicVolume = -1
    If Options\MusicVolume = 0
      StopSound(#PB_Any)
      StopMusic(#PB_Any)
    ElseIf GameState = #GAMESTATE_PLAYING
      LabyPlayMusic(PlayerGetInLevel(*CurrentPlayer)\Music)    
    Else
      LabyPlayMusic(#MUSIC_ARCHONS)
    EndIf
  EndIf

EndProcedure

; -------------------------------------------------------------------------------

Procedure DisplayDevelopmentOptions()
  Static Selected.w = 0
  Protected x.w, y.w, Value$

  OptionKeyboard(2)
  
  ;Do each option button
  x = 20
  y = 70
  
  ;Town Block editor  
  If DoOptionsButton(x, y, GetString("MESSAGE_0123"), "", Selected, 0 )
    OpenMapEditor(13, #FIELD_GRASS)
  EndIf
  y + #OPTION_BUTTON_HEIGHT
  
  ;Recreate spell readme
  If DoOptionsButton(x, y, "Generate spell readme", "", Selected, 1 )
    CreateSpellReadme()
    AddMessage(*CurrentPlayer, "Spell readme successfully created!", #COLOR_ORANGE)
  EndIf
  y + #OPTION_BUTTON_HEIGHT
  
  ;Recreate spell readme
  If DoOptionsButton(x, y, "Recalculate Checksum", "", Selected, 2 )
    If SaveChecksumFile()
      AddMessage(*CurrentPlayer, "Successfully updated checksum! Please restart the game!", #COLOR_ORANGE)
    Else
      AddMessage(*CurrentPlayer, "Create checksum failed!", #COLOR_RED)
    EndIf
  EndIf
  y + #OPTION_BUTTON_HEIGHT

EndProcedure

; -------------------------------------------------------------------------------

Procedure DoOptionsScreen( MainMenu.b )
  Static OptionsMode.b = #OPTION_MODE_GENERAL
  Protected ExitToMainMenu.b
  
  ExitToMainMenu = GameState
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ; #PB_KEY_Escape
    If LabyKeyPressed(#PB_Key_Escape) Or (MouseInput\RightButton And Not MouseInput\RightButton_wait_release)
      MouseInput\RightButton_wait_release = #True
      Break
    EndIf
    

    
    If something_changed
      Protected x.w, y.w
      
      ClearScreen(0)
      draw_plain_frame()
      
      ; Display last few messages
      DrawOldMessages(16) 
      
      ;Buttons to change option mode
      x = 120
      y = 15
      
      ;General options
      If DoButton(#BUTTON_BLANK, x, y, #PB_Key_F1, OptionsMode ! #OPTION_MODE_GENERAL)
        OptionsMode = #OPTION_MODE_GENERAL
      EndIf
      MyDrawText(x+40, y+10, GetString("MESSAGE_1109"), RGB(255, 255, 255), 0, #ALIGN_CENTER)
      x + 100
      
      ;Gameplay options
      If DoButton(#BUTTON_BLANK, x, y, #PB_Key_F2, OptionsMode ! #OPTION_MODE_GAMEPLAY)
        OptionsMode = #OPTION_MODE_GAMEPLAY
      EndIf
      MyDrawText(x+40, y+10, GetString("MESSAGE_1110"), RGB(255, 255, 255), 0, #ALIGN_CENTER)
      x + 100
      
      ;Graphic options
      If DoButton(#BUTTON_BLANK, x, y, #PB_Key_F3, OptionsMode ! #OPTION_MODE_GRAPHICS)
        OptionsMode = #OPTION_MODE_GRAPHICS
      EndIf
      MyDrawText(x+40, y+10, GetString("MESSAGE_1111"), RGB(255, 255, 255), 0, #ALIGN_CENTER)
      x + 100
      
      ;Audio options
      If DoButton(#BUTTON_BLANK, x, y, #PB_Key_F4, OptionsMode ! #OPTION_MODE_SOUND)
        OptionsMode = #OPTION_MODE_SOUND
      EndIf
      MyDrawText(x+40, y+10, GetString("MESSAGE_1112"), RGB(255, 255, 255), 0, #ALIGN_CENTER)
      x + 100
      
      ;Development options
      CompilerIf #DEBUG_SWITCH_DEVELOPER_MODE
        If DoButton(#BUTTON_BLANK, x, y, #PB_Key_F5, OptionsMode ! #OPTION_MODE_DEVELOPMENT)
          OptionsMode = #OPTION_MODE_DEVELOPMENT
        EndIf
        MyDrawText(x+40, y+10, GetString("MESSAGE_1113"), RGB(255, 255, 255), 0, #ALIGN_CENTER)
        x + 100
      CompilerEndIf
      
      ;Display options
      Select OptionsMode
        Case #OPTION_MODE_GENERAL
          If DisplayGeneralOptions()
            Break  ;game has been loaded -> auto-exit options
          EndIf
        Case #OPTION_MODE_GRAPHICS
          DisplayGraphicsOptions()
        Case #OPTION_MODE_GAMEPLAY
          DisplayGamePlayOptions()
        Case #OPTION_MODE_SOUND
          DisplayAudioOptions()
        Case #OPTION_MODE_DEVELOPMENT
          DisplayDevelopmentOptions()
      EndSelect
      
      ;OK Button
      If DoButton(#BUTTON_OK, 520, 420, #PB_Key_Escape)
        Break
      EndIf
      
      end_screen()
    EndIf
    
  Until GameState = #GAMESTATE_EXIT Or ExitToMainMenu <> GameState
  
  ;Save any changes
  save_settings()
  
EndProcedure

; -------------------------------------------------------------------------------

Procedure LanguageSelectionScreen()

  Protected row_count.i = 1, column_count.i = 1
  Protected langcount.i = ArraySize( Translations() ) + 1

  ;calculate proper grid size (border frame is 17 pixels)
  While row_count*column_count < langcount
    If (480-2*17) / (row_count) > (640-2*17) / (column_count)
      row_count = row_count + 1
    Else
      column_count = column_count + 1
    EndIf
  Wend

  Protected x_dist.i = (640-2*17) / (column_count)
  Protected y_dist.i = (480-2*17) / (row_count)
  Protected langpos.i, act_pos.i = 0
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ; #PB_KEY_Escape
    If LabyKeyPressed(#PB_Key_Escape) Or (MouseInput\RightButton And Not MouseInput\RightButton_wait_release)
      MouseInput\RightButton_wait_release = #True
      ProcedureReturn
    EndIf
    
    If LabyKeyPressed(#PB_Key_Right,150)
      act_pos = ( act_pos + 1 ) % langcount
    EndIf
    If LabyKeyPressed(#PB_Key_Left,150)
      act_pos = ( act_pos - 1 + langcount ) % langcount
    EndIf
    If LabyKeyPressed(#PB_Key_Down,150)
      act_pos = ( act_pos + column_count ) % langcount
    EndIf
    If LabyKeyPressed(#PB_Key_Up,150)
      act_pos = ( act_pos - column_count + langcount ) % langcount
    EndIf
    If LabyKeyPressed(#PB_Key_Return)
      language = act_pos
      Break
    EndIf
    
    If something_changed
      Protected x.i, y.i
      Protected s.f = 0.35 ;scalar to determine box size
      
      ClearScreen(RGB(32,32,32))
      draw_plain_frame(-1)
      
      For langpos = 0 To ArraySize(Translations())
        y = (  langpos / column_count ) * y_dist + y_dist / 2 + 17
        x = (  langpos % column_count ) * x_dist + x_dist / 2 + 17
        If MouseInput\x > x - x_dist*s And MouseInput\x < x + x_dist*s And MouseInput\y > y - y_dist*s And MouseInput\y < y + y_dist*s
          ;mouse is over
          MyFrameBox(x - x_dist*s, y - y_dist*s, x_dist*2*s, y_dist*2*s, RGB(255,255,0))
          If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
            ;clicked on
            MouseInput\LeftButton_wait_release = #True
            language = langpos
            Break 2
          EndIf
        EndIf
        If langpos = act_pos
          ;text cursor
          MyFrameBox(x - x_dist*s + 1, y - y_dist*s + 1, x_dist*2*s - 2 , y_dist*2*s - 2, RGB(0,255,0))
        EndIf
        DisplayTransparentSprite(Translations(langpos)\flag, x-14, y - 25)
        MyDrawText(x, y + 5, Translations(langpos)\selfname$, RGB(255, 255, 255), x_dist, #ALIGN_CENTER)
      Next langpos
      
      end_screen()
    EndIf
    
  ForEver
  
  Options\language$ = Translations(language)\ID$  

EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 321
; FirstLine = 276
; Folding = ----
; Markers = 248
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
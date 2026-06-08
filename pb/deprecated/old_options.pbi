; -------------------------------------------------------------------------------

Procedure get_actual_options()
  
  Shared frame, akt_option, yplus, stepcounter, stepred, gb_CallFromTitleScreen, akt_zauber_offset2
  Shared mauszauber, joystick_used, klicking, autopickup, knopf5, flaschen
  Shared no_mouse_text, autopickup_text, sound_text, music_text, klicking_text, knopf5_text, flaschen_text, versioncheck_text
  Protected i.w
  
  If Not MouseInput\Enabled
    no_mouse_text = message_text(956,language+1)
  Else
    no_mouse_text = message_text(957,language+1)
  EndIf
  
  If autopickup = 1
    autopickup_text = message_text(958,language+1)
  Else
    autopickup_text = message_text(959,language+1)
  EndIf
  
  If Options\SoundEnabled
    sound_text = message_text(958,language+1)
  Else
    sound_text = message_text(959,language+1)
  EndIf
  
  If Options\MusicEnabled
    music_text = message_text(958,language+1)
  Else
    music_text = message_text(959,language+1)
  EndIf
  
  If klicking = 1
    klicking_text = message_text(958,language+1)
  Else
    klicking_text = message_text(959,language+1)
  EndIf
  
  If knopf5 = 1
    knopf5_text = message_text(958,language+1)
  Else
    knopf5_text = message_text(959,language+1)
  EndIf
  
  If flaschen = 1
    flaschen_text = message_text(958,language+1)
  Else
    flaschen_text = message_text(959,language+1)
  EndIf
  
  If Options\VersionCheck
    versioncheck_text = message_text(958,language+1)
  Else
    versioncheck_text = message_text(959,language+1)
  EndIf
  
  For i = 1 To 130
    optionenliste(i) = ""
  Next
  
  Protected option_count.w = 1
  
  optionenliste(akt_zauber_offset2+option_count)  = message_text(960,language+1)
  option_count + 1
  optionenliste(akt_zauber_offset2+option_count)  = message_text(961,language+1)
  option_count + 1
  
  Select (delay_animation)
    Case #GAMESPEED_WAIT_VERY_SLOW: 
      optionenliste(akt_zauber_offset2+option_count)  = message_text(776,language+1) + message_text(781,language+1)
    Case #GAMESPEED_WAIT_SLOW: 
      optionenliste(akt_zauber_offset2+option_count)  = message_text(776,language+1) + message_text(778,language+1)
    Case #GAMESPEED_WAIT_NORMAL:
      optionenliste(akt_zauber_offset2+option_count)  = message_text(776,language+1) + message_text(779,language+1)
    Case #GAMESPEED_WAIT_FAST:
      optionenliste(akt_zauber_offset2+option_count)  = message_text(776,language+1) + message_text(780,language+1)
    Case #GAMESPEED_WAIT_VERY_FAST:
      optionenliste(akt_zauber_offset2+option_count)  = message_text(776,language+1) + message_text(782,language+1)
    Default:
      optionenliste(akt_zauber_offset2+option_count)  = message_text(776,language+1) + message_text(779,language+1)
  EndSelect
  option_count + 1
  
  Select (delay_animation2)
    Case #GAMESPEED_ANIMATION_VERY_SLOW: 
      optionenliste(akt_zauber_offset2+option_count)  = message_text(777,language+1) + message_text(781,language+1)
    Case #GAMESPEED_ANIMATION_SLOW: 
      optionenliste(akt_zauber_offset2+option_count)  = message_text(777,language+1) + message_text(778,language+1)
    Case #GAMESPEED_ANIMATION_NORMAL:
      optionenliste(akt_zauber_offset2+option_count)  = message_text(777,language+1) + message_text(779,language+1)
    Case #GAMESPEED_ANIMATION_FAST:
      optionenliste(akt_zauber_offset2+option_count)  = message_text(777,language+1) + message_text(780,language+1)
    Case #GAMESPEED_ANIMATION_VERY_FAST:
      optionenliste(akt_zauber_offset2+option_count)  = message_text(777,language+1) + message_text(782,language+1)
    Default:
      optionenliste(akt_zauber_offset2+option_count)  = message_text(777,language+1) + message_text(779,language+1)
  EndSelect
  option_count + 1
  
  optionenliste(akt_zauber_offset2+option_count)  = message_text(963,language+1)
  option_count + 1
  If Options\WindowedMode
    optionenliste(akt_zauber_offset2+option_count)  = message_text(962,language+1)
  Else
    optionenliste(akt_zauber_offset2+option_count)  = message_text(964,language+1)
  EndIf
  option_count + 1
  optionenliste(akt_zauber_offset2+option_count)  = message_text(965,language+1)
  option_count + 1
  optionenliste(akt_zauber_offset2+option_count)  = message_text(966,language+1) + ": " + no_mouse_text
  option_count + 1
  optionenliste(akt_zauber_offset2+option_count)  = message_text(967,language+1) + ": " + autopickup_text
  option_count + 1
  optionenliste(akt_zauber_offset2+option_count) = message_text(968,language+1) + ": " + sound_text   ;TODO
  option_count + 1
  optionenliste(akt_zauber_offset2+option_count) = message_text(969,language+1) + ": " + music_text   ;TODO 
  option_count + 1
  optionenliste(akt_zauber_offset2+option_count) = message_text(970,language+1) + ": " + klicking_text    ;TODO
  option_count + 1
  optionenliste(akt_zauber_offset2+option_count) = message_text(971,language+1) + ": " + knopf5_text    ;TODO
  option_count + 1
  optionenliste(akt_zauber_offset2+option_count) = message_text(972,language+1) + ": " + flaschen_text
  option_count + 1
  If Not gb_CallFromTitleScreen
    optionenliste(akt_zauber_offset2+option_count) = message_text(975,language+1) + ": " + Str(spieler(akt_spieler)\mousepointer)
    option_count + 1
  EndIf
  optionenliste(akt_zauber_offset2+option_count) = message_text(405,language+1)
  option_count + 1
  optionenliste(akt_zauber_offset2+option_count) = message_text(556,language+1) + ": " + Str(stepcounter) ;TODO
  option_count + 1
  optionenliste(akt_zauber_offset2+option_count) = message_text(796,language+1) + ": " + Str(stepred) ;TODO
  option_count + 1
  If Not gb_CallFromTitleScreen
    optionenliste(akt_zauber_offset2+option_count) = message_text(974,language+1)
    option_count + 1
  EndIf
  optionenliste(akt_zauber_offset2+option_count) = message_text(1051,language+1) + ": " + versioncheck_text
  option_count + 1
  optionenliste(akt_zauber_offset2+option_count) = message_text(1101,language+1) ;TODO
  option_count + 1
  optionenliste(akt_zauber_offset2+option_count) = message_text(1104,language+1) + message_text(1200,language)
  option_count + 1
  optionenliste(akt_zauber_offset2+option_count) = message_text(650,language+1)
  option_count + 1
  
EndProcedure

; -------------------------------------------------------------------------------

Procedure menupoint_clicked()
  
  Shared frame, akt_option, akt_zauber_offset2, yplus, gb_CallFromTitleScreen
  Shared mauszauber, joystick_used, klicking, autopickup
  Shared knopf5, flaschen, raushier, stepcounter, stepred
  Shared no_mouse_text, autopickup_text, sound_text, music_text, klicking_text, knopf5_text, flaschen_text, versioncheck_text
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(960,language+1)
    raushier = #True
    GameState = #GAMESTATE_MAIN_MENU
    ProcedureReturn
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(961,language+1)
    raushier = #True
    GameState = #GAMESTATE_EXIT
    ProcedureReturn
  EndIf 
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(776,language+1) + message_text(781,language+1)
    delay_animation = #GAMESPEED_WAIT_SLOW
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(776,language+1) + message_text(778,language+1)
    delay_animation = #GAMESPEED_WAIT_NORMAL
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(776,language+1) + message_text(779,language+1)
    delay_animation = #GAMESPEED_WAIT_FAST
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(776,language+1) + message_text(780,language+1)
    delay_animation = #GAMESPEED_WAIT_VERY_FAST
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(776,language+1) + message_text(782,language+1)
    delay_animation = #GAMESPEED_WAIT_VERY_SLOW
  EndIf
  
  
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(777,language+1) + message_text(781,language+1)
    delay_animation2 = #GAMESPEED_ANIMATION_SLOW
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(777,language+1) + message_text(778,language+1)
    delay_animation2 = #GAMESPEED_ANIMATION_NORMAL
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(777,language+1) + message_text(779,language+1)
    delay_animation2 = #GAMESPEED_ANIMATION_FAST
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(777,language+1) + message_text(780,language+1)
    delay_animation2 = #GAMESPEED_ANIMATION_VERY_FAST
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(777,language+1) + message_text(782,language+1)
    delay_animation2 = #GAMESPEED_ANIMATION_VERY_SLOW
  EndIf
  
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(963,language+1)
    
    If save_settings()
      message("MESSAGE_0486",#COLOR_WHITE)
    Else
      message("MESSAGE_0487",#COLOR_RED)
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(964,language+1) Or optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(962,language+1)
    If Options\WindowedMode 
      Options\WindowedMode = #False
    Else
      Options\WindowedMode = #True
    EndIf
    
    save_settings()
    message("MESSAGE_0519",#COLOR_WHITE)      
    message("MESSAGE_0520",#COLOR_WHITE)
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(965,language+1)
    MouseInput\Enabled = #False
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(966,language+1) + ": " + no_mouse_text
    If MouseInput\Enabled
      MouseInput\Enabled = #False
    Else
      MouseInput\Enabled = #True
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(967,language+1) + ": " + autopickup_text
    If autopickup = 1
      autopickup = 0
    Else
      autopickup = 1
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(968,language+1) + ": " + sound_text
    If Options\SoundEnabled
      Options\SoundEnabled = #False
    Else
      Options\SoundEnabled = #True
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(969,language+1) + ": " + music_text
    If Options\MusicEnabled
      Options\MusicEnabled = #False
      StopModule(#PB_Any)
      StopSound(#PB_Any)
    Else
      Options\MusicEnabled = #True
      PlayLevelMusic( PlayerGetInLevel(akt_spieler) )
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(970,language+1) + ": " + klicking_text
    If klicking = 1
      klicking = 0
    Else
      klicking = 1
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(405,language+1)
    DoLoadSaveScreen(#False)
    init_keyboard_options()
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(974,language+1)
    If Not gb_CallFromTitleScreen
      DoLoadSaveScreen(#True)
      init_keyboard_options()
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(971,language+1) + ": " + knopf5_text
    If knopf5 = 1
      knopf5 = 0
    Else
      knopf5 = 1
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(972,language+1) + ": " + flaschen_text
    If flaschen = 0
      flaschen = 1
    Else
      flaschen = 0
    EndIf
  EndIf
  
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(975,language+1) + ": " + Str(spieler(akt_spieler)\mousepointer)
    If Not gb_CallFromTitleScreen
      spieler(akt_spieler)\Mousepointer+1
      If spieler(akt_spieler)\Mousepointer > 12
        spieler(akt_spieler)\Mousepointer = 1
      EndIf
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(556,language+1) + ": " + Str(stepcounter)
    stepcounter+1
    If stepcounter > 12
      stepcounter = 0
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(796,language+1) + ": " + Str(stepred)
    stepred+1
    If stepred > 6
      stepred = 0
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(650,language+1)
    raushier = 1
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(1051,language+1) + ": " + flaschen_text
    If Options\VersionCheck
      Options\VersionCheck = #False
    Else
      Options\VersionCheck = #True
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(1104,language+1) + message_text(1200,language)
    language + 1
    If language > #NR_OF_LANGUAGES-1
      language = 0
    EndIf
    get_actual_options()
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1 + mauszauber - 14) = message_text(1101,language+1)
    roomeditor()
  EndIf
  
EndProcedure

; -------------------------------------------------------------------------------

Procedure menupoint_selected()
  
  Shared frame, akt_option, akt_zauber_offset2, yplus
  Shared mauszauber, joystick_used, klicking, autopickup
  Shared knopf5, flaschen, raushier
  Shared no_mouse_text, autopickup_text, sound_text, music_text, klicking_text, knopf5_text, flaschen_text, versioncheck_text
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(960,language+1)
    raushier = #True
    GameState = #GAMESTATE_MAIN_MENU
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(961,language+1)
    raushier = #True
    GameState = #GAMESTATE_EXIT
  EndIf
  
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(776,language+1) + message_text(781,language+1)
    delay_animation = #GAMESPEED_WAIT_SLOW
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(776,language+1) + message_text(778,language+1)
    delay_animation = #GAMESPEED_WAIT_NORMAL
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(776,language+1) + message_text(779,language+1)
    delay_animation = #GAMESPEED_WAIT_FAST
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(776,language+1) + message_text(780,language+1)
    delay_animation = #GAMESPEED_WAIT_VERY_FAST
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(776,language+1) + message_text(782,language+1)
    delay_animation = #GAMESPEED_WAIT_VERY_SLOW
  EndIf
  
  
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(777,language+1) + message_text(781,language+1)
    delay_animation2 = #GAMESPEED_ANIMATION_SLOW
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(777,language+1) + message_text(778,language+1)
    delay_animation2 = #GAMESPEED_ANIMATION_NORMAL
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(777,language+1) + message_text(779,language+1)
    delay_animation2 = #GAMESPEED_ANIMATION_FAST
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(777,language+1) + message_text(780,language+1)
    delay_animation2 = #GAMESPEED_ANIMATION_VERY_FAST
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(777,language+1) + message_text(782,language+1)
    delay_animation2 = #GAMESPEED_ANIMATION_VERY_SLOW
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(963,language+1)
    If save_settings()
      message("MESSAGE_0486",#COLOR_WHITE)
    Else
      message("MESSAGE_0487",#COLOR_RED)
    EndIf
  EndIf
  
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(964,language+1) Or optionenliste(akt_option + akt_zauber_offset2+1) = message_text(962,language+1)
    If Options\WindowedMode 
      Options\WindowedMode = #False
    Else
      Options\WindowedMode = #True
    EndIf
    
    save_settings()
    message("MESSAGE_0519",#COLOR_WHITE)      
    message("MESSAGE_0520",#COLOR_WHITE)
  EndIf
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(965,language+1)
    joystick_used = 1
    If InitJoystick() = 0
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(966,language+1) + ": " + no_mouse_text
    If MouseInput\Enabled
      MouseInput\Enabled = #False
    Else
      MouseInput\Enabled = #True
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(967,language+1) + ": " + autopickup_text
    If autopickup = 1
      autopickup = 0
    Else
      autopickup = 1
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(968,language+1) + ": " + sound_text
    If Options\SoundEnabled
      Options\SoundEnabled = #False
    Else
      Options\SoundEnabled = #True
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(969,language+1) + ": " + music_text
    If Options\MusicEnabled
      Options\MusicEnabled = #False
      StopModule(#PB_Any)
      StopSound(#PB_Any)
    Else
      Options\MusicEnabled = #True
      PlayLevelMusic( PlayerGetInLevel(akt_spieler) )
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(970,language+1) + ": " + klicking_text
    If klicking = 1
      klicking = 0
    Else
      klicking = 1
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(405,language+1)
    DoLoadSaveScreen(#False)
    init_keyboard_options()
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(974,language+1)
    If Not gb_CallFromTitleScreen
      DoLoadSaveScreen(#True)
      init_keyboard_options()
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(971,language+1) + ": " + knopf5_text
    If knopf5 = 1
      knopf5 = 0
    Else
      knopf5 = 1
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(972,language+1) + ": " + flaschen_text
    If flaschen = 0
      flaschen = 1
    Else
      flaschen = 0
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(975,language+1) + ": " + Str(spieler(akt_spieler)\mousepointer)
    spieler(akt_spieler)\Mousepointer + 1
    If spieler(akt_spieler)\Mousepointer > 12
      spieler(akt_spieler)\Mousepointer = 1
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(650,language+1)
    raushier = 1
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(970,language+1) + ": " + versioncheck_text
    If Options\VersionCheck
      Options\VersionCheck = #False
    Else
      Options\VersionCheck = #True
    EndIf
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(1104,language+1) + message_text(1200,language)
    language + 1
    If language > #NR_OF_LANGUAGES
      language = 1
    EndIf
    get_actual_options()
  EndIf
  
  If optionenliste(akt_option + akt_zauber_offset2+1) = message_text(1101,language+1)
    roomeditor()
  EndIf
  
EndProcedure

; ------------------------------------------------------------------------------------------
; Optionenmenue

Procedure OldOptions()
  
  Shared frame, akt_option, akt_zauber_offset2, yplus
  Shared mauszauber, joystick_used, klicking, autopickup
  Shared knopf5, flaschen, raushier
  Shared no_mouse_text, autopickup_text, sound_text, music_text, klicking_text, knopf5_text, flaschen_text
  
  Protected over_upbutton.b, over_downbutton.b, over_exitbutton.b
  Protected i.w, old_language.w
  
  akt_option = 13
  old_language = language
  raushier = 0
  optionen_rahmen()
  get_actual_options()
  
  init_keyboard_options()
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ; #PB_KEY_DOWN
    If (used_keys(1)\pressed And used_keys(1)\wait_release = 0) Or jay > 0
      used_keys(1)\wait_release = 1
      If akt_option < #NR_OF_OPTIONS
        akt_option = akt_option + 1
      EndIf
    EndIf
    
    ; #PB_KEY_UP
    If (used_keys(2)\pressed And used_keys(2)\wait_release = 0) Or jay < 0
      used_keys(2)\wait_release = 1
      If akt_option > 0
        akt_option = akt_option - 1
      EndIf
    EndIf
    
    ; #PB_KEY_Return
    If used_keys(3)\pressed And used_keys(3)\wait_release = 0
      used_keys(3)\wait_release = 1
      menupoint_selected()
      optionen_rahmen()
      get_actual_options()
    EndIf
    
    If MouseInput\LeftButton And mauszauber > 0 And MouseInput\LeftButton_wait_release = 0
      MouseInput\LeftButton_wait_release = 1
      menupoint_clicked()
      optionen_rahmen()
      get_actual_options()
    EndIf
    
    ; #PB_KEY_Escape
    If (used_keys(5)\pressed And used_keys(5)\wait_release = 0) Or jay < 0
      used_keys(5)\wait_release = 1
      raushier = 1
    EndIf 
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      MouseInput\RightButton_wait_release = 1
      raushier = 1
    EndIf
    
    If MouseInput\x >= #POS_BUTTON_OPTIONS_HOCH_X And MouseInput\x <= #POS_BUTTON_OPTIONS_HOCH_X + 32 And MouseInput\y >= #POS_BUTTON_OPTIONS_HOCH_Y And MouseInput\y <= #POS_BUTTON_OPTIONS_HOCH_Y + 32
      over_upbutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        If akt_option > 0
          akt_option = akt_option - 1
        EndIf
      EndIf
    Else
      over_upbutton = #False
    EndIf
    
    ;Mouse wheel scrolling
    If MouseInput\z > 0      
      akt_option = Max( 0, akt_option - 1 )
    ElseIf MouseInput\z < 0      
      akt_option = Min( #NR_OF_OPTIONS, akt_option + 1 )
    EndIf
    
    If MouseInput\x > #POS_BUTTON_OPTIONS_RUNTER_X And MouseInput\x < #POS_BUTTON_OPTIONS_RUNTER_X + 32 And MouseInput\y > #POS_BUTTON_OPTIONS_RUNTER_Y And MouseInput\y < #POS_BUTTON_OPTIONS_RUNTER_Y + 32
      over_downbutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        If akt_option < #NR_OF_OPTIONS
          akt_option = akt_option + 1
        EndIf
      EndIf
    Else
      over_downbutton = 0
    EndIf
    
    If MouseInput\x >= #POS_BUTTON_ESC_xx And MouseInput\x <= #POS_BUTTON_ESC_xx + 32 And MouseInput\y >= #POS_BUTTON_ESC_yy And MouseInput\y <= #POS_BUTTON_ESC_yy + 32
      over_exitbutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        raushier = 1
      EndIf
    Else
      over_exitbutton = 0
    EndIf
    
    If something_changed
      optionen_rahmen()
      get_actual_options()
      
      ; Display last few messages
      DrawOldMessages()
    
      ; Mit Maus gewaehlt ?
      mauszauber = 0
      Protected y.w = 52
      Protected aktuell.w = 1
      
      If MouseInput\x > 200 And MouseInput\x < 460
        For i = 1 To #anzz
          If MouseInput\y >= y And MouseInput\y <= y + yplus
            mauszauber = aktuell
          EndIf
          y = y + yplus
          aktuell = aktuell + 1
        Next
      EndIf
      
      If over_upbutton
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 6*32, 0, 31, 31)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 4*32, 0, 31, 31)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_BUTTON_OPTIONS_HOCH_X, #POS_BUTTON_OPTIONS_HOCH_Y)
      
      ; Unten
      If over_downbutton
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 7*32, 0, 31, 31)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 5*32, 0, 31, 31)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_BUTTON_OPTIONS_RUNTER_X, #POS_BUTTON_OPTIONS_RUNTER_Y)
      
      ; exit button
      If over_exitbutton = 1
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 3*32, 32, 31, 31)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 2*32, 32, 31, 31)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_BUTTON_ESC_xx, #POS_BUTTON_ESC_yy)
      
      end_screen()
    EndIf ; something_changed
    
  Until raushier = 1 Or jb(1) = 1
  If old_language <> language
    PreloadSkillTextSprites()
  EndIf
  
EndProcedure

Procedure optionen_rahmen()
  
  Shared akt_option, yplus, yplus2, mauszauber
  Protected x.w,y.w, i.w
  Protected temp_color.l
  
  ClearScreen(0)
  draw_plain_frame(-1)
  
  MyDrawText(250,19,message_text(76,language),RGB(255,255,255))
  
  ; Optionen darstellen
  x = 230
  y = 52
  
  For i = 1 To #anzz-3
    temp_color.l = RGB(255,255,255)  ; white
    If i = (#anzz+2)/2
      temp_color = RGB(1,255,1)  ; green
    EndIf
    If i = mauszauber
      temp_color = RGB(1,1,255)  ; blue
    EndIf
    MyDrawText(x,y,optionenliste(i + akt_option),temp_color)
    y = y + yplus
  Next
  
EndProcedure

; -------------------------------------------------------------------------------

Procedure oldload(name.s)
  
  Shared anfangszeit, nr_of_saves, gb_CallFromTitleScreen
  Protected i.w,j.w,k.w,x.w,y.w,numberOfLevels.w
  Protected *Item.item_type, itemID.w
  Protected number.w, status.w, duration.w
  Protected id.w, hp.w, numberOfRooms.w, numberOfTriggers.w, merch_count.w, amount.w
  Protected act_piece.w, numToLoad.w
  Protected fileID.q = ReadFile(#PB_Any, environment + "/" + name)
  If Not fileID
    fileID = ReadFile(#PB_Any, "./" + name)
  EndIf
  
  ;First reset players so nothing remains from our previous game!
  ResetPlayers()
  
  ;Failed to open file?
  If Not fileID
    message("MESSAGE_0406", #COLOR_RED)
    ProcedureReturn
  EndIf
  
  ;Check if Version matches
  If ReadString(fileID) <> #LASTCHANGE And #DEBUG_SWITCH_IGNORE_VERSION = #False
    message("MESSAGE_0320", #COLOR_RED)
    ProcedureReturn
  EndIf
  
  ;Check if monster checksum matches
;  If ReadQuad(fileID) <> MonsterCRC32Checksum
;    message("MESSAGE_1054", #COLOR_RED)
;    ProcedureReturn
;  EndIf
  
  nr_of_saves     = ReadWord(fileID)
  nr_of_players   = ReadWord(fileID)
  akt_spieler     = ReadWord(fileID)
  anfangszeit     = ReadString(fileID)
  
  PermutationSeed = ReadLong(fileID)
  InitializeItems( PermutationSeed )
  
  ;Load random number buffers
  For j = 0 To #buff_size
    spell_chance_buff(j) = ReadWord(fileID)
    critical_chance_buff(j) = ReadWord(fileID)
    damage_buff(j) = ReadWord(fileID)
    damage_buff2(j) = ReadWord(fileID)
    scroll_buff(j) = ReadWord(fileID)
    gold_buff(j) = ReadWord(fileID)
    god_bonus_buff(j) = ReadWord(fileID)
    boulder_buff(j) = ReadWord(fileID)
  Next
  PercentChanceSeed = ReadLong(fileID)
  CointossChanceSeed = ReadLong(fileID)
  HerbChanceSeed = ReadLong(fileID)
  CrysoliteChanceSeed = ReadLong(fileID)
  PowerLevelChanceSeed = ReadLong(fileID)
  BreakItemChanceSeed = ReadLong(fileID)
  ResistChanceSeed = ReadLong(fileID)
  MonsterSpawnChanceSeed = ReadLong(fileID)
  TreasureChanceSeed = ReadLong(fileID)
  FishingChanceSeed = ReadLong(fileID)
  AttackChanceSeed = ReadLong(fileID)
  LoreChanceSeed = ReadLong(fileID)
  AlchemyChanceSeed = ReadLong(fileID)
  ThamaturugyChanceSeed = ReadLong(fileID)
  
  ;Load random level seeds
  For i = 0 To #MAXLEVELS
    RandomLevelSeed(i) = ReadLong(fileID)
  Next
  
  ;Staff of the Coventant data
  NextStaffPiece = ReadByte(fileID)
  StaffPieceNumber = ReadByte(fileID)
  
  smalltraders = ReadByte(fileID)
  
  ;Clear all levels and free any allocated resources
  ForEach LabyrinthLevels()
    For x = 0 To LabyrinthLevels()\Size
      For y = 0 To LabyrinthLevels()\Size
        RemoveMonster(x, y, LabyrinthLevels())    ;Monsters have been dynamically allocated so have to be 
      Next                                        ;freed manually unless we risk a memory leak
    Next
  Next
  ClearList( LabyrinthLevels() )
  
  
  ;Load all levels
  numberOfLevels.w = ReadWord(fileID)
  For i = 0 To numberOfLevels-1
    Protected numberOfUnique.w
    Protected *LoadLevel.DungeonLevel = AddElement( LabyrinthLevels() )
    LoadingScreen("Loading dungeon levels (" + Str( (100.0 / numberOfLevels) * i) + "%)")
    
    ;Default dungeon data
    *LoadLevel\Size = ReadWord(fileID)
    *LoadLevel\Level = ReadWord(fileID)
    *LoadLevel\Entrance\x = ReadWord(fileID)
    *LoadLevel\Entrance\y = ReadWord(fileID)
    *LoadLevel\Exit\x = ReadWord(fileID)
    *LoadLevel\Exit\y = ReadWord(fileID)
    *LoadLevel\LevelCurse = ReadWord(fileID)
    For j = 0 To #NR_OF_MONSTERTYPES
      *LoadLevel\MonsterLeaders[j] = ReadByte(fileID)
    Next
    
    ;Standard floor and wall type for this level
    *LoadLevel\FloorType = ReadWord(fileID)
    *LoadLevel\WallType = ReadWord(fileID)
    
    ;Special level modifiers
    *LoadLevel\SpecialLevel = ReadWord(fileID)
    *LoadLevel\LevelModifiers = ReadWord(fileID)
    *LoadLevel\River = ReadByte(fileID)
    
    ;Traders and merchants
    *LoadLevel\SmallTrader = ReadWord(fileID)
    *LoadLevel\SkillTrader = ReadWord(fileID)
    
    ;Store level counters
    *LoadLevel\SpellBook = ReadByte(fileID)
    *LoadLevel\Cauldron = ReadByte(fileID)
    For j = 1 To nr_of_players
      *LoadLevel\PickPocket[j] = ReadByte(fileID)
    Next
    
    ;Read all tiles
    For j = 0 To *LoadLevel\Size
      For k = 0 To *LoadLevel\Size
        Protected *CurrentTile.laby_tile = GetTile(j, k, *LoadLevel)
        
        ;The tile itself
        *CurrentTile\feld = ReadWord(fileID)
        *CurrentTile\stat1 = ReadWord(fileID)
        *CurrentTile\stat2 = ReadWord(fileID)
        
        ;Any item
        If ReadByte(fileID)
          itemID = ReadWord(fileID)
          number = ReadWord(fileID)
          *Item = SpawnItem(ItemID, number)
          *Item\Status = ReadWord(fileID)
          *Item\PowerLevel = ReadWord(fileID)
          *Item\Durability = ReadWord(fileID)
          *ITem\Duration = ReadWord(fileID)
          *Item\Enchantments = ReadQuad(fileID)
          *Item\Identified = ReadByte(fileID)
          TileSetItem( j, k, *LoadLevel, *Item )
        EndIf
        
        ;Automap status
        SetAutomapTileExplored( j, k, *LoadLevel, ReadByte(fileID) )
        
        ;Is there a monster here as well?
        If ReadByte(fileID)
          Protected MonsterName$ = ReadString(fileID)
          id = GetMonsterIDByName(MonsterName$)            
          hp = ReadWord(fileID)
          status = ReadWord(fileID)
          duration = ReadWord(fileID)
          Protected *Monster.monster_type = SpawnMonster(j, k, *LoadLevel, id, hp, status, duration, #False, #False)
          *Monster\container = ReadWord(fileID)
          *Monster\item = ReadWord(fileID)
          *Monster\skilldrop = ReadWord(fileID)
          *Monster\Room = ReadWord(fileID)
          *Monster\Poison = ReadWord(fileID)
        EndIf
        
      Next
    Next
    
    ;Load rooms
    numberOfRooms = ReadByte(fileID)
    For j = 0 To numberOfRooms-1
      Protected *Room.room_type = AddElement( *LoadLevel\RoomList() )
      *Room\type = ReadWord(fileID)
      *Room\x = ReadWord(fileID)
      *Room\y = ReadWord(fileID)
      *Room\stat1 = ReadWord(fileID)
      *Room\stat2 = ReadWord(fileID)
      *Room\exit_x = ReadWord(fileID)
      *Room\exit_y = ReadWord(fileID)
      For k = 1 To #NR_OF_PLAYERS
        *Room\only_once[k] = ReadWord(fileID)
      Next
      *Room\visions = ReadWord(fileID)
      *Room\nr_in_level = ReadWord(fileID)
    Next
    
    ;Load triggers
    numberOfTriggers = ReadByte(fileID)
    For j = 0 To numberOfTriggers-1
      Protected *Trigger.trigger_struct = AddElement( *LoadLevel\Trigger() )
      *Trigger\x = ReadWord(fileID)
      *Trigger\y = ReadWord(fileID)
      *Trigger\target_x = ReadWord(fileID)
      *Trigger\target_y = ReadWord(fileID)
      *Trigger\signal = ReadWord(fileID)
      *Trigger\action = ReadWord(fileID)
      *Trigger\one_time = ReadByte(fileID)
    Next
    
    ;Load unique monster list
    numberOfUnique = ReadWord(fileID)
    For j = 0 To numberOfUnique-1
      *LoadLevel\MonsterExists(ReadString(fileID)) = #True
    Next
  Next
  
  ;Clear merchants
  ForEach Merchants()
    For i = 0 To #BACKPACK_LIMIT
      RemoveItem( Merchants()\Inventory[i] )         ;Free item pointers manually to prevent memory leaks
    Next
  Next
  ClearList( Merchants() )
  
  ;Load merchants
  merch_count.w = ReadWord(fileID)
  For j = 0 To merch_count-1
    AddElement(Merchants())
    Merchants()\face = ReadWord(fileID)
    For i = 0 To #BACKPACK_LIMIT
      If ReadByte(fileID)
        ItemID = ReadWord(fileID)
        Amount = ReadWord(fileID)
        
        Merchants()\Inventory[i] = SpawnItem(ItemID, Amount)
        Merchants()\Inventory[i]\Status = ReadWord(fileID)
        Merchants()\Inventory[i]\PowerLevel = ReadWord(fileID)
        Merchants()\Inventory[i]\Durability = ReadWord(fileID)
        Merchants()\Inventory[i]\Enchantments = ReadQuad(fileID)
        Merchants()\Inventory[i]\Identified = #True
      EndIf
    Next
  Next
  
  ;Load staffpieces
  For i = 1 To 10
    staffpieces(i) = ReadWord(fileID)
  Next
  
  ;Load monster extinction
  For i = 0 To nr_of_monsters_loaded
    monster(i)\IsExtinct = ReadByte(fileID)
  Next
  ;printN("l.nr_of_monsters_loaded: "+str(nr_of_monsters_loaded) )
  ;printN("l.filepos: " +str(Loc(fileID) ) )
  
  ;Load players
  For i = 1 To nr_of_players
    Protected nr_of_curses.b
    LoadingScreen("Loading player data (" + Str( (100.0 / nr_of_players) * i) + "%)")
    
    spieler(i)\Status = ReadWord(fileID)
    spieler(i)\verifikation = ReadString(fileID)
    spieler(i)\Name = ReadString(fileID)   
    
    ;Which level are we on?
    SelectElement(LabyrinthLevels(), ReadWord(fileID) - 1)
    spieler(i)\InLevel = LabyrinthLevels()
    
    spieler(i)\skill_points = ReadWord(fileID)
    spieler(i)\Maennchen = ReadWord(fileID)
    spieler(i)\Mousepointer = ReadWord(fileID)
    spieler(i)\Lifepoints = ReadWord(fileID)
    spieler(i)\LifeLimit = ReadWord(fileID)
    spieler(i)\MaxLifepoints = ReadWord(fileID)
    spieler(i)\LifeGain = ReadWord(fileID)
    spieler(i)\Mana = ReadWord(fileID)
    spieler(i)\ManaLimit = ReadWord(fileID)
    spieler(i)\MaxMana = ReadWord(fileID)
    spieler(i)\ManaGain = ReadWord(fileID)
    spieler(i)\Attack = ReadWord(fileID)
    spieler(i)\Dexterity = ReadWord(fileID)
    spieler(i)\DexterityLimit = ReadWord(fileID)
    spieler(i)\Strength = ReadWord(fileID)
    spieler(i)\StrengthLimit = ReadWord(fileID)
    spieler(i)\MaxSpeed = ReadWord(fileID)
    spieler(i)\Speed = ReadWord(fileID)
    spieler(i)\SpeedLimit = ReadWord(fileID)
    spieler(i)\Perception = ReadWord(fileID)
    spieler(i)\PerceptionLimit = ReadWord(fileID)
    spieler(i)\Luck_score = ReadWord(fileID)
    spieler(i)\LuckLimit = ReadWord(fileID)
    spieler(i)\Power_score = ReadWord(fileID)
    spieler(i)\PowerLimit = ReadWord(fileID)
    spieler(i)\Circle = ReadWord(fileID)
    spieler(i)\gold = ReadLong(fileID)
    spieler(i)\magic_resistance = ReadWord(fileID)
    spieler(i)\poison_resistance = ReadWord(fileID)
    spieler(i)\fire_resistance = ReadWord(fileID)
    spieler(i)\cold_resistance = ReadWord(fileID)
    spieler(i)\lightning_resistance = ReadWord(fileID)
    spieler(i)\spellweaving = ReadWord(fileID)
    spieler(i)\style = ReadWord(fileID)
    spieler(i)\light = ReadWord(fileID)
    spieler(i)\Hunger = ReadWord(fileID)
    spieler(i)\Durst = ReadWord(fileID)
    spieler(i)\betrunken = ReadWord(fileID)
    spieler(i)\weisheit = ReadWord(fileID)
    spieler(i)\schleichen = ReadWord(fileID)
    spieler(i)\charge = ReadWord(fileID)
    
    ;Load each curse
    nr_of_curses = ReadByte(fileID)
    For j = 1 To nr_of_curses
      AddElement(spieler(i)\CurseList())
      spieler(i)\CurseList()\CurseID = ReadWord(fileID)
      spieler(i)\CurseList()\Duration = ReadWord(fileID)
    Next
    
    spieler(i)\krankheit = ReadWord(fileID)
    spieler(i)\krankheitdauer = ReadWord(fileID)
    spieler(i)\poison = ReadWord(fileID)
    spieler(i)\verhungern = ReadWord(fileID)
    spieler(i)\verdursten = ReadWord(fileID)
    spieler(i)\lifepointgegenstand = ReadWord(fileID)
    spieler(i)\managegenstand = ReadWord(fileID)
    spieler(i)\staerkegegenstand = ReadWord(fileID)
    spieler(i)\zugweitegegenstand = ReadWord(fileID)
    spieler(i)\dexteritygegenstand = ReadWord(fileID)
    spieler(i)\gluecksgegenstand = ReadWord(fileID)
    spieler(i)\bogentreffergegenstand = ReadWord(fileID)
    spieler(i)\bogenschadengegenstand = ReadWord(fileID)
    spieler(i)\powergegenstand = ReadWord(fileID)
    spieler(i)\perceptiongegenstand = ReadWord(fileID)
    spieler(i)\attackgegenstand = ReadWord(fileID)
    spieler(i)\stealthgegenstand = ReadWord(fileID)
    spieler(i)\damagegegenstand = ReadWord(fileID)
    spieler(i)\lichtgegenstand = ReadWord(fileID)
    spieler(i)\diebstahlgegenstand = ReadWord(fileID)
    spieler(i)\goblinlehre = ReadWord(fileID)
    spieler(i)\spinnenlehre = ReadWord(fileID)
    spieler(i)\untotenlehre = ReadWord(fileID)
    spieler(i)\pflanzenlehre = ReadWord(fileID)
    spieler(i)\tierkunde = ReadWord(fileID)
    spieler(i)\demonlore = ReadByte(fileID)
    spieler(i)\fallenlehre = ReadWord(fileID)
    spieler(i)\giftlehre = ReadWord(fileID)
    spieler(i)\pos_zaubermenue = ReadWord(fileID)
    spieler(i)\pos_experience = ReadWord(fileID)
    spieler(i)\dumm = ReadWord(fileID)
    spieler(i)\face = ReadWord(fileID)
    spieler(i)\hinterhalt = ReadWord(fileID)
    spieler(i)\udjat_ben = ReadWord(fileID)
    spieler(i)\akt_zauber = ReadWord(fileID)
    spieler(i)\schule = ReadWord(fileID)
    spieler(i)\moves = ReadWord(fileID)
    spieler(i)\anker_x = ReadWord(fileID)
    spieler(i)\anker_y = ReadWord(fileID)
    spieler(i)\anker_level = ReadWord(fileID)
    
    spieler(i)\cause_of_death = ReadWord(fileID)
    spieler(i)\cause_of_death_monster = ReadWord(fileID)
    spieler(i)\character_x = ReadWord(fileID)
    spieler(i)\character_y = ReadWord(fileID)
    For act_piece = 1 To 9
      spieler(i)\staff_pieces[act_piece] = ReadWord(fileID)
    Next
    spieler(i)\creature_typ = ReadWord(fileID)
    spieler(i)\creature_schaden_min = ReadWord(fileID)
    spieler(i)\creature_schaden_max = ReadWord(fileID)
    spieler(i)\in_water = ReadWord(fileID)
    spieler(i)\ConsecutiveMisses = ReadWord(fileID)
    
    ;Read statistics
    spieler(i)\Statistics\ItemsDrunk = ReadWord(fileID)
    spieler(i)\Statistics\ItemsEaten = ReadWord(fileID)
    spieler(i)\Statistics\MaxLevel = ReadWord(fileID)
    spieler(i)\Statistics\MonstersKilled = ReadLong(fileID)
    spieler(i)\Statistics\RoomsExplored = ReadWord(fileID)
    spieler(i)\Statistics\SanctumsUsed = ReadWord(fileID)
    spieler(i)\Statistics\SecretDoorsFound = ReadWord(fileID)
    spieler(i)\Statistics\SpellsCast = ReadWord(fileID)
    spieler(i)\Statistics\TotalGold = ReadLong(fileID)
    spieler(i)\Statistics\TotalSteps = ReadLong(fileID)
    spieler(i)\Statistics\TrapsDisarmed = ReadWord(fileID)
    spieler(i)\Statistics\WishesUsed = ReadWord(fileID)
    
    ;Read old turns for time travel
    numToLoad = ReadWord(fileID)
    For j = 0 To numToLoad-1
      AddElement(spieler(i)\OldTurns())
      With spieler(i)\OldTurns()
        \Pos\x = ReadWord(fileID)
        \Pos\y = ReadWord(fileID)
        \Level = ReadWord(fileID)
        \Life = ReadWord(fileID)
        \MaxLife = ReadWord(fileID)
        \Mana = ReadWord(fileID)
        \MaxMana = ReadWord(fileID)
        \Poison = ReadWord(fileID)
        \Disease = ReadWord(fileID)
        \DiseaseDuration = ReadWord(fileID)
        \Drunk = ReadWord(fileID)
        \Hunger = ReadWord(fileID)
        \Thirst = ReadWord(fileID)
        \Facing = ReadByte(fileID)
      EndWith
    Next
    
    ;Active spells
    numToLoad = ReadWord(fileID)
    For j = 0 To numToLoad-1
      AddElement( spieler(i)\Enchantments() )
      With spieler(i)\Enchantments()
        \SpellID = ReadWord(fileID)
        \Power = ReadWord(fileID)
        \Duration = ReadWord(fileID)
        \Source = ReadWord(fileID)
      EndWith
    Next
    
    ;Skills known
    For j = 1 To #ANZ_SKILLS
      skills(j,i)\gewaehlt = ReadWord(fileID)
    Next
    
    ;Inventory
    For j = 1 To #BACKPACK_LIMIT
      If ReadByte(fileID)
        ItemID = ReadWord(fileID)
        Amount = ReadWord(fileID)
        
        spieler(i)\inventory[j] = SpawnItem(ItemID, Amount)
        spieler(i)\inventory[j]\Status = ReadWord(fileID)
        spieler(i)\inventory[j]\PowerLevel = ReadWord(fileID)
        spieler(i)\inventory[j]\Durability = ReadWord(fileID)
        spieler(i)\inventory[j]\Duration = ReadWord(fileID)
        spieler(i)\inventory[j]\Enchantments = ReadQuad(fileID)
        spieler(i)\inventory[j]\Equipped = ReadByte(fileID)
        spieler(i)\inventory[j]\Identified = ReadByte(fileID)
      EndIf
    Next
    
    ;Spells known
    For j = 1 To #NR_OF_SPELLS
      learned(i,j) = ReadWord(fileID)
      
      For k = 0 To #MAXLEVELS
        SpellLimit(j, i, k) = ReadByte(fileID)
      Next
    Next
    
    For j = 0 To #ANZ_GEGENSTAENDE
      spieler(akt_spieler)\know_item[j] = ReadByte(fileID)
    Next
    
    ;Quickbar
    For j = 1 To #MAX_QUICKBAR
      spieler(i)\Quickbar[j]\Type = ReadByte(fileID)
      spieler(i)\Quickbar[j]\Content = ReadWord(fileID)
    Next
    
  Next ; nr_of_players
  
  message("MESSAGE_0299",#COLOR_WHITE)
  CloseFile(fileID)
  
  ;Begin playing
  los_matrix(0, 0) ;clear los chache
  
  gb_CallFromTitleScreen = 0
  GameState = #GAMESTATE_INITIALIZE_GAME
  
EndProcedure

; -------------------------------------------------------------------------------

Procedure oldsave(name.s)
  
  Shared anfangszeit, anz_levels, nr_of_saves
  Protected i.w,j.w,k.w, act_piece.w
  
  If CreateFile(0, environment + "/" + name)
    WriteStringN(0, #LASTCHANGE)
    
    ;CRC32 Checksum
;    WriteQuad(0, MonsterCRC32Checksum)
    
    nr_of_saves = nr_of_saves + 1
    WriteWord(0,nr_of_saves)
    WriteWord(0,nr_of_players)
    WriteWord(0,akt_spieler)
    WriteStringN(0,anfangszeit)
    
    ;Save seed for permutations
    WriteLong(0, PermutationSeed)
    
    ;Save random number buffer
    For j = 0 To #buff_size
      WriteWord(0,spell_chance_buff(j))
      WriteWord(0,critical_chance_buff(j))
      WriteWord(0,damage_buff(j))
      WriteWord(0,damage_buff2(j))
      WriteWord(0,scroll_buff(j))
      WriteWord(0,gold_buff(j))
      WriteWord(0,god_bonus_buff(j))
      WriteWord(0,boulder_buff(j))
    Next
    WriteLong(0, PercentChanceSeed)
    WriteLong(0, CointossChanceSeed)
    WriteLong(0, HerbChanceSeed)
    WriteLong(0, CrysoliteChanceSeed)
    WriteLong(0, PowerLevelChanceSeed)
    WriteLong(0, BreakItemChanceSeed)
    WriteLong(0, ResistChanceSeed)
    WriteLong(0, MonsterSpawnChanceSeed)
    WriteLong(0, TreasureChanceSeed)
    WriteLong(0, FishingChanceSeed)
    WriteLong(0, AttackChanceSeed)
    WriteLong(0, LoreChanceSeed)
    WriteLong(0, AlchemyChanceSeed)
    WriteLong(0, ThamaturugyChanceSeed)
    
    
    ;Save random seeds for level generation
    For i = 0 To #MAXLEVELS
      WriteLong(0, RandomLevelSeed(i))
    Next
    
    ;Staff of the Coventant data
    WriteByte(0, NextStaffPiece)
    WriteByte(0, StaffPieceNumber)
    
    WriteByte(0, smalltraders)
    
    ;Write number of levels we are about to save
    WriteWord(0 , ListSize(LabyrinthLevels()) )
    
    ;Save each level that has been generated so far
    ForEach LabyrinthLevels() 
      LoadingScreen("Saving world (" + Str( (100.0 / ListSize(LabyrinthLevels())) * ListIndex(LabyrinthLevels())) + "%)")
      
      ;Default dungeon data
      WriteWord(0, LabyrinthLevels()\Size)
      WriteWord(0, LabyrinthLevels()\Level)
      WriteWord(0, LabyrinthLevels()\Entrance\x)
      WriteWord(0, LabyrinthLevels()\Entrance\y)
      WriteWord(0, LabyrinthLevels()\Exit\x)
      WriteWord(0, LabyrinthLevels()\Exit\y)
      WriteWord(0, LabyrinthLevels()\LevelCurse)
      For i = 0 To #NR_OF_MONSTERTYPES
        WriteByte(0, LabyrinthLevels()\MonsterLeaders[i])
      Next
      
      ;Standard floor and wall type for this level
      WriteWord(0, LabyrinthLevels()\FloorType)
      WriteWord(0, LabyrinthLevels()\WallType)
      
      ;Special level modifiers
      WriteWord(0, LabyrinthLevels()\SpecialLevel)
      WriteWord(0, LabyrinthLevels()\LevelModifiers)
      WriteByte(0, LabyrinthLevels()\River)
      
      ;Traders and merchants
      WriteWord(0, LabyrinthLevels()\SmallTrader)
      WriteWord(0, LabyrinthLevels()\SkillTrader)
      
      ;Store level counters
      WriteByte(0, LabyrinthLevels()\SpellBook)
      WriteByte(0, LabyrinthLevels()\Cauldron)
      For i = 1 To nr_of_players
        WriteByte(0, LabyrinthLevels()\PickPocket[i])
      Next
      
      ;Save all tiles
      For j = 0 To LabyrinthLevels()\Size
        For k = 0 To LabyrinthLevels()\Size
          
          ;Save the tile itself
          WriteWord(0, GetTile(j,k, LabyrinthLevels())\feld)
          WriteWord(0, GetTile(j,k, LabyrinthLevels())\stat1)
          WriteWord(0, GetTile(j,k, LabyrinthLevels())\stat2)
          
          ;Save item (if any)
          Protected *Item.item_type = GetTileItem(j, k, LabyrinthLevels())
          If *Item
            WriteByte(0, #True)       ;Item on this tile
            WriteWord(0, *Item\ItemID)
            WriteWord(0, *Item\Amount)
            WriteWord(0, *Item\Status)
            WriteWord(0, *Item\PowerLevel)
            WriteWord(0, *Item\Durability)
            WriteWord(0, *Item\Duration)
            WriteQuad(0, *Item\Enchantments)
            WriteByte(0, *Item\Identified)
          Else
            WriteByte(0, #False)      ;No item on this tile
          EndIf
          
          ;Automap status
          WriteByte(0, AutomapTileIsExplored(j, k, LabyrinthLevels()))
          
          ;Save monster (if any)
          Protected *Monster.monster_type = GetTileMonster(j, k, LabyrinthLevels())
          If *Monster And Not *Monster\mainmonster
            WriteByte(0, #True)       ;Monster on this tile
            WriteStringN(0, monster(*Monster\number)\name[1])
            WriteWord(0, *Monster\hp)
            WriteWord(0, *Monster\status)
            WriteWord(0, *Monster\duration)
            WriteWord(0, *Monster\container)
            WriteWord(0, *Monster\item)
            WriteWord(0, *Monster\skilldrop)
            WriteWord(0, *Monster\room)
            WriteWord(0, *Monster\Poison)
          Else
            WriteByte(0, #False)      ;No monster on this tile
          EndIf
        Next
      Next
      
      ;Save rooms
      WriteByte( 0, ListSize( LabyrinthLevels()\RoomList() ) )
      ForEach LabyrinthLevels()\RoomList()
        Protected *Room.room_type = LabyrinthLevels()\RoomList()
        WriteWord(0, *Room\type)
        WriteWord(0, *Room\x)
        WriteWord(0, *Room\y)
        WriteWord(0, *Room\stat1)
        WriteWord(0, *Room\stat2)
        WriteWord(0, *Room\exit_x)
        WriteWord(0, *Room\exit_y)
        For k = 1 To #NR_OF_PLAYERS
          WriteWord(0, *Room\only_once[k])
        Next
        WriteWord(0, *Room\visions)
        WriteWord(0, *Room\nr_in_level)
      Next
      
      ;Save triggers
      WriteByte( 0, ListSize( LabyrinthLevels()\Trigger() ) )
      ForEach LabyrinthLevels()\Trigger()
        Protected *Trigger.trigger_struct = LabyrinthLevels()\Trigger()
        WriteWord(0, *Trigger\x)
        WriteWord(0, *Trigger\y)
        WriteWord(0, *Trigger\target_x)
        WriteWord(0, *Trigger\target_y)
        WriteWord(0, *Trigger\signal)
        WriteWord(0, *Trigger\action)
        WriteByte(0, *Trigger\one_time)
      Next
      
      ;Save unique monsters
      WriteWord(0, MapSize(LabyrinthLevels()\MonsterExists()))
      ForEach LabyrinthLevels()\MonsterExists()
        WriteStringN( 0, MapKey(LabyrinthLevels()\MonsterExists()) )
      Next
    Next
    
    ;Save Merchants
    WriteWord(0,ListSize(Merchants()))
    ForEach Merchants()
      WriteWord(0,Merchants()\face)
      For i = 0 To #BACKPACK_LIMIT
        If Merchants()\Inventory[i]
          *Item = Merchants()\Inventory[i]
          WriteByte(0, #True)  ;Valid item in this slot
          WriteWord(0, *Item\ItemID)
          WriteWord(0, *Item\Amount)
          WriteWord(0, *Item\Status)
          WriteWord(0, *Item\PowerLevel)
          WriteWord(0, *Item\Durability)
          WriteQuad(0, *Item\Enchantments)
        Else
          WriteByte(0, #False) ;No item in this slot
        EndIf
      Next
    Next
    
    ;Save staffpieces
    For i = 1 To 10
      WriteWord(0,staffpieces(i))
    Next
    ;Save monster extinction
    For i = 0 To nr_of_monsters_loaded
      WriteByte(0, monster(i)\IsExtinct)
    Next
    
    ;printN("s.nr_of_monsters_loaded: "+str(nr_of_monsters_loaded))
    ;printN("s.filepos: " +str(Loc(0) ) )
    ;Save players
    For i = 1 To nr_of_players
      LoadingScreen("Saving player data (" + Str( (100.0 / nr_of_players) * i) + "%)")
      WriteWord(0,spieler(i)\Status)
      WriteStringN(0,spieler(i)\verifikation)
      WriteStringN(0,spieler(i)\Name)
      WriteWord(0,spieler(i)\InLevel\Level)
      WriteWord(0,spieler(i)\skill_points)
      WriteWord(0,spieler(i)\Maennchen)
      WriteWord(0,spieler(i)\Mousepointer)
      WriteWord(0,spieler(i)\Lifepoints)
      WriteWord(0,spieler(i)\LifeLimit)
      WriteWord(0,spieler(i)\MaxLifepoints)
      WriteWord(0,spieler(i)\LifeGain)
      WriteWord(0,spieler(i)\Mana)
      WriteWord(0,spieler(i)\ManaLimit)
      WriteWord(0,spieler(i)\MaxMana)
      WriteWord(0,spieler(i)\ManaGain)
      WriteWord(0,spieler(i)\Attack)
      WriteWord(0,spieler(i)\Dexterity)
      WriteWord(0,spieler(i)\DexterityLimit)
      WriteWord(0,spieler(i)\Strength)
      WriteWord(0,spieler(i)\StrengthLimit)
      WriteWord(0,spieler(i)\MaxSpeed)
      WriteWord(0,spieler(i)\Speed)
      WriteWord(0,spieler(i)\SpeedLimit)
      WriteWord(0,spieler(i)\Perception)
      WriteWord(0,spieler(i)\PerceptionLimit)
      WriteWord(0,spieler(i)\Luck_score)
      WriteWord(0,spieler(i)\LuckLimit)
      WriteWord(0,spieler(i)\Power_score)
      WriteWord(0,spieler(i)\PowerLimit)
      WriteWord(0,spieler(i)\Circle)
      WriteLong(0,spieler(i)\gold)
      WriteWord(0,spieler(i)\magic_resistance)
      WriteWord(0,spieler(i)\poison_resistance)
      WriteWord(0,spieler(i)\fire_resistance)
      WriteWord(0,spieler(i)\cold_resistance)
      WriteWord(0,spieler(i)\lightning_resistance)
      WriteWord(0,spieler(i)\spellweaving)
      WriteWord(0,spieler(i)\style)
      WriteWord(0,spieler(i)\light)
      WriteWord(0,spieler(i)\Hunger)
      WriteWord(0,spieler(i)\Durst)
      WriteWord(0,spieler(i)\betrunken)
      WriteWord(0,spieler(i)\weisheit)
      WriteWord(0,spieler(i)\schleichen)
      WriteWord(0,spieler(i)\charge)
      
      ;Save each curse
      WriteByte(0, ListSize(spieler(i)\CurseList()))
      ForEach spieler(i)\CurseList()
        WriteWord(0, spieler(i)\CurseList()\CurseID)
        WriteWord(0, spieler(i)\CurseList()\Duration)
      Next
      
      WriteWord(0,spieler(i)\krankheit)
      WriteWord(0,spieler(i)\krankheitdauer)
      WriteWord(0,spieler(i)\poison)
      WriteWord(0,spieler(i)\verhungern)
      WriteWord(0,spieler(i)\verdursten)
      WriteWord(0,spieler(i)\lifepointgegenstand)
      WriteWord(0,spieler(i)\managegenstand)
      WriteWord(0,spieler(i)\staerkegegenstand)
      WriteWord(0,spieler(i)\zugweitegegenstand)
      WriteWord(0,spieler(i)\dexteritygegenstand)
      WriteWord(0,spieler(i)\gluecksgegenstand)
      WriteWord(0,spieler(i)\bogentreffergegenstand)
      WriteWord(0,spieler(i)\bogenschadengegenstand)
      WriteWord(0,spieler(i)\powergegenstand)
      WriteWord(0,spieler(i)\perceptiongegenstand)
      WriteWord(0,spieler(i)\attackgegenstand)
      WriteWord(0,spieler(i)\stealthgegenstand)
      WriteWord(0,spieler(i)\damagegegenstand)
      WriteWord(0,spieler(i)\lichtgegenstand)
      WriteWord(0,spieler(i)\diebstahlgegenstand)
      WriteWord(0,spieler(i)\goblinlehre)
      WriteWord(0,spieler(i)\spinnenlehre)
      WriteWord(0,spieler(i)\untotenlehre)
      WriteWord(0,spieler(i)\pflanzenlehre)
      WriteWord(0,spieler(i)\tierkunde)
      WriteByte(0,spieler(i)\demonlore)
      WriteWord(0,spieler(i)\fallenlehre)
      WriteWord(0,spieler(i)\giftlehre)
      WriteWord(0,spieler(i)\pos_zaubermenue)
      WriteWord(0,spieler(i)\pos_experience)
      WriteWord(0,spieler(i)\dumm)
      WriteWord(0,spieler(i)\face)
      WriteWord(0,spieler(i)\hinterhalt)
      WriteWord(0,spieler(i)\udjat_ben)
      WriteWord(0,spieler(i)\akt_zauber)
      WriteWord(0,spieler(i)\schule)
      WriteWord(0,spieler(i)\moves)
      WriteWord(0,spieler(i)\anker_x)
      WriteWord(0,spieler(i)\anker_y)
      WriteWord(0,spieler(i)\anker_level)
      WriteWord(0,spieler(i)\cause_of_death)
      WriteWord(0,spieler(i)\cause_of_death_monster)
      WriteWord(0,spieler(i)\character_x)
      WriteWord(0,spieler(i)\character_y)
      For act_piece = 1 To 9
        WriteWord(0,spieler(i)\staff_pieces[act_piece])
      Next
      WriteWord(0,spieler(i)\creature_typ)
      WriteWord(0,spieler(i)\creature_schaden_min)
      WriteWord(0,spieler(i)\creature_schaden_max)
      WriteWord(0,spieler(i)\in_water)
      WriteWord(0,spieler(i)\ConsecutiveMisses)
      
      ;Statistics
      WriteWord(0,spieler(i)\Statistics\ItemsDrunk)
      WriteWord(0,spieler(i)\Statistics\ItemsEaten)
      WriteWord(0,spieler(i)\Statistics\MaxLevel)
      WriteLong(0,spieler(i)\Statistics\MonstersKilled)
      WriteWord(0,spieler(i)\Statistics\RoomsExplored)
      WriteWord(0,spieler(i)\Statistics\SanctumsUsed)
      WriteWord(0,spieler(i)\Statistics\SecretDoorsFound)
      WriteWord(0,spieler(i)\Statistics\SpellsCast)
      WriteLong(0,spieler(i)\Statistics\TotalGold)
      WriteLong(0,spieler(i)\Statistics\TotalSteps)
      WriteWord(0,spieler(i)\Statistics\TrapsDisarmed)
      WriteWord(0,spieler(i)\Statistics\WishesUsed)
      
      ;Save old turns for time travel
      WriteWord(0, ListSize(spieler(i)\OldTurns()))
      ForEach spieler(i)\OldTurns()
        With spieler(i)\OldTurns()
          WriteWord(0, \Pos\x)
          WriteWord(0, \Pos\y)
          WriteWord(0, \Level)
          WriteWord(0, \Life)
          WriteWord(0, \MaxLife)
          WriteWord(0, \Mana)
          WriteWord(0, \MaxMana)
          WriteWord(0, \Poison)
          WriteWord(0, \Disease)
          WriteWord(0, \DiseaseDuration)
          WriteWord(0, \Drunk)
          WriteWord(0, \Hunger)
          WriteWord(0, \Thirst)
          WriteByte(0, \Facing)
        EndWith
      Next
      
      ;Active spells
      WriteWord( 0, ListSize(spieler(i)\Enchantments()) )
      ForEach spieler(i)\Enchantments()
        With spieler(i)\Enchantments()
          WriteWord(0, \SpellID)
          WriteWord(0, \Power)
          WriteWord(0, \Duration)
          WriteWord(0, \Source)
        EndWith
      Next
      
      ;Skills known
      For j = 1 To #ANZ_SKILLS
        WriteWord(0,skills(j,i)\gewaehlt)
      Next
      
      ;Inventory
      For j = 1 To #BACKPACK_LIMIT
        
        ;Is there an item in this slot?
        If Not spieler(i)\inventory[j]
          WriteByte(0, #False)
          Continue
        EndIf
        
        ;There is an item here!
        WriteByte(0, #True)
        
        WriteWord(0, spieler(i)\Inventory[j]\ItemID)
        WriteWord(0, spieler(i)\Inventory[j]\Amount)
        WriteWord(0, spieler(i)\Inventory[j]\Status)
        WriteWord(0, spieler(i)\Inventory[j]\PowerLevel)
        WriteWord(0, spieler(i)\Inventory[j]\Durability)
        WriteWord(0, spieler(i)\Inventory[j]\Duration)
        WriteQuad(0, spieler(i)\Inventory[j]\Enchantments)
        WriteByte(0, spieler(i)\Inventory[j]\Equipped)
        WriteByte(0, spieler(i)\Inventory[j]\Identified)
      Next
      
      ;Spells known
      For j = 1 To #NR_OF_SPELLS
        WriteWord(0, learned(i,j))
        
        For k = 0 To #MAXLEVELS
          WriteByte(0, SpellLimit(j, i, k))
        Next
      Next
      
      For j = 0 To #ANZ_GEGENSTAENDE
        WriteByte(0, spieler(akt_spieler)\know_item[j] )
      Next
      
      ;Quickbar
      For j = 1 To #MAX_QUICKBAR
        WriteByte(0, spieler(i)\Quickbar[j]\Type)
        WriteWord(0, spieler(i)\Quickbar[j]\Content)
      Next
      
    Next
    
    ;All finished!
    CloseFile(0)
    
    ;Save screenshot
    UsePNGImageEncoder()
    laby_screen(#False)
    Protected screenshotID.i = GrabSprite( #PB_Any, 0, 0, 640, 480 ) 
    SaveSprite( screenshotID,  environment + "/screenshot_" + name + ".png", #PB_ImagePlugin_PNG )
    FreeSprite(screenshotID)
    ClearScreen( 0 )
  Else
    message("MESSAGE_0407",#COLOR_RED)
  EndIf
  
  message("MESSAGE_0298",#COLOR_WHITE)
  
EndProcedure


; IDE Options = PureBasic 4.60 (Windows - x64)
; CursorPosition = 570
; FirstLine = 509
; Folding = --
; EnableXP
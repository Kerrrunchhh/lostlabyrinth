;Global NewMap ModuleMusic.s()
Global NewMap SoundMap.i()

; --------------------------------------------------------------------------------
;Play a sound effect
Procedure LabyPlaySound(SoundID.i, RelativeVolume.f = 1.0)
  
  If Options\SoundVolume And IsSound(SoundID)
    PlaySound(SoundID, #PB_Sound_MultiChannel, Options\SoundVolume*RelativeVolume)
  EndIf
  
EndProcedure


; ---------------------------------------------------------------------------------------
; This procedure stops the current music and begins playing the specified song
; It is safe to use and checks if the specified module has been correctly loaded
Procedure LabyPlayMusic(MusicID.w, ForceReset.b = #True)
  Static CurrentPlaying.w = -1
  Static OldPattern.w = -1, OldRow.w
  Protected Pattern.w, Row.w

  ;Compiler switch to disable music
  CompilerIf #DEBUG_SWITCH_DISABLE_MUSIC
    ProcedureReturn
  CompilerEndIf
  
  If (MusicID > 0) And
     (MusicID < #COMPILER_OGG_MUSIC_START) And
     ( Not IsMusic(MusicID) )
    LOG_WARNING("Trying to play invalid music with ID: " + Str(MusicID))
    ProcedureReturn
  EndIf
  
  CompilerIf Not #EXTENDED_VERSION
    If MusicID >= #COMPILER_EXTENDED_MUSIC_START
      ProcedureReturn
    EndIf
  CompilerEndIf
  
  ;Only play music if music is enabled
  If Not Options\MusicVolume
    ProcedureReturn
  EndIf
  
  ;Already playing this music?
  If CurrentPlaying = MusicID And Not ForceReset
    ProcedureReturn
  EndIf
  
  ;music restart mode for PB can't loop module music
  If MusicID = < 0
    If CurrentPlaying > 0 And CurrentPlaying < #COMPILER_OGG_MUSIC_START ;music IS module
      Pattern = GetMusicPosition(CurrentPlaying)
      Row = GetMusicRow(CurrentPlaying)
      ;PrintN("Music Position: "+Str(Pattern)+":"+Str(Row))
      If Pattern = OldPattern And Row = OldRow ;same position so module HAS ended
        SetMusicPosition(CurrentPlaying, 0)
        OldPattern = -1
        LOG_DEBUG("restart mod music: "+Str(MusicID))
      Else
        OldPattern = Pattern
        OldRow = Row
      EndIf  
    EndIf
    ProcedureReturn
  EndIf

  ;Stop any existing playing music
  StopMusic(#PB_Any)
  StopSound(#PB_Any)
  OldPattern = -1
  
  Protected mname$
  ForEach SoundMap()
    If SoundMap() = MusicID
      mname$ = MapKey(SoundMap())
      Break
    EndIf
  Next  
  ;Play the soundtrack
  If MusicID < #COMPILER_OGG_MUSIC_START
    LOG_DEBUG("play mod music: "+mname$+" = "+Str(MusicID))
    MusicVolume(MusicID, Options\MusicVolume)
    PlayMusic(MusicID)
  Else
    LOG_DEBUG("play ogg music: "+mname$+" = "+Str(MusicID))
    PlaySound(MusicID, #PB_Sound_MultiChannel | #PB_Sound_Loop, Options\MusicVolume)
  EndIf
  LOG_DEBUG("music vol.: "+Str(Options\MusicVolume))
  
  CurrentPlaying = MusicID
  
EndProcedure

; ---------------------------------------------------------------------------------------
Procedure LabyLoadSound( SoundID.i, FileName$, Flags.i = 0 )
  Protected LoadID.i
  
  ;Is sound already loaded?
  If FindMapElement(SoundMap(), FileName$)
    SoundID = SoundMap()
    ProcedureReturn SoundMap()
  EndIf
  
  ;Try loading the sound!
  LoadID = LoadSound(SoundID, FileName$, Flags)
  
  ;Did we succeed?
  If Not LoadID
    LOG_WARNING("Could not load sound: " + FileName$)
    ProcedureReturn #Null
  EndIf
  
  ;Dynamic SoundID?
  If SoundID = #PB_Any
    SoundID = LoadID
  EndIf
  
  ;All OK!
  SoundMap(FileName$) = SoundID
  ProcedureReturn SoundID
EndProcedure

; ---------------------------------------------------------------------------------------
Procedure LabyLoadMusic( musicID.w, filePath$ )
  Static numLoaded = 1
  numLoaded + 1

  LoadingScreen("Loading music "+ Str(numLoaded) + "/" + Str(#NR_OF_MUSIC))
  
  If Not LoadMusic( musicID,  filePath$)  ;, #PB_Sound_Streaming )      ;Load as a streaming ogg sound
    LOG_WARNING("Unable to load music: " + filePath$);  
  EndIf
  SoundMap(filePath$) = musicID
EndProcedure


; ---------------------------------------------------------------------------------------

Procedure load_sounds( *Thread )
  
  If Options\MulticoreEnabled
    LOG_DEBUG("Loading sounds in own thread...")
  Else
    LoadingScreen("Loading audio...")
  EndIf
  
  If Not InitSound()
    LOG_WARNING("Unable to initialize sound!")
    Options\SoundVolume = 0
    Options\MusicVolume = 0
    ProcedureReturn
  EndIf  
  
  ;Enable loading of OGG files
  UseOGGSoundDecoder()
  UseFLACSoundDecoder()
  
  ; load sounds
  LabyLoadSound( #SOUND_BLOW1, "sounds/blow1.wav" )
  LabyLoadSound( #SOUND_BLOW2, "sounds/blow2.wav" )
  LabyLoadSound( #SOUND_BLOW3, "sounds/blow3.wav" )
  LabyLoadSound( #SOUND_BLOW4, "sounds/blow4.wav" )
  LabyLoadSound( #SOUND_BLOW5, "sounds/blow5.wav" )
  LabyLoadSound( #SOUND_BLOW6, "sounds/blow6.wav" )
  LabyLoadSound( #SOUND_BLOW7, "sounds/blow7.wav" )
  LabyLoadSound( #SOUND_BLOW8, "sounds/blow8.wav" )
  LabyLoadSound( #SOUND_BLOW9, "sounds/blow9.wav" )
  LabyLoadSound( #SOUND_BLOW10, "sounds/blow10.wav" )
  LabyLoadSound( #SOUND_BLOW11, "sounds/blow11.wav" )
  LabyLoadSound( #SOUND_BLOW12, "sounds/blow12.wav" )
  LabyLoadSound( #SOUND_BLOW13, "sounds/blow13.wav" )
  LabyLoadSound( #SOUND_BOW, "sounds/bow.wav" )
  LabyLoadSound( #SOUND_CHAOS, "sounds/chaos.wav" )
  LabyLoadSound( #SOUND_DARKNESS, "sounds/darkness.wav" )
  LabyLoadSound( #SOUND_DEATH, "sounds/deathcry.ogg" )
  LabyLoadSound( #SOUND_DEATH_F, "sounds/deathcryf.ogg" )
  LabyLoadSound( #SOUND_DING, "sounds/ding.wav" )
  LabyLoadSound( #SOUND_EVASION, "sounds/evasion.wav" )
  LabyLoadSound( #SOUND_MISSED, "sounds/missed.wav" )   ;OK (improvement wanted)
  LabyLoadSound( #SOUND_FALL, "sounds/fall.ogg" )
  LabyLoadSound( #SOUND_FALL_F, "sounds/fallf.ogg" )
  LabyLoadSound( #SOUND_FLAME, "sounds/flame.wav" )     ;OK (improvement wanted)
  LabyLoadSound( #SOUND_FLAME2, "sounds/flame2.wav" )
  LabyLoadSound( #SOUND_GULP, "sounds/gulp.wav" )
  LabyLoadSound( #SOUND_HARP, "sounds/harp.wav" )
  LabyLoadSound( #SOUND_HOLY, "sounds/holy.wav" )
  LabyLoadSound( #SOUND_KEY, "sounds/open.wav" )
  LabyLoadSound( #SOUND_LAAA, "sounds/laaa.ogg" )       ;OK (improvement wanted)
  LabyLoadSound( #SOUND_MOAN, "sounds/moan.wav" )
  LabyLoadSound( #SOUND_OW, "sounds/ow.ogg" )
  LabyLoadSound( #SOUND_OW_F, "sounds/owf.ogg" )
  LabyLoadSound( #SOUND_SELECT, "sounds/select.wav" )
  LabyLoadSound( #SOUND_SPLASH, "sounds/splash.ogg" )
  LabyLoadSound( #SOUND_SPLISH, "sounds/splish.wav" )
  LabyLoadSound( #SOUND_FILLUP, "sounds/fillup.ogg" )
  LabyLoadSound( #SOUND_SUCCESS, "sounds/success.wav" )
  LabyLoadSound( #SOUND_WIND, "sounds/wind.wav" )
  LabyLoadSound( #SOUND_GLASS, "sounds/glass.wav" )
  LabyLoadSound( #SOUND_CHICKEN, "sounds/chicken.wav" )
  LabyLoadSound( #SOUND_EARTH, "sounds/earth.ogg" )
  LabyLoadSound( #SOUND_HOHOHO, "sounds/hohoho.ogg" )
  LabyLoadSound( #SOUND_FROGS, "sounds/frog.wav" )
  LabyLoadSound( #SOUND_CANNON, "sounds/cannon.wav" )
  LabyLoadSound( #SOUND_CANNON2, "sounds/cannon2.wav" )
  LabyLoadSound( #SOUND_BLACKCAT, "sounds/blackcat.ogg" )
  LabyLoadSound( #SOUND_WOLF, "sounds/wolf.ogg" )
  LabyLoadSound( #SOUND_JAWA, "sounds/jawa.wav" )
  LabyLoadSound( #SOUND_JAWA_F, "sounds/jawaf.wav" )
  LabyLoadSound( #SOUND_METAL, "sounds/metal.wav" )
  LabyLoadSound( #SOUND_HORSE, "sounds/horse.wav" )
  LabyLoadSound( #SOUND_HOWL, "sounds/howl.ogg" )
  LabyLoadSound( #SOUND_HUH, "sounds/huh.wav" )
  LabyLoadSound( #SOUND_SCREAMING_WOMAN, "sounds/screaming_woman.ogg" )
  LabyLoadSound( #SOUND_ROAR, "sounds/roar.ogg" )
  LabyLoadSound( #SOUND_BOAR, "sounds/boar.wav" )
  LabyLoadSound( #SOUND_BLITZ, "sounds/lightning.ogg" )
  LabyLoadSound( #SOUND_INSEKT, "sounds/insect.wav" )
  LabyLoadSound( #SOUND_CRACK, "sounds/cracking.wav" )
  LabyLoadSound( #SOUND_SPECIAL_SUCCESS, "sounds/crystal_glass.ogg" )
  LabyLoadSound( #SOUND_BOTCH, "sounds/power06.wav" )
  LabyLoadSound( #SOUND_BUY, "sounds/buy.wav" )
  LabyLoadSound( #SOUND_GOLD, "sounds/gold.wav" )
  LabyLoadSound( #SOUND_GOLD1, "sounds/gold1.wav" )
  LabyLoadSound( #SOUND_FIREBALL, "sounds/fireball.wav" )
  LabyLoadSound( #SOUND_BITE, "sounds/bite.wav" )
  LabyLoadSound( #SOUND_OPEN_DOOR, "sounds/open_door.ogg" )
  LabyLoadSound( #SOUND_OPEN_CHEST, "sounds/open_chest.wav" )
  LabyLoadSound( #SOUND_GENIE, "sounds/genie.ogg" )
  LabyLoadSound( #SOUND_LEVELUP, "sounds/lvlup.ogg" )
  LabyLoadSound( #SOUND_DEMONLAUGH, "sounds/demonlaugh.wav" )
  LabyLoadSound( #SOUND_DEATHMAGIC, "sounds/deathmagic.ogg" )
  LabyLoadSound( #SOUND_ICE, "sounds/ice.ogg" )
  LabyLoadSound( #SOUND_EERIE, "sounds/eerie.ogg" )
  LabyLoadSound( #SOUND_TIMEGATE, "sounds/timegate.ogg" )
  LabyLoadSound( #SOUND_LESSER_LIGHT, "sounds/light_lesser.ogg" )
  LabyLoadSound( #SOUND_LIGHT, "sounds/light.ogg" )
  LabyLoadSound( #SOUND_GREATER_LIGHT, "sounds/light_greater.ogg" )
  LabyLoadSound( #SOUND_SAND, "sounds/sand.ogg" )
  LabyLoadSound( #SOUND_STORM, "sounds/storm.ogg" )
  LabyLoadSound( #SOUND_MONSTER_CHARGE, "sounds/charge.ogg" )
  LabyLoadSound( #SOUND_JINGLE, "sounds/jingle.ogg" )
  LabyLoadSound( #SOUND_EXORCISM, "sounds/exorcism.wav" )
  LabyLoadSound( #SOUND_DICE_SHAKE, "sounds/dice-shake.ogg" )
  LabyLoadSound( #SOUND_DICE_ROLL, "sounds/dice-roll.ogg" )
  LabyLoadSound( #SOUND_CARD_FLIP, "sounds/card_flip.ogg" )
  LabyLoadSound( #SOUND_CARD_SHUFFLE, "sounds/card_shuffle.ogg" )
  LabyLoadSound( #SOUND_SLEEP, "sounds/sleep.ogg" )
  LabyLoadSound( #SOUND_PAGEFLIP, "sounds/page_flip.ogg" )
  LabyLoadSound( #SOUND_PAGEFLIP2, "sounds/page_flip2.ogg" )
  LabyLoadSound( #SOUND_MOUSE_OVER, "sounds/mouseover.wav" )
  LabyLoadSound( #SOUND_ERROR, "sounds/error.ogg" )
  LabyLoadSound( #SOUND_BUTTON, "sounds/button.wav" )
  LabyLoadSound( #SOUND_ALARM, "sounds/alarm.ogg" )
  LabyLoadSound( #SOUND_MECHANIC, "sounds/mechanic.ogg" )
  LabyLoadSound( #SOUND_CHAIN, "sounds/chain.ogg" )
  LabyLoadSound( #SOUND_POP, "sounds/pop.ogg" )
  LabyLoadSound( #SOUND_RAIN, "sounds/rain.ogg" )
  LabyLoadSound( #SOUND_OOPS, "sounds/oops.wav" )
  LabyLoadSound( #SOUND_WEAPONDROP, "sounds/weapon_fall.wav" )
 
  ;Music
  LabyLoadMusic( #MUSIC_ARCHONS,             "music/archonsoflight.xm" )
  LabyLoadMusic( #MUSIC_BALLADA,             "music/ballada.mod" )
  LabyLoadMusic( #MUSIC_GAMBLE,              "music/gamble.mod" )
  LabyLoadMusic( #MUSIC_CREATURE,            "music/creature.s3m" )
  LabyLoadMusic( #MUSIC_LASTSUN,             "music/lastsun.xm" )
  LabyLoadMusic( #MUSIC_GREATNESS,           "music/greatness.xm" )
  CompilerIf #EXTENDED_VERSION
    LabyLoadMusic( #MUSIC_ANCIENT,           "music-extended/ancientstories.xm" )
    LabyLoadMusic( #MUSIC_ILLUSION,          "music-extended/illusions.it" )
    LabyLoadMusic( #MUSIC_COLD,              "music-extended/cold.mod" )
    LabyLoadSound( #MUSIC_ANGLOZULU,         "music-extended/AngloZulu.ogg" )
    LabyLoadSound( #MUSIC_DARKSTAR,          "music-extended/DarkStar.ogg" )
    LabyLoadSound( #MUSIC_FIRESONG,          "music-extended/Firesong.ogg" )
    LabyLoadMusic( #MUSIC_FOREST,            "music-extended/forest.xm" )
    LabyLoadSound( #MUSIC_HALLSOFTHEUNDEAD,  "music-extended/HallsOfTheUndead.ogg" )
    LabyLoadSound( #MUSIC_NERVES,            "music-extended/Nerves.ogg" )
    LabyLoadSound( #MUSIC_OMINOUSINTRO,      "music-extended/OminousIntro.ogg" )
    LabyLoadSound( #MUSIC_DUNGEON,           "music-extended/dungeontheme.ogg" )
    LabyLoadMusic( #MUSIC_CREDITS,           "music-extended/credits.s3m" )
  CompilerEndIf
  
  If Options\MulticoreEnabled
    LOG_DEBUG("Sounds finished loading in multithread!")
  EndIf
  
  ;Start playing main menu music as soon as possible
  LabyPlayMusic(#MUSIC_ARCHONS)
  
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 8
; FirstLine = 1
; Folding = --
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
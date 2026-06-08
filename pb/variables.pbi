; Common variables
Global GameState.b = #GAMESTATE_MAIN_MENU ;For main game loop
Global MainWindowID.i
Global LargeFont.i
Global SmallFont.i
Global TinyFont.i
Global MyFont.i ;the font used by MyDrawTrext
Global file_integrity.b = #True       ;Has the checksum integrity been breached? If so do not upload highscore
Global xmod.w
Global ymod.w
Global mouse_tile_x.i    ;tile under mouse cursor
Global mouse_tile_y.i
Global mouse_tile_clicked.b = 0
Global language.b = #ENGLISH          ;Selects langauage used through the entire game
Global English.b = 0                  ;in case we need english texts
Global something_changed.b
Global skip_monster_turn = #False

Global main_wait_release.b = #True          ;to stop unwanted movements after player change
Global MyColor.l = RGB(255,255,255)         ;used for the sprite text drawing

Global scroll_chance_sum.l ;accummulated scoll generation chances

; ------------------------------------------------------
;Static data
Global Dim Curse.CurseStructure(#NR_OF_DEBUFFS)     ;Curses
Global Dim skills.skill(#NR_OF_SKILLS)              ;Skills

; ------------------------------------------------------
;Random monster generation
Global nr_of_monsters_loaded = 0

;A global map that maps monster names directly to their ID number
Global NewMap GetMonsterIDByName.w()

Global NewMap KeyWaitRelease.w()       ;Keyboard

; ------------------------------------------------------
;Available laby rooms
Global NewMap MapsLoaded.MapTemplate()         ;data structure for all maps that are loaded
Global Dim RandomRoomTable.s(0)                 ;array of rooms that appear random (some rooms are listed more than once for room multiplier)

; ------------------------------------------------------
;Array of all players
Global NewList PlayerList.character_data()      ;LinkedList of all players dead and alive
Global *CurrentPlayer.character_data            ;Pointer to current active player

; ------------------------------------------------------
; Arrays
Global Dim matrix.w (#MATRIX_SIZE,#MATRIX_SIZE)
Global Dim matrix2.l (#MATRIX_SIZE,#MATRIX_SIZE)

; ------------------------------------------------------
;some 3D monochrome sprites  
;Global SpriteR.l,SpriteG.l,SpriteB.l
;Global Sprite3dR.l,Sprite3dG.l,Sprite3dB.l
;Global SpriteY.l,SpriteGray50.l,SpriteBlack.l,SpriteGray90
;Global Sprite3dY.l,Sprite3dGray50.l,Sprite3dBlack.l
;Global Sprite3DGray90.l,SpriteW.l,Sprite3dW.l

; ------------------------------------------------------
;Game options
Global Options.OptionsStructure
Define released.w = 1
Define klicking.w = 1
Define knopf5.w = 0
Global Dim SaveGameList.SaveGame(#MAX_SAVE_GAMES+1) ;Savegame meta data
Global Dim PDSaveGameList.SaveGame(#MAX_PD_SAVE_GAMES+1) ;Savegames meta data permanent death 

;Networking
Global NetworkInitialized.b = #False  ;Have network systems been initialized
Global ActiveNetworkGame.b            ;Are we currently playing a network game?

;Multithreading Mutexes
Global GenerateLevelMutex = CreateMutex()   ;Is there a thread that is generating a level?
Global MasterThreadMutex = CreateMutex()    ;Used for testing if this is the master thread

;Shared stuff
Define itemmenue_aktiv.w = 0
Define bewegen.w = 0
Define force.b = #True
Define aktuell.w = 0
Define frame.b = 0        ; Animationsframe des Charakters
Define framestep.b = 0    ; Verzoegerung der Animation des Charakters
Define zw_bild.b = 0      ; Splash Bilder
Define benutzen.b         ; Fuer Inventarmenue
Define sprite_x.w
Define sprite_y.w
Define spell_x.w
Define spell_y.w
Define blocked.w
Define feld.w
;Define bewegt.b = 0
Define cinfo_menu.w = 1
Define mauszauber2.b
Define letzter_eintrag.b = 0
Define abbrechen.w = 0
Define over_item.w = 0
Define matrix_pos_x.w = 0
Define matrix_pos_y.w = 0
Define item_spell.w
Define xPos.w
Define yPos.w
Define posX.w
Define posY.w
Define karten_typ.w
Define yplus.w =0
Define yplus2.w =0

Define button_pushed.b = #False
Define first_empty.w
Define bew_geg_pos.w
; IDE Options = PureBasic 5.22 LTS (Linux - x64)
; CursorPosition = 58
; FirstLine = 53
;
; ------------------------------------------------------------
;
;   testswitches.pbi
;   Switches to make testing laby easier
;
; ------------------------------------------------------------
;

; ---------------------------------------------------------------------------------------------------------------------------
; general
#DEBUG_SWITCH_DEVELOPER_MODE          = #True     ; Developers mode enables dev tools and disables highscore upload
#DEBUG_SWITCH_EASYCLIMB               = #False     ; Can climb everywhere (without mine shaft or clib skill)
#DEBUG_SWITCH_IGNORE_VERSION          = #False     ; Let us load old games that do not match version
#DEBUG_SWITCH_WRITE_LISTS             = #False     ; Print out monster, messages and treasure list
#DEBUG_SWITCH_WRITE_CSV               = #False     ; Writes skills as skills.csv
#DEBUG_SWITCH_DISABLE_MUSIC           = #False     ; The music can get very annoying at times!
#DEBUG_SWITCH_AMBUSHES                = #False     ; We get ambushed every round
#DEBUG_SWITCH_TEST_BOOK               = #False     ; Game ends after reading the book
#DEBUG_SWITCH_WRITE_XML_NPCS          = #False     ; Create xml for npc conversations
#DEBUG_SWITCH_TEST_WORLD_GENERATION   = #False     ; Generate worldmap instead of Labyrinth
#DEBUG_SWITCH_ROOMTEST                = #False     ; Allows to select room before entering

; ---------------------------------------------------------------------------------------------------------------------------
;Lighting engine
#DEBUG_SWITCH_NEW_LIGHTNING_ENGINE    = #False      ;Use alternative lighting engine
#DEBUG_SWITCH_LIGHT_INFO              = #False      ;Debug alternative lightning
#DEBUG_SWITCH_LOS_TABLE               = #False      ;Dump LOS matrix
#TILE_SHRINK                          = 0.05        ;shrink wall tiles blocking area by this (to allow see-through corners) 

; ---------------------------------------------------------------------------------------------------------------------------
;character
#DEBUG_SWITCH_EXTRA_ITEMS             = #False     ; enable additional items to test them or make the game easier (change in advance.pbi)
#DEBUG_SWITCH_POWERMAGE               = #False     ; always starts with spell circle 15 and a lot of mana
#DEBUG_SWITCH_EXTRA_HP                = #False     ; player starts with 150 hp
#DEBUG_SWITCH_START_IN_ROOM           = #False     ; Teleport the player to nearest room

; ---------------------------------------------------------------------------------------------------------------------------
; laby generation
#DEBUG_SWITCH_FIXED_ROOMS             = #False     ; Level has the same room always (change room in levelgeneration/labyrinth.pbi)
#DEBUG_SWITCH_PLACE_RUNES             = #False     ; Place 5 runes in the laby
#DEBUG_SWITCH_PLACE_TREASURE          = #False     ; Place 5 treasures in the laby
#DEBUG_SWITCH_FORCE_MODS              = #False     ; all levels get 3 levelmods
#DEBUG_SWITCH_PLACE_PORTCULIS         = #False     ; Place extra portculis in the laby
#DEBUG_SWITCH_PLACE_TRAPS             = #False     ; Place additional traps in the laby (set in labyrinth.pbi)
#DEBUG_SWITCH_PLACE_TELEPORTERS       = #False     ; Place extra teleporters in the laby
#DEBUG_SWITCH_PLACE_FIELD             = #False     ; Place special field (change in levelgeneration/labyrinth.pbi)
#DEBUG_SWITCH_PLACE_MONSTERS          = #False     ; Place specific monster in the laby (change in levelgeneration/labyrinth.pbi)
#DEBUG_SWITCH_TWO_ROOMS               = #False     ; Level always has 2 rooms (should set fixed level size as well!)
#DEBUG_SWITCH_FIXED_LEVEL_SIZE        = #False     ; All levels are 32x32
#DEBUG_SWITCH_FIXED_STAFFPIECE        = #False     ; Every room is a staffpiece room
#DEBUG_SWITCH_LABYRINTH_GENERATION    = #False     ; Print to console some debug info about how effective level generation is
#DEBUG_SWITCH_GAMBLING                = #False     ; Place 3 gamblers in every level
#DEBUG_MAZE_ALGORITHM                 = 0          ; maze algo to use 0: random choice, 1: always old algo, 2: always new algo
#DEBUG_ENTRANCE_UPPER_LEFT            = #False     ; Entrance always in upper left corner
#DEBUG_TILES_PLACEMENT                = #False     ; Write out every tile placed in laby generation
#DEBUG_SWITCH_ROOMS                   = #False     ; Write out info about used rooms
#DEBUG_SWITCH_MT_LEVEL_GENERATION     = #False     ; Generate levels in seperate threads?
#DEBUG_SWITCH_PLACE_TRADER            = #False     ; Place a random trader near the entrance
#DEBUG_FIXED_SEED                     = 0          ; <> 0 -> Set this seed as master
#MIMIC_RATE                           = 20         ; percent chance for chests to be mimics default: 20 %
; IDE Options = PureBasic 6.30 (Linux - x64)
; CursorPosition = 11
; EnableXP
; EnableUnicode
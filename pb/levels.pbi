; ------------------------------------------------------------------------------------------------------------------
;
; levelgeneration.pbi
; contains high level routines and procedures for generating random levels
;
; ------------------------------------------------------------------------------------------------------------------

Declare GenerateRandomDungeon(TileID.w)

XIncludeFile "levelgeneration/worldmap.pbi"       ;The one and only worldmap
XIncludeFile "levelgeneration/caves.pbi"          ;Work in progress, unused
XIncludeFile "levelgeneration/labyrinth.pbi"      ;The normal dungeon level for this game (both old and FMA)
XIncludeFile "levelgeneration/desert.pbi"         ;Desert Levels
XIncludeFile "levelgeneration/archpielgo.pbi"     ;Archipelago of the Ancients
XIncludeFile "levelgeneration/town.pbi"           ;Any kind of town, village or city
XIncludeFile "levelgeneration/dungeon.pbi"        ;Work in progress, unused

; ---------------------------------------------------------------------------------------
;Multithreaded level generation
Structure MultithreadLevelParameters
  DungeonID.w
  LevelID.w
  LevelSize.w
  DungeonLevel.w
  LevelType.b
  PreviousLevelType.w
EndStructure

; ---------------------------------------------------------------------------------------
;Spawns a monster at the specified location. If a monster already is there, the existing monster will be replaced
;Returns the pointer to the monster that was created
Procedure SpawnMonster(xPos.w, yPos.w, *Level.World, monsterID.w, lifepoints.w = #PB_Default, status.w = #MONSTERSTATUS_NORMAL, duration.w = 0, room.w = 0, item_drop = #False, *mainmonster.monster_type = #Null, staffpiece.w = 0)
  Protected container.w = 0
  Protected item.w = 0, x.w,y.w
  Protected *NewMonster.monster_type = #Null
  Protected IsBigMonster.b = #False
    
  ;Make this procedure failsafe by not spawning invalid monsters
  If Not IsMonster(monsterID) Or Not ValidLevelBounds(xPos, yPos, *Level)
    ProcedureReturn #Null
  EndIf
  
  ;Do not spawn extinct monsters
  If FindMapElement(Game\ExtinctMonsters(), monster(MonsterID)\hash)
    ProcedureReturn #Null
  EndIf
  
  LOG_DEBUG_SWITCH("placing monster (" + monster(MonsterID)\hash + ") on: x:" + Str(xPos) + "/y:" + Str(yPos), #DEBUG_TILES_PLACEMENT)
    
  ;Find out if we are trying to spawn a big monster
  If *mainmonster = #Null And monster(MonsterID)\MonsterSize\x + monster(MonsterID)\MonsterSize\y <> 2
    IsBigMonster = #True
  EndIf
  
  ;Big monsters have special restrictions on where they can spawn
  If IsBigMonster
    ;Make sure the entire monster is inside the map
    If Not ValidLevelBounds(xPos + monster(MonsterID)\MonsterSize\x, yPos + monster(MonsterID)\MonsterSize\y, *Level)
      ProcedureReturn #Null
    EndIf
    
    ;Cant spawn big monsters on top of other monsters
    For x = 0 To monster(MonsterID)\MonsterSize\x-1
      For y = 0 To monster(MonsterID)\MonsterSize\y-1
        If GetTileMonster( xPos+x, yPos+y, *Level )
          ProcedureReturn #Null
        EndIf
      Next
    Next
  EndIf
  
  ;Is there already a monster there? If so, replace it
  *NewMonster = GetTile( xPos, yPos, *Level )\monster
  
  ;Free tile, allocate the memory for this new monster
  If Not *NewMonster
    *NewMonster = AllocateMemory( SizeOf(monster_type) )
  EndIf
  
  ;Default max life?
  If lifepoints = #PB_Default
    lifepoints = monster(monsterID)\Life
  EndIf
  
  ;Initialize the structure
  *NewMonster\x = xPos
  *NewMonster\y = yPos
  *NewMonster\number = monsterID
  *NewMonster\hp = lifepoints
  *NewMonster\status = status
  *NewMonster\duration = duration
  *NewMonster\room = room
  *NewMonster\container = #False             ;Default no chest
  *NewMonster\item = #False                  ;Default no item
  *NewMonster\mainmonster = *mainmonster     ;Point to main tile of a big monster
  
  ;Place the monster on the tile
  GetTile(xPos,yPos, *Level)\monster = *NewMonster
  
  ;If we are just part of a bigger monster, then we are done here
  If *mainmonster
    ProcedureReturn *NewMonster
  EndIf
  
  ;Place bigmonster on all affected tiles
  If IsBigMonster
    For x = 0 To monster(MonsterID)\MonsterSize\x-1
      For y = 0 To monster(MonsterID)\MonsterSize\y-1
        If x <> 0 Or y <> 0
          SpawnMonster(xPos+x, yPos+y, *Level, MonsterID, lifepoints, 0, 0, 0, #False, *NewMonster)
        EndIf
      Next
    Next
  EndIf  
  
  
  ;Handle unique monster flag
  If MonsterHasTrait( monsterID, #MONSTERABILITY_UNIQUE )
    *Level\MonsterExists(Str(monsterID)) = #True
  EndIf
  
  ;Keep count of monster leaders
  If MonsterHasTrait( monsterID, #MONSTERABILITY_LEADER )
    If monster(monsterID)\type <> #TYPE_NONE
      *Level\MonsterLeaders[monster(monsterID)\type] + 1
    EndIf
    If monster(monsterID)\subtype <> #TYPE_NONE
      *Level\MonsterLeaders[monster(monsterID)\subtype] + 1
    EndIf
  EndIf
  
  ;Randomize item drops?
  If item_drop
    *NewMonster\skilldrop = Random(999)
  Else
    *NewMonster\skilldrop = 1000
    ProcedureReturn *NewMonster ;skip treasure generation
  EndIf
  
  ;Specific monsters drop special items
  Select monster(monsterID)\hash
    Case "monsters/spiderqueen/", "monsters/lordoftheundead/", "monsters/goblinking/"
      If get_chance(#CHANCE_TREASURE) < 70
        item = GenerateMagicTreasure( monster(MonsterID)\minlevel )
      EndIf
      
    Case "Unicorn"
      If get_chance(#CHANCE_TREASURE) < 50
        item = #OBJECT_HORN
      EndIf
  EndSelect
  
  ; magic treasure trait
  If MonsterHasTrait(monsterID, #MONSTERABILITY_HAT_MAG_SCHATZ) And Random(1) And item = 0
    
    Protected TreasureType.w
    
    ;force containers type on mimics
    Select monster(monsterID)\hash
      Case "monsters/mimic_blue/"
        TreasureType = 75
      Case "monsters/mimic_green/"
        TreasureType = 95
      Default  
        TreasureType = get_chance(#CHANCE_TREASURE)
    EndSelect
    
    ;Randomize treasure
    Select TreasureType
        
      ;40% chance for gold
      Case 1 To 40
        container = #FIELD_GOLD
        item = -1 ; gold insted of item
        
      ;30% chance for normal chest
      Case 51 To 70
        container = #FIELD_CHEST
        item = GenerateMundaneTreasure(monster(MonsterID)\minlevel)
        
      ;20% chance for blue chest
      Case 71 To 90
      
        ;50% chance it is locked
        If MyRand(#CHANCE_TREASURE,1)
          container = #FIELD_BLUECHEST1
        Else
          container = #FIELD_BLUECHEST2
        EndIf
        item = GenerateUncommonTreasure(monster(MonsterID)\minlevel)
        
      ;10% chance for green chest
      Case 91 To 100
      
        ;50% chance it is locked
        If MyRand(#CHANCE_TREASURE,1)
          container = #FIELD_GREENCHEST1
        Else
          container = #FIELD_GREENCHEST2
        EndIf
      
        item = GenerateMagicTreasure(monster(MonsterID)\minlevel)
        
    EndSelect

  EndIf
  
  ; normal treasure trait
  If MonsterHasTrait(monsterID, #MONSTERABILITY_HAT_SCHATZ) And Random(1) And item = 0
    
    ;Randomize treasure
    Select get_chance(#CHANCE_TREASURE)
        
      ;75% chance for gold
      Case 1 To 75
        container = #FIELD_GOLD
        item = -1 ; gold instead of item
      
      ;20% chance for normal chest
      Case 76 To 95
        container = #FIELD_CHEST
        item = GenerateMundaneTreasure(monster(MonsterID)\minlevel)
      
      ;5% chance for blue chest
      Case 96 To 100
    
        ;50% locked
        If Random(1)
          container = #FIELD_BLUECHEST1
        Else
          container = #FIELD_BLUECHEST2
        EndIf
  
        item = GenerateUncommonTreasure(monster(MonsterID)\minlevel)
    EndSelect
  EndIf
  
  If staffpiece > 0
    container = #FIELD_GREENCHEST2
    item = #OBJECT_STAFF_LAST_COVENANT_1-1+staffpiece
  EndIf
  
  ;Give the monster the treasure (if any)
  *NewMonster\Container = container
  *NewMonster\Item = item
  
  ProcedureReturn *NewMonster
EndProcedure

Macro DeleteEnvironmentMods
  DeleteMapElement(ModMap(),Str(#LEVELMOD_GIFTIGER_NEBEL))
  DeleteMapElement(ModMap(),Str(#LEVELMOD_EXTREME_HOT))
  DeleteMapElement(ModMap(),Str(#LEVELMOD_EXTREME_COLD))
  DeleteMapElement(ModMap(),Str(#LEVELMOD_GEHEIMTUEREN))
  CompilerIf #DEBUG_SWITCH_DEVELOPER_MODE
    AddMessage(*CurrentPlayer, "** Disabled environmental mods**", #COLOR_CYAN)
  CompilerEndIf
EndMacro
; ---------------------------------------------------------------------------------------
Procedure SetLevelMods(*Level.World, NrMods.i)
  
  With *Level
  Protected act_mod.u = 0
  Protected i.i,j.i
  
  NewMap ModMap.i(#NR_OF_LEVELMODS)
  For i = 1 To #NR_OF_LEVELMODS
    ModMap(Str(i)) = i
  Next i
  
  ;delete it , does nothing right now
  DeleteMapElement(ModMap(),Str(#LEVELMOD_BLOCKED_EXIT))
  
  ;these mods are not compatible with special levels
  If *Level\LevelType < #LEVELTYPE_LABYRINTH
    DeleteEnvironmentMods
  EndIf
  ;re-enable hot and poison mod for desert
  If \LevelType = #LEVELTYPE_DESERT
    ModMap(Str(#LEVELMOD_EXTREME_HOT)) = #LEVELMOD_EXTREME_HOT
    ModMap(Str(#LEVELMOD_GIFTIGER_NEBEL)) = #LEVELMOD_GIFTIGER_NEBEL
  EndIf
  
  ;those have no walls anyway
  If \LevelType = #LEVELTYPE_DESERT Or
     \LevelType = #LEVELTYPE_ARCHIPEL Or
     \LevelType = #LEVELTYPE_SWAMP
    DeleteMapElement(ModMap(),Str(#LEVELMOD_UNZERSTOERBARE_WAENDE))
  EndIf
  
  ;no traps appear in these special level anyway
  If \DungeonLevel < 3 Or \LevelType = #LEVELTYPE_SWAMP Or
     \LevelType = #LEVELTYPE_FOREST Or \LevelType = #LEVELTYPE_SPIDERLAIR Or
     \LevelType = #LEVELTYPE_ICE_CAVERN Or \LevelType = #LEVELTYPE_HALL_OF_ILLUSIONS
    DeleteMapElement(ModMap(),Str(#LEVELMOD_FIERCE_TRAPS))
  EndIf

  For i = 1 To NrMods
    ResetMap(ModMap())
    ;select random element from the map
    Protected modnumber.i = Random(MapSize(ModMap())-1)
    For j = 0 To modnumber
      NextMapElement(ModMap())
    Next j
    act_mod = ModMap()
    DeleteMapElement(ModMap()) ;remove seleted mod from map -> no double selection
    
    ;these mods are incompatible with each other
    If (act_mod = #LEVELMOD_GIFTIGER_NEBEL) Or
       (act_mod = #LEVELMOD_EXTREME_HOT) Or
       (act_mod = #LEVELMOD_EXTREME_COLD) Or
       (act_mod = #LEVELMOD_GEHEIMTUEREN)
      DeleteEnvironmentMods
    EndIf
    ;shift existing mods up one digit
    \LevelModifiers = \LevelModifiers * (#NR_OF_LEVELMODS + 1)
    \LevelModifiers = \LevelModifiers + act_mod
    ;AddMessage(*CurrentPlayer, "write: "+Str(act_mod), #COLOR_WHITE)
  Next i
  
  ClearMap(ModMap())
  
  ;For i = 1 To #NR_OF_LEVELMODS
  ;  If HasLevelMod(*Level, i)
  ;    AddMessage(*CurrentPlayer, "read: "+Str(i), #COLOR_TEAL)
  ;  EndIf
  ;Next i
  
  EndWith
  
EndProcedure
; ---------------------------------------------------------------------------------------
Procedure HasLevelMod(*Level.World, testmod.u)
  
  Protected levelmods.u = *Level\LevelModifiers
  
  While levelmods
    Protected act_mod = levelmods % (#NR_OF_LEVELMODS + 1)
    levelmods = levelmods / (#NR_OF_LEVELMODS + 1)
    If act_mod = testmod
      ProcedureReturn #True
    EndIf
  Wend

  ProcedureReturn #False
  
EndProcedure
; ---------------------------------------------------------------------------------------
Procedure GenerateMonsterStatus(*Level.World, MonsterID.w)
    Protected monstat.w = #MONSTERSTATUS_NORMAL
    If HasLevelMod(*Level,#LEVELMOD_ALERTED_MONSTERS)
      monstat = #MONSTERSTATUS_ALERT
    ElseIf Random(99) < 10
      If Random(99) < 50 
        If Not MonsterHasTrait(MonsterID, #MONSTERABILITY_SLEEPIMMUNE)
          monstat = #MONSTERSTATUS_SCHLAEFT
         EndIf
      Else
        monstat = #MONSTERSTATUS_ALERT
      EndIf
    EndIf
    ProcedureReturn monstat
EndProcedure
; ---------------------------------------------------------------------------------------
;Spawn a random monster at a random position in the specified level
Procedure SpawnRandomMonster(*Level.World, MonsterID.w, drop_item.w = #True, water_lurker.b = #False)
  
  Protected x.w, y.w, i.w
  Protected counter.w, monstat.w
  Protected WaterMonster.b, ValidSpawnFound.b
  Protected Dim Vision.w(ListSize(PlayerList()))
  
  ;Make sure monster is valid
  If Not IsMonster(MonsterID)
    LOG_WARNING("WARNING: Trying to spawn an invalid random monster with ID: " + Str(MonsterID))
    ProcedureReturn
  EndIf
  
  ;LOG_DEBUG("Spawning: "+monster(MonsterID)\hash)
  
  ;Calculate the vision range for each player and cache it in an array
  i = 0
  ForEach PlayerList()
    If PlayerGetInLevel(PlayerList())
      Vision(i) = 32 + PlayerGetVision(PlayerList())
    Else
      Vision(i) = 8*32
    EndIf
    i + 1
  Next
    
  ;Is it a water monster? If so, we can only spawn it on water
  WaterMonster = MonsterHasType( MonsterID, #TYPE_WATER )
  
  ;Find a non-wall tile that is not occupied by another monster or that can be seen by the player
  Repeat
    x = Random(*Level\Size)
    y = Random(*Level\Size)
    
    ;Assume it is going to fail
    ValidSpawnFound = #False
    
    ;Is there room for a monster here?
    If TileIsFreeForMonster(x, y, *Level, WaterMonster)
      ValidSpawnFound = #True
      
      ;Don't spawn monsters in vision of any player
      i = 0
      ForEach PlayerList()
        Protected *Player.character_data = PlayerList()
        If *Player\Status <> #PLAYERSTATUS_ALIVE
          Continue
        EndIf

        If 32 + Vision(i) > iAbs(*Player\character_x - x)*32 + iAbs(*Player\character_y - y)*32
          ValidSpawnFound = #False
          Break
        EndIf
        i + 1
      Next
      
      ;Dont spawn monsters inside no-spawn zones
      If ValidSpawnFound
        ForEach *Level\NoSpawnZones()
          If iAbs(*Level\NoSpawnZones()\x - x) + iAbs(*Level\NoSpawnZones()\y - y) <= 4
            ValidSpawnFound = #False
            Break
          EndIf
        Next
      EndIf
      
    EndIf
    
    ;Give up after 256 tries
    counter + 1
  Until ValidSpawnFound Or counter > 256
  
  
  If ValidSpawnFound
    
    ;Randomize monster status
    monstat = GenerateMonsterStatus(*Level , MonsterID )

    ;Actually spawn the monster now!
    If WaterMonster And water_lurker
      SetTile(x, y, *Level, #FIELD_WATER, #FIELD_WATERMONSTER, MonsterID, monstat)
    Else
      SpawnMonster(x, y, *Level, MonsterID, monster(MonsterID)\life, monstat, 0, 0, drop_item)
    EndIf
    
  EndIf
  
EndProcedure

; ---------------------------------------------------------------------------------------
Procedure GenerateLevelMT(*Parameters.MultithreadLevelParameters)
  
  ;Begin generating the level in this thread
  LOG_DEBUG("Starting multithreaded level generation...")
  GenerateLevel(*Parameters\DungeonID, *Parameters\LevelID, *Parameters\LevelSize, *Parameters\DungeonLevel, *Parameters\LevelType, *Parameters\PreviousLevelType, #False)
  
  ;Finished! Exit the thread and release resources
  LOG_DEBUG("Finished multithreaded level generation!")
  FreeMemory(*Parameters)
  
EndProcedure


; ---------------------------------------------------------------------------------------
Procedure CreateDungeon(Name$, Difficulity.w, MaxDepth.w, Type.b, Size.w)
  Protected DungeonID.w
  
  ;Allocate memory and generate an unique ID
  ReDim Game\DungeonList( ArraySize(Game\DungeonList()) + 1 ) ;Increase array size by 1
  DungeonID = ArraySize(Game\DungeonList())
  
  ;Fill it up with the data
  With Game\DungeonList(DungeonID)
    \DungeonName = Name$
    \BaseDifficulity = Difficulity
    \MaxDepth = MaxDepth
    \DungeonType = Type
    \BaseSize = Size
    \DungeonSeed = Random(#MAX_LONG)
    \SeedDisplacement = Random(#MAX_LONG)
  EndWith
  
  ;Finished!
  ProcedureReturn DungeonID
EndProcedure

; ---------------------------------------------------------------------------------------
;Generates a random dungeon depending on it's entrance tile
Procedure GenerateRandomDungeon(TileID.w)
  Protected Name$ = ""
  Protected Type.b, Difficulity.w, MaxLevels.w, Size.w
  
  ;First part
  Select Random(18)
    Case 0:  Name$ + "Bo"
    Case 1:  Name$ + "Ke"
    Case 2:  Name$ + "Dre"
    Case 3:  Name$ + "Si"
    Case 4:  Name$ + "Az"
    Case 5:  Name$ + "Ze"
    Case 6:  Name$ + "Lo"
    Case 7:  Name$ + "Gul"
    Case 8:  Name$ + "Hi"
    Case 9:  Name$ + "Bla"
    Case 10: Name$ + "Mo"
    Case 11: Name$ + "Si"
    Case 12: Name$ + "Se"
    Case 13: Name$ + "San"
    Case 14: Name$ + "Sha"
    Case 15: Name$ + "Dar"
    Case 16: Name$ + "Blo"
    Case 17: Name$ + "Jo"
    Case 18: Name$ + "Ma"
  EndSelect
  
  ;Second part
  Select Random(18)
    Case 0:  Name$ + "ne"
    Case 1:  Name$ + "n"
    Case 2:  Name$ + "ad"
    Case 3:  Name$ + "ve"
    Case 4:  Name$ + "ka"
    Case 5:  Name$ + "ni"
    Case 6:  Name$ + "th"
    Case 7:  Name$ + "ga"
    Case 8:  Name$ + "dans"
    Case 9:  Name$ + "ppos"
    Case 10: Name$ + "ck"
    Case 11: Name$ + "ni"
    Case 12: Name$ + "cret"
    Case 13: Name$ + "ctum"
    Case 14: Name$ + "dow"
    Case 15: Name$ + "kne"
    Case 16: Name$ + "k"
    Case 17: Name$ + "od"
    Case 18: Name$ + "rk"
  EndSelect
  
  ;Third part
  Select Random(18)
    Case 0:  Name$ + " Hill"
    Case 1:  Name$ + "sai"
    Case 2:  Name$ + "moore"
    Case 3:  Name$ + "fish"
    Case 4:  Name$ + "ban"
    Case 5:  Name$ + "th"
    Case 6:  Name$ + "ss"
    Case 8:  Name$ + " Doom"
    Case 9:  Name$ + " Death"
    Case 10: Name$ + " Treasure"
    Case 11: Name$ + " Trust"
    Case 12: Name$ + " Sorrow"
    Case 13: Name$ + " Malice"
    Case 14: Name$ + "ster"
    Case 15: Name$ + " Vale"
    Case 16: Name$ + "star"
    Case 17: Name$ + "er"
    Case 18: Name$ + " Rest"
  EndSelect
  
  ;Special suffix or prefix
  Select TileID
    Case #FIELD_CRYPT_ENTRANCE, #FIELD_NIGHTMARE_CRYPT_ENTRANCE
      Name$ + " Crypt"
      
    Case #FIELD_RUINS_ENTRANCE
      If Random(1)
        Name$ + " Ruins"
      ElseIf Random(1)
        Name$ = "Ruins of " + Name$
      ElseIf Random(1)
        Name$ = "Fallen city of " + Name$
      Else
        Name$ = "Fallen temple of " + Name$
      EndIf
      
    Case #FIELD_DARK_TOWER_ENTRANCE
      If Random(1)
        Name$ + " Tower"
      Else  
        Name$ = "Tower of " + Name$
      EndIf
      
    Case #FIELD_TOWN_ENTRANCE
      If Random(1)
        Name$ + " town"
      Else
        Name$ + " village"
      EndIf
      
    Default
      Name$ + " Dungeon"
  EndSelect
  
  ;Determine level type, size and difficulty
  Select TileID
    Case #FIELD_CRYPT_ENTRANCE
      Difficulity = 1 + Random(3)
      Size = 8 + Random(4)
      Type = #LEVELTYPE_HALL_OF_THE_DEAD
      MaxLevels = 5 + Random(10)
      
    Case #FIELD_NIGHTMARE_CRYPT_ENTRANCE
      Difficulity = 10 + Random(15)
      Size = 20 + Random(5)
      Type = #LEVELTYPE_HALL_OF_THE_DEAD
      MaxLevels = 5 + Random(10)
      
    Case #FIELD_DARK_TOWER_ENTRANCE
      Difficulity = 10 + Random(10)
      Size = 20 + Random(20)
      Type = #LEVELTYPE_HALL_OF_ILLUSIONS
      MaxLevels = 3 + Random(4)
      
    Case #FIELD_TOWN_ENTRANCE
      Difficulity = 0
      Size = 30
      Type = #LEVELTYPE_TOWN
      MaxLevels = 1
      
    Default
      Difficulity = 1 + Random(5)
      Size = 8 + Random(4)
      Type = #LEVELTYPE_LABYRINTH
      MaxLevels = 10 + Random(20)
  EndSelect
  
  
  ProcedureReturn CreateDungeon(Name$, Difficulity, MaxLevels, Type, Size)
EndProcedure

; ---------------------------------------------------------------------------------------
;Generates a completely new level and adds it into the specified dungeon
;Returns the address pointer to the new level that was generated
;*Entrance - the Door from last level to this level
;LevelSize - Size of level to generate
;DungeonLevel - Difficulty
;LevelType - What kind of level algorithm to use
;PreviousLevelType - The type of the previous level (0 means no previous level)
;Multithreaded - Do this in a new thread?
Procedure GenerateLevel(DungeonID.w, LevelID.w, LevelSize.w, DungeonLevel.w, LevelType.b, PreviousLevelType.b, Multithreaded.b = #PB_Compiler_Thread)
  Protected i.w,j.w,x.w,y.w, nr_in_level.w
  Protected *NewLevel.World
  Protected River.b, where.w, algo.w
  
  ;Make sure input values are valid
  If (Not DungeonID) Or (Not LevelID) Or (LevelSize < 10) Or (Not LevelType)
    LOG_ERROR("Aborting level generation! Either LevelID, LevelType, DungeonID or Size is invalid")
    ProcedureReturn #Null
  EndIf
  
  LockMutex(GenerateLevelMutex)
  
  ;Already generated? Then there is nothing to do here
  If FindMapElement(Game\DungeonList(DungeonID)\LevelList(), Str(LevelID))
    UnlockMutex(GenerateLevelMutex)
    ProcedureReturn Game\DungeonList(DungeonID)\LevelList()
  EndIf

  ;Multithreading?
  If Multithreaded And Options\MulticoreEnabled
    Protected *Parameters.MultithreadLevelParameters = AllocateMemory(SizeOf(MultithreadLevelParameters))
    *Parameters\DungeonID = DungeonID
    *Parameters\LevelID = LevelID
    *Parameters\LevelSize = LevelSize
    *Parameters\DungeonLevel = DungeonLevel
    *Parameters\LevelType = LevelType
    *Parameters\PreviousLevelType = PreviousLevelType
    
    ;Let the thread work for itself, we are done here
    CreateThread( @GenerateLevelMT(), *Parameters)
    UnlockMutex(GenerateLevelMutex)
    ProcedureReturn #Null
  EndIf
   
   ;Profiler for level generation
  CompilerIf #DEBUG_SWITCH_LABYRINTH_GENERATION
    Static totalTime.l = 0
    Static totalLevelNum = 0
    Protected startTime.i = ElapsedMilliseconds()
    totalLevelNum + 1
  CompilerEndIf
  
  ;Display current level we are generating
  LOG_DEBUG("Generating Labyrinth (Level " + Str(DungeonLevel) + ")")
  
  ;Test mode has fixed level size
  CompilerIf #DEBUG_SWITCH_FIXED_LEVEL_SIZE
    LevelSize = 32
  CompilerEndIf
  
  ;Show loading screen
  LoadingScreen("Generating Labyrinth")   
  
  ;A friendly warning to prevent future headaches
  If(LevelSize > 256)
    LOG_WARNING("Generating map with size bigger than 256. This will fail because 16-bit variables limits the size to 256*256")
  EndIf
  
  ;Allocate memory for this world
  *NewLevel = AllocateMemory(SizeOf(World))
  InitializeStructure( *NewLevel, World )
  
  ;Set random generation seed
  MySeed( Game\DungeonList(DungeonID)\DungeonSeed + DungeonLevel*Game\DungeonList(DungeonID)\SeedDisplacement )

  ;Towns have a fixed size
  If LevelType = #LEVELTYPE_TOWN
    LevelSize = 44
  EndIf
    
  ;Set some default values
  With *NewLevel
    
    ;Initialize default world data
    \Size = LevelSize
    \SmallTrader = -1             ;no small trader
    \LevelType = LevelType
    \DungeonLevel = DungeonLevel
    \DungeonID = DungeonID
    \LevelID = LevelID
    
    ;Randomize this level curse
    If Random(99) < Min(20 + \DungeonLevel, 90)
      \LevelCurse = Random(#NR_OF_DEBUFFS-2) + 1
    EndIf
    
    ;Initialize counters for how often we are allowed to use special items
    \Spellbook = 1
    \Cauldron = 1
    
    ;Allocate memory for all tiles
    Dim \Tiles( (\Size+1) * (\Size+1) )
    Dim \Automap( (\Size+1) * (\Size+1) )
    
    ;Place the newely generated level inside the dungeon
    Game\DungeonList(\DungeonID)\LevelList(Str(\LevelID)) = *NewLevel
    
    ;prevent giving XP for level 1
    If \DungeonLevel < 2 
      \PlayersExplored = %111111111111111
    EndIf          
    
  EndWith
  
  
  ;Generate the level
  Select LevelType
      
    Case #LEVELTYPE_DESERT
      GenerateDesert(*NewLevel)
      
    Case #LEVELTYPE_ARCHIPEL
      GenerateArchpielgo(*NewLevel)
      
    Case #LEVELTYPE_WORLD_MAP
      GenerateWorldMap(*NewLevel)
      
    Case #LEVELTYPE_TOWN
      GenerateTown(*NewLevel)
      
    Case #LEVELTYPE_CAVES
      GenerateCaves(*NewLevel)
      
    Default
      GenerateLabyrinth(*NewLevel)
  EndSelect
  
  
  ;Place way back to previous level?
  If PreviousLevelType
    RemoveMonster(*NewLevel\Entrance\x, *newLevel\Entrance\y, *newLevel)
    TileRemoveItem(*NewLevel\Entrance\x, *newLevel\Entrance\y, *newLevel)
    SetTile(*newLevel\Entrance\x, *newLevel\Entrance\y, *newLevel, *newLevel\FloorType, #FIELD_STAIRS_UP, PreviousLevelType)      ;TODO: replace #FIELD_STAIRS_UP with previous level type
  EndIf
  
  ;Place exit
  If Game\DungeonList(DungeonID)\MaxDepth = #MAXLEVELS Or *NewLevel\LevelID < Game\DungeonList(DungeonID)\MaxDepth
    Protected NextLevelType.w
        
    ;Determine what the next level will be like
    Select Game\DungeonList(DungeonID)\DungeonType
        
      Case #FIELD_DARK_TOWER_ENTRANCE
        NextLevelType = #LEVELTYPE_HALL_OF_ILLUSIONS
        
      Case #FIELD_CRYPT_ENTRANCE, #FIELD_NIGHTMARE_CRYPT_ENTRANCE
        NextLevelType = #LEVELTYPE_HALL_OF_THE_DEAD
        
      Default
        If *newLevel\DungeonLevel >= 10 And 
           (*newLevel\DungeonLevel < Game\NextStaffPiece Or Game\StaffPieceNumber > 8) And
           ( Random(99) < 20 );MyRand(#RNG_LEVELGEN,99)
           NextLevelType = 1 + Random(#NR_OF_LEVELTYPES-2) ;disable "caves" they are broken
           ;NextLevelType = #LEVELTYPE_ARCHIPEL ;for testing
        Else
          NextLevelType = #LEVELTYPE_LABYRINTH
        EndIf
        LOG_DEBUG("NextLevelType = "+Str(NextLevelType))
      
    EndSelect
 
    ClearTile(*NewLevel\Exit\x, *NewLevel\Exit\y, *NewLevel, #True)    
    TileRemoveItem(*NewLevel\Exit\x, *newLevel\Exit\y, *newLevel)
    SetTile(*newLevel\Exit\x, *newLevel\Exit\y, *newLevel, *newLevel\FloorType, GetExitTileID(NextLevelType), NextLevelType) ;stat1
  EndIf
  
  
  ;End profiler for level generation
  CompilerIf #DEBUG_SWITCH_LABYRINTH_GENERATION
    LOG_DEBUG("Finished generating level " + Str(totalLevelNum) + " in " + Str(ElapsedMilliseconds()-startTime) + " ms... (average: " + Str(totalTime/totalLevelNum) + " ms)")
    totalTime + (ElapsedMilliseconds()-startTime)
  CompilerEndIf

  
  ;Finished!
  UnlockMutex(GenerateLevelMutex)
  ProcedureReturn *newLevel
  
EndProcedure


; ---------------------------------------------------------------------------------------
Procedure FreeWorld(*World.World)
  Protected x.w, y.w  
  
  ;Nothing to remove?
  If *World = #Null
    ProcedureReturn
  EndIf
  
  ;Monsters and items have been dynamically allocated so have to be 
  ;freed manually unless we risk a memory leak
  For x = 0 To *World\Size
    For y = 0 To *World\Size
      RemoveMonster(x, y, *World)
      TileRemoveItem(x, y, *World)
    Next                                        
  Next
  
  ;Free allocated memory
  ;Dim *World\Tiles (0)
  ;Dim *World\Automap (0)
  ;ClearList(*World\RoomList() )
  ;ClearList(*World\NoSpawnZones() )
  ;FreeMap( *World\MonsterExists() )
  ;ClearList(*World\Trigger() )
  ClearStructure(*World, World)
  FreeMemory(*World)
  
EndProcedure

; --------------------------------------------------------------------------------------
; Makes the specified player enter a different dungeon level
Procedure PlayerEnterLevel(*Player.character_data, xPos.w, yPos.w, AllowLevelUp.b = #True)
  Protected *CurrentLevel.World = PlayerGetInLevel(*Player)
  Protected *NextLevel.World
  Protected DungeonID.w, LevelID.w
  Protected j.w
  Protected *ExitTile.laby_tile = GetTile(xPos, yPos, *CurrentLevel)
  Protected GoingDown.b
  
  ;Wait until all threads have finished generating levels
  If Options\MulticoreEnabled
    While Not TryLockMutex(GenerateLevelMutex)
      LoadingScreen("Waiting for thread to finish level generation...")
      LabyDelay(250)
    Wend
    UnlockMutex(GenerateLevelMutex)
  EndIf
  
  ;Is this a valid link?
  If Not *ExitTile\stat1
    LOG_WARNING("Player is trying to enter new level through invalid link!")
    ProcedureReturn
  EndIf
  
  ;Going up or down a level?
  If xPos = *CurrentLevel\Entrance\x And yPos = *CurrentLevel\Entrance\y
    GoingDown = #False
  Else
    GoingDown = #True
  EndIf
  
  ;Figure out what level and dungeon we end up in
  If GoingDown
    DungeonID = *Player\Dungeon    ;still inside the same dungeon for now
    LevelID = *CurrentLevel\DungeonLevel + 1
  Else
    DungeonID = *Player\Dungeon    ;still inside the same dungeon for now
    LevelID = *CurrentLevel\DungeonLevel - 1
  EndIf
  
  GenerateStatchecksum(*Player, #False) ;check stats agains manipulation

  
  ; Reached the end of the labyrinth? (TODO: Arcade mode only)
  If LevelID > #MAXLEVELS
    PlayerWinGame(*Player)
    ProcedureReturn
  EndIf
  
  ;Remove all movement
  ClearList(movementlist())
  
  ;Is this the first time we enter this dungeon? then we need to generate it!
  If Not FindMapElement(Game\DungeonList(DungeonID)\LevelList(), Str(LevelID))
    
    ;Is this the first level in this dungeon?
    If MapSize(Game\DungeonList(DungeonID)\LevelList()) = 0
      GenerateLevel(DungeonID, LevelID, Game\DungeonList(DungeonID)\BaseSize, Game\DungeonList(DungeonID)\BaseDifficulity, *ExitTile\stat1, *CurrentLevel\LevelType, #False)
    Else
      GenerateLevel(DungeonID, LevelID, *CurrentLevel\Size+1, *CurrentLevel\DungeonLevel+1, *ExitTile\stat1, *CurrentLevel\LevelType, #False)
    EndIf
    
  EndIf
  
  ;Get pointer to the next level
  FindMapElement(Game\DungeonList(DungeonID)\LevelList(), Str(LevelID))  
  *NextLevel = Game\DungeonList(DungeonID)\LevelList()
  If Not *NextLevel
    LOG_ERROR("The next level is invalid!")
    ProcedureReturn
  EndIf
  
  If IsWall(*NextLevel\Entrance\x, *NextLevel\Entrance\y, *NextLevel)
    LOG_ERROR("The entrance of the next level is inside a wall!")
    ProcedureReturn
  EndIf
  
  ;Up or down a level?
  If GoingDown
    message("MESSAGE_0193", #COLOR_WHITE)
  Else
    message("MESSAGE_0439", #COLOR_WHITE)   
  EndIf  
  
  ;Special level?
  If *NextLevel\LevelType <> #LEVELTYPE_WORLD_MAP And *NextLevel\LevelType <> #LEVELTYPE_LABYRINTH
    DisplaySpecialLevelText(*NextLevel\LevelType)
  EndIf
  
  ;Play some music
  LabyPlayMusic( *NextLevel\Music )
  
  ;Tell them about any level modifiers
  If *NextLevel\LevelModifiers
    levelmodtext( *NextLevel\LevelModifiers )
  EndIf
  
  ;Place player inside the new level
  If GoingDown
    *Player\character_x = *NextLevel\Entrance\x
    *Player\character_y = *NextLevel\Entrance\y
  Else  
    *Player\character_x = *NextLevel\Exit\x
    *Player\character_y = *NextLevel\Exit\y
  EndIf
  *Player\Level = LevelID
  *Player\Dungeon = DungeonID
  
  ;TODO: Maybe this should be implemented
  ;If *NextLevel\DungeonLevel > spieler(PlayerID)\Statistics\MaxLevel
  ;  spieler(PlayerID)\Statistics\MaxLevel = *NextLevel\DungeonLevel
  ;EndIf
  
  ;set creatures (if any) at same position
  ForEach PlayerList()
    If PlayerList()\Status <> #PLAYERSTATUS_ALIVE
      Continue
    EndIf
    
    If Not PlayerList()\creature_typ Or *Player\PlayerID <> PlayerList()\PlayerID
      Continue
    EndIf
    
    With PlayerList()
      \character_x = *Player\character_x
      \character_y = *Player\character_y
      \Level       = *Player\Level
      \Dungeon     = *Player\Dungeon
    EndWith    
  Next
  
  ;Have we been here before?
  LOG_VERBOSE("PlayerHasExploredLevel:" + Str(PlayerHasExploredLevel(*Player\PlayerID, *NextLevel)))
  If Not PlayerHasExploredLevel(*Player\PlayerID, *NextLevel)
    
    ;Now we have been here before
    *NextLevel\PlayersExplored | (1 << *Player\PlayerID)

    ;Gain 10 adventure points
    ScoreEvent(*Player, #SCORE_NEW_LEVEL)

    ;we are nice here as players simply can't prepare for monsters right around the stairs
    skip_monster_turn = #True
    
    ;Allow udjat eye to work again
    *Player\udjat_ben = #True
    
    ;Give level ups
    If AllowLevelUp 
      GivePlayerLevelUp(*Player, #True)
    EndIf

    ;Arcane writings?
    If *Player\SkillsKnown[#SKILL_ARCANE_WRITINGS] And GetBackpackspace(*Player)
      AddBackpackItem(*Player, SpawnItem(#OBJECT_SCHRIFTROLLE),#ITEM_GET_LOOT )
    EndIf
    
    ; Fletchery?
    If *Player\SkillsKnown[#SKILL_PFEILMACHER] And GetBackpackspace(*Player)
      Protected ItemID.w
      
      ; special arrows
      Select( MyRand(#CHANCE_TREASURE,6)+1 )
        Case 1: ItemID = #OBJECT_KOECHER
        Case 2: ItemID = #OBJECT_PFEILE_SCHWARZ
        Case 3: ItemID = #OBJECT_ZAUBERPFEIL
        Case 4: ItemID = #OBJECT_PFEIL1
        Case 5: ItemID = #OBJECT_PFEIL2
        Case 6: ItemID = #OBJECT_PFEIL3
        Case 7: ItemID = #OBJECT_PFEIL4
      EndSelect
      AddBackpackItem(*Player,SpawnItem(ItemID, 5 + *NextLevel\DungeonLevel / 3 ),#ITEM_GET_LOOT )
      
      ;Plus normal arrows!
      AddBackpackItem(*Player,SpawnItem(#OBJECT_PFEIL, 15 + *NextLevel\DungeonLevel *0.75),#ITEM_GET_LOOT )
    EndIf
    
    ; Merchant ?
    If *Player\SkillsKnown[#SKILL_HAENDLER] And (*NextLevel\DungeonLevel % 8 = 3)
      Protected traderID.w = CreateMerchant( #PB_Any, *NextLevel\DungeonLevel, #False )
      DisplayMerchantScreen( traderID )
      DeleteMerchant(traderID)
    EndIf
    
    ; Mercenary?
    If *Player\SkillsKnown[#SKILL_SOELDNER]
      PlayerGiveGold(*Player, *NextLevel\DungeonLevel*5)
    EndIf
    
    ; Natural Mana ?
    If *Player\SkillsKnown[#SKILL_NATURAL_MANA] And Not *Player\Statistics\LevelsExplored % 2
      If *Player\MaxMana < *Player\ManaLimit
        GenerateStatchecksum(*Player, #False) ;check stats against manipulation
        *Player\MaxMana + 1
        GenerateStatchecksum(*Player, #True) ;set new checksum after legal stat change
      EndIf
      If *Player\Mana < *Player\MaxMana
        *Player\Mana + 1
      EndIf
    EndIf
    
    ; Cursed disadvantage?
    If *Player\SkillsKnown[#SKILL_VERFLUCHT] And *NextLevel\LevelCurse
      message("MESSAGE_0029", #COLOR_GREY)
      PlayerAddCurse(*Player, *NextLevel\LevelCurse, Random(6) + 5 + *NextLevel\DungeonLevel)
    EndIf
    
    ; Visions?
    If *Player\SkillsKnown[#SKILL_VISIONEN] Or #DEBUG_SWITCH_EXTRA_ITEMS
      Protected message$ = ""
      ForEach *NextLevel\RoomList()
        If message$ = ""
          message$ = GetString(skills(#SKILL_VISIONEN)\hash + "_name" )+": "
        Else
          message$ + ", "
        EndIf
        Protected *act_room.MapTemplate = FindMapElement(MapsLoaded(), *NextLevel\RoomList()\type$)
        If Not *act_room
          LOG_ERROR("Could not find map: " + *NextLevel\RoomList()\type$)
          Break
        Else
          message$ + GetString( *act_room\path + "/name" )
          If *act_room\ContainsStaffPiece
            message$ + ", " + GetString( item(#OBJECT_STAFF_LAST_COVENANT_1)\hash + "_name" )
          EndIf
        EndIf
      Next
      If message$ <> ""
        AddMessage(*Player, message$, #COLOR_CYAN)
      EndIf
    EndIf
    
    CompilerIf #DEBUG_SWITCH_EXTRA_ITEMS
      AddMessage(*Player, "Next Staff piece: level "+Str(Game\NextStaffPiece), #COLOR_CYAN)
    CompilerEndIf

  Else
    LOG_VERBOSE("has been here before!")
  EndIf
  
  ;Debug switch to teleport player near a room
  CompilerIf #DEBUG_SWITCH_START_IN_ROOM
    ForEach PlayerList()
      ForEach *NextLevel\RoomList()
        PlayerList()\character_x = *NextLevel\RoomList()\x
        PlayerList()\character_y = *NextLevel\RoomList()\y
      Next
    Next
  CompilerEndIf  
  
  ;Clear LOS cache
  los_matrix(-1,-1)
  
  ;Allow threads to generate levels again
  If Options\MulticoreEnabled
    LevelID + 1
    ;Do we need to generate next level?
    If LevelID < Game\DungeonList(DungeonID)\MaxDepth
      *ExitTile = GetTile(*NextLevel\Exit\x, *NextLevel\Exit\y, *NextLevel)
      GenerateLevel(DungeonID, LevelID, *NextLevel\Size + 1, *NextLevel\DungeonLevel + 1, *ExitTile\stat1, *NextLevel\LevelType)
    EndIf
  EndIf
  
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 195
; FirstLine = 174
; Folding = ---
; EnableXP
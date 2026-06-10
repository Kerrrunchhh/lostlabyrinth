;
; ------------------------------------------------------------
;
;   save_games.pbi
;   These are the new optimized and improved saving and loading
;   routines. Maybe we should implement cross-version compatability here?
; ------------------------------------------------------------
;

; -------------------------------------------------------------------------------
Macro WriteLinkedList( FILEID, LINKEDLIST, BYTESIZE )
  
  WriteWord(0, ListSize(LINKEDLIST))
  ForEach LINKEDLIST
    WriteData(FILEID, @LINKEDLIST, BYTESIZE)
  Next
  
EndMacro

; -------------------------------------------------------------------------------
Macro ReadLinkedList(FILEID, LINKEDLIST, BYTESIZE )
  
  ;Define variables if needed
  CompilerIf Defined(NrToLoad, #PB_Variable) = #False
    Protected NrToLoad.i
  CompilerEndIf
  CompilerIf Defined(n, #PB_Variable) = #False
    Protected n.i
  CompilerEndIf
  CompilerIf Defined(*Memory, #PB_Variable) = #False
    Protected *Memory
  CompilerEndIf
  
  ;Clear any old data first
  ClearList(LINKEDLIST)
  
  ;Load each element
  NrToLoad = ReadWord(FileID) - 1
  For n = 0 To NrToLoad
    *Memory = AddElement(LINKEDLIST)
    ReadData(FileID, *Memory, BYTESIZE)
  Next n
  
EndMacro

; -------------------------------------------------------------------------------
Procedure LoadGame( FileName$, checksum$ = "fallback" )
  
  Protected i.l, j.w, k.w, x.w, y.w, numberOfLevels.w, numberOfDungeons.w
  Protected *Item.item_type, itemID.w, DungeonID.w
  Protected act_piece.w
  Protected FileID.i, nrToLoad.l, n.w, *Memory
  Protected MonsterName$
  Protected ID.w
  Protected *Monster.monster_type
  Protected *MainMonster.monster_type
  
  ;First clear any previous active game data
  ResetGameData()

  ;Try to open file
  FileID = 1
  ReadFile(FileID, LABY_ENVIRONMENT_PATH$ + "/" + FileName$)
  
  ;Try opening in different path if it failed
  If Not IsFile(FileID)
    ReadFile(FileID, "./" + FileName$)
  EndIf
  
  ;Failed to open file?
  If Not IsFile(FileID)
    message("MESSAGE_0406", #COLOR_RED)
    ProcedureReturn
  EndIf
  
  ;Check if Version matches
  Protected SaveVersion.b = ReadByte(FileID)

  If ReadString(fileID) <> #LASTCHANGE
    LOG_INFO("Loading older version game")
  EndIf
  
  If SaveVersion <> #SAVEGAME_VERSION
    CompilerIf #DEBUG_SWITCH_IGNORE_VERSION = #False
      message("MESSAGE_0320", #COLOR_RED)
      LOG_WARNING("Incompitable save game version!")
      ProcedureReturn
    CompilerEndIf
  EndIf
  
  ;Read game data
  ReadData(FileID, @Game, SizeOf(GameInstanceSave))
  Game\StartTime = ReadString(FileID)
  *CurrentPlayer = SelectElement(PlayerList(), Game\ActivePlayer)

  ;Initialize items after obtaining the master seed (stored in Game\Seed)
  MySeed(Game\Seed\MasterSeed)
  InitializePotions()
  InitializeMushrooms()

  ;Protected Dim zz.w(19) ;randomizearray test
  ;for i = 0 to 19: zz(i) = i:next i
  ;for i = 0 to 19: print(str(zz(i))+","):next i: printN("")
  ;RandomSeed(Game\Seed\MasterSeed)
  ;RandomizeArray(zz())   
  ;for i = 0 to 19: print(str(zz(i))+","):next i: printN("")
  ;for i = 0 to 19: zz(i) = i:next i
  ;RandomSeed(Game\Seed\MasterSeed)
  ;RandomizeArray(zz())   
  ;for i = 0 to 19: print(str(zz(i))+","):next i: printN("")
  
  ;Load extinct monsters
  nrToLoad = ReadWord(FileID)
  For i = 1 To nrToLoad
    MonsterName$ = ReadString(FileID)
    Game\ExtinctMonsters(MonsterName$) = GetMonsterIDByName(MonsterName$)
  Next i

  ;load list of monsters inside the temporal rift
  nrToLoad = ReadLong(FileID)
  For i = 1 To nrToLoad
    AddElement(TemporalRift())
    With TemporalRift()
      \minlevel = ReadWord(FileID)
      \turnindex = ReadWord(FileID)
      MonsterName$ = ReadString(FileID)
      id = GetMonsterIDByName(MonsterName$)
      If id = 0
        LOG_WARNING("temoral rift - broken monstername: "+MonsterName$)
        End
      EndIf     
      \Monster = AllocateMemory( SizeOf(monster_type) )            
      ReadData(FileID, \Monster, SizeOf(monster_type))
      \Monster\number = id
    EndWith
  Next
  
  ;Unique items
  nrToLoad = ReadWord(FileID)
  For i = 1 To nrToLoad
    Protected Key$
    ItemID = ReadWord(FileID)
    Key$ = item(ItemID)\hash
    Game\UniqueItems(Key$) = ItemID
  Next i
  
  ;Load merchants
  nrToLoad = ReadWord(fileID)
  For i = 1 To nrToLoad
    
    AddElement(Game\Merchants())
    With Game\Merchants()
      \face = ReadWord(fileID)
      For j = 0 To #BACKPACK_LIMIT
        If ReadByte(fileID)
          \Inventory[j] = AllocateMemory(SizeOf(item_type))
          ReadData(FileID, \Inventory[j], SizeOf(item_type))
        EndIf
      Next
    EndWith
  Next i
  
  ;Load nulti-item containers
  nrToLoad = ReadWord(fileID)
  For i = 1 To nrToLoad
    
    AddElement(Game\Containers())
    With Game\Containers()
      \type = ReadWord(fileID)
      \flags = ReadQuad(FileID)
      For j = 0 To #BACKPACK_LIMIT
        If ReadByte(fileID)
          \Inventory[j] = AllocateMemory(SizeOf(item_type))
          ReadData(FileID, \Inventory[j], SizeOf(item_type))
        EndIf
      Next
    EndWith
  Next i
  
  ;Load old messages
  nrToLoad = ReadWord(FileID)
  For i = 1 To nrToLoad
    AddElement( Game\OldMessages() )
    With Game\OldMessages()
      \color = ReadByte(FileID)
      \message = ReadString(FileID)
      \sprite = ReadByte(FileID)
      \time = ReadString(FileID)
    EndWith
  Next i
  
  ;Load each dungeon
  numberOfDungeons = ReadWord(fileID)
  ReDim Game\DungeonList(numberOfDungeons)
  For DungeonID = 1 To numberOfDungeons
    
    ;Read dungeon data
    ReadData(FileID, Game\DungeonList(DungeonID), SizeOf(DungeonEntrySave))
    
    ;Load each level in this dungeon
    numberOfLevels = ReadWord(fileID)
    For i = 1 To numberOfLevels
      Protected numberOfUnique.w
      Protected *LoadLevel.World
      Protected *CurrentTile.laby_tile
      
      ;Allocate memory
      *LoadLevel = AllocateMemory(SizeOf(World))
      InitializeStructure(*LoadLevel, World)
      
      ;Display loading screen
      LoadingScreen("Loading dungeon levels (" + Str( (100.0 / numberOfLevels) * i) + "%)")
      
      ;Read level data
      ReadData(FileID, *LoadLevel, SizeOf(WorldSaveData))
      
      ;Allocate memory for tiles and automap
      Dim *LoadLevel\Tiles( (*LoadLevel\Size+1) * (*LoadLevel\Size+1) )
      Dim *LoadLevel\Automap( (*LoadLevel\Size+1) * (*LoadLevel\Size+1) )
      
      ;Read all tiles
      For j = 0 To *LoadLevel\Size
        For k = 0 To *LoadLevel\Size
          *CurrentTile = GetTile(j, k, *LoadLevel) 
          
          ;Read default tile data
          *CurrentTile\Background = ReadWord(FileID)
          *CurrentTile\Foreground = ReadWord(FileID)
          *CurrentTile\stat1 = ReadWord(FileID)
          *CurrentTile\stat2 = ReadWord(FileID)
          
          ;Any item
          If ReadByte(fileID)
            *Item = AllocateMemory(SizeOf(item_type))
            ReadData(FileID, *Item, SizeOf(item_type))
            TileSetItem( j, k, *LoadLevel, *Item )
          EndIf
          
          ;Is there a monster here as well?
          If ReadByte(fileID)
            
            ;Allocate memory for this monster
            MonsterName$ = ReadString(fileID)
            id = GetMonsterIDByName(MonsterName$)
            If id = 0
              LOG_WARNING("broken monstername: "+MonsterName$)
              End
            EndIf     
            *Monster = SpawnMonster(j, k, *LoadLevel, id)
            
            If *Monster
              ;Read memory block from file but keep our allocated mainmonster pointer
              *MainMonster = *Monster\mainmonster
              ReadData(FileID, *Monster, SizeOf(monster_type))
              *Monster\mainmonster = *MainMonster
              *Monster\number = id
            Else
              LOG_WARNING("can't spawn: "+MonsterName$)
              ;read away the data to the next (hopefully correct file position)
              For x = 1 To SizeOf(monster_type)
                ReadByte(fileID)
              Next x
            EndIf
          EndIf
          
          ;Load automap explored
          SetAutomapTileExplored(j, k, *LoadLevel, ReadByte(FileID))
        Next k
      Next j
      
      ;Load rooms
      ReadLinkedList( FileID, *LoadLevel\RoomList(), SizeOf(room_type) )
      
      ;Load no spawn zones
      ReadLinkedList( FileID, *LoadLevel\NoSpawnZones(), SizeOf(Position) )
      
      ;Load triggers
      ReadLinkedList( FileID, *LoadLevel\Trigger(), SizeOf(trigger_struct) )
      
      ;Load unique monster list
      numberOfUnique = ReadWord(fileID)
      For j = 0 To numberOfUnique-1
        *LoadLevel\MonsterExists(ReadString(fileID)) = #True
      Next j
      
      ;add the level to the level list in this dungeon
      Game\DungeonList(*LoadLevel\DungeonID)\LevelList(Str(*LoadLevel\LevelID)) = *LoadLevel
      
    Next i
  
  Next DungeonID

  ;Load players
  Protected numberOfPlayers.w = ReadWord(FileID)
  For i = 1 To numberOfPlayers
    Protected nr_of_curses.b
    LoadingScreen("Loading player data (" + Str( (100.0 / numberOfPlayers) * i) + "%)")
    
    Protected *LoadPlayer.character_data = AddElement(PlayerList())
    
    ;Initialize the memory block
    ReadData(FileID, *LoadPlayer, SizeOf(character_data_savefile))
    
    ;Character name and verifictation code
    *LoadPlayer\Name = ReadString(FileID)
    *LoadPlayer\verifikation = ReadString(FileID)
    *LoadPlayer\StatChecksum$ = ReadString(FileID)

    PrintN("load player name: "+*LoadPlayer\Name)
    PrintN("load player level: "+Str(*LoadPlayer\Level) )

    
    ;Inventory
    For j = 1 To #BACKPACK_LIMIT
      
      ;Free memory of any items that are already allocated in here
      If *LoadPlayer\inventory[j]
        FreeMemory(*LoadPlayer\inventory[j])
        *LoadPlayer\inventory[j] = #Null
      EndIf
      
      ;Is there a new item to load into this slot?
      If ReadByte(fileID)
        *LoadPlayer\inventory[j] = AllocateMemory(SizeOf(item_type))
        ReadData(FileID, *LoadPlayer\inventory[j], SizeOf(item_type))
      EndIf
    Next j
    
    ;Load each curse
    ReadLinkedList(FileID, *LoadPlayer\CurseList(), SizeOf(ActiveCurse))
    
    ;Read old turns for time travel
    ReadLinkedList(FileID, *LoadPlayer\OldTurns(), SizeOf(SaveTurn))
    
    ;Active spells
    ReadLinkedList(FileID, *LoadPlayer\Enchantments(), SizeOf(ActiveEnchantment))
    
    ;Load spells limits
    nrToLoad = ReadWord(fileID)
    For j = 1 To nrToLoad
      Key$ = ReadString(fileID)
      *LoadPlayer\SpellLimit(Key$) = ReadByte(fileID)
    Next j
    
  Next

  Protected ActivePlayer.w = ReadWord(FileID)
  *CurrentPlayer = SelectElement(PlayerList(), ActivePlayer)
    
  ;Finished!
  message("MESSAGE_0299", #COLOR_WHITE)
  CloseFile(fileID)

  If checksum$ <> "fallback"
    If checksum$ <> SaltedFileChecksum(LABY_ENVIRONMENT_PATH$ + "/" + FileName$, "file$"+Str(#RNG_A3) )
      file_integrity = #False
    EndIf
  EndIf
  
  ;Disable upload if file integrity is broken
  If Not file_integrity
    Game\AllowHighscoreUpload = #False
  EndIf
  
  Game\LoadTime = Date()

  CompilerIf #EXTENDED_VERSION = #False
    ShowExtendedVersionReminder()
  CompilerEndIf
  
  GameState = #GAMESTATE_INITIALIZE_GAME
  
EndProcedure


; -------------------------------------------------------------------------------
;This is version 2 of the save game procedure
Procedure SaveGame( FileName$ )
  
  Protected i.w, j.w, k.w, DungeonID.w, act_piece.w
  
  If CreateFile(0, LABY_ENVIRONMENT_PATH$ + "/" + FileName$)
    
    Game\AccummulatedSeconds = Game\AccummulatedSeconds + ( Date() - Game\LoadTime )
    
    ;Increase number of times saved by 1
    Game\NrOfSaves + 1
    
    ;Version number stamp (for forward compatability)
    WriteByte(0, #SAVEGAME_VERSION)
    
    ;Game version stamp
    WriteStringN(0,#LASTCHANGE)
    
    Game\ActivePlayer = ListIndex(PlayerList())
    ;General game data
    WriteData(0, @Game, SizeOf(GameInstanceSave))            
    WriteStringN(0, Game\StartTime)

    ;Extinct monsters
    WriteWord( 0, MapSize(Game\ExtinctMonsters()) )
    ForEach Game\ExtinctMonsters()
      WriteStringN( 0, MapKey(Game\ExtinctMonsters()) )
    Next
    
    ;save list of monsters inside the temporal rift
    WriteLong(0, ListSize(TemporalRift()))
    ForEach TemporalRift()
      With TemporalRift()
        WriteWord(0, \minlevel)
        WriteWord(0, \turnindex)
        WriteStringN(0, monster(\Monster\number)\hash)
        WriteData(0, \Monster, SizeOf(monster_type))
      EndWith
    Next

    ;Unique items
    WriteWord( 0, MapSize(Game\UniqueItems()) )
    ForEach Game\UniqueItems()
      WriteWord( 0, Game\UniqueItems() )
    Next
    
    ;Save Merchants
    WriteWord( 0, ListSize(Game\Merchants()) )
    ForEach Game\Merchants()
      With Game\Merchants()
        WriteWord(0, \face)
        For i = 0 To #BACKPACK_LIMIT
          If \Inventory[i]
            WriteByte(0, #True)  ;Valid item in this slot
            WriteData(0, \Inventory[i], SizeOf(item_type))
          Else
            WriteByte(0, #False) ;No item in this slot
          EndIf
        Next i
      EndWith
    Next
    
    ;Save Multi-item Containers
    WriteWord( 0, ListSize(Game\Containers()) )
    ForEach Game\Containers()
      With Game\Containers()
        WriteWord(0, \type)
        WriteQuad(0, \flags)
        For i = 0 To #BACKPACK_LIMIT
          If \Inventory[i]
            WriteByte(0, #True)  ;Valid item in this slot
            WriteData(0, \Inventory[i], SizeOf(item_type))
          Else
            WriteByte(0, #False) ;No item in this slot
          EndIf
        Next i
      EndWith
    Next
    
    ;Save old messages
    WriteWord(0, ListSize(Game\OldMessages()))
    ForEach Game\OldMessages()
      With Game\OldMessages()
        WriteByte(0,    \color)
        WriteStringN(0, \message)
        WriteByte(0,    \sprite)
        WriteStringN(0, \time)
      EndWith
    Next

    ;Write number of dungeons we are about to save
    WriteWord(0, ArraySize(Game\DungeonList()) )
    For DungeonID = 1 To ArraySize(Game\DungeonList())
      Protected *SaveDungeon.DungeonEntry = Game\DungeonList(DungeonID)
      Protected NrOfLevels.w = MapSize( *SaveDungeon\LevelList() )
      
      
      ;Save dungeon data
      WriteData(0, *SaveDungeon, SizeOf(DungeonEntrySave))
      
      ;Write number of levels we are about to save
      WriteWord(0, NrOfLevels)
      
      ;Save each level that has been generated so far
      i = 0
      ForEach *SaveDungeon\LevelList()
        Protected *SaveLevel.World = Game\DungeonList(DungeonID)\LevelList()
        
        ;Loading screen
        i + 1
        LoadingScreen("Saving dungeons (" + Str( (100.0 / ArraySize(Game\DungeonList())) * i) + "%)", "Level " + Str(i) + "/" + Str(NrOfLevels) )
        
        ;Save general level data
        WriteData(0, *SaveLevel, SizeOf(WorldSaveData))
        
        ;Save contents of each pointer on each tile
        For j = 0 To *SaveLevel\Size
          For k = 0 To *SaveLevel\Size
            Protected *Tile.laby_tile = GetTile(j, k, *SaveLevel)
            
            ;Save tile data
            WriteWord(0, *Tile\Background)
            WriteWord(0, *Tile\Foreground)
            WriteWord(0, *Tile\stat1)
            WriteWord(0, *Tile\stat2)
            
            ;Save item (if any)
            If *Tile\Item
              WriteByte(0, #True)       ;Item on this tile
              WriteData(0, *Tile\Item, SizeOf(item_type))
            Else
              WriteByte(0, #False)      ;No item on this tile
            EndIf
            
            ;Save monster (if any)
            If *Tile\Monster And Not *Tile\Monster\mainmonster
              WriteByte(0, #True)       ;Monster on this tile
              WriteStringN(0, monster(*Tile\Monster\number)\hash)
              WriteData(0, *Tile\Monster, SizeOf(monster_type))
            Else
              WriteByte(0, #False)      ;No monster on this tile
            EndIf
            
            ;Save Automap status of this tile
            WriteByte( 0, AutomapTileIsExplored(j, k, *SaveLevel) )
          Next k
        Next j
        
        ;Save rooms
        WriteLinkedList(0, *SaveLevel\RoomList(), SizeOf(room_type))
        
        ;Save no spawn zones
        WriteLinkedList(0, *SaveLevel\NoSpawnZones(), SizeOf(Position))
        
        ;Save triggers
        WriteLinkedList(0, *SaveLevel\Trigger(), SizeOf(trigger_struct))
        
        ;Save unique monsters
        WriteWord(0, MapSize(*SaveLevel\MonsterExists()))
        ForEach *SaveLevel\MonsterExists()
          WriteStringN( 0, MapKey(*SaveLevel\MonsterExists()) )
        Next
      Next
    Next DungeonID
 
    ;Save players
    Protected NrOfPlayers.w = ListSize(PlayerList())
    WriteWord(0, NrOfPlayers)

    ;get list position of active player
    ChangeCurrentElement(PlayerList(), *CurrentPlayer)
    Protected ActivePlayer.w = ListIndex(PlayerList())

    ForEach PlayerList()
      LoadingScreen("Saving player data (" + Str( (100.0 / NrOfPlayers) * i) + "%)")
      
      Protected *SavePlayer.character_data = PlayerList()
      
      ;Save the memory block
      WriteData(0, *SavePlayer, SizeOf(character_data_savefile))
      
      ;Player name and verification
      WriteStringN(0, *SavePlayer\Name)
      WriteStringN(0, *SavePlayer\verifikation)
      WriteStringN(0, *SavePlayer\StatChecksum$)

      ;Inventory
      For j = 1 To #BACKPACK_LIMIT
        
        ;Is there an item in this slot?
        If Not *SavePlayer\inventory[j]
          WriteByte(0, #False)
          Continue
        EndIf
        
        ;There is an item here!
        WriteByte(0, #True)
        WriteData(0, *SavePlayer\Inventory[j], SizeOf(item_type))
      Next j
      
      ;Save each curse
      WriteLinkedList(0, *SavePlayer\CurseList(), SizeOf(ActiveCurse))
      
      ;Save old turns for time travel
      WriteLinkedList(0, *SavePlayer\OldTurns(), SizeOf(SaveTurn))
      
      ;Active spells
      WriteLinkedList(0, *SavePlayer\Enchantments(), SizeOf(ActiveEnchantment))
      
      ;Spells cast
      WriteWord(0, MapSize(*SavePlayer\SpellLimit()) )
      ForEach *SavePlayer\SpellLimit()
        WriteStringN(0, MapKey(*SavePlayer\SpellLimit()) )
        WriteByte(0, *SavePlayer\SpellLimit())
      Next      
      
    Next

    WriteWord(0, ActivePlayer)
    
    ;All finished!
    CloseFile(0)
    
    ;Save screenshot
    Protected screenshotID.i
    laby_screen(#False)
    screenshotID = GrabSprite( #PB_Any, 0, 0, 640, 480 )
    TransparentSpriteColor(screenshotID, RGB(254,252,253))
    SaveSprite( screenshotID,  LABY_ENVIRONMENT_PATH$ + "/screenshot_" + FileName$ + ".png", #PB_ImagePlugin_PNG )
    FreeSprite(screenshotID)
    ClearScreen( 0 )
    message("MESSAGE_0298", #COLOR_WHITE)
    Game\LoadTime = Date()
  Else
    message("MESSAGE_0407", #COLOR_RED)
  EndIf
  
  
EndProcedure
; ------------------------------------------------------------------------------
;update PD meta
Procedure UpdatePDmeta()
  Protected i.i
  Protected loadFileID.i = 1
  CreateFile(loadFileID, LABY_ENVIRONMENT_PATH$ + "/savenames_pd.sav")
  If IsFile(loadFileID)
    For i = 1 To #MAX_PD_SAVE_GAMES
          
      With PDSaveGameList(i)
        WriteByte(loadFileID, \valid)
        WriteStringN(loadFileID, \version + "#" + \checksum)
        WriteStringN(loadFileID, \name)
        WriteStringN(loadFileID, \date)
        WriteStringN(loadFileID, \level)
        WriteStringN(loadFileID, \numplayers)
      EndWith
    Next i
    CloseFile(loadFileID)
  EndIf
EndProcedure

; ------------------------------------------------------------------------------
; delete PD slot and update the meta data
Procedure DeletePDSlot(slot)
  With PDSaveGameList(slot)
    \valid = 0
    \version = ""
    \checksum = ""
    \name = ""
    \date = "free_slot"
    \level = ""
    \numplayers = ""
  EndWith
  UpdatePDmeta()
  DeleteFile(LABY_ENVIRONMENT_PATH$ + "/laby_pd" + Str(Game\permadeath) + ".sav")
EndProcedure

; ------------------------------------------------------------------------------
; save game into slot and update the meta data
Procedure SaveToSlot(selectedSave.i, newSaveName$)

    Protected i.i, pd.b = #False
    Protected listitem.savegame
    Protected savename$ = "laby" + Str(selectedSave) + ".sav"
    Protected metaname$ = "/savenames.sav"
    If selectedSave > #MAX_SAVE_GAMES
      pd.b = #True
      savename$ = "laby_pd" + Str(selectedSave-#MAX_SAVE_GAMES) + ".sav"
    EndIf

    ;actually save the game
    SaveGame(savename$)
    Protected checksum$ = SaltedFileChecksum( LABY_ENVIRONMENT_PATH$ + "/" + savename$ , "file$"+Str(#RNG_A3) )

    ;update the meta data for this slot
    With listitem
      \valid = #True
      \version = Str(#SAVEGAME_VERSION)
      \checksum = checksum$
      \name = newSaveName$ 
      \date = FormatDate("%yyyy%mm%dd%hh%ii%ss", Date())
      \level = Str(PlayerGetInLevel(*CurrentPlayer)\DungeonLevel)
      \numplayers = Str(Game\NrOfPlayers)
    EndWith

    If pd
      PDSaveGameList(selectedSave-#MAX_SAVE_GAMES) = listitem
      UpdatePDmeta()
      ProcedureReturn
    Else
      SaveGameList(selectedSave) = listitem
    EndIf

    ;write the save file list meta data
    Protected loadFileID.i = 1
    CreateFile(loadFileID, LABY_ENVIRONMENT_PATH$ + metaname$)
    If IsFile(loadFileID)
      For i = 1 To #MAX_SAVE_GAMES
        With SaveGameList(i)
          WriteByte(loadFileID, \valid)
          WriteStringN(loadFileID, \version + "#" + \checksum)
          WriteStringN(loadFileID, \name)
          WriteStringN(loadFileID, \date)
          WriteStringN(loadFileID, \level)
          WriteStringN(loadFileID, \numplayers)
        EndWith
      Next i
      CloseFile(loadFileID)
    EndIf
      
EndProcedure
; ------------------------------------------------------------------------------
; ; decide on proper slot to save game into and save it
Procedure quicksave()

    Protected i.i, slot.i = 0
    Protected savename$
    Protected dateNow$ = FormatDate("%yyyy%mm%dd%hh%ii%ss", Date())
    Protected oldest$ = dateNow$
  
    If Game\permadeath
      SaveToSlot( #MAX_SAVE_GAMES+Game\permadeath, "permadeath_"+Str(Game\permadeath) )
      ProcedureReturn
    EndIf

    ;search for the oldest save sitting in a slot marked for quicksaving
    For i = 1 To #MAX_SAVE_GAMES
      If (SaveGameList(i)\date < oldest$) And Mid(Options\quicksave_slots$,i,1) = "q"
        slot = i
        oldest$ = SaveGameList(i)\date
      EndIf
    Next i

    If slot ;found a suitable slot
      SaveToSlot( slot, "auto_"+Str(Game\NrOfSaves) )
    EndIf
      
EndProcedure
; ------------------------------------------------------------------------------
; Load savegame meta data from savenames.sav
Procedure LoadSaveGameMeta()

  Protected i.i, splitpos.i

  ;Try to load savegame list
  Protected loadFileID.i = 1

  ReadFile(loadFileID, LABY_ENVIRONMENT_PATH$ + "/savenames.sav")
  
  ;Try again with different path
  If Not IsFile(loadFileID)
    ReadFile(loadFileID, "./savenames.sav")
  EndIf

  ;Load contents of save list
  If IsFile(loadFileID)
    For i = 1 To #MAX_SAVE_GAMES
      With SaveGameList(i)
        \valid = ReadByte(loadFileID)
        \version = ReadString(loadFileID)
        splitpos = FindString(\version, "#")
        If splitpos
          \checksum = Mid( \version, splitpos+1)
          \version = Left( \version, splitpos-1)
        Else 
          \checksum = ""
        EndIf
        \name = ReadString(loadFileID)
        \date = ReadString(loadFileID)
        \level = ReadString(loadFileID)
        \numplayers = ReadString(loadFileID)
      EndWith
    Next
    CloseFile(loadFileID)
  EndIf
  
  ;now permadeath slots
  ReadFile(loadFileID, LABY_ENVIRONMENT_PATH$ + "/savenames_pd.sav")
  
  ;Try again with different path
  If Not IsFile(loadFileID)
    ReadFile(loadFileID, "./savenames_pd.sav")
  EndIf

  ;Load contents of save list
  If IsFile(loadFileID)
    For i = 1 To #MAX_PD_SAVE_GAMES
      With PDSaveGameList(i)
        \valid = ReadByte(loadFileID)
        \version = ReadString(loadFileID)
        splitpos = FindString(\version, "#")
        If splitpos
          \checksum = Mid( \version, splitpos+1)
          \version = Left( \version, splitpos-1)
        Else 
          \checksum = ""
        EndIf
        \name = ReadString(loadFileID)
        \date = ReadString(loadFileID)
        \level = ReadString(loadFileID)
        \numplayers = ReadString(loadFileID)
      EndWith
    Next
    CloseFile(loadFileID)
  Else
    For i = 1 To #MAX_PD_SAVE_GAMES
      With PDSaveGameList(i)
        \date = "free_slot"
      EndWith
    Next
  EndIf

EndProcedure

; ------------------------------------------------------------------------------
; Do the Save or Load screen
Procedure DoLoadSaveScreen( save.b )
  Protected abort.b, i.w, yy.w, allowed_savegames.w, saveNumber.w
  Protected selectedSave.w, typingSaveName.b = #False
  Protected newSaveName$, ClickSave.b
  Protected cursor.w, sel.w, color_temp.l, color_sel.l
  Protected Message$,path$
  Protected oldMouseX.w, oldMouseY.w
  Protected pd.b = #False
  Protected game.savegame, showgame.savegame
  Protected showselect.b
  
  Protected Dim screenshotCache.i(#MAX_SAVE_GAMES + #MAX_PD_SAVE_GAMES + 1)
  Protected Dim screenshotCacheSprite.l(#MAX_SAVE_GAMES + #MAX_PD_SAVE_GAMES  + 1)
  

  ;prechache the screenshots
  For i = 1 To #MAX_SAVE_GAMES ;normal saves
      
    path$ = LABY_ENVIRONMENT_PATH$ + "/screenshot_laby" + Str(i) + ".sav.png"
    If FileSize(path$) = -1
      ;No screenshot found for this savegame
      screenshotCache(i) = 0
      screenshotCacheSprite(i) = 0
    Else
      ;Load the screenshot!
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
        screenshotCacheSprite(i) = LoadSprite(#PB_Any, path$, #PB_Sprite_AlphaBlending)
        ZoomSprite(screenshotCacheSprite(i),320,240)
      CompilerElse
        screenshotCache(i) = LoadImage( #PB_Any, path$ )
        screenshotCacheSprite(i) = CreateSprite(#PB_Any, 320, 240, #PB_Sprite_AlphaBlending)
        StartDrawing( SpriteOutput(screenshotCacheSprite(i) ) )
          DrawImage( ImageID(screenshotCache(i)), 0, 0, 320, 240 )
        StopDrawing()
      CompilerEndIf
    EndIf
  Next
  
  For i = 1 To #MAX_PD_SAVE_GAMES ;permadeath saves
      
    path$ = LABY_ENVIRONMENT_PATH$ + "/screenshot_laby_pd" + Str(i) + ".sav.png"
    If FileSize(path$) = -1
      ;No screenshot found for this savegame
      screenshotCache(#MAX_SAVE_GAMES+i) = 0
      screenshotCacheSprite(#MAX_SAVE_GAMES+i) = 0
    Else
      ;Load the screenshot!
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
        screenshotCacheSprite(#MAX_SAVE_GAMES+i) = LoadSprite(#PB_Any, path$, #PB_Sprite_AlphaBlending)
        ZoomSprite(screenshotCacheSprite(#MAX_SAVE_GAMES+i),320,240)
      CompilerElse
        screenshotCache(#MAX_SAVE_GAMES+i) = LoadImage( #PB_Any, path$ )
        screenshotCacheSprite(#MAX_SAVE_GAMES+i) = CreateSprite(#PB_Any, 320, 240, #PB_Sprite_AlphaBlending)
        StartDrawing( SpriteOutput(screenshotCacheSprite(#MAX_SAVE_GAMES+i) ) )
          DrawImage( ImageID(screenshotCache(#MAX_SAVE_GAMES+i)), 0, 0, 320, 240 )
        StopDrawing()
      CompilerEndIf
    EndIf
  Next

  ;just fail saveing for proper string length here
  Options\quicksave_slots$ = Left(Options\quicksave_slots$ + "...........", #MAX_SAVE_GAMES )

  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ;Redraw screen?
    If something_changed
      ClearScreen(RGB(80*(1-save),0,0))
      ;BlackScreen()
      ;DisplayRGBFilter(0,0,639,479, 40* (1-save) , 0 , 0)
      draw_plain_frame(-1)
      yy = 65
      
      ;Describe if we are saving or loading
      If save
        color_sel = RGB(255,50,50)
        MyDrawText(190,yy,GetString("MESSAGE_0568"),color_sel)
        ClipSprite(#SPRITE_ELEMENTS, 32*2, 0, 32, 32)
      Else
        color_sel = RGB(50,255,50)
        MyDrawText(190,yy,GetString("MESSAGE_0570"),color_sel)
        ClipSprite(#SPRITE_ELEMENTS, 32*3, 0, 32, 32)
      EndIf
      DisplayTransparentSprite(#SPRITE_ELEMENTS, 150, yy)
      yy = yy + 15
      MyDrawText(190,yy,GetString("MESSAGE_0569"),RGB(255,255,255))
      
      CompilerIf #EXTENDED_VERSION
        allowed_savegames.w = #MAX_SAVE_GAMES
      CompilerElse
        allowed_savegames = 1
      CompilerEndIf
      
      showselect.b = #False

      For i = 1 To #MAX_SAVE_GAMES + #MAX_PD_SAVE_GAMES

        If i > #MAX_SAVE_GAMES
          pd = #True
          saveNumber = i - #MAX_SAVE_GAMES
          game = PDSaveGameList(saveNumber)
        Else
          pd = #False
          saveNumber = i
          game = SaveGameList(saveNumber)
        EndIf
        
        If saveNumber <= allowed_savegames
          ;Selection box
          If Not typingSaveName And (MouseInput\x > 40) And (MouseInput\x < 250) And
             (MouseInput\y > 99+i*20) And (MouseInput\y < 119+i*20)
            
            If sel = 1
              color_temp = color_sel
            Else
              color_temp = RGB(255,255,255)  ; white
            EndIf
            MyDrawText(40,100+i*20,Str(saveNumber),color_temp)
            
            ;Click on save game?
            If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
              MouseInput\LeftButton_wait_release = #True
              selectedSave = i
              ClickSave = #True
            EndIf
            
            ;Update which save is selected, but only if the mouse actually moved
            If MouseInput\x <> OldMouseX Or MouseInput\y <> OldMouseY
              selectedSave = i
              
              ;Remember our previous mouse position
              oldMouseX = MouseInput\x
              oldMouseY = MouseInput\y
            EndIf
          EndIf
          
          ;Valid savegames are white
          color_temp = RGB(255,255,255)  ; white
          
          ;Save games you hover over with mouse are drawn as blue
          If selectedSave = i
            color_temp = color_sel  ; blue
            showselect.b = i
            showgame = game
            ;Hover over AND invalid
            If game\version <> Str(#SAVEGAME_VERSION) Or Not game\valid
              color_temp = RGB(50,50,50)  ; dark gray
              showselect.b = 0
            EndIf
            
            ;Invalid savegames are gray
          ElseIf game\version <> Str(#SAVEGAME_VERSION) Or Not game\valid
            color_temp = RGB(128,128,128) ;gray
          EndIf

          If pd
            If ( MouseInput\x >= 23 ) And ( MouseInput\x <= 23+15 ) And
               ( MouseInput\y >= 100+i*20 ) And ( MouseInput\y <= 100+i*20+15 )
              ;mouseover explanation
              MyDrawText(30, 400, GetString("MESSAGE_delete_savegame"), RGB(255,255,255),260)
              ClipSprite(#SPRITE_TILESET_ENCHANTMENTS,16*9,16*3,16,16)
              If MouseInput\LeftButton And (Not MouseInput\LeftButton_wait_release)
                MouseInput\LeftButton_wait_release = #True
                DeletePDSlot(saveNumber)
              EndIf
            Else
              ClipSprite(#SPRITE_TILESET_ENCHANTMENTS,16*2,16*2,16,16)
            EndIf
            DisplayTransparentSprite(#SPRITE_TILESET_ENCHANTMENTS,23,100+i*20)
          Else
          ;quickslot selection checkbox
            Protected q$ = Mid(Options\quicksave_slots$,saveNumber,1)
            If ( MouseInput\x >= 23 ) And ( MouseInput\x <= 23+15 ) And
               ( MouseInput\y >= 100+saveNumber*20 ) And ( MouseInput\y <= 100+saveNumber*20+15 )
              ;mouseover explanation
              MyDrawText(30, 400, GetString("MESSAGE_QUICKSAVE_MOUSEOVER"), RGB(255,255,255),260)
              If MouseInput\LeftButton And (Not MouseInput\LeftButton_wait_release)
                MouseInput\LeftButton_wait_release = #True
                If q$ = "q" ;invert
                  q$ = "."
                Else
                  q$ = "q"
                EndIf
                ;Options\quicksave_slots$[saveNumber] = "q$" ;<-too bad it does not work this way..
                Options\quicksave_slots$ = Left(Options\quicksave_slots$,saveNumber-1) + q$ + Mid(Options\quicksave_slots$,saveNumber+1)
              EndIf   
            EndIf
            If q$ = "q"
              ClipSprite(#SPRITE_TILESET_ENCHANTMENTS,113+15,64,15,15)
            Else
              ClipSprite(#SPRITE_TILESET_ENCHANTMENTS,113,64,15,15)
            EndIf
            DisplayTransparentSprite(#SPRITE_TILESET_ENCHANTMENTS,23,100+i*20)
          EndIf

          ;Number
          MyDrawText(40,100+i*20,Str(saveNumber),color_temp)
          
          ;Name
          If selectedSave <> i Or Not typingSaveName
            MyDrawText(80,100+i*20,game\name,color_temp)
          EndIf
        Else
          MyDrawText(40, 100+i*20, Str(saveNumber), RGB(100,100,100))
          MyDrawText(80, 100+i*20, GetString("MESSAGE_1032"), RGB(100,100,100))
        EndIf
        
      Next i
      
      ;Typing a name?
      If typingSaveName
        
        MyFrontColor(RGB(255,255,255))
        Protected twidth.w = MyTextWidth(newSaveName$)
        Protected savename_width.w = 90+MyTextWidth(GetString("MESSAGE_0571"))
        If cursor < 16
          ;Box(savename_width+twidth, 100+selectedSave*20, 2, 15)
          ClipSprite(#SPRITE_GREY_1,0,0,2,15)
          DisplayTransparentSprite(#SPRITE_GREY_1, savename_width+twidth, 100+selectedSave*20 )
        EndIf
        
        ;Number
        MyDrawText(40,100+selectedSave*20,Str(selectedSave),RGB(255,255,255))
        
        ;Tell them that they are typing            
        MyDrawText(80,100+selectedSave*20,GetString("MESSAGE_0571"),RGB(255,255,255))
        
        ;New save name
        MyDrawText(savename_width,100+selectedSave*20,newSaveName$,RGB(255,255,255))  
      EndIf
      
      ;Draw save game info if this is a valid save
      If showselect
     
        ;draw date of selected save
        If showgame\date <> ""
          MyDrawText(320,120,"Date:",RGB(255,255,255))
          Protected date$ = FormatDate("%dd.%mm.%yyyy %hh:%ii",ParseDate("%yyyy%mm%dd%hh%ii%ss", showgame\date))
          MyDrawText(450,120,date$,RGB(255,255,255))
        EndIf
        
        ;Draw current dungeon level
        If showgame\level <> ""
          MyDrawText(320,140,"Labyrinth Level:",RGB(255,255,255))
          MyDrawText(450,140,showgame\level,RGB(255,255,255))
        EndIf
        
        ;Draw number of players
        If showgame\numplayers <> ""
          MyDrawText(320,160,"Players:",RGB(255,255,255))
          MyDrawText(450,160,showgame\numplayers,RGB(255,255,255))
        EndIf
        
        ;Draw screenshot of selected savegame?
        If IsSprite( screenshotCacheSprite(showselect) )
          DisplayTransparentSprite(screenshotCacheSprite(showselect),300, 220)
        EndIf
      EndIf
      
      ;Draw any message
      MyDrawText(25, 440, Message$, RGB(255, 255, 255))
      
      end_screen()       
    EndIf
    
    ;Use arrow keys to select a save
    If Not typingSaveName
      
      ; #PB_Key_Up
      If LabyKeyPressed(#PB_Key_Up,150)
        selectedSave = Max( 1, selectedSave - 1 )
      EndIf
      
      ; #PB_Key_Down
      If LabyKeyPressed(#PB_Key_Down,150)
        selectedSave = Min( selectedSave + 1, #MAX_SAVE_GAMES + #MAX_PD_SAVE_GAMES )
      EndIf
      
    EndIf
    
    ; #PB_Key_Return
    If selectedSave
      
      If LabyKeyPressed(#PB_Key_Return)
        ClickSave = #True
      EndIf

      ;quickslot toggle with keyboard
      If LabyKeyPressed(#PB_Key_Q) And selectedSave <= allowed_savegames
        q$ = Mid(Options\quicksave_slots$,selectedSave,1)
        If q$ = "q" ;invert
          q$ = "."
        Else
          q$ = "q"
        EndIf
        ;Options\quicksave_slots$[selectedSave] = "q$" ;<-too bad it does not work this way..
        Options\quicksave_slots$ = Left(Options\quicksave_slots$,selectedSave-1) + q$ + Mid(Options\quicksave_slots$,selectedSave+1)
      EndIf

      ;permadeath slot deletion with keyboard
      If LabyKeyPressed(#PB_Key_Delete) And (selectedSave > #MAX_SAVE_GAMES)
        DeletePDSlot(selectedSave-#MAX_SAVE_GAMES)
      EndIf

    EndIf
    
    ;Used keyboard or mouse to initiate saving the game?
    If ClickSave
      ClickSave = #False
      
      ;go go!
      If save And selectedSave <= allowed_savegames 
        If typingSaveName
          abort = #True
        Else
          newSaveName$ = SaveGameList(selectedSave)\name
        EndIf
        typingSaveName = #True
      Else
        If selectedSave <= #MAX_SAVE_GAMES
          ;Empty savegame?
          If SaveGameList(selectedSave)\Name = ""
            Message$ = GetString("MESSAGE_0406")
            Continue
          EndIf
        
          ;Wrong save version?
          If SaveGameList(selectedSave)\version <> Str(#SAVEGAME_VERSION) And #DEBUG_SWITCH_IGNORE_VERSION = #False
            Message$ = GetString("MESSAGE_0320")
            Continue
          EndIf
        Else
          ;Wrong save version?
          If PDSaveGameList(selectedSave-#MAX_SAVE_GAMES)\version <> Str(#SAVEGAME_VERSION) And #DEBUG_SWITCH_IGNORE_VERSION = #False
            Message$ = GetString("MESSAGE_0320")
            Continue
          EndIf
        EndIf
        abort = #True
      EndIf
      
    EndIf
    
    ; #PB_Key_Escape
    If LabyKeyPressed(#PB_Key_Escape)
      If typingSaveName
        typingSaveName = #False
      Else
        selectedSave = #False
        abort = #True
      EndIf
    EndIf 
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      MouseInput\RightButton_wait_release = 1
      If typingSaveName
        typingSaveName = #False
      Else
        selectedSave = #False
        abort = #True
      EndIf
    EndIf
    
    ;Typing a save game name?
    If typingSaveName
      Protected oldName$ = newSaveName$
      newSaveName$ = keyboard_string(newSaveName$)
      If Len(newSaveName$) > 13
        newSaveName$ = Mid(newSaveName$, 1, 13)
      EndIf
      If oldName$ <> newSaveName$
        something_changed = #True
      EndIf
      
      cursor = (cursor + 1) % 32
      If cursor % 16 = 0
        something_changed = #True
      EndIf
      
      If abort And newSaveName$ = ""
        abort = #False
        typingSaveName = #False
      EndIf
    EndIf    
    
  Until abort
  
  ;Clear the screenshot cache
  For i = 1 To #MAX_SAVE_GAMES + #MAX_PD_SAVE_GAMES
    If IsImage( screenshotCache(i) )
      FreeImage( screenshotCache(i) )
    EndIf
    If IsSprite( screenshotCacheSprite(i) )
      FreeSprite(screenshotCacheSprite(i))
    EndIf
  Next i
  FreeArray( screenshotCache() )
  
  ;Save or load the game?
  If selectedSave
    If selectedSave <= #MAX_SAVE_GAMES
      Protected savename$ = "laby" + Str(selectedSave) + ".sav"
      ;Save the game?
      If save
      
        ;actually save the game
        SaveToSlot(selectedSave, newSaveName$)
      
        ;Load the game?
      Else
        LoadGame(savename$, SaveGameList(selectedSave)\checksum )
        ProcedureReturn 1
      EndIf
    ElseIf Not save ;load a permadeath game (no normal save option for those)
      savename$ = "laby_pd" + Str(selectedSave-#MAX_SAVE_GAMES) + ".sav"
      LoadGame(savename$, PDSaveGameList(selectedSave-#MAX_SAVE_GAMES)\checksum )
      ProcedureReturn 1
    EndIf

  EndIf
  
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 443
; FirstLine = 400
; Folding = ---
; EnableXP
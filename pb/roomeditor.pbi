;
; ------------------------------------------------------------
;
;   mapeditor.pbi
;   editor to create and edit maps
;
; ------------------------------------------------------------

Macro GetMapTile(XPOSITION, YPOSITION, MAPTEMPLATE)
  MAPTEMPLATE\room( (XPOSITION) * (MAPTEMPLATE\Size+1) + (YPOSITION) )
EndMacro

; --------------------------------------------------------------------------------------
;Inserts a map template into the specified coordinates
Procedure InsertMap(x.w, y.w, *Map.MapTemplate, *Level.World)
  Protected i.w, j.w, stat1.w
  Protected MonsterID.w, monstat.w
  
  ;Check if map fits
  If x + *Map\Size > *Level\Size Or y + *Map\Size > *Level\Size
    LOG_ERROR("Map does not fit inside map!")
    ProcedureReturn
  EndIf
  
  ;Spawn all objects in the room
  For i = 0 To *Map\Size-1
    For j = 0 To *Map\Size-1
      Protected *Tile.laby_tile = GetMapTile(i, j, *Map)

      ;ramdomize water tiles 
      Protected reset_water.w = #False
      If *Tile\Background = #FIELD_WATER And *Tile\Foreground = 0
        reset_water = #True
        Select MyRand(#RNG_LEVELGEN,31)
          Case 31
            *Tile\Background = #FIELD_WATER_GREEN_CHEST
          Case 29,30
            *Tile\Background = #FIELD_WATER_CHEST
          Case 27,28
            *Tile\Background = #FIELD_WATER_GOLD
          Case 25,26 ;bones need to be foreground
            *Tile\Foreground = #FIELD_WATER_SKELETON
          Default
            ;1 monster every 12th water tile
            If (*Tile\Monster = 0) And MyRand(#RNG_LEVELGEN,11) = 0
              MonsterID = GenerateRandomMonster(*Level\DungeonLevel, #RANDOM_WATER_MONSTER )
              monstat = GenerateMonsterStatus(*Level , MonsterID )
              If MyRand(#RNG_LEVELGEN,9) = 9 ;spawn active
                SpawnMonster(x+i, y+j, *Level, MonsterID, #PB_Default, monstat, 0, 0, #True )
              Else ;spwan lurker
                *Tile\Foreground = #FIELD_WATERMONSTER
                *Tile\stat1 = MonsterID
                *Tile\stat2 = monstat
              EndIf
            EndIf
        EndSelect
      EndIf


      ;set all those missing tile stats      
      If *Tile\Foreground = #FIELD_STAFFPIECE
        *Tile\stat1 =  *Map\ContainsStaffPiece
      EndIf
      
      If *Tile\Foreground = #FIELD_GAMBLER
        *Tile\stat1 =  *Level\DungeonLevel * 7 + MyRand(#RNG_PLAYER_DAMAGE,*Level\DungeonLevel * 6)
      EndIf
      
      If fields(*Tile\Foreground)\has_treasure; And *Tile\stat1 = 0
        Select *Tile\Foreground
          Case #FIELD_CHEST, #FIELD_MEADOW_CHEST
            *Tile\stat1 = GenerateMundaneTreasure(*Level\DungeonLevel + PlayerGetLuck(*CurrentPlayer) -1 )
          Case #FIELD_BLUECHEST1,#FIELD_BLUECHEST2
            *Tile\stat1 = GenerateUncommonTreasure(*Level\DungeonLevel + PlayerGetLuck(*CurrentPlayer)  -1)
          Case #FIELD_MEADOW_GREENCHEST1, #FIELD_GREENCHEST1,#FIELD_MEADOW_GREENCHEST2, #FIELD_GREENCHEST2
            *Tile\stat1 = GenerateMagicTreasure(*Level\DungeonLevel + PlayerGetLuck(*CurrentPlayer) -1)
        EndSelect
      EndIf
      If fields(*Tile\Background)\has_treasure; And *Tile\stat1 = 0
        Select *Tile\Background
          Case #FIELD_WATER_CHEST
            *Tile\stat1 = GenerateMundaneTreasure(*Level\DungeonLevel + PlayerGetLuck(*CurrentPlayer))
          Case  #FIELD_WATER_GREEN_CHEST
            *Tile\stat1 = GenerateMagicTreasure(*Level\DungeonLevel + PlayerGetLuck(*CurrentPlayer))
        EndSelect
      EndIf

      If fields(*Tile\Foreground)\IsTrap
        *Tile\stat1 = MyRand(#RNG_LEVELGEN,99)  ;Difficulity
        *Tile\stat2 = MyRand(#RNG_LEVELGEN,99)  ;Detect chance
      EndIf

      If fields(*Tile\Foreground)\HasBones 
        ;25% of all skeletons and bones are really bone lurkers
        *Tile\stat1 = #False
        If (Not reset_water) And MyRand(#RNG_LEVELGEN,99) < 25 ;not water bones
          *Tile\stat1 = GenerateRandomMonster(*Level\DungeonLevel, #RANDOM_BONE_LURKER_MONSTER)
        EndIf
      EndIf

      ;Place tile
      SetTile(x+i, y+j, *Level, *Tile\Background, *Tile\Foreground, *Tile\stat1, *Tile\stat2)

      If reset_water = #True
        *Tile\Background = #FIELD_WATER
        *Tile\Foreground = 0
        *Tile\stat1 = 0
        *Tile\stat2 = 0
      EndIf
      
      ;Spawn monsters
      If *Tile\Monster And Not *Tile\Monster\mainmonster
        MonsterID = *Tile\Monster\number
        monstat = GenerateMonsterStatus(*Level , MonsterID )
        SpawnMonster(x+i, y+j, *Level, MonsterID, #PB_Default, monstat, 0, 0, #True )
      EndIf
      
      ;Spawn item
      If *Tile\Item
        GetTile(x+i, y+j, *Level)\Item = SpawnItem(*Tile\Item\ItemID, *Tile\Item\Amount, *Tile\Item\Status, *Tile\Item\PowerLevel, *Tile\Item\Durability)  
      EndIf
      
    Next
  Next
  
  ;handle triggers
  ForEach *Map\room_trigger()
    If *Map\room_trigger()\signal = #TRIGGER_SIGNAL_ON_ENTER
      *CurrentPlayer\character_x = x + *Map\room_trigger()\target_x
      *CurrentPlayer\character_y = y + *Map\room_trigger()\target_y
    Else
      If *Map\room_trigger()\action = #TRIGGER_ACTION_PLACE_STAFF_PIECE
        *Map\room_trigger()\action = #TRIGGER_ACTION_PLACE_STAFF_PIECE + *Map\ContainsStaffPiece
      EndIf
      AddTrigger(*Level, x+*Map\room_trigger()\x, y+*Map\room_trigger()\y, x+*Map\room_trigger()\target_x, y+*Map\room_trigger()\target_y, *Map\room_trigger()\signal, *Map\room_trigger()\action, *Map\room_trigger()\one_time)
    EndIf
  Next
  
  ;handle special fields
  ForEach *Map\special()
    Protected MerchantID.w, TrapID.w
    ;*Tile.laby_tile = GetMapTile(*Map\special()\x, *Map\special()\y, *Map)
    
    Select *Map\special()\field
      Case #SPECIAL_RANDOM_MONSTER:
        MonsterID = GenerateRandomMonster(*Level\DungeonLevel, #RANDOM_LAND_MONSTER )
        SpawnMonster(*Map\special()\x+x,*Map\special()\y+y,*Level, MonsterID, #PB_Default, #MONSTERSTATUS_NORMAL, 0, 0, #True )
      Case #SPECIAL_RANDOM_TRAP:
        TrapID = RandomTrap(*Level\DungeonLevel)
        If TrapID
          SetTile(*Map\special()\x+x,*Map\special()\y+y, *Level, 0 , TrapID, MyRand(#RNG_LEVELGEN,99), MyRand(#RNG_LEVELGEN,99))
        EndIf
      Case #SPECIAL_RANDOM_TRAINER:
        SetTile(*Map\special()\x+x, *Map\special()\y+y, *Level, 0, #FIELD_TRAINER1+MyRand(#RNG_LEVELGEN,9), 0)
      Case #SPECIAL_RANDOM_COMPANION:
        SetTile(*Map\special()\x+x,*Map\special()\y+y, *Level, 0, #FIELD_TRAINER1+MyRand(#RNG_LEVELGEN,9), -1)
      Case #SPECIAL_RANDOM_MERCHANT:
        MerchantID = CreateMerchant(#PB_Any, *Level\DungeonLevel, #False)
        SetTile(*Map\special()\x+x, *Map\special()\y+y, *Level, 0, Game\Merchants()\face, MerchantID )
    EndSelect
  Next
  
EndProcedure

; --------------------------------------------------------------------------------------------

Procedure ResetRoom( *Room.MapTemplate )
  Protected i.i, Size.b, DefaultFloor.a
  
  ;Save room size
  Size = *Room\Size
  DefaultFloor = *Room\standard_tile
  
  ;Release any allocated memory
  For i = 0 To ArraySize(*Room\room())
    ;release memory
    If *Room\room(i)\Monster
      FreeMemory( *Room\room(i)\Monster )
      *Room\room(i)\Monster = #Null
    EndIf
    
    ;release memory
    If *Room\room(i)\Item
      FreeMemory( *Room\room(i)\Item )  
      *Room\room(i)\Item = #Null
    EndIf
  Next
  
  ;Clear and reset everything
  ClearStructure(*Room, MapTemplate)
  InitializeStructure(*Room, MapTemplate)
  
  ;Allocate memory for tiles
  *Room\Size = Size
  ReDim *Room\room((Size+1) * (Size+1))
  
  ;Fill room with default floor
  *Room\standard_tile = DefaultFloor
  For i = 0 To ArraySize(*Room\room())
    *Room\room(i)\Background = *Room\standard_tile
    *Room\room(i)\Foreground = 0
  Next
  
EndProcedure

; --------------------------------------------------------------------------------------------
;spawns a monster in the room editor... returns #True on success
Procedure RoomEditorSpawnMonster(x.w, y.w, MonsterID.w, *Room.MapTemplate)
  Protected *NewMonster.monster_type
  Protected *BigMonster.monster_type
  Protected bigmonster_x, bigmonster_y
  Protected Bigmonster.b
  Protected xd, yd
  
  ; if there is a monster already overwrite it
  *NewMonster = GetMapTile(x, y, *Room)\monster
  
  ;Already a monster pointer here?
  If *NewMonster
    Protected OldMonsterID.w = *NewMonster\number
    
    ;Cannot spawn any monsters on top of bigmonsters
    If *NewMonster\mainmonster
      ProcedureReturn #False
    EndIf
    
    ;Are we replacing an existing bigmonster?
    If monster(OldMonsterID)\MonsterSize\x + monster(OldMonsterID)\MonsterSize\y > 2
      For bigmonster_x = 0 To monster(OldMonsterID)\MonsterSize\x-1
        For bigmonster_y = 0 To monster(OldMonsterID)\MonsterSize\y-1
          If bigmonster_x  <> 0 Or bigmonster_y <> 0
            xd = x+bigmonster_x+1
            yd = y+bigmonster_y
            FreeMemory( GetMapTile(xd, yd, *Room)\monster )
            GetMapTile(xd, yd, *Room)\Monster = #Null
          EndIf
        Next bigmonster_y 
      Next bigmonster_x
    EndIf
  EndIf
  
  ;Are we spawning a bigmonster?
  Bigmonster = #False
  If monster(MonsterID)\MonsterSize\x + monster(MonsterID)\MonsterSize\y > 2
    BigMonster = #True
  EndIf
  
  ;Can't spawn big monsters on top of other monsters or on positions they dont fit
  If Bigmonster
    For bigmonster_x = 0 To monster(MonsterID)\MonsterSize\x-1
      For bigmonster_y = 0 To monster(MonsterID)\MonsterSize\y-1
        If bigmonster_x <> 0 Or bigmonster_y <> 0
          xd = x+bigmonster_x+1
          yd = y+bigmonster_y
          
          If xd > *Room\size Or yd > *Room\size Or *Room\room(yd * *Room\size + xd)\monster
            ProcedureReturn #False
          EndIf
        EndIf  
      Next bigmonster_y 
    Next bigmonster_x
  EndIf
  
  ;Allocate memory
  If Not *NewMonster
    *NewMonster = AllocateMemory( SizeOf(monster_type) )
    GetMapTile(x, y, *Room)\monster = *NewMonster
  EndIf
  
  ;Set new monster
  *NewMonster\x = x
  *NewMonster\y = y
  *NewMonster\number = MonsterID
  *NewMonster\hp = monster(MonsterID)\Life
  *NewMonster\status = #MONSTERSTATUS_NORMAL
  *NewMonster\duration = 0
  *NewMonster\room = 0
  *NewMonster\container = #False             ;Default no chest
  *NewMonster\item = #False                  ;Default no item
  *NewMonster\mainmonster = #Null            ;Point to main tile of a big monster 
  
  ; place other bigmonster tiles
  If Bigmonster
    For bigmonster_x = 0 To monster(MonsterID)\MonsterSize\x-1
      For bigmonster_y = 0 To monster(MonsterID)\MonsterSize\y-1
        If bigmonster_x <> 0 Or bigmonster_y <> 0
          *BigMonster = AllocateMemory( SizeOf(monster_type) )
          *BigMonster\x = x+bigmonster_x
          *BigMonster\y = y+bigmonster_y
          *BigMonster\number = MonsterID
          *BigMonster\hp = monster(MonsterID)\Life
          *BigMonster\mainmonster = *NewMonster     ;Point to main tile of a big monster                    
          GetMapTile(x+bigmonster_x, y+bigmonster_y, *Room)\monster = *BigMonster
        EndIf
      Next bigmonster_y
    Next bigmonster_x              
  EndIf
  
  ProcedureReturn #True
EndProcedure

; --------------------------------------------------------------------------------------------
;Version 4 map loader
Procedure LoadOneMapV4(*Room.MapTemplate, dir.s, Type.b)
  Protected x.w, y.w
  
  *Room\path = dir
  ;Allocate memory for tilemap (dynamic sized)
  *Room\Size            = ReadPreferenceLong("size", #DEFAULT_ROOM_SIZE)
  ReDim *Room\room( (*Room\Size+1) * (*Room\Size+1) )
  
  *Room\Type            = Type
  *Room\name            = ReadPreferenceString("name", "Unnamed")
  *Room\author          = ReadPreferenceString("author", "")
  *Room\created         = ReadPreferenceString("created", "")
  *Room\sound           = ReadPreferenceString("sound", "")
  *Room\multiplier      = ReadPreferenceLong("chance_multiplier", 1)
  *Room\minlevel        = ReadPreferenceLong("minlevel", 1)
  *Room\standard_tile   = ReadPreferenceLong("standard_tile", #FIELD_EMPTY)
  *Room\message_color   = ReadPreferenceLong("message_color", 1)
  
  ;Load Image (if any)
  Protected Image$ = ReadPreferenceString("picture", "")
  If Image$ <> ""
    *Room\SpriteID = LoadSprite(#PB_Any, Image$, #PB_Sprite_AlphaBlending)
    If Not IsSprite(*Room\SpriteID)
      LOG_WARNING("Failed to load custom map image: " + dir + "/" + Image$)
    EndIf
  EndIf
  
  ;Load sound effects (if any)
  If *Room\sound <> ""
    ;Load it from the local folder
    If FileSize(dir + "/" + *Room\name + "/" + *Room\sound) <> -1
      *Room\SoundID = LabyLoadSound( #PB_Any, dir + "/" + *Room\name + "/" + *Room\sound )
      
      ;Load it from the global folder
    Else
      *Room\SoundID = LabyLoadSound( #PB_Any, "sounds/" + *Room\sound )
    EndIf
    
  EndIf  
  
  ;Finished reading text file
  ClosePreferences()
  
  ;Try load data file
  Protected FileID.i = 1
  ReadFile(FileID, dir + "/map.dat")
  If Not IsFile(FileID)
    LOG_ERROR("Error loading room file! (" + dir + "/map.dat)")
    ProcedureReturn #False
  EndIf
  
  
  ;Temproary arrays for room convertion
  Protected Dim TempMap.laby_tile( ArraySize(*Room\room()) )  
  Protected Dim TempMonster.w( ArraySize(*Room\room()) )
  
  ;Load tile data
  For x = 0 To *Room\Size
    For y = 0 To *Room\Size
      Protected *Tile.laby_tile
      Protected *Item.item_type
      
      *Tile = TempMap(y * *Room\Size + x + 1)
      
      ;Load tile data
      *Tile\Background = ReadWord(FileID)
      *Tile\Foreground = ReadWord(FileID)
      *Tile\stat1 = ReadWord(FileID)
      *Tile\stat2 = ReadWord(FileID)
      
      ;Any item
      If ReadByte(fileID)
        *Item = AllocateMemory(SizeOf(item_type))
        ReadData(FileID, *Item, SizeOf(item_type))
        *Tile\Item = *Item
      EndIf
      
      ;Is there a monster here as well?
      If ReadByte(fileID)
        Protected MonsterName$
        Protected MonsterID.w
        
        ;Spawn monster
        MonsterName$ = ReadString(fileID)
        TempMonster(x * (*Room\Size+1) + y) = GetMonsterIDByName(MonsterName$)
        
      EndIf      
      
    Next y
  Next x
  
  ;Convert from old format to new
  For x = 0 To *Room\Size
    For y = 0 To *Room\Size
      CopyStructure(TempMap(y * *Room\Size + x + 1), GetMapTile(x, y, *Room), laby_tile)
      
      ;Spawn monster here?
      If TempMonster(x * (*Room\Size+1) + y)
        RoomEditorSpawnMonster(x, y, TempMonster(x * (*Room\Size+1) + y), *Room)
      EndIf
    Next y
  Next x
  
  ;Read linked lists
  ReadLinkedList( FileID, *Room\room_trigger(), SizeOf(trigger_struct) )
  ReadLinkedList( FileID, *Room\special(), SizeOf(special_struct) )
  
  ;Convert linked lists to new version
  ForEach *Room\room_trigger()
    *Room\room_trigger()\target_x - 1
    *Room\room_trigger()\x - 1
  Next
  ForEach *Room\special()
    *Room\special()\x - 1
  Next
  
  ;all done!
  CloseFile(FileID)  
  FreeArray(TempMap())
  FreeArray(TempMonster())
EndProcedure

; --------------------------------------------------------------------------------------------

Procedure LoadOneMap(*Room.MapTemplate, dir.s, Type.b)
  Protected x, y, i.w
  Protected FileID.i
  Protected *Item.item_type
  Protected FileVersion.l
  
  ;Make sure room file exists
  If Not OpenPreferences(dir + "/map.txt")
    LOG_WARNING("Could not open room file (" + dir + "/map.txt)")
    ProcedureReturn
  EndIf
  
  ;Check if versions match (if they don't, try to load anyway but spit out a warning)
  FileVersion = ReadPreferenceLong("file_version", 0)
  If #ROOM_VERSION <> FileVersion
    
    Select FileVersion
      Case 1 To 4
        LOG_INFO("Converting old map format to new: " + dir)
        LoadOneMapV4(*Room, dir, Type)
        ClosePreferences()
        ProcedureReturn
        
      Default
        LOG_WARNING("Trying to load older or newer map format.")        
    EndSelect
    
  EndIf
  
  *Room\path = dir
  ;Allocate memory for tilemap (dynamic sized)
  *Room\Size            = ReadPreferenceLong("size", #DEFAULT_ROOM_SIZE)
  ReDim *Room\room( (*Room\Size+1) * (*Room\Size+1) )
  
  *Room\Type                = Type
  *Room\name                = ReadPreferenceString("name", "Unnamed")
  *Room\author              = ReadPreferenceString("author", "")
  *Room\created             = ReadPreferenceString("created", "")  
  *Room\sound               = ReadPreferenceString("sound", "")
  *Room\multiplier          = ReadPreferenceLong("chance_multiplier", 1)
  *Room\minlevel            = ReadPreferenceLong("minlevel", 1)
  *Room\standard_tile       = ReadPreferenceLong("standard_tile", #FIELD_EMPTY)
  *Room\message_color       = ReadPreferenceLong("message_color", 1)
  *Room\ContainsStaffPiece  = ReadPreferenceLong("staff_piece", 0)
  

  ;Load Image (if any)
  Protected Image$ = ReadPreferenceString("picture", "")
  If Image$ <> ""
    *Room\SpriteID = LoadSprite(#PB_Any, dir + "/" + Image$, #PB_Sprite_AlphaBlending)
    If Not IsSprite(*Room\SpriteID)
      LOG_WARNING("Failed to load custom map image: " + dir + "/" + Image$)
    EndIf
  EndIf
  
  ;Load sound effects (if any)
  If *Room\sound <> ""
    ;Load it from the local folder
    If FileSize(dir + "/" + *Room\name + "/" + *Room\sound) <> -1
      *Room\SoundID = LabyLoadSound( #PB_Any, dir + "/" + *Room\name + "/" + *Room\sound )
      
      ;Load it from the global folder
    Else
      *Room\SoundID = LabyLoadSound( #PB_Any, "sounds/" + *Room\sound )
    EndIf
  EndIf
  
  ;Finished reading text file
  ClosePreferences()
  
  ;Try load data file
  FileID = 1
  ReadFile(FileID, dir + "/map.dat")
  If Not IsFile(FileID)
    LOG_ERROR("Error loading room file! (" + dir + "/map.dat)")
    ProcedureReturn
  EndIf
  
  ;Load tile data
  For x = 0 To *Room\Size
    For y = 0 To *Room\Size
      Protected *Tile.laby_tile
      
      ;Room map format changed in version 5 and later, but we still support the old one
      *Tile = GetMapTile(x, y, *Room)

      ;Load tile data
      *Tile\Background = ReadWord(FileID)
      *Tile\Foreground = ReadWord(FileID)
      *Tile\stat1 = ReadWord(FileID)
      *Tile\stat2 = ReadWord(FileID)
      
      ;Any item
      If ReadByte(fileID)
        *Item = AllocateMemory(SizeOf(item_type))
        ReadData(FileID, *Item, SizeOf(item_type))
        *Tile\Item = *Item
      EndIf
      
      ;Is there a monster here as well?
      If ReadByte(fileID)
        Protected MonsterName$
        Protected MonsterID.w
        
        ;Spawn monster
        MonsterName$ = ReadString(fileID)
        MonsterID = GetMonsterIDByName(MonsterName$)
        If Not MonsterID
          LOG_WARNING("Invalid monster name: " + MonsterName$ + " (" + *Room\name + ")")
          Continue
        EndIf
        
        RoomEditorSpawnMonster(x, y, MonsterID, *Room)
      EndIf      
      
    Next y
  Next x
  
  ;Read linked lists
  ReadLinkedList( FileID, *Room\room_trigger(), SizeOf(trigger_struct) )
  ReadLinkedList( FileID, *Room\special(), SizeOf(special_struct) )
  
  ;all done!
  CloseFile(FileID)
EndProcedure

; ------------------------------------------------------------
Procedure LoadMapList(Type.b, Local.b, List GameDir.directory_struct())
  Protected Type$, Path$
  Protected *entry.directory_struct
  
  ;Determine folder name
  Select Type
    Case #MAPTYPE_ROOM
      Type$ = "rooms"
      
    Case #MAPTYPE_TOWN_BLOCK
      Type$ = "townblocks"
      
    Default
      Type = #MAPTYPE_LEVEL
      Type$ = "levels"
  EndSelect
  
  ;Build pathname
  If Local
    Path$ = LABY_ENVIRONMENT_PATH$ + "/maps/" + Type$
  Else
    Path$ = "maps/" + Type$
  EndIf
  
  ;Build a list of all valid rooms
  If ExamineDirectory(0, Path$, "*")  
    While NextDirectoryEntry(0)
      If DirectoryEntryName(0) <> "." And DirectoryEntryName(0) <> ".."
        *entry = AddElement(GameDir())
        With *entry
          \name = Path$ + "/" + DirectoryEntryName(0)
          \Date = FormatDate("%dd.%mm.%yyyy", DirectoryEntryDate(0, #PB_Date_Modified))
          \Type = Type
        EndWith
      EndIf
    Wend
    FinishDirectory(0)
  EndIf
  
EndProcedure

; ------------------------------------------------------------

Procedure load_room(*act_room.MapTemplate)
  
  Protected NewList gamedir.directory_struct()
  Protected rowcounter.w, pagecounter.w, status.w = 0
  Protected over_exitbutton.b
  Protected up.w = 0, down.w = 0, offset.w = 0, i.w
  
  ;Build a list of all valid rooms
  
  LoadMapList(#MAPTYPE_ROOM, #True, gamedir())
  LoadMapList(#MAPTYPE_ROOM, #False, gamedir())
  LoadMapList(#MAPTYPE_TOWN_BLOCK, #True, gamedir())
  LoadMapList(#MAPTYPE_TOWN_BLOCK, #False, gamedir())
  LoadMapList(#MAPTYPE_LEVEL, #True, gamedir())
  LoadMapList(#MAPTYPE_LEVEL, #False, gamedir())
        
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ;Right mousebutton to abort
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      MouseInput\RightButton_wait_release = #True
      status = 1
    EndIf
    
    If MouseInput\x >= #POS_EXIT_X And MouseInput\x <= #POS_EXIT_X + 32 And MouseInput\y >= #POS_EXIT_Y And MouseInput\y <= #POS_EXIT_Y + 32
      over_exitbutton = 1
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
        MouseInput\LeftButton_wait_release = 1
        status = 1
      EndIf 
    Else
      over_exitbutton = 0
    EndIf
    
    
    If something_changed
      ClearScreen(0)  
      
      ;Draw buttons
      If DoButton(#BUTTON_PAGE_UP, #POS_LEVEL_UP_X, #POS_LEVEL_UP_Y-64, #PB_Key_PageUp, 1, "", 0, 0, 150)
        up = 15
      EndIf
      
      If DoButton(#BUTTON_PAGE_DOWN, #POS_LEVEL_UP_X, #POS_LEVEL_UP_Y+32, #PB_Key_PageDown, 1, "", 0, 0, 150 )
        down = 15
      EndIf
      
      If DoButton(#BUTTON_UP, #POS_LEVEL_UP_X, #POS_LEVEL_UP_Y-32, #PB_Key_Up, 1, "", 0, 0, 100) Or MouseInput\z > 0
        up = 1
      EndIf
      
      If DoButton(#BUTTON_DOWN, #POS_LEVEL_UP_X, #POS_LEVEL_UP_Y, #PB_Key_Down, 1, "", 0, 0, 100) Or MouseInput\z < 0
        down = 1
      EndIf
      
      ;Draw toptext
      MyDrawText(#POS_LOADSAVE_X, 5, "FILE NAME", RGB(255, 255, 0))
      MyDrawText(#POS_FILESIZE_X, 5, "MODIFIED", RGB(255, 255, 0))
      MyDrawText(#POS_FILESIZE_X-100, 5, "TYPE", RGB(255, 255, 0))
      
      ;Draw each entry
      rowcounter = 1
      SelectElement(gamedir(), offset)
      For i = 0 To 29
        
        MyFrontColor(RGB(255,255,255))
        If MouseInput\x > #POS_LOADSAVE_X And MouseInput\x < #POS_LOADSAVE_X+400 And MouseInput\y >= #POS_LOADSAVE_Y+i*20 And MouseInput\y <= #POS_LOADSAVE_Y+i*20+20
          MyFrontColor(RGB(1,1,255))
          If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
            MouseInput\LeftButton_wait_release = #True
            ResetRoom(*act_room)
            LoadOneMap(*act_room, gamedir()\name, gamedir()\Type)
            ProcedureReturn #True
          EndIf
        EndIf
        MyDrawText( #POS_LOADSAVE_X, #POS_LOADSAVE_Y+i*20, Right(gamedir()\name, 35) )
        MyDrawText( #POS_FILESIZE_X, #POS_LOADSAVE_Y+i*20, gamedir()\Date )
        
        Select gamedir()\type
          Case #MAPTYPE_ROOM
            MyDrawText( #POS_FILESIZE_X-100, #POS_LOADSAVE_Y+i*20, "Room"  )
          Case #MAPTYPE_LEVEL
            MyDrawText( #POS_FILESIZE_X-100, #POS_LOADSAVE_Y+i*20, "Level"  )
          Case #MAPTYPE_TOWN_BLOCK
            MyDrawText( #POS_FILESIZE_X-100, #POS_LOADSAVE_Y+i*20, "Town Block"  )
          Default
            MyDrawText( #POS_FILESIZE_X-100, #POS_LOADSAVE_Y+i*20, "Unknown"  )
        EndSelect
        
        If Not NextElement(gamedir())
          Break
        EndIf
      Next
      
      If up
        offset = offset - up
        If offset < 0
          offset = 0
        EndIf
        up = 0
      EndIf
      
      If down
        offset = offset + down
        If offset > ListSize(gamedir()) - 10
          offset = Max(0, ListSize(gamedir()) - 10)
        EndIf
        down = 0
      EndIf
      
      ; exit button
      If over_exitbutton
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 3*32, 32, 31, 31)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 2*32, 32, 31, 31)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_EXIT_X, #POS_EXIT_Y)
      
      end_screen()
    EndIf ; something_changed
    
  Until status > 0
  
  
  ProcedureReturn #False
  
EndProcedure

; ------------------------------------------------------------

Procedure SaveMap(*act_room.MapTemplate, Type.b)
  
  Protected x, y
  Protected Path$
  Protected MyEnv$ = LABY_ENVIRONMENT_PATH$ + "/"

  CompilerIf #DEBUG_SWITCH_DEVELOPER_MODE
    MyEnv$ = ""
  CompilerEndIf
  
  If *act_room\name = ""
    AddMessage(*CurrentPlayer, "No map name!", #COLOR_RED)
    ProcedureReturn #False
  EndIf
  
  ;Determine folder name
  Select Type
    Case #MAPTYPE_ROOM
      Path$ = MyEnv$ + "maps/rooms"
      
    Case #MAPTYPE_TOWN_BLOCK
      Path$ = MyEnv$ + "maps/townblocks"
      
    Default
      Path$ = MyEnv$ + "maps/levels"
  EndSelect  
  
  ;Make sure the maps folder exists
  CreateDirectory(MyEnv$ + "maps")
  
  If FileSize(Path$) < 0
    CreateDirectory(Path$)
  EndIf
  
  If FileSize(Path$ + *act_room\name) <> -2
    CreateDirectory(Path$ + "/" + *act_room\name)
  EndIf
  
  If Not CreatePreferences(Path$ + "/" + *act_room\name + "/map.txt")
    AddMessage(*CurrentPlayer, "Could not create file: " + Path$ + "/" + *act_room\name + "/map.txt", #COLOR_RED)
    ProcedureReturn #False
  EndIf
  
  WritePreferenceLong("file_version", #ROOM_VERSION)
  WritePreferenceString("name", *act_room\name)
  WritePreferenceLong("size", *act_room\Size)
  WritePreferenceString("author", *act_room\author)
  If *act_room\created = ""
    *act_room\created = FormatDate("%dd.%mm.%yyyy", Date())
  EndIf
  
  ClosePreferences()
  
  ;Try to save data file
  If CreateFile(0, Path$ + "/" + *act_room\name + "/map.dat")
    
    ;Save each tile
    For x = 0 To *act_room\Size
      For y = 0 To *act_room\Size
        Protected *Tile.laby_tile = GetMapTile(x, y, *act_room)
        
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
        Else
          WriteByte(0, #False)      ;No monster on this tile
        EndIf   
        
      Next y
    Next x    
    
    ;Save linked lists
    WriteLinkedList(0, *act_room\room_trigger(), SizeOf(trigger_struct))
    WriteLinkedList(0, *act_room\special(), SizeOf(special_struct))
    
    ;Finished!
    CloseFile(0)
    AddMessage(#Null, "Map was successfully saved!", #COLOR_GREEN)
    ProcedureReturn #True
  EndIf
  
  ;Something went wrong!
  AddMessage(#Null, "Could not save map!", #COLOR_RED)
  ProcedureReturn #False
  
EndProcedure

; ------------------------------------------------------------
Procedure EditMapOptions(*Map.MapTemplate)
  Protected typingCreatorName.b, typingRoomName.b, InputLanguage.b, typingMessage.b
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    If (MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release) Or MouseInput\RightButton
      typingCreatorName = #False
      typingRoomName = #False
      typingMessage = #False
    EndIf
    
    If something_changed
      Protected x.w, y.w
      ClearScreen(0)
      draw_plain_frame(-1)
      
      If DoButton(#BUTTON_OK, 520, 420, #PB_Key_Escape)
        Break
      EndIf
      
      x = 20
      y = 50
      
      ;Map name
      MyDrawText( x, y, "Roomname:", RGB(255,255,255) )
      y + 20
      If MouseInput\x > x And MouseInput\x < x+#ROOMNAME_WIDTH And MouseInput\y > y And MouseInput\y < y+#ROOMNAME_HEIGHT
        If MouseInput\LeftButton
          typingRoomName = #True
          MouseInput\LeftButton_wait_release = #True
        EndIf
      EndIf
      *Map\name = DoInputField(x, y, *Map\name, 250, typingRoomName)
      y + 40
      
      ;Author
      MyDrawText( x, y, "Author:", RGB(255,255,255) )
      y + 20
      If MouseInput\x > x And MouseInput\x < x+#ROOMNAME_WIDTH And MouseInput\y > y And MouseInput\y < y+#ROOMNAME_HEIGHT
        If MouseInput\LeftButton
          typingCreatorName = #True
          MouseInput\LeftButton_wait_release = #True
        EndIf
      EndIf    
      *Map\author = DoInputField(x, y, *Map\author, 250, typingCreatorName)
      y + 40
      
      ;Multiplier
      y + 20
      MyDrawText( x, y, "How often does this appear randomly?", RGB(255,255,255) )
      y + 10
      *Map\multiplier = DoOptionsSlider(x+20, y, *Map\multiplier, 0, 8, 1, 2)
      y + 40
      
      ;Minlevel
      y + 20
      MyDrawText( x, y, "Minimum Level before room appears:", RGB(255,255,255) )
      y + 10
      *Map\minlevel = DoOptionsSlider(x+20, y, *Map\minlevel, 0, #MAXLEVELS, 1, 2)
      y + 40
      
      x = 350
      y = 420
      
      ; Load Rooms
      If MouseInput\x >= x And MouseInput\x <= x+32 And MouseInput\y >= y And MouseInput\y <= y + 32
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 7*32, 4*32, 31, 31)
        MyDrawText( #POS_TOOLTIP_X, #POS_TOOLTIP_Y-20, "Load room", RGB(150,150,150) )
        If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
          MouseInput\LeftButton_wait_release = #True
          load_room(*Map)
          Break
        EndIf
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 6*32, 4*32, 31, 31)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, x, y)
      
      x + 40
      
      ; Save Rooms
      If MouseInput\x >= x And MouseInput\x <= x+32 And MouseInput\y >= y And MouseInput\y <= y + 32
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 5*32, 4*32, 31, 31)
        MyDrawText( #POS_TOOLTIP_X, #POS_TOOLTIP_Y-20, "Save room", RGB(150,150,150) )
        If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
          MouseInput\LeftButton_wait_release = #True
          SaveMap(*Map, *Map\Type)
        EndIf
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 4*32, 4*32, 31, 31)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, x, y)      
      
      ;Tell them what is happening
      DrawOldMessages(16)
      
      end_screen()
    EndIf
    
  ForEver
  
EndProcedure

; ------------------------------------------------------------

Procedure OpenMapEditor(Size.b = #DEFAULT_ROOM_SIZE, DefaultFloor.a = #FIELD_EMPTY)
  
  Protected Dim PaintTileID.w(#NR_OF_TILETYPES-1)
  
  Protected act_room.MapTemplate
  
  Protected page.w = 1, roomeditor_tileset.w, tileset.w = 1, tile_background_pages.w, tile_foreground_pages.w
  Protected trigger_pages.w, item_pages.w, special_pages.w
  Protected act_monster.w, act_item.w, act_trigger.w, act_tile.w, act_special.w
  Protected display_field.b, mon_nr.w, spriteID.i, monster_pages.w, bossmonster_pages.w
  Protected i.w, *Monster.monster_type, *NewItem.item_type = #Null
  Protected layer_tiles.b = #True, layer_monster.b = #True, layer_items.b = #True, layer_trigger.b = #True, layer_special.b = #True
  Protected edit_mode.b = #False, edit_act_tile.w, edit_act_tile_old.w, sprite_x.w, sprite_y.w, selected_action.w
  Protected edit_what.w, x.w, y.w, pos_x.w, pos_y.w, xOffset.w, yOffset.w
  Protected typingRoomName.b = #False, abort.b
  Protected typingCreatorName.b = #False, special1.s, special2.s
  Protected occupied.b, bigmonster_x.w, bigmonster_y.w
  Protected message.w, message_wait.w, message_text.s
  Protected enter_attribute1.b = #False, enter_attribute2.b = #False, set_floor.b = #False, edit_standard_tile.b = #False
  
  Protected ForegroundTiles.w, BackgroundTiles.w
  Protected HideTileset.b = #True
  Protected *EditTrigger.trigger_struct
  Protected TriggerPos.Position
  
  Protected dummyPlayer.character_data, *SaveCurrent.character_data = *CurrentPlayer
  *CurrentPlayer = @dummyPlayer
  ; ------------------------------------------------------------------------------------------
  
  ;Set default room size
  act_room\Size = Size
  ReDim act_room\room( (act_room\Size+1) * (act_room\Size+1) )
  
  ;Fill room with default floor tiles
  act_room\standard_tile = DefaultFloor
  For i = 0 To ArraySize( act_room\room() )
    act_room\room(i)\Background = act_room\standard_tile
    act_room\room(i)\Foreground = 0
  Next
  
  ;calculate number of pages
  For i = 0 To #NR_OF_FIELDS
    
    ;Skip invalid tiles
    If fields(i)\hash = ""
      Continue
    EndIf
    
    ;Foreground tile
    If fields(i)\IsForeground
      ForegroundTiles + 1
      
      ;Background tile
    Else
      BackgroundTiles + 1
    EndIf
    
  Next i
  tile_background_pages = BackgroundTiles / #ITEMS_PER_PAGE + 1
  tile_foreground_pages = ForegroundTiles / #ITEMS_PER_PAGE + 1
  
  
  monster_pages = nr_of_monsters_loaded / #ITEMS_PER_PAGE + 1
  item_pages = #NR_OF_ITEMS / #ITEMS_PER_PAGE + 1
  trigger_pages = #NR_OF_TRIGGER_SIGNAL / #ITEMS_PER_PAGE + 1
  bossmonster_pages = 3
  special_pages = 1
  xOffset = 320 - Size*16
  yOffset = 200 - Size*16
  
  Repeat
    Protected GridSize.b = 0
    
    If Not ReadInput() : Continue : EndIf
    
    ; #PB_Key_Return
    If LabyKeyPressed(#PB_Key_Return) Or (MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release) Or (MouseInput\RightButton And Not MouseInput\RightButton_wait_release)
      typingRoomName = #False
      typingCreatorName = #False
      enter_attribute1 = #False
      enter_attribute2 = #False
    EndIf
    
    ;Use keyboard arrow keys to move the tileset
    If LabyKeyPressed(#PB_Key_Left, #PB_Any)
      xOffset - 4
    ElseIf LabyKeyPressed(#PB_Key_Right, #PB_Any)
      xOffset + 4
    EndIf
    
    If LabyKeyPressed(#PB_Key_Up, #PB_Any)
      yOffset - 4
    ElseIf LabyKeyPressed(#PB_Key_Down, #PB_Any)
      yOffset + 4
    EndIf
    
    
    If something_changed
      ClearScreen(0)
      *EditTrigger = #Null
      
      If edit_mode And act_room\room(edit_act_tile)\Foreground
        If MouseInput\x > #POS_ATTRIBUTE2_X And MouseInput\x < #POS_ATTRIBUTE2_X+32 And MouseInput\y > #POS_ATTRIBUTE2_Y And MouseInput\y < #POS_ATTRIBUTE2_Y+32
          If MouseInput\LeftButton
            set_floor = #True
          EndIf
        EndIf
      EndIf
      
      ;Tileset selection popup when mouse is close to right edge
      If MouseInput\x > 550
        HideTileset = #False
      ElseIf MouseInput\x < 340
        HideTileset = #True
      EndIf
      
      ;Draw the room
      For pos_x = 0 To act_room\Size-1
        For pos_y = 0 To act_room\Size-1
          x = pos_x * (act_room\Size+1) + pos_y
          
          ;draw tile
          If layer_tiles
            If edit_act_tile = x
              edit_what = #LAYER_TILE
            EndIf
            DrawTile(act_room\room(x)\Background, act_room\room(x)\Foreground, pos_x, pos_y, #ROOMTILES_X+xOffset, #ROOMTILES_Y+yOffset, #True)
          EndIf
          
          ;draw monster
          If layer_monster
            *Monster = act_room\room(x)\Monster
            If *Monster
              If edit_act_tile = x
                edit_what = #LAYER_MONSTER
              EndIf
              DrawMonster(pos_x, pos_y, #ROOMTILES_X+xOffset, #ROOMTILES_Y+yOffset, *Monster, #False, #True)
            EndIf
          EndIf
          
          ;draw item
          If layer_items
            If act_room\room(x)\Item 
              If edit_act_tile = x
                edit_what = #LAYER_ITEM
              EndIf
              draw_item(act_room\room(x)\Item\ItemID, pos_x, pos_y, #ROOMTILES_X+xOffset, #ROOMTILES_Y+yOffset)
            EndIf
          EndIf
          
          ;draw triggers
          If layer_trigger
            
            ForEach act_room\room_trigger()
              If act_room\room_trigger()\x = pos_x And act_room\room_trigger()\y = pos_y And act_room\room_trigger()\signal
                sprite_x = act_room\room_trigger()\signal-1
                sprite_y = sprite_x / 10
                sprite_x = sprite_x % 10
                ClipSprite(#SPRITE_TRIGGER_SIGNAL, sprite_x * 32, sprite_y * 32, 32, 32)
                DisplayTransparentSprite(#SPRITE_TRIGGER_SIGNAL, pos_x*(32+GridSize)-64+#ROOMTILES_X+xOffset, pos_y*(32+GridSize)-64+#ROOMTILES_Y+yOffset)
                
                If edit_act_tile = x
                  *EditTrigger = act_room\room_trigger()
                EndIf 
              EndIf
              
              If act_room\room_trigger()\target_x = pos_x And act_room\room_trigger()\target_y = pos_y And act_room\room_trigger()\action
                sprite_x = act_room\room_trigger()\action-1
                sprite_y = sprite_x / 10
                sprite_x = sprite_x % 10
                ClipSprite(#SPRITE_TRIGGER_ACTION, sprite_x * 32, sprite_y * 32, 32, 32)
                DisplayTransparentSprite(#SPRITE_TRIGGER_ACTION, pos_x*(32+GridSize)-64+#ROOMTILES_X+xOffset, pos_y*(32+GridSize)-64+#ROOMTILES_Y+yOffset)
                
                If edit_act_tile = x
                  edit_what = #LAYER_TRIGGER
                  *EditTrigger = act_room\room_trigger()
                EndIf              
              EndIf
            Next
            
          EndIf
          
          
          ;draw special fields
          If layer_special
            ForEach act_room\special()
              If act_room\special()\x  = pos_x And act_room\special()\y = pos_y
                If edit_act_tile = x
                  edit_what = #LAYER_SPECIAL
                EndIf
                sprite_x = act_room\special()\field-1
                sprite_y = sprite_x / 10
                sprite_x = sprite_x % 10
                ClipSprite(#SPRITE_SPECIAL, sprite_x * 32, sprite_y * 32, 32, 32)
                DisplayTransparentSprite(#SPRITE_SPECIAL, pos_x*(32+GridSize)-64+#ROOMTILES_X+xOffset, pos_y*(32+GridSize)-64+#ROOMTILES_Y+yOffset)
              EndIf
            Next
          EndIf
          
          ;edit mode
          If edit_mode
            ;Topmost tile will be edited
            If edit_act_tile = x
              ClipSprite(#SPRITE_TILESET_LABYRINTH, 0, 32, 32, 32)
              DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, pos_x*(32+GridSize)-64+#ROOMTILES_X+xOffset , pos_y*(32+GridSize)-64+#ROOMTILES_Y+yOffset)
              
              Select(edit_what)
                  ; Special field?
                Case #LAYER_SPECIAL:
                  MyDrawText( #POS_EDITFIELD_X, #POS_EDITFIELD_Y, "edit special field", RGB(255,255,255) )
                  
                  ;Trigger?
                Case #LAYER_TRIGGER:
                  MyDrawText( #POS_EDITFIELD_X, #POS_EDITFIELD_Y, "edit trigger", RGB(255,255,255) )
                  
                  ;display trigger actions
                  For act_trigger = 1 To #NR_OF_TRIGGER_SIGNAL-1
                    sprite_x = act_trigger - 1
                    sprite_y = sprite_x / 10
                    sprite_x = sprite_x % 10
                    
                    ClipSprite(#SPRITE_TRIGGER_SIGNAL, sprite_x*32, sprite_y*32, 32, 32)
                    DisplayTransparentSprite(#SPRITE_TRIGGER_SIGNAL, act_trigger*32-64+20+#POS_EDITFIELD_X, #POS_EDITFIELD_Y+20 )
                    
                    ;Mouse over?
                    If MouseInput\x > act_trigger*32-64+20+#POS_EDITFIELD_X And MouseInput\x < act_trigger*32-64+20+#POS_EDITFIELD_X + 32 And MouseInput\y > #POS_EDITFIELD_Y+20 And MouseInput\y < #POS_EDITFIELD_Y + 32+20
                      ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
                      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, act_trigger*32-64+20+#POS_EDITFIELD_X, #POS_EDITFIELD_Y+20 )
                      
                      If MouseInput\LeftButton
                        TriggerPos\x = pos_x
                        TriggerPos\y = pos_y
                        selected_action = act_trigger
                      EndIf
                      
                      Select(selected_action)
                        Case #TRIGGER_SIGNAL_MONSTER_DIES
                          MyDrawText( #POS_TILENAME_X+50, #POS_TILENAME_Y+16, "when selected monster dies", RGB(255,100,100) )
                        Case #TRIGGER_SIGNAL_ON_ENTER
                          MyDrawText( #POS_TILENAME_X+50, #POS_TILENAME_Y+16, "when room is entered", RGB(255,100,100) )
                      EndSelect
                      
                    EndIf
                    
                    ;Is this tile selected?
                    If selected_action = act_trigger
                      ClipSprite(#SPRITE_TILESET_LABYRINTH, 0, 32, 32, 32)
                      DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, act_trigger*32-64+20+#POS_EDITFIELD_X, #POS_EDITFIELD_Y+20)
                    EndIf
                  Next
                  
                  ;Item?
                Case #LAYER_ITEM:
                  MyDrawText( #POS_EDITFIELD_X, #POS_EDITFIELD_Y, "edit item", RGB(255,255,255) )
                  
                  ;Monster
                Case #LAYER_MONSTER:
                  MyDrawText( #POS_EDITFIELD_X, #POS_EDITFIELD_Y, "edit monster", RGB(255,255,255) )
                  
                  ;Tile only?
                Case #LAYER_TILE:
                  MyDrawText( #POS_EDITFIELD_X, #POS_EDITFIELD_Y, "edit tile", RGB(255,255,255) )
                  If MouseInput\x > #POS_ATTRIBUTE1_X And MouseInput\x < #POS_ATTRIBUTE1_X+80 And MouseInput\y > #POS_ATTRIBUTE1_Y And MouseInput\y < #POS_ATTRIBUTE1_Y+15 And MouseInput\LeftButton
                    enter_attribute1 = #True
                  EndIf
                  If fields(act_room\room(edit_act_tile)\Foreground)\has_charges
                    special1 = "(Charges)"
                  EndIf
                  If fields(act_room\room(edit_act_tile)\Foreground)\has_treasure
                    special1 = "(Treasure)"
                  EndIf
                  If Not act_room\room(edit_act_tile)\Foreground
                    special2 = "(Floor)"
                  EndIf
                  MyDrawText( #POS_ATTRIBUTE1_X, #POS_ATTRIBUTE1_Y-15, "Att1:" + special1, RGB(255,255,255) )
                  
                  If Not fields(act_room\room(edit_act_tile)\Foreground)\has_treasure
                    ClipSprite(#SPRITE_EDIT, 0, 0, 80, 15)
                    DisplayTransparentSprite(#SPRITE_EDIT, #POS_ATTRIBUTE1_X, #POS_ATTRIBUTE1_Y)
                  EndIf
                  
                  If MouseInput\x > #POS_ATTRIBUTE2_X And MouseInput\x < #POS_ATTRIBUTE2_X+80 And MouseInput\y > #POS_ATTRIBUTE2_Y And MouseInput\y < #POS_ATTRIBUTE2_Y+15 And MouseInput\LeftButton
                    enter_attribute2 = #True
                  EndIf
                  MyDrawText( #POS_ATTRIBUTE2_X, #POS_ATTRIBUTE2_Y-15, "Att2: " + special2, RGB(255,255,255) )
                  
                  If Not act_room\room(edit_act_tile)\Foreground
                    ClipSprite(#SPRITE_EDIT, 0, 0, 80, 15)
                    DisplayTransparentSprite(#SPRITE_EDIT, #POS_ATTRIBUTE2_X, #POS_ATTRIBUTE2_Y)
                  EndIf
                  
              EndSelect
              
            EndIf
          EndIf
          
          ; mouse here?
          If HideTileset
            If MouseInput\x >= pos_x*(32+GridSize)-64+#ROOMTILES_X+xOffset And MouseInput\x <= pos_x*(32+GridSize)-64+#ROOMTILES_X+32+xOffset And MouseInput\y >= pos_y*(32+GridSize)-64+#ROOMTILES_Y+yOffset And MouseInput\y <= pos_y*(32+GridSize)-64+GridSize+#ROOMTILES_Y+32+yOffset
              ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
              DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, pos_x*(32+GridSize)-64+#ROOMTILES_X+xOffset , pos_y*(32+GridSize)-64+#ROOMTILES_Y+yOffset )
              
              If edit_mode
                ;edit trigger
                If MouseInput\LeftButton
                  If selected_action
                    
                    ;Change the signal for this trigger
                    ForEach act_room\room_trigger()
                      
                      If TriggerPos\x = act_room\room_trigger()\target_x And TriggerPos\y = act_room\room_trigger()\target_y
                        act_room\room_trigger()\signal = selected_action
                        act_room\room_trigger()\x = pos_x
                        act_room\room_trigger()\y = pos_y
                        Break
                      EndIf
                    Next
                    
                    selected_action = #False
                  EndIf
                  
                  edit_act_tile = x
                EndIf
              Else
                ;Paint tile
                If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release And PaintTileID(tileset)
                  MouseInput\LeftButton_wait_release = #True
                  
                  Select(tileset)
                      
                    Case #TILESET_FIELD_BACKGROUND
                      GetMapTile(pos_x, pos_y, act_room)\Background = PaintTileID(tileset)
                      MouseInput\LeftButton_wait_release = #False
                      
                    Case #TILESET_FIELD_FOREGROUND
                      GetMapTile(pos_x, pos_y, act_room)\Foreground = PaintTileID(tileset)
                      MouseInput\LeftButton_wait_release = #False           
                      
                    Case #TILESET_MONSTER, #TILESET_BOSSMONSTER
                      RoomEditorSpawnMonster(pos_x, pos_y, PaintTileID(tileset), @act_room)
                      
                    Case #TILESET_ITEM:
                      ; if there is a item already overwrite it
                      *NewItem = GetMapTile(pos_x, pos_y, act_room)\item
                      If *NewItem
                        RemoveItem( *NewItem )
                      EndIf
                      
                      *NewItem = SpawnItem(PaintTileID(tileset))
                      
                      *NewItem\Equipped = #False
                      *NewItem\Identified = #False
                      
                      ; place item
                      GetMapTile(pos_x, pos_y, act_room)\item = *NewItem
                      
                    Case #TILESET_TRIGGER:
                      AddElement(act_room\room_trigger())
                      act_room\room_trigger()\x = 0
                      act_room\room_trigger()\y = 0
                      act_room\room_trigger()\target_x = pos_x
                      act_room\room_trigger()\target_y = pos_y
                      act_room\room_trigger()\signal = 0
                      act_room\room_trigger()\action = PaintTileID(tileset)
                      act_room\room_trigger()\one_time = #True
                      
                    Case #TILESET_SPECIAL:
                      AddElement(act_room\special())
                      act_room\special()\x = pos_x
                      act_room\special()\y = pos_y
                      act_room\special()\field = PaintTileID(tileset)
                  EndSelect
                EndIf
                
                ;Delete tile
                If MouseInput\RightButton And Not MouseInput\RightButton_wait_release
                  MouseInput\RightButton_wait_release = #True
                  
                  Select(tileset)
                    Case #TILESET_FIELD_BACKGROUND
                      act_room\room(x)\Background = act_room\standard_tile
                      MouseInput\RightButton_wait_release = #False
                      
                    Case #TILESET_FIELD_FOREGROUND
                      act_room\room(x)\Foreground = 0
                      MouseInput\RightButton_wait_release = #False
                      
                      
                    Case #TILESET_MONSTER, #TILESET_BOSSMONSTER
                      *Monster = GetMapTile(pos_x, pos_y, act_room)\item
                      
                      ;Is there a monster here?
                      If *Monster
                        
                        ;Are we part of a bigger picture?
                        If *Monster\mainmonster
                          *Monster = *Monster\mainmonster
                        EndIf
                        
                        ;Are we a bigmonster? Then we need to remove the rest of our body as well
                        If monster(*Monster\number)\MonsterSize\x + monster(*Monster\number)\MonsterSize\y > 2
                          For pos_x = 0 To monster(*Monster\number)\MonsterSize\x-1
                            For pos_y = 0 To monster(*Monster\number)\MonsterSize\y-1
                              If pos_x  <> 0 Or pos_y <> 0
                                Protected TileNumber = ((pos_y + *Monster\y) * act_room\Size) + pos_x + *Monster\x + 1
                                FreeMemory(act_room\room(TileNumber)\monster)
                                act_room\room(TileNumber)\Monster = #Null
                              EndIf
                            Next pos_y
                          Next pos_x
                        EndIf
                        
                        ;All done!
                        FreeMemory(*Monster)
                        act_room\room(x)\Monster = #Null                    
                      EndIf
                      
                    Case #TILESET_ITEM
                      If act_room\room(x)\Item
                        FreeMemory(act_room\room(x)\Item)
                        act_room\room(x)\Item = #Null
                      EndIf
                      
                    Case #TILESET_TRIGGER
                      ForEach act_room\room_trigger()
                        If act_room\room_trigger()\target_x = pos_x And act_room\room_trigger()\target_y = pos_y
                          DeleteElement(act_room\room_trigger())
                        EndIf
                      Next
                      
                    Case #TILESET_SPECIAL
                      ForEach act_room\special()
                        If act_room\special()\x = pos_x And act_room\special()\y = pos_y
                          DeleteElement(act_room\special())
                        EndIf
                      Next
                      
                  EndSelect
                  
                EndIf
              EndIf
            EndIf
          EndIf
        Next pos_y
      Next pos_x
      
      
      ; tileset
      If set_floor
        MyDrawText( #ITEMS_X+30, #ITEMS_Y-93, "Set floor", RGB(150,150,150) )
      ElseIf edit_standard_tile
        MyDrawText( #ITEMS_X+30, #ITEMS_Y-93, "Set standard tile", RGB(150,150,150) )
      EndIf
      
      ; Button for Layer - Tiles
      If MouseInput\x >= #POS_LAYERS_X And MouseInput\x <= #POS_LAYERS_X+32 And MouseInput\y >= #POS_LAYERS_Y And MouseInput\y <= #POS_LAYERS_Y + 32
        MyDrawText( #POS_TOOLTIP_X, #POS_TOOLTIP_Y, "Tiles layer", RGB(150,150,150) )
        If layer_tiles
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 5*32, 3*32, 31, 31)
          If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
            MouseInput\LeftButton_wait_release = #True
            layer_tiles = #False
          EndIf
        Else
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 7*32, 3*32, 31, 31)
          If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
            MouseInput\LeftButton_wait_release = #True
            layer_tiles = #True
          EndIf
        EndIf
      Else
        If layer_tiles
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 4*32, 3*32, 31, 31)
        Else
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 6*32, 3*32, 31, 31)
        EndIf
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_LAYERS_X, #POS_LAYERS_Y)
      
      ; Button for Layer - Monsters
      If MouseInput\x >= #POS_LAYERS_X+33 And MouseInput\x <= #POS_LAYERS_X+32+33 And MouseInput\y >= #POS_LAYERS_Y And MouseInput\y <= #POS_LAYERS_Y + 32
        MyDrawText( #POS_TOOLTIP_X, #POS_TOOLTIP_Y, "Monster layer", RGB(150,150,150) )
        If layer_monster
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 1*32, 3*32, 31, 31)
          If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
            MouseInput\LeftButton_wait_release = #True
            layer_monster = #False
          EndIf
        Else
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 3*32, 3*32, 31, 31)
          If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
            MouseInput\LeftButton_wait_release = #True
            layer_monster = #True
          EndIf
        EndIf
      Else
        If layer_monster
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 0*32, 3*32, 31, 31)
        Else
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 2*32, 3*32, 31, 31)
        EndIf
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_LAYERS_X+33, #POS_LAYERS_Y)
      
      ; Button for Layer - Items
      If MouseInput\x >= #POS_LAYERS_X+33+33 And MouseInput\x <= #POS_LAYERS_X+32+33+33 And MouseInput\y >= #POS_LAYERS_Y And MouseInput\y <= #POS_LAYERS_Y + 32
        MyDrawText( #POS_TOOLTIP_X, #POS_TOOLTIP_Y, "Item layer", RGB(150,150,150) )
        If layer_items
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 9*32, 3*32, 31, 31)
          If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
            MouseInput\LeftButton_wait_release = #True
            layer_items = #False
          EndIf
        Else
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 11*32, 3*32, 31, 31)
          If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
            MouseInput\LeftButton_wait_release = #True
            layer_items = #True
          EndIf
        EndIf
      Else
        If layer_items
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 8*32, 3*32, 31, 31)
        Else
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 10*32, 3*32, 31, 31)
        EndIf
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_LAYERS_X+33+33, #POS_LAYERS_Y)
      
      ; Button for Layer - Trigger
      If MouseInput\x >= #POS_LAYERS_X+33+33+33 And MouseInput\x <= #POS_LAYERS_X+32+33+33+33 And MouseInput\y >= #POS_LAYERS_Y And MouseInput\y <= #POS_LAYERS_Y + 32
        MyDrawText( #POS_TOOLTIP_X, #POS_TOOLTIP_Y, "Trigger layer", RGB(150,150,150) )
        If layer_trigger
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 1*32, 4*32, 31, 31)
          If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
            MouseInput\LeftButton_wait_release = #True
            layer_trigger = #False
          EndIf
        Else
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 3*32, 4*32, 31, 31)
          If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
            MouseInput\LeftButton_wait_release = #True
            layer_trigger = #True
          EndIf
        EndIf
      Else
        If layer_trigger
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 0*32, 4*32, 31, 31)
        Else
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 2*32, 4*32, 31, 31)
        EndIf
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_LAYERS_X+33+33+33, #POS_LAYERS_Y)
      
      ; Button for Layer - Special fields
      If MouseInput\x >= #POS_LAYERS_X+33+33+33+33 And MouseInput\x <= #POS_LAYERS_X+32+33+33+33+33 And MouseInput\y >= #POS_LAYERS_Y And MouseInput\y <= #POS_LAYERS_Y + 32
        MyDrawText( #POS_TOOLTIP_X, #POS_TOOLTIP_Y, "Special layer", RGB(150,150,150) )
        If layer_special
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 9*32, 4*32, 31, 31)
          If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
            MouseInput\LeftButton_wait_release = #True
            layer_special = #False
          EndIf
        Else
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 11*32, 4*32, 31, 31)
          If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
            MouseInput\LeftButton_wait_release = #True
            layer_special = #True
          EndIf
        EndIf
      Else
        If layer_special
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 8*32, 4*32, 31, 31)
        Else
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 10*32, 4*32, 31, 31)
        EndIf
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_LAYERS_X+33+33+33+33, #POS_LAYERS_Y)
      
      ; Button for edit/placement mode
      If MouseInput\x >= #POS_LAYERS_X+110+33+33 And MouseInput\x <= #POS_LAYERS_X+32+110+33+33 And MouseInput\y >= #POS_LAYERS_Y And MouseInput\y <= #POS_LAYERS_Y + 32
        MyDrawText( #POS_TOOLTIP_X, #POS_TOOLTIP_Y, "Edit/Placement mode", RGB(150,150,150) )
        If edit_mode
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 13*32, 3*32, 31, 31)
          If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
            MouseInput\LeftButton_wait_release = #True
            edit_mode = #False
          EndIf
        Else
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 14*32, 3*32, 31, 31)
          If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
            MouseInput\LeftButton_wait_release = #True
            edit_mode = #True
          EndIf
        EndIf
      Else
        If edit_mode
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 12*32, 3*32, 31, 31)
        Else
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 14*32, 2*32, 31, 31)
        EndIf
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_LAYERS_X+110+33+33, #POS_LAYERS_Y)
      
      ; Standard Floortile
      If MouseInput\x >= #POS_STANDARDTILE_X And MouseInput\x <= #POS_STANDARDTILE_X+32 And MouseInput\y >= #POS_STANDARDTILE_Y And MouseInput\y <= #POS_STANDARDTILE_Y + 32
        If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
          MouseInput\LeftButton_wait_release = #True
          edit_standard_tile = #True
        EndIf
        MyDrawText( #POS_TOOLTIP_X, #POS_TOOLTIP_Y, "Standard Floortile", RGB(150,150,150) )
      EndIf
      sprite_x = act_room\standard_tile
      sprite_y = sprite_x / 10
      sprite_x = sprite_x % 10
      ClipSprite(#SPRITE_TILESET_LABYRINTH, sprite_x*32, sprite_y*32, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, #POS_STANDARDTILE_X, #POS_STANDARDTILE_Y)
      ClipSprite(#SPRITE_TILESET_LABYRINTH, 0, 32, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, #POS_STANDARDTILE_X, #POS_STANDARDTILE_Y)
      
      ;Edit map settings button
      If DoButton(#BUTTON_MAP, #POS_STANDARDTILE_X - 40, #POS_STANDARDTILE_Y, #PB_Key_Tab)
        EditMapOptions(@act_room)
      EndIf
      
      ;Do right side popup bar
      If HideTileset Or edit_standard_tile Or set_floor
        DoButton(#BUTTON_LEFT, 640-32, 240, 0)
      Else
        Protected Enabled.b = #True
        
        ;Retract button indicatior
        DoButton(#BUTTON_RIGHT, 355-32, 240, 0, #False)
        
        ;Black background
        ClipSprite(#SPRITE_CLEANER, 0, 0, 300, 480)
        DisplayTransparentSprite(#SPRITE_CLEANER, 350, 0)
        
        ; page
        If Not set_floor And Not edit_standard_tile
          MyDrawText( #ITEMS_X+30, #ITEMS_Y-60, "Page: " + Str(page), RGB(150,150,150) )
        EndIf
        
        ;Left Tiletype
        If Tileset > 1 : Enabled = #True : Else : Enabled = #False : EndIf
        If DoButton(#BUTTON_LEFT, #POS_BUTTON_LEFT_X, #POS_BUTTON_LEFT_Y-30, #PB_Key_Home, Enabled, "", 0, 0, 150)
          tileset - 1
          page = 1
        EndIf
        
        ; Right Tiletype
        If Tileset < #NR_OF_TILETYPES-1 : Enabled = #True : Else : Enabled = #False : EndIf
        If DoButton(#BUTTON_RIGHT, #POS_BUTTON_RIGHT_X, #POS_BUTTON_RIGHT_Y-30, #PB_Key_End, Enabled, "", 0, 0, 150)
          tileset + 1
          page = 1
        EndIf   
        
        ; Page Left
        If page > 1 : Enabled = #True : Else : Enabled = #False : EndIf
        If DoButton(#BUTTON_LEFT, #POS_BUTTON_LEFT_X, #POS_BUTTON_LEFT_Y, #PB_Key_PageUp, Enabled, "", 0, 0, 150)
          page - 1
        EndIf
        
        ; Page Right
        If (tileset = #TILESET_BOSSMONSTER And page < bossmonster_pages) Or (tileset = #TILESET_FIELD_FOREGROUND And page < tile_foreground_pages) Or (tileset = #TILESET_FIELD_BACKGROUND And page < tile_background_pages) Or (tileset = #TILESET_MONSTER And page < monster_pages) Or (tileset = #TILESET_ITEM And page < item_pages) Or (tileset = #TILESET_TRIGGER And page < trigger_pages)
          Enabled = #True
        Else
          Enabled = #False
        EndIf
        If DoButton(#BUTTON_RIGHT, #POS_BUTTON_RIGHT_X, #POS_BUTTON_RIGHT_Y, #PB_Key_PageDown, Enabled, "", 0, 0, 150)
          page + 1
        EndIf
        
        ;What tilseset is currently selected?
        Protected Name$
        Select(tileset)
          Case #TILESET_FIELD_BACKGROUND
            Name$ = "Background Tiles"
            
          Case #TILESET_FIELD_FOREGROUND
            Name$ = "Foreground Tiles"
            
          Case #TILESET_MONSTER:
            Name$ = "Monster"
            
          Case #TILESET_BOSSMONSTER:
            Name$ = "BossMonster"
            
          Case #TILESET_ITEM:
            Name$ = "Items"
            
          Case #TILESET_TRIGGER:
            Name$ = "Trigger"
            
          Case #TILESET_SPECIAL:
            Name$ = "Special fields"
            
        EndSelect
        MyDrawText( #ITEMS_X+30, #ITEMS_Y-93, Name$, RGB(150,150,150) )
        
      EndIf
      
      ;Draw current selected tile
      If Not edit_mode
        Protected Tile$
        Select(tileset)
          Case #TILESET_FIELD_BACKGROUND
            Tile$ = GetString(fields(PaintTileID(tileset))\hash + "_name" )
            DrawTile(PaintTileID(tileset), 0, 0, 0, #POS_TILENAME_X + 60, #POS_TILENAME_Y + 50, #True)
            
          Case #TILESET_FIELD_FOREGROUND
            Tile$ = GetString(fields(PaintTileID(tileset))\hash + "_name" )
            DrawTile(PaintTileID(tileset), 0, 0, 0, #POS_TILENAME_X + 60, #POS_TILENAME_Y + 50, #True)
            
          Case #TILESET_MONSTER
            Tile$ = GetString(monster(PaintTileID(tileset))\hash) + " (" + GetString("MESSAGE_0525") + " " + Str(monster(PaintTileID(tileset))\minlevel) + ")"
            If IsSprite(monster(PaintTileID(tileset))\sprite)
              ClipSprite(monster(PaintTileID(tileset))\sprite, 0, 0, 32, 32)
              DisplayTransparentSprite(monster(PaintTileID(tileset))\sprite, #POS_TILENAME_X-10, #POS_TILENAME_Y-10)
            EndIf
            
          Case #TILESET_BOSSMONSTER
            Tile$ = GetString(monster(PaintTileID(tileset))\hash)
            If IsSprite(monster(PaintTileID(tileset))\sprite)
              DisplayTransparentSprite(GetSizedSprite(monster(PaintTileID(tileset))\sprite, 32, 32), #POS_TILENAME_X-10, #POS_TILENAME_Y-10)
            EndIf
            
          Case #TILESET_ITEM
            Tile$ = GetString( item(PaintTileID(tileset))\hash + "_name" )
            draw_item(PaintTileID(tileset), 0, 0, #POS_TILENAME_X + 60, #POS_TILENAME_Y + 50)
            
            
          Case #TILESET_TRIGGER
            Select(PaintTileID(tileset))
              Case #TRIGGER_ACTION_PLACE_EXIT
                Tile$ = "Place open door here"
              Case #TRIGGER_ACTION_PLACE_STAFF_PIECE
                Tile$ = "Place next staff piece here"
              Case #TRIGGER_ACTION_TELEPORT_HERE
                Tile$ = "Teleport player here"
            EndSelect
            
          Case #TILESET_SPECIAL
            Select(PaintTileID(tileset))
              Case #SPECIAL_RANDOM_MONSTER:
                Tile$ = "Random monster"
              Case #SPECIAL_RANDOM_TRAP:
                Tile$ = "Random trap"
              Case #SPECIAL_RANDOM_TRAINER:
                Tile$ = "Random trainer"
              Case #SPECIAL_RANDOM_COMPANION:
                Tile$ = "Random companion"
              Case #SPECIAL_RANDOM_MERCHANT:
                Tile$ = "Random merchant"
            EndSelect
            
        EndSelect
        MyDrawText( #POS_TILENAME_X + 32, #POS_TILENAME_Y, Tile$, RGB(255,255,255) )      
      EndIf
      
      ; Clear Room button
      If DoButton(#BUTTON_DELETE, #POS_CLEAR_X, #POS_CLEAR_Y, 0, #True, "MESSAGE_0148", #POS_TOOLTIP_X, #POS_TOOLTIP_Y)
        MouseInput\LeftButton_wait_release = #True          
        ResetRoom(@act_room)
      EndIf
      
      ; Exit button
      If MouseInput\x >= #POS_EXIT_X And MouseInput\x <= #POS_EXIT_X+32 And MouseInput\y >= #POS_EXIT_Y-15 And MouseInput\y <= #POS_EXIT_Y + 32-15
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 3*32, 32, 32, 32)
        If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
          ProcedureReturn #True
        EndIf
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS5, 2*32, 32, 32, 32)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, #POS_EXIT_X, #POS_EXIT_Y-15)
      
      ; Display items
      Protected act_x.w = 1
      Protected act_y.w = 1
      
      If set_floor Or edit_standard_tile
        For act_tile = 1 To #NR_OF_FIELDS-1
          If Not fields(act_tile)\block_walk And Not fields(act_tile)\IsForeground
            sprite_x = act_tile % 10
            sprite_y = act_tile / 10
            ClipSprite(#SPRITE_TILESET_LABYRINTH, sprite_x*32, sprite_y*32, 32, 32)
            DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, act_x*34-64+#ITEMS_X, act_y*34-64+#ITEMS_Y)
            
            ;Mouse over?
            If MouseInput\x > act_x*34-64+#ITEMS_X And MouseInput\x < act_x*34-64+#ITEMS_X + 32 And MouseInput\y > act_y*34-64+#ITEMS_Y And MouseInput\y < act_y*34-64+#ITEMS_Y + 32
              ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
              DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, act_x*34-64+#ITEMS_X, act_y*34-64+#ITEMS_Y )
              
              If MouseInput\LeftButton
                If set_floor
                  act_room\room(edit_act_tile)\stat2 = act_tile
                  set_floor = #False
                EndIf
                If edit_standard_tile
                  act_room\standard_tile = act_tile
                  edit_standard_tile = #False
                EndIf
              EndIf
            EndIf
            
            ;New row?
            act_x + 1
            If act_x > 8
              act_x = 1
              act_y + 1
            EndIf
          EndIf
        Next
      ElseIf Not HideTileset
        
        Select tileset
            ; tile
          Case #TILESET_FIELD_BACKGROUND, #TILESET_FIELD_FOREGROUND
            
            Protected TilesDrawn = 0
            
            For act_tile = (page-1)*#ITEMS_PER_PAGE To #NR_OF_FIELDS
              
              ;Skip invalid tiles
              If fields(act_tile)\hash = ""
                Continue
              EndIf
              
              ;Only foreground or background tiles permitted
              If fields(act_tile)\IsForeground XOr (tileset = #TILESET_FIELD_FOREGROUND)
                Continue
              EndIf
              
              ;Number of tiles drawn
              TilesDrawn + 1
              
              ;Limit to maximum #ITEMS_PER_PAGE different tiles
              If TilesDrawn = #ITEMS_PER_PAGE+1
                Break
              EndIf
              
              ;Draw tile sprite
              sprite_x = act_tile % 10
              sprite_y = act_tile / 10
              ClipSprite(#SPRITE_TILESET_LABYRINTH, sprite_x*32, sprite_y*32, 32, 32)
              DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, act_x*34-64+#ITEMS_X, act_y*34-64+#ITEMS_Y)
              
              ;Mouse over?
              If MouseInput\x > act_x*34-64+#ITEMS_X And MouseInput\x < act_x*34-64+#ITEMS_X + 32 And MouseInput\y > act_y*34-64+#ITEMS_Y And MouseInput\y < act_y*34-64+#ITEMS_Y + 32
                ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
                DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, act_x*34-64+#ITEMS_X, act_y*34-64+#ITEMS_Y )
                
                If MouseInput\LeftButton
                  PaintTileID(tileset) = act_tile
                EndIf
              EndIf
              
              ;Is this tile selected?
              If act_tile = PaintTileID(tileset)
                ClipSprite(#SPRITE_TILESET_LABYRINTH, 0, 32, 32, 32)
                DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, act_x*34-64+#ITEMS_X, act_y*34-64+#ITEMS_Y)
              EndIf
              
              ;New row?
              act_x + 1
              If act_x > 8
                act_x = 1
                act_y + 1
              EndIf
              
            Next act_tile
            
            ; monster
          Case #TILESET_MONSTER:
            act_monster = 1
            For mon_nr = page*#ITEMS_PER_PAGE-#ITEMS_PER_PAGE+1 To nr_of_monsters_loaded
              If Not MonsterHasTrait(mon_nr, #MONSTERABILITY_BOSSMONSTER)
                spriteID = monster(mon_nr)\sprite
                ClipSprite(spriteID, 0, 0, 32 * monster(mon_nr)\MonsterSize\x, 32 * monster(mon_nr)\MonsterSize\y)
                DisplayTransparentSprite(spriteID, act_x*32-64+#ITEMS_X, act_y*32-64+#ITEMS_Y)
                
                ;Mouse over?
                If MouseInput\x > act_x*32-64+#ITEMS_X And MouseInput\x < act_x*32-64+#ITEMS_X + 32 And MouseInput\y > act_y*32-64+#ITEMS_Y And MouseInput\y < act_y*32-64+#ITEMS_Y + 32
                  ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
                  DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, act_x*32-64+#ITEMS_X, act_y*32-64+#ITEMS_Y )
                  
                  If MouseInput\LeftButton
                    PaintTileID(tileset) = act_monster + ((page-1)*#ITEMS_PER_PAGE)
                  EndIf
                EndIf
                
                ;Is this tile selected?
                If PaintTileID(tileset) = act_monster + ((page-1)*#ITEMS_PER_PAGE)
                  ClipSprite(#SPRITE_TILESET_LABYRINTH, 0, 32, 32, 32)
                  DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, act_x*32-64+#ITEMS_X, act_y*32-64+#ITEMS_Y)
                EndIf
                
                ;New row?
                act_x + 1
                act_monster + 1
                If act_monster > #ITEMS_PER_PAGE
                  Break
                EndIf
                If act_x > 8
                  act_x = 1
                  act_y + 1
                EndIf
              Else
                act_monster + 1
              EndIf
            Next
            
            ; bossmonster
          Case #TILESET_BOSSMONSTER:
            ; move to actual monster
            act_monster = 1
            For mon_nr = 1 To nr_of_monsters_loaded
              If MonsterHasTrait(mon_nr, #MONSTERABILITY_BOSSMONSTER)
                If act_monster = page
                  Break
                EndIf
                act_monster + 1
              EndIf
            Next
            
            spriteID = monster(mon_nr)\sprite
            ClipSprite(spriteID, 0, 0, 32 * monster(mon_nr)\MonsterSize\x, 32 * monster(mon_nr)\MonsterSize\y)
            DisplayTransparentSprite(spriteID, act_x*32-64+#ITEMS_X, act_y*32-64+#ITEMS_Y)
            
            ;Mouse over?
            If MouseInput\x > act_x*32-64+#ITEMS_X And MouseInput\x < act_x*32-64+#ITEMS_X + 32 And MouseInput\y > act_y*32-64+#ITEMS_Y And MouseInput\y < act_y*32-64+#ITEMS_Y + 32
              ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
              DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, act_x*32-64+#ITEMS_X, act_y*32-64+#ITEMS_Y )
              
              If MouseInput\LeftButton
                PaintTileID(tileset) = mon_nr
              EndIf
            EndIf
            
            ;Is this tile selected?
            If PaintTileID(tileset) = mon_nr
              ClipSprite(#SPRITE_TILESET_LABYRINTH, 0, 32, 32, 32)
              DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, act_x*32-64+#ITEMS_X, act_y*32-64+#ITEMS_Y)
            EndIf
            
            ; items
          Case #TILESET_ITEM:
            For act_item = (page-1)*#ITEMS_PER_PAGE+1 To (page-1)*#ITEMS_PER_PAGE+#ITEMS_PER_PAGE
              sprite_x = act_item - 1
              sprite_y = sprite_x / 16
              sprite_x = sprite_x % 16
              ClipSprite(#SPRITE_TILESET_ITEMS, sprite_x*32, sprite_y*32, 32, 32)
              DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, act_x*32-64+#ITEMS_X, act_y*32-64+#ITEMS_Y)
              
              ;Mouse over?
              If MouseInput\x > act_x*32-64+#ITEMS_X And MouseInput\x < act_x*32-64+#ITEMS_X + 32 And MouseInput\y > act_y*32-64+#ITEMS_Y And MouseInput\y < act_y*32-64+#ITEMS_Y + 32
                ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
                DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, act_x*32-64+#ITEMS_X, act_y*32-64+#ITEMS_Y )
                
                Protected *Item.item_type = SpawnItem(act_item)
                DisplayItemTooltip(*Item, 50, 50)
                RemoveItem(*Item)
                
                If MouseInput\LeftButton
                  PaintTileID(tileset) = act_item
                EndIf
              EndIf
              
              ;Is this tile selected?
              If PaintTileID(tileset) = act_item
                ClipSprite(#SPRITE_TILESET_LABYRINTH, 0, 32, 32, 32)
                DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, act_x*32-64+#ITEMS_X, act_y*32-64+#ITEMS_Y)
              EndIf
              
              If act_item > #NR_OF_ITEMS
                Break
              EndIf
              
              ;New row?
              act_x + 1
              If act_x > 8
                act_x = 1
                act_y + 1
              EndIf
            Next
            
            ; trigger
          Case #TILESET_TRIGGER:
            For act_trigger = 1 To #NR_OF_TRIGGER_ACTION-1
              sprite_x = act_trigger - 1
              sprite_y = sprite_x / 10
              sprite_x = sprite_x % 10
              
              ClipSprite(#SPRITE_TRIGGER_ACTION, sprite_x*32, sprite_y*32, 32, 32)
              DisplayTransparentSprite(#SPRITE_TRIGGER_ACTION, act_x*32-64+#ITEMS_X, act_y*32-64+#ITEMS_Y)
              
              ;Mouse over?
              If MouseInput\x > act_x*32-64+#ITEMS_X And MouseInput\x < act_x*32-64+#ITEMS_X + 32 And MouseInput\y > act_y*32-64+#ITEMS_Y And MouseInput\y < act_y*32-64+#ITEMS_Y + 32
                ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
                DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, act_x*32-64+#ITEMS_X, act_y*32-64+#ITEMS_Y )
                
                If MouseInput\LeftButton
                  PaintTileID(tileset) = act_trigger
                EndIf
              EndIf
              
              ;Is this tile selected?
              If PaintTileID(tileset) = act_trigger
                ClipSprite(#SPRITE_TILESET_LABYRINTH, 0, 32, 32, 32)
                DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, act_x*32-64+#ITEMS_X, act_y*32-64+#ITEMS_Y)
              EndIf
              
              ;New row?
              act_x + 1
              If act_x > 8
                act_x = 1
                act_y + 1
              EndIf
            Next
            
            ; special fields
          Case #TILESET_SPECIAL:
            For act_special = 1 To #NR_OF_SPECIAL_FIELDS-1
              sprite_x = act_special - 1
              sprite_y = sprite_x / 10
              sprite_x = sprite_x % 10
              
              ClipSprite(#SPRITE_SPECIAL, sprite_x*32, sprite_y*32, 32, 32)
              DisplayTransparentSprite(#SPRITE_SPECIAL, act_x*32-64+#ITEMS_X, act_y*32-64+#ITEMS_Y)
              
              ;Mouse over?
              If MouseInput\x > act_x*32-64+#ITEMS_X And MouseInput\x < act_x*32-64+#ITEMS_X + 32 And MouseInput\y > act_y*32-64+#ITEMS_Y And MouseInput\y < act_y*32-64+#ITEMS_Y + 32
                ClipSprite(#SPRITE_TILESET_ITEMS, 224, 320, 32, 32)
                DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, act_x*32-64+#ITEMS_X, act_y*32-64+#ITEMS_Y )
                
                If MouseInput\LeftButton
                  PaintTileID(tileset) = act_special
                EndIf
              EndIf
              
              ;Is this tile selected?
              If PaintTileID(tileset) = act_special
                ClipSprite(#SPRITE_TILESET_LABYRINTH, 0, 32, 32, 32)
                DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, act_x*32-64+#ITEMS_X, act_y*32-64+#ITEMS_Y)
              EndIf
              
              ;New row?
              act_x + 1
              If act_x > 8
                act_x = 1
                act_y + 1
              EndIf
            Next
        EndSelect
      EndIf
      
      ;Describe what triggers do
      If edit_mode And *EditTrigger
        Protected Text$
        
        ;Effect
        Select *EditTrigger\action
          Case #TRIGGER_ACTION_PLACE_EXIT
            Text$ = "Place exit here when "
          Case #TRIGGER_ACTION_PLACE_STAFF_PIECE
            Text$ = "Place next staff piece here when "
          Case #TRIGGER_ACTION_TELEPORT_HERE
            Text$ = "Teleport the active player here when "
          Default
            Text$ = "Unkown trigger effect when "
        EndSelect
        
        ;Cause
        Select *EditTrigger\signal
            
          Case #TRIGGER_SIGNAL_MONSTER_DIES
            If GetMapTile(*EditTrigger\x, *EditTrigger\y, act_room)\monster
              Protected MonsterID.w
              MonsterID = GetMapTile(*EditTrigger\x, *EditTrigger\y, act_room)\monster\number
              Text$ + Translations(English)\hashmap(monster(MonsterID)\hash) + " dies."
            Else 
              Text$ + "-NO MONSTER SELECTED- dies"
            EndIf
            
          Case #TRIGGER_SIGNAL_ON_ENTER
            Text$ + "player enters room"
            
          Default
            Text$ + "-NEVER-"
            
        EndSelect
        
        ;Write the entire trigger in text form
        MyDrawText(#POS_TILENAME_X, #POS_TILENAME_Y, Text$, RGB(255,255,255))
        
      EndIf
      
      If edit_mode And edit_what = #LAYER_TILE
        ;Typing Attribute1?
        act_room\room(edit_act_tile)\stat1 = Val( DoInputField(#POS_ATTRIBUTE1_X, #POS_ATTRIBUTE1_Y, Str(act_room\room(edit_act_tile)\stat1), 80, #True) )
        
        ;Typing Attribute2?
        If act_room\room(edit_act_tile)\Foreground
          If act_room\room(edit_act_tile)\stat2 = 0
            ZoomSprite(#SPRITE_USED_FIELD, 32, 32)
            DisplayTransparentSprite(#SPRITE_USED_FIELD, #POS_ATTRIBUTE2_X, #POS_ATTRIBUTE2_Y)
          Else
            sprite_x = act_room\room(edit_act_tile)\stat2 % 10
            sprite_y = act_room\room(edit_act_tile)\stat2 / 10
            ClipSprite(#SPRITE_TILESET_LABYRINTH, sprite_x*32, sprite_y*32, 32, 32)
            DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, #POS_ATTRIBUTE2_X, #POS_ATTRIBUTE2_Y)
          EndIf
        Else
          act_room\room(edit_act_tile)\stat2 = Val( DoInputField(#POS_ATTRIBUTE2_X, #POS_ATTRIBUTE2_Y, Str(act_room\room(edit_act_tile)\stat2), 80, #True) )
        EndIf
      EndIf
      
      If message_wait > 0
        MyDrawText(70,150,message_text,RGB(255,255,255))
      EndIf
      
      end_screen()
    EndIf
    
    If message_wait > 0
      message_wait - 1
      If message_wait = 0
        something_changed = #True
      EndIf
    EndIf
    
  Until LabyKeyPressed(#PB_Key_Escape)
  
  *CurrentPlayer = *SaveCurrent

  ProcedureReturn #True
  
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 1283
; FirstLine = 1257
; Folding = ---
; EnableXP
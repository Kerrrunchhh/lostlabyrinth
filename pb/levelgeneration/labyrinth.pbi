; ------------------------------------------------------------------------------------------------------------------
;
; maze.pbi - Two different implementations of Maze generating algorithms
;
; ------------------------------------------------------------------------------------------------------------------

;Local procedures only
Declare GenerateOldMaze(*newLevel.World)
Declare GenerateMaze( *Level.World)

Procedure RandomBones()
  Select (Random(11))
    Case 0:  ProcedureReturn #FIELD_SKELETON
    Case 1:  ProcedureReturn #FIELD_SKELETON2
    Case 2:  ProcedureReturn #FIELD_SKELETON3
    Case 3:  ProcedureReturn #FIELD_BONES1
    Case 4:  ProcedureReturn #FIELD_BONES2
    Case 5:  ProcedureReturn #FIELD_BONES3
    Case 6:  ProcedureReturn #FIELD_BONES4
    Case 7:  ProcedureReturn #FIELD_BONES5
    Case 8:  ProcedureReturn #FIELD_BONES6
    Case 9:  ProcedureReturn #FIELD_BONES7
    Case 10: ProcedureReturn #FIELD_BONES8
    Case 11: ProcedureReturn #FIELD_BONES9
  EndSelect
EndProcedure
; ------------------------------------------------------------------------------------------------------------------
Procedure PlaceCorridorEndFeature( x.w, y.w, *Level.World )
  Protected i.w, MinLevel.w
  Protected Contains.w, FieldType.w, Treasure.w
  
  ;Dont place features where there already is something
  If GetTile(x, y, *Level)\Foreground Or GetTile(x, y, *Level)\Item
    ProcedureReturn
  EndIf
  
  ;33% chance to place a door here
  If *Level\LevelType <> #LEVELTYPE_SWAMP And *Level\LevelType <> #LEVELTYPE_FOREST
    For i = 1 To 4
      Protected xPos.w = x+neighbour(i)\x
      Protected yPos.w = y+neighbour(i)\y
      
      ;Place a doorway?
      If Random(5) = 5 ;one in 6
        PlaceDoor(xPos, yPos, *Level)
      EndIf
    Next i
  EndIf
  
  ;Randomize the feature
  Select Random(99)
      
      ;25% for shaft or gold pile
    Case 0 To 24
      ;If Random(100) > 90 ;removed shafts to get better control of their number
      ;  FieldType = #FIELD_SHAFT
      ;Else
        FieldType = #FIELD_GOLD
      ;EndIf
      
      ;25% for a chest
    Case 25 To 49
      FieldType = #FIELD_CHEST
      If Random(99) < 10  ;10 % blue chests
        If Random(99) < 50
          FieldType = #FIELD_BLUECHEST1
        Else
          FieldType = #FIELD_BLUECHEST2   ;Unlocked
        EndIf
        MinLevel = Monster(GetMonsterIDByName("monsters/mimic_blue/"))\minlevel
        If *Level\DungeonLevel >= MinLevel And Random(99) < #MIMIC_RATE
         ;Chest is actually mimic?
          If FindMapElement(Game\ExtinctMonsters(), "monsters/mimic_blue/")
            FieldType = 0
          Else
            FieldType = #FIELD_MIMIC_BLUE
          EndIf
        EndIf
          
      EndIf
      
      ;Green chest?
      If FieldType = #FIELD_CHEST And Random(99) < *Level\DungeonLevel / 3
        If Random(99) < 50
          FieldType = #FIELD_GREENCHEST1
        Else
          FieldType = #FIELD_GREENCHEST2   ;Unlocked
        EndIf
        MinLevel = Monster(GetMonsterIDByName("monsters/mimic_green/"))\minlevel
        If *Level\DungeonLevel >= MinLevel And Random(99) < #MIMIC_RATE
         ;Chest is actually mimic?
          If FindMapElement(Game\ExtinctMonsters(), "monsters/mimic_green/")
            FieldType = 0
          Else
            FieldType = #FIELD_MIMIC_GREEN
          EndIf
        EndIf
      EndIf
      
      MinLevel = Monster(GetMonsterIDByName("monsters/mimic/"))\minlevel
      ;Chest is actually mimic?
      If FieldType = #FIELD_CHEST And *Level\DungeonLevel >= MinLevel And Random(99) < #MIMIC_RATE
        If FindMapElement(Game\ExtinctMonsters(), "monsters/mimic/")
          FieldType = 0
        Else
          FieldType = #FIELD_MIMIC
        EndIf
      EndIf
      
      
      ;35% for mushroom or hidden treasure
    Case 50 To 84
      If Random(99) < 50
        FieldType = #FIELD_HIDDEN_TREASURE
      Else
        ;mushroom
        TileSetItem(x, y, *Level, SpawnItem(GenerateRandomItem(#ITEMTYPE_MUSHROOM, #True, *Level\DungeonLevel)))
        FieldType = 0
      EndIf
      
      ;Rock or spiderweb
    Case 85 To 99
      If Random(1)
        FieldType = #FIELD_ROCK
      Else
        If *Level\LevelType <> #LEVELTYPE_LAVA_CAVERN
          FieldType = #FIELD_NET
        EndIf
      EndIf
      
    Default
      FieldType = 0
      
  EndSelect
  
  
  Contains = 0
  
  Select FieldType
    Case #FIELD_CHEST
      Contains = GenerateMundaneTreasure(*Level\DungeonLevel)
      
    Case #FIELD_GREENCHEST1
      Contains = GenerateMagicTreasure(*Level\DungeonLevel)
      
    Case #FIELD_BLUECHEST1, #FIELD_BLUECHEST2
      Contains = GenerateUncommonTreasure(*Level\DungeonLevel)
      
    Case #FIELD_HIDDEN_TREASURE
      If Random(100) > 50
        If Random(100) > 80
         Treasure = GenerateMagicTreasure(*Level\DungeonLevel)
          If Random(100) > 80
            Contains = #FIELD_GREENCHEST2
          Else
            Contains = #FIELD_GREENCHEST1
          EndIf
        Else
          Contains = #FIELD_CHEST
          Treasure = GenerateMundaneTreasure(*Level\DungeonLevel)
        EndIf
      Else
        Contains = #FIELD_GOLD
      EndIf
      
    Case #FIELD_MIMIC
      Contains = 0
  EndSelect
  
  SetTile(x, y, *Level, *Level\FloorType, FieldType, Contains, Treasure)
EndProcedure

; ------------------------------------------------------------------------------------------------------------------
;Tries to place a door at the specified coordinate (but only if it fits)
Procedure PlaceDoor(x.w, y.w, *Level.World, blockerMode.w = #False)
  Protected i.w,range.w
  
  ;Make sure door placement is valid
  If Not ValidLevelBounds(x, y, *Level) Or GetTile(x, y, *Level)\Foreground
    ProcedureReturn #False
  EndIf
  
  If blockerMode
    If GetTile(x, y, *Level)\Background <> *Level\FloorType Or
       GetTileStat2(x, y, *Level)
      ProcedureReturn #False
    EndIf
    range = 89
  Else
    If GetTile(x, y, *Level)\Background <> *Level\WallType
      ProcedureReturn #False
    EndIf
    range = 99
  EndIf
  
  ;Place only doors inside a wall section with a wall tile on each side of it
  If GetTileBackground(x+1, y, *Level) <> *Level\WallType Or GetTileBackground(x-1, y, *Level) <> *Level\WallType       ;Check X direction
    If GetTileBackground(x, y+1, *Level) <> *Level\WallType Or GetTileBackground(x, y-1, *Level) <> *Level\WallType     ;Check Y direction
      ProcedureReturn #False
      
    ;Make sure leads somewhere (X direction)
    ElseIf GetTileBackground(x+1, y, *Level) <> *Level\FloorType Or GetTileBackground(x-1, y, *Level) <> *Level\FloorType
      ProcedureReturn #False
    EndIf
    
  ;Make sure leads somewhere (Y direction)
  ElseIf GetTileBackground(x, y+1, *Level) <> *Level\FloorType Or GetTileBackground(x, y-1, *Level) <> *Level\FloorType
    ProcedureReturn #False
  EndIf
  
  ;Dont place passages next to another passage
  For i = 1 To 4
    Protected Foreground.w = GetTileForeground(x + neighbour(i)\x, y + neighbour(i)\y,  *Level)
    If Foreground = #FIELD_SECRET_DOOR Or Foreground = #FIELD_ROCK Or Foreground = #FIELD_DOOR2
      ProcedureReturn #False
    EndIf
  Next i
  
  ;Randomize the passage type
  Select Random(range)
      
    ;35% chance for secret door
    Case 0 To 34
      SetTile(x, y, *Level, *Level\FloorType, #FIELD_SECRET_DOOR, Random(99))
    
    ;15% chance for boulder
    Case  35 To 49
      SetTile(x, y, *Level, *Level\FloorType, #FIELD_ROCK)
      
    ;40% chance for normal door
    Case 50 To 89
      SetTile(x, y, *Level, *Level\FloorType, #FIELD_DOOR2, 0)
    
    ;10% chance for unlocked door
    Case 90 To 99
      SetTile(x, y, *Level, *Level\FloorType, #FIELD_DOOR2, 2)
      
  EndSelect
  
  ProcedureReturn #True
  
EndProcedure

; ---------------------------------------------------------------------------------------
;Returns a random free tile in the specified level or #False if it fails
Procedure.b GetFreeTile( Map FreeTiles.Position(), *Pos.Position )
    
  ;No free tiles left?
  If Not MapSize( FreeTiles() )
    ProcedureReturn #False
  EndIf
  
  ;Randomize what tile we want
  Protected tileNum.w = Random( MapSize( FreeTiles() )-1 )
  
  ;Iterate until we find our tile
  Protected i.w = 0
  
  ForEach FreeTiles()
    If i = tileNum
      *Pos\x = FreeTiles()\x
      *Pos\y = FreeTiles()\y
      DeleteMapElement( FreeTiles() )
      ProcedureReturn #True
    EndIf
    i + 1
  Next
  
  ProcedureReturn #False
EndProcedure

; ---------------------------------------------------------------------------------------
;Marks a tile as free in the Free tiles Map
Procedure MarkFreeTile( Map FreeTiles.Position(), x.w, y.w )
   AddMapElement( FreeTiles(), Str(x) + " " + Str(y) )
   FreeTiles()\x = x
   FreeTiles()\y = y        
EndProcedure

; ------------------------------------------------------------------------------------------------------------------

Procedure GenerateLabyrinth(*newLevel.World)
  Protected River.b, algo.b
  Protected.i x, y, i, j, counter
  Protected act_room_nr.w, okay.b
  Protected NewMap FreeTiles.Position() 
  Protected NewMap FreeWaterTiles.Position() 
  Protected Pos.Position
  
  LOG_DEBUG("GenerateLabyrinth")
  
  ;Begin generating
  With *newLevel
    
    ;Randomize location of the entrance
    Protected where.i = Random(3)
    CompilerIf #DEBUG_ENTRANCE_UPPER_LEFT
      where = 0
    CompilerEndIf
    
    
    Select where        
        ;Topleft corner
      Case 0
        \Entrance\x = 1
        \Entrance\y = 1  
        
        ;Top right
      Case 1
        \Entrance\x = \Size
        \Entrance\y = 1  
        
        ;Bottom left
      Case 2
        \Entrance\x = 1
        \Entrance\y = \Size
        
        ;Bottom right
      Case 3
        \Entrance\x = \Size
        \Entrance\y = \Size
        
    EndSelect
   
    ; Level modifier?
    If \DungeonLevel > 25
      If \DungeonLevel > 100 ;40%/1 at level 100, 107 ~ 50% 0/1 each
                             ;127 ~ 33% 0/1/2 each, 147 ~ 25% 0/1/2/3 
        i = Random( 100 + (\DungeonLevel - 100) * 3) / 60
        If i
          SetLevelMods(*NewLevel, Min(i,3)) ;set i levelmods, limit to 3
        EndIf
      Else;chance goes linear up from 1 to 40 -> 20 avg.
        If Random(99) < (1 + (\DungeonLevel-25) * 40 / 75 )
          SetLevelMods(*NewLevel, 1) ;set 1 levelmod
        EndIf
      EndIf
    EndIf
    CompilerIf #DEBUG_SWITCH_FORCE_MODS
      ;for testing only
      \LevelModifiers = 0
      SetLevelMods(*NewLevel, 3) ;set 3 levelmods !
    CompilerEndIf
    
    ; River? 25% chance at level 10 and higher
    If \DungeonLevel >= 10 And (Random(3) = 0) And
       (\DungeonLevel <> Game\NextStaffPiece) And
       (\LevelType = #LEVELTYPE_LABYRINTH Or \LevelType = #LEVELTYPE_LAVA_CAVERN)
      River = 1
      If ( \DungeonLevel > 100 And Random(2) ) Or 
         (\LevelType = #LEVELTYPE_LAVA_CAVERN)
        River = 2 ;river of lava !
      EndIf
    EndIf
    
    ;20% chance for a trader each level through the Merchant skill (guarantee 1 every 6 levels)
    ;If \DungeonLevel > 1 And Game\SkillTraderRequired
    ;  If Random(100) <= 20 Or Game\LastSkillTrader > 5
    ;    \SkillTrader = CreateMerchant( #PB_Any, \DungeonLevel, #False )
    ;    Game\LastSkillTrader = 0
    ;  Else
    ;    Game\LastSkillTrader + 1
    ;  EndIf
    ;EndIf
    
    ;Generate random small traders for level 10 and above
    ;chance going down linear from 33% at lvl.10 to 0% at lvl.100
    If \DungeonLevel > 9  And \LevelType <> #LEVELTYPE_LAVA_CAVERN And 
       Random(99) <  33 - ((\DungeonLevel - 10 ) * 33 ) / 90
      If Random(1)
        \SmallTrader = CreateMerchant(#FIELD_TRADER9, \DungeonLevel, #True)
      Else
        \SmallTrader = CreateMerchant(#FIELD_TRADER10, \DungeonLevel, #True)
      EndIf
    EndIf
    
    ;Place Traders in the first 10 levels to reduce needed luck for map generation
    If \DungeonLevel < 10 
      If ((\DungeonLevel -1 ) % 3 ) = (Game\SmallTraders % 3) ;pre-determined trader position?
        If Random(1)
          \SmallTrader = CreateMerchant( #FIELD_TRADER9, \DungeonLevel, #True)
        Else
          \SmallTrader = CreateMerchant( #FIELD_TRADER10, \DungeonLevel, #True )
        EndIf
      EndIf
      If (\DungeonLevel  % 3 ) = 0 ;shift to trader position for next 3 levels
        Game\SmallTraders = Game\SmallTraders / 3
      EndIf
    EndIf
    
    
    ;Special floors and walls depending in special levels
    Select \LevelType
        
      Case #LEVELTYPE_ICE_CAVERN
        \FloorType = #FIELD_SNOW
        \WallType = #FIELD_WALL_WHITE
        \Music = #MUSIC_COLD
        
      Case #LEVELTYPE_LAVA_CAVERN
        \FloorType = #FIELD_LAVA_FLOOR
        \WallType = #FIELD_CAVE2_WALL
        \Music = #MUSIC_DARKSTAR
        
      Case #LEVELTYPE_HALL_OF_THE_DEAD
        \FloorType = Game\LabyrinthFloorID
        \WallType = #FIELD_TOMBSTONE
        \Music = #MUSIC_HALLSOFTHEUNDEAD
        
      Case #LEVELTYPE_GOBLIN_LAIR
        \FloorType  = #FIELD_CAVE2_EMPTY
        \WallType = #FIELD_WALL
        \Music = #MUSIC_FIRESONG
        
      Case  #LEVELTYPE_THIEVES_NEST
        \FloorType = #FIELD_WOOD_FLOOR
        \WallType = #FIELD_WALL5
        \Music = #MUSIC_DUNGEON
        
      Case  #LEVELTYPE_FOREST
        \WallType = #FIELD_FOREST_WALL
        \FloorType = #FIELD_GRASS
        \Music = #MUSIC_FOREST
        \Outdoor = #True
        
      Case  #LEVELTYPE_HALL_OF_ILLUSIONS
        \WallType = #FIELD_MOON
        \FloorType = #FIELD_STARS2
        \Music = #MUSIC_ILLUSION
        
      Case  #LEVELTYPE_SPIDERLAIR
        \WallType = #FIELD_CAVE2_WALL
        \FloorType = #FIELD_CAVE2_EMPTY
        \Music = #MUSIC_NERVES
        
      Case  #LEVELTYPE_SWAMP
        \WallType = #FIELD_SWAMP2
        \FloorType = #FIELD_SWAMP1
        \Music = #MUSIC_OMINOUSINTRO
        
      Case #LEVELTYPE_CAVES
        \WallType = #FIELD_CAVE2_WALL
        \FloorType = #FIELD_CAVE2_EMPTY
        \Music = #MUSIC_DUNGEON
        
      Default
        ;ass-covering fallback
        \LevelType = #LEVELTYPE_LABYRINTH

        ;Change To new tileset?
        ;Protected verg1.f = \DungeonLevel / 5
        ;Protected verg2.f = Int(\DungeonLevel / 5)
        If (\DungeonLevel % 5) = 0
          If Random(5) > 4
            Game\LabyrinthWallID = #FIELD_WALL
          Else
            Game\LabyrinthWallID = #FIELD_WALL2 + Random(3)
          EndIf
          If Random(6) > 5
            Game\LabyrinthFloorID = #FIELD_EMPTY
          Else
            Game\LabyrinthFloorID  = #FIELD_FLOOR1 + Random(4)
          EndIf
        EndIf
        
        ;Set default floor and wall
        \FloorType = Game\LabyrinthFloorID
        \WallType = Game\LabyrinthWallID
        
        ;Pick a random song
        Select Min(130, Random(\DungeonLevel*10))
            ;Default dungeon theme
          Case 0 To 30
            \Music = #MUSIC_BALLADA
            
          Case 31 To 70
            \Music = #MUSIC_GREATNESS
            
          Case 71 To 110
            \Music = #MUSIC_LASTSUN
            
          Case 111 To 130
            \Music = #MUSIC_CREATURE
        EndSelect
        
    EndSelect
    
    ;Randomize between FMA and the old labyrinth algorithm
    CompilerIf #DEBUG_MAZE_ALGORITHM
      algo = #DEBUG_MAZE_ALGORITHM-1
    CompilerElse
      algo = Random(1)
    CompilerEndIf
    
    LOG_VERBOSE("Entrance: " + Str(*newLevel\Entrance\x) + ", " + Str(*newLevel\Entrance\y) + "... Size: " + Str(\Size))
    
    If *newLevel\LevelType = #LEVELTYPE_CAVES
      GenerateCaves(*newLevel)
    
    ;Generate the actual maze!
    ElseIf algo
      GenerateMaze(*newLevel)
    Else
      ;old algo requires odd number for entrance
      *newLevel\Entrance\x - 1 + (*newLevel\Entrance\x & 1 )
      *newLevel\Entrance\y - 1 + (*newLevel\Entrance\y & 1 )
      GenerateOldMaze(*newLevel)
    EndIf
        
    ;Now generate the rooms
    If (\DungeonLevel > 3 Or #DEBUG_SWITCH_TWO_ROOMS) And (Not River) And (\LevelType = #LEVELTYPE_LABYRINTH)
      Protected nr_of_rooms.i, nr_in_level.i
      
      ;How many
      If \Size < #TWO_ROOMS_BORDER             ;Size 50 and below have only 1 room
        nr_of_rooms = 1
      ElseIf \Size  < #THREE_ROOMS_BORDER    ;Size 51 to 100 have 2 rooms
        nr_of_rooms = 2
      Else
        nr_of_rooms = 3                             ;Size 101 to 150 have 3 rooms!
      EndIf
      
      ;Should we place 2 rooms in the level?
      CompilerIf #DEBUG_SWITCH_TWO_ROOMS
        nr_of_rooms = 2
      CompilerEndIf
      
      ;Place each room
      For nr_in_level = 1 To nr_of_rooms
        Protected *Room.room_type
        Protected RoomName$
        
        ;Try to generate room
        *Room = PlaceRoom(*newLevel, nr_in_level)
        
        ;Is there no room for another room?
        If Not *Room
          LOG_WARNING("Could not place room!")
          Break
        EndIf

        CompilerIf #DEBUG_SWITCH_FIXED_STAFFPIECE
          Game\NextStaffPiece = 0
        CompilerEndIf
        
        ;Force a staff piece every 10 levels (max 9 pieces total)
        If (\DungeonLevel => Game\NextStaffPiece And Game\StaffPieceNumber < 9)

          LOG_VERBOSE("PLACING STAFF PIECE " + Str(Game\StaffPieceNumber+1))

          ForEach MapsLoaded()
            
            ;Is this a room?
            If MapsLoaded()\Type <> #MAPTYPE_ROOM
              Continue
            EndIf
            
            ;Is this the next staff piece room?
            If MapsLoaded()\ContainsStaffPiece = Game\StaffPieceNumber + 1
              RoomName$ = MapsLoaded()\name
              Game\StaffPieceNumber + 1
              Game\NextStaffPiece = 10 + Random(9) + 10 * Game\StaffPieceNumber
              LOG_VERBOSE("NEXT STAFF PIECE in LEVEL:" + Str(Game\NextStaffPiece))
              Break
            EndIf
            
          Next
          
          If RoomName$ = ""
            LOG_ERROR("Could not find valid staff piece room for piece nr " + Str(Game\StaffPieceNumber))
            RoomName$ = RandomRoomTable(0)
          EndIf
        Else
                  
          ;Determine room type within level limit
          Repeat
            act_room_nr = Random(ArraySize(RandomRoomTable()))
            RoomName$ = RandomRoomTable(act_room_nr)
          Until MapsLoaded(RoomName$)\minlevel <= \DungeonLevel
          
        EndIf

        ;Test mode can force a specific room type
        CompilerIf #DEBUG_SWITCH_FIXED_ROOMS
          RoomName$ = "firedemon2"
        CompilerEndIf
        
        CompilerIf #DEBUG_SWITCH_ROOMS
          LOG_DEBUG("Placed room nr "+Str(nr_in_level)+": " + RoomName$)
        CompilerEndIf
        
        ;Set room type
        *Room\Type$ = RoomName$
      Next
    EndIf
    
    ;Generate the river
    If River
      Protected x_offset.w, y_offset.w, vertical.b
      Protected width.w = \Size / 3
      
      ;Vertical
      If Random(1)
        vertical = 1
        If \Exit\x > \Size / 2
          x_offset = Random( \exit\x - width-2)+1
          y_offset = 0
        Else
          x_offset = Random( \Size - \exit\x - width -3) +1 + \exit\x
          y_offset = 0
        EndIf
        
        ;Horizontal
      Else
        vertical = 0
        If \Exit\y > \Size / 2
          x_offset = 0
          y_offset = Random( \exit\y - width-2)+1
        Else
          x_offset = 0
          y_offset = Random( \Size - \exit\y - width -3) +1 + \exit\y
        EndIf

      EndIf
        
      ;Now place the river
      For i = 0 To \Size
        For j = 0 To width
          x = x_offset + i*(1-vertical) + j*vertical
          y = y_offset + j*(1-vertical) + i*vertical
          TileRemoveItem(x, y, *newLevel)
          If River > 1
            SetTile(x ,y, *newLevel, #FIELD_LAVA)
          Else
            If Random(99) < 90
              SetTile(x ,y, *newLevel, #FIELD_WATER)
              MarkFreeTile( FreeWaterTiles(), x, y)
            Else
              SetTile(x, y, *newLevel, #FIELD_WATER, #FIELD_WATERMONSTER, GenerateRandomMonster(\DungeonLevel, #RANDOM_WATER_MONSTER))
            EndIf
          EndIf
        Next j
      Next i

    EndIf
        
    ;Generate map over all free tiles and place doors
    For x = 0 To *newLevel\Size
      For y = 0 To *newLevel\Size      
        Protected *Tile.laby_tile = GetTile(x, y, *newLevel)
        
        ;Entrance and exit are never free
        If (x = *newLevel\Entrance\x And y = *newLevel\Entrance\y) Or (x = *newLevel\Exit\x And y = *newLevel\Exit\y)
          Continue
        EndIf
        
        ;Place doors (10% chance)
        If Random(100) <= 10
          If Not *Tile\Foreground And *Tile\Background = *newLevel\WallType
            If x <> 0 And y <> 0 And x <> *newLevel\Size And y <> *newLevel\Size And *newLevel\LevelType <> #LEVELTYPE_SWAMP
              For i = 1 To 4
                Protected xPos.w = x + neighbour(i)\x
                Protected yPos.w = y + neighbour(i)\y
                
                ;Cant lead back to ourselves!
                If xPos+neighbour(i)\x = x And yPos+neighbour(i)\y = y
                  Continue
                EndIf          
                
                PlaceDoor(xPos, yPos, *newLevel)          
              Next i
            EndIf  
          EndIf
        EndIf
        
        
        If *Tile\Background = *newLevel\FloorType And Not *Tile\Foreground
          AddMapElement( FreeTiles(), Str(x) + " " + Str(y) )
          FreeTiles()\x = x
          FreeTiles()\y = y        
        EndIf     
        
      Next y
    Next x
    
    Protected shaft_count.w = 0

    ;Place Traps at level 3 and above (but not on specific special levels)
    If \DungeonLevel > 2 And \LevelType <> #LEVELTYPE_SWAMP And
       \LevelType <> #LEVELTYPE_FOREST And \LevelType <> #LEVELTYPE_SPIDERLAIR And
       \LevelType <> #LEVELTYPE_ICE_CAVERN And \LevelType <> #LEVELTYPE_HALL_OF_ILLUSIONS
      
      ;Figure out the number of traps (1 per ~ 8x8 tiles)
      Protected trapcount.w = MapSize( FreeTiles() ) / 30
      Protected trap.w 
      
      ;Triple amount of traps!
      If HasLevelMod(*newLevel, #LEVELMOD_FIERCE_TRAPS)
        trapcount = trapcount * 3
      EndIf
      
      LOG_VERBOSE("level size: "+Str(\Size)+" traps: "+Str(trapcount))

      For i = 0 To trapcount
        
        If GetFreeTile(FreeTiles(), @Pos)
          trap = RandomTrap(\DungeonLevel)
          If trap
            SetTile(Pos\x, Pos\y, *newLevel, *newLevel\FloorType, trap, Random(99), Random(99))
          Else
            LOG_WARNING("no traps found for Level "+Str(\DungeonLevel)+"!")
            Break
          EndIf
        Else
           LOG_WARNING("no room to place traps!")
           Break
        EndIf
        
      Next

      If \DungeonLevel > 99
        shaft_count = Random(1) ;mineshaft only every second level in the deep
      Else
        shaft_count = Random(2) ;average of 1 shaft per level
      EndIf

    EndIf
    
    
    ; Place Runes
    If \DungeonLevel > 2 And \LevelType = #LEVELTYPE_LABYRINTH
      Protected runecount.w = Random( MapSize( FreeTiles() ) / 20)
      
      ;Always 5 runes in test mode
      CompilerIf #DEBUG_SWITCH_PLACE_RUNES
        runecount = 5
      CompilerEndIf
      
      ;Now place each of the runes randomly
      For i = 0 To runecount
        If GetFreeTile(FreeTiles(), @Pos)
          ;Randomize Rune type
          Select(Random(2))
            Case 0: SetTile(Pos\x, Pos\y, *newLevel, \FloorType, #FIELD_RUNE1, Random(99))
            Case 1: SetTile(Pos\x, Pos\y, *newLevel, \FloorType, #FIELD_RUNE2, Random(99))
            Case 2: SetTile(Pos\x, Pos\y, *newLevel, \FloorType, #FIELD_RUNE3, Random(99))
          EndSelect            
        EndIf
        
      Next
      
    EndIf
    
    ; Place Skeletons
    Protected numberOfSkeletons.w = \DungeonLevel
    Protected numberOfBoneLurkers.w = 0
    
    ;Thrice amount of skeletons in crypts
    If \LevelType = #LEVELTYPE_HALL_OF_THE_DEAD
      numberOfSkeletons * 3
    EndIf
    
    For i = 0 To numberOfSkeletons
 
      If (river = 1) And (i % 3) = 1
        If GetFreeTile(FreeWaterTiles(), @Pos)
          SetTile(Pos\x,Pos\y,*newLevel,#FIELD_WATER, #FIELD_WATER_SKELETON)
        EndIf
      ElseIf GetFreeTile(FreeTiles(), @Pos)
        Protected undead.w
        
        ;25% of all skeletons and bones are really bone lurkers
        undead = #False
        If Random(99) >= 75
          numberOfBoneLurkers + 1
          undead = GenerateRandomMonster(\DungeonLevel, #RANDOM_BONE_LURKER_MONSTER)
        EndIf
        
        ;place the bones
        SetTile(Pos\x,Pos\y,*newLevel,\FloorType, RandomBones(), undead)
      EndIf
      
    Next
    
    LOG_VERBOSE("Bonlurkers:"+Str(numberOfBoneLurkers)+", Bone Tiles: "+Str(numberOfSkeletons+1))
    
    ;Place the Nexus
    If Not HasLevelMod(*newLevel,#LEVELMOD_KEIN_NEXUS)
      If GetFreeTile(FreeTiles(), @Pos)
        SetTile(Pos\x, Pos\y, *newLevel, 0, #FIELD_NEXUS, 3) 
      Else
        LOG_WARNING("no room for nexus!")
      EndIf
    EndIf
    
    
    ;Place the Sanctum
    If Not HasLevelMod(*newLevel,#LEVELMOD_KEIN_SANKTUM)
      If GetFreeTile(FreeTiles(), @Pos)
        SetTile(Pos\x, Pos\y, *newLevel, 0, #FIELD_SANKTUM, 3)
      Else
        LOG_WARNING("no room for sanctum!")
      EndIf
    EndIf
    
    If HasLevelMod(*newLevel,#LEVELMOD_GEHEIMTUEREN)
      shaft_count = 0
    EndIf

    
    ;Place special features around the level
    Select \LevelType
        
        ;Swamp features
      Case #LEVELTYPE_SWAMP
        ;Plants
        For i = 1 To \Size*\Size / 12
          If GetFreeTile(FreeTiles(), @Pos)
            SetTile(Pos\x, Pos\y, *newLevel, \FloorType, #FIELD_PLANT) 
          EndIf
        Next
        
        ;Poison
        For i = 1 To \Size*\Size / 12
          If GetFreeTile(FreeTiles(), @Pos)
            SetTile(Pos\x, Pos\y, *newLevel, \FloorType, #FIELD_POISONEOUS, \DungeonLevel / 7) 
          EndIf
        Next
        
        ;Water
        For i = 1 To \Size*\Size / 24
          If GetFreeTile(FreeTiles(), @Pos)
            SetTile(Pos\x, Pos\y, *newLevel, #FIELD_WATER) 
          EndIf
        Next

        shaft_count = 0

      ;Lava Cavern
      Case #LEVELTYPE_LAVA_CAVERN
        
        ;Replace 15% of floor tiles with fire and lava
        For x = 1 To \Size
          For y = 1 To \Size
            If Random(99) < 15 And 
               (GetTile(x, y, *newLevel)\Background = \FloorType) And
               (Not GetTile(x, y, *newLevel)\Foreground)
              If Random(99) < 33
                SetTile(x, y, *newLevel, \FloorType, #FIELD_FIRE2)
              Else
                SetTile(x, y, *newLevel, #FIELD_LAVA)
              EndIf
            EndIf
          Next
        Next

        
        ;Spider Nest
      Case #LEVELTYPE_SPIDERLAIR
        
        ; Place SpiderWebs
        For i = 1 To \Size
          If GetFreeTile(FreeTiles(), @Pos)
            SetTile(Pos\x, Pos\y, *newLevel, \FloorType, #FIELD_NET, \DungeonLevel / 7) 
          EndIf
        Next
        
        ;Place Spider Queen
        Protected MonsterID.w = GetMonsterIDByName("monsters/spiderqueen/")
        counter = 1
        Repeat
          x = Random(\Size-3) + 2
          y = Random(\Size-3) + 2
          counter + 1
        Until (GetTileBackground(x, y, *newLevel) = \FloorType And x > \Size / 2 And y > \Size / 2) Or counter > 500
        
        If counter <= 500
          SpawnMonster(x, y, *newLevel, MonsterID, #PB_Default, #MONSTERSTATUS_NORMAL, 0, 0, #True)
        EndIf
        
        
        ;Goblin Lair
      Case #LEVELTYPE_GOBLIN_LAIR
        
        ;Place the Goblin King
        MonsterID = GetMonsterIDByName("monsters/goblinking/")
        counter = 1
        Repeat
          x = Random(\Size-3) + 2
          y = Random(\Size-3) + 2
          counter + 1
        Until (GetTileBackground(x, y, *newLevel) = \FloorType And x > \Size / 2 And y > \Size / 2) Or counter > 500
        
        If counter <= 500
          SpawnMonster(x,y,*newLevel,MonsterID,monster(MonsterID)\life,#MONSTERSTATUS_NORMAL,0,0,#True)
        EndIf
        
        ;Hall of the Dead
      Case #LEVELTYPE_HALL_OF_THE_DEAD
        
        ;Place Lord of the Undead
        MonsterID = GetMonsterIDByName("monsters/lordoftheundead/")
        counter = 1
        
        Repeat
          x = Random(\Size-3) + 2
          y = Random(\Size-3) + 2
          counter + 1
        Until (GetTileBackground(x, y, *newLevel) = \FloorType And x > \Size / 2 And y > \Size / 2) Or counter > 500
        
        If counter <= 500
          SpawnMonster(x,y,*newLevel,MonsterID,monster(MonsterID)\life,#MONSTERSTATUS_NORMAL,0,0,#True)
        EndIf
        
        ;Ice Cavern
      Case #LEVELTYPE_ICE_CAVERN
        
        ;Ice Blocks
        For i = 0 To \Size*\Size / 12
          If GetFreeTile(FreeTiles(), @Pos)
            SetTile(Pos\x, Pos\y, *newLevel, \FloorType, #FIELD_ICE) 
          EndIf
        Next
        
        shaft_count = 0
        
        ;No special level
      Default
        
        ;Place herbs and Crysolits
        Protected anz_herbs.w = Random(\DungeonLevel / 2)+1
        For i = 1 To anz_herbs
          If GetFreeTile(FreeTiles(), @Pos)
            If Random(100) > 80
              TileSetItem(Pos\x, Pos\y, *newLevel, SpawnItem(#OBJECT_CRYSOLIT))
            Else
              TileSetItem(Pos\x, Pos\y, *newLevel, SpawnItem(#OBJECT_KRAEUTER))
            EndIf
          EndIf
        Next
        
        ; Place Scrolls
        Protected anz_scrolls.w = Random(\DungeonLevel / 4)+1
        For i = 1 To anz_scrolls
          If GetFreeTile(FreeTiles(), @Pos)
            TileSetItem( Pos\x, Pos\y, *newLevel, SpawnItem(#OBJECT_SCHRIFTROLLE))
          EndIf
        Next
        
    
        ;Place Holy Altar (30% chance)
        If \DungeonLevel >= 5 And Not \LevelType And Random(100) >= 70
          If GetFreeTile(FreeTiles(), @Pos)
            SetTile(Pos\x, Pos\y, *newLevel, \FloorType, #FIELD_ALTAR)
          EndIf
        EndIf
        
        ;Place Fountain (40% chance)
        If \DungeonLevel >= 3 And Not \LevelType And Random(100) >= 60
          If GetFreeTile(FreeTiles(), @Pos)
            If Random(1)
              SetTile(Pos\x, Pos\y, *newLevel, \FloorType, #FIELD_FOUNTAIN_BLUE, Random(100))
            Else
              SetTile(Pos\x, Pos\y, *newLevel, \FloorType, #FIELD_FOUNTAIN_RED, Random(100))
            EndIf
          EndIf
        EndIf
        
    EndSelect

    ;place mine shafts
    For i = 1 To shaft_count
      Pos\x = Random(\size)
      Pos\y = Random(\size)
      For j = 0 To max_neighbour_offset
        If ValidLevelBounds(Pos\x+neighbour(j)\x, Pos\y+neighbour(j)\y, *newLevel)
          If GetTileForeground(Pos\x+neighbour(j)\x, Pos\y+neighbour(j)\y, *newLevel) = #FIELD_GOLD
            SetTile(Pos\x+neighbour(j)\x, Pos\y+neighbour(j)\y, *newLevel, \FloorType, #FIELD_SHAFT)
            Break
          EndIf
        EndIf
      Next j
    Next i
    
    Protected NrOfGraves.b = 0
    
    ;20% chance for a unmarked grave in this level
    If Random(99) < 20 And \LevelType <> #LEVELTYPE_SWAMP
      NrOfGraves + 1
    EndIf
    
    ;Hall of the Undead has many unmarked graves
    If \LevelType = #LEVELTYPE_HALL_OF_THE_DEAD
      NrOfGraves = \DungeonLevel / 5
    EndIf
    
    ; Place unmarked graves
    For i = 1 To NrOfGraves
      Protected container.w, treasure.w
      
      If GetFreeTile(FreeTiles(), @Pos)
        If Random(99) < 50
          treasure = GenerateMagicTreasure(\DungeonLevel)
          If Random(99) < 20
            container = #FIELD_GREENCHEST2
          Else
            container = #FIELD_GREENCHEST1
          EndIf
        Else
          If Random(99) < 50
            container = #FIELD_CHEST
            treasure = GenerateMundaneTreasure(\DungeonLevel)
          Else
            container = #FIELD_GOLD
            treasure = 0
          EndIf
        EndIf
        
        SetTile(Pos\x, Pos\y, *newLevel, *newLevel\FloorType, #FIELD_UNMARKED_GRAVE, container, treasure)
      EndIf
    Next
    
    ;Place additional treasure chests?
    CompilerIf #DEBUG_SWITCH_PLACE_TREASURE
      For i = 1 To 5
        If GetFreeTile(FreeTiles(), @Pos)
          SetTile(Pos\x, Pos\y, *newLevel, \FloorType, #FIELD_BLUECHEST1, GenerateUncommonTreasure(\DungeonLevel))
        EndIf
      Next
    CompilerEndIf
    
    ;Place additional monsters?
    CompilerIf #DEBUG_SWITCH_PLACE_MONSTERS
      For i = 1 To 10
        If GetFreeTile(FreeTiles(), @Pos)
          MonsterID = GetMonsterIDByName("monsters/blackmagician/")
          SpawnMonster(Pos\x, Pos\y, *newLevel, MonsterID, #PB_Default, #MONSTERSTATUS_NORMAL, 0, 0 )
        EndIf
      Next
    CompilerEndIf
    
    ;Place those prison gates
    If \LevelType <> #LEVELTYPE_SWAMP And (\DungeonLevel > 5 Or #DEBUG_SWITCH_PLACE_PORTCULIS)
      For i = 1 To \Size / 10
        If GetFreeTile(FreeTiles(), @Pos)
          SetTile(Pos\x, Pos\y, *newLevel, *newLevel\FloorType, #FIELD_PORTCULIS1)
        EndIf
      Next
    EndIf
    
    CompilerIf #DEBUG_SWITCH_PLACE_TRAPS
      For i = 1 To 10
        If GetFreeTile(FreeTiles(), @Pos)
          SetTile( Pos\x, Pos\y, *newLevel, \FloorType, #FIELD_NET_TRAP, 50, #False)
        EndIf
      Next
    CompilerEndIf
    
    ;Place pit traps
    If \LevelType <> #LEVELTYPE_SWAMP And (\DungeonLevel > 7 Or #DEBUG_SWITCH_PLACE_TRAPS)
      For i = 1 To Random( MapSize( FreeTiles() ) / 20 )
        If GetFreeTile(FreeTiles(), @Pos)
          SetTile( Pos\x, Pos\y, *newLevel, \FloorType, #FIELD_NAILPIT, 999, -1)
        EndIf
      Next
    EndIf
    
    ;Place test tile
    CompilerIf #DEBUG_SWITCH_PLACE_FIELD
      For i = 1 To 10
        If GetFreeTile(FreeTiles(), @Pos)
          SetTile( Pos\x, Pos\y, *newLevel, \FloorType, #FIELD_ROCK)
        EndIf
      Next
    CompilerEndIf
    
    ; Wounded Hero (5%)
    If \DungeonLevel >= 8 And Random(100) > 95
      If GetFreeTile(FreeTiles(), @Pos)
        SetTile( Pos\x, Pos\y, *newLevel, \FloorType, #FIELD_WOUNDED_HERO1)
      EndIf
    EndIf
    
    ;Small Trader
    If \SmallTrader > -1
      If GetFreeTile(FreeTiles(), @Pos)
        SelectElement( Game\Merchants(), \SmallTrader )
        SetTile( Pos\x, Pos\y, *newLevel, \FloorType, Game\Merchants()\face, \SmallTrader)
      EndIf
    EndIf
    
    
    ; Place Teleporters
    If (\LevelType = #LEVELTYPE_HALL_OF_ILLUSIONS) Or 
       ((\DungeonLevel > 3) And (Random(99) < 60) ) Or #DEBUG_SWITCH_PLACE_TELEPORTERS
      Protected numberOfTeleporters.w = 1
      Protected freeneighbour.b 
      Protected valid.b, tile.w
      Protected loopagain.b = #True
      Protected invalids.i = 0
      Protected key1.s , key2.s , key3.s
      
      Structure telemap
        posX.i
        posY.i
        destX.i
        destY.i
        valid.b
      EndStructure
      Protected NewMap teles.telemap()
      
      If \DungeonLevel > 10 And Random(100) > 50
        numberOfTeleporters + 1
      EndIf
      
      If \DungeonLevel > 20 And Random(100) > 50
        numberOfTeleporters + 1
      EndIf
      
      ;Halls of illusions has many teleporters!
      If \LevelType = #LEVELTYPE_HALL_OF_ILLUSIONS
        numberOfTeleporters = (\Size * \Size) / 12
      EndIf

      For i = 1 To numberOfTeleporters
        Protected Source.Position        
        Protected Destination.Position
        
        ;Source
        If GetFreeTile(FreeTiles(), @Pos)
          Source\x = Pos\x
          Source\y = Pos\y
        Else ;no free tile? Then abort
          LOG_DEBUG("no free tile for teleporter")
          Break
        EndIf

        ;destination
        If GetFreeTile(FreeTiles(), @Pos)
          Destination\x = Pos\x
          Destination\y = Pos\y
        Else ;no free tile? Then mark Source free again and abort
          MarkFreeTile( FreeTiles(), Source\x, Source\y )
          LOG_DEBUG("no free tile for teleporter")
          Break
        EndIf

        ;We have a source and destination ready
        SetTile(Source\x, Source\y, *newLevel, \FloorType, #FIELD_TELEPORTER, Destination\x, Destination\y)
        SetTile(Destination\x, Destination\y, *newLevel, \FloorType, #FIELD_TELEPORTER, Source\x, Source\y)
        AddMapElement(teles(),Str(Source\x)+","+Str(Source\y))
        teles()\posX = Source\x
        teles()\posY = Source\y
        teles()\destX = Destination\x
        teles()\destY = Destination\y
        teles()\valid = 0
        AddMapElement(teles(),Str(Destination\x)+","+Str(Destination\y))
        teles()\posX = Destination\x
        teles()\posY = Destination\y
        teles()\destX = Source\x
        teles()\destY = Source\y
        teles()\valid = 0
        invalids + 2
        
      Next i
      
      ;now check for infinite loops
      While loopagain
        loopagain = #False
        ForEach teles()
          
          If (teles()\valid & #VALID_TARGET) = 0
            key1 = Str(teles()\posX)+","+Str(teles()\posY)
            key2 = Str(teles()\destX)+","+Str(teles()\destY)
            freeneighbour = #False
            
            For i = 1 To 4 ;check neighbour tiles
              tile = GetTileForeground(teles()\posX + neighbour(i)\x , teles()\posY + neighbour(i)\y , *newLevel)
              If tile = #FIELD_TELEPORTER
                key3 = Str( teles()\posX + neighbour(i)\x ) + "," + Str( teles()\posY + neighbour(i)\y )
                valid = teles(key3)\valid
                FindMapElement(teles(),key1) ; restore map pos
                If valid & #VALID_NEIGHBOUR
                  freeneighbour = #True
                EndIf
                
                ;tile has neighbour allowing us to step off the tele and step on again
              ElseIf Not TileIsImpassable(teles()\posX + neighbour(i)\x , teles()\posY + neighbour(i)\y , *newLevel)  
                freeneighbour = #True
              EndIf
              
              If freeneighbour = #True
                FindMapElement(teles(),key2) ; map pos to target tele
                teles()\valid = teles()\valid | #VALID_NEIGHBOUR ;mark as valid neighbour tele
                FindMapElement(teles(),key1) ; restore map pos
                teles()\valid = teles()\valid | #VALID_TARGET
                invalids - 1
                loopagain = #True
                Break
              EndIf
            Next i
            
          EndIf
        Next
        
      Wend
      
      ;now we have marked all valid teleports
      If invalids > 0
        ForEach teles()
          If (teles()\valid & #VALID_TARGET) = 0 ;this tele is not a valid target position
            loopagain = 20
            While loopagain
              
              If GetFreeTile(FreeTiles(), @Pos)
                Source\x = Pos\x
                Source\y = Pos\y
              Else ;no free tile? Then abort
                loopagain = 0
                Break
              EndIf

              For i = 1 To 4 ;check neighbour tiles
                tile = GetTileBackground(Source\x + neighbour(i)\x, Source\y + neighbour(i)\y , *newLevel)
                
                ;found valid new spot?
                If (tile <> #FIELD_TELEPORTER) And (Not TileIsImpassable(Source\x + neighbour(i)\x, Source\y + neighbour(i)\y , *newLevel)) 
                  ClearTile(teles()\posX, teles()\posY, *newLevel) ;remove old tele pos
                  ;mark tile as free again
                  MarkFreeTile( FreeTiles(), teles()\posX, teles()\posY )
                  SetTile(teles()\destX, teles()\destY, *newLevel, \FloorType, #FIELD_TELEPORTER, Source\x, Source\y) ;bend connected tele to new pos
                  SetTile(Source\x, Source\y, *newLevel, \FloorType, #FIELD_TELEPORTER, teles()\destX, teles()\destY) ;place tele on new pos
                  Break 2
                EndIf 
                
              Next i
              ;mark tile as free again
              MarkFreeTile( FreeTiles(), Source\x, Source\y )
              loopagain - 1
            Wend

            If loopagain = 0 ;did not find a valid spot?
              ;then simply remove this teleport pair
              ClearTile(teles()\posX, teles()\posY, *newLevel) ;remove tele
              MarkFreeTile( FreeTiles(), teles()\posX, teles()\posY )
              ClearTile(teles()\destX, teles()\destY, *newLevel) ;remove it's counterpart
              MarkFreeTile( FreeTiles(), teles()\destX, teles()\destY )
            Else
              invalids = invalids - 1
            EndIf
          EndIf
        Next
      EndIf
      
      FreeMap(teles())
     EndIf
    
     LOG_DEBUG("Teleporters: "+Str(numberOfTeleporters)+" invalids: "+Str(invalids))

    ;Place water trickles
    If (\LevelType <> #LEVELTYPE_LAVA_CAVERN) And
       (\LevelType <> #LEVELTYPE_HALL_OF_ILLUSIONS) And
       (Not HasLevelMod(*newLevel,#LEVELMOD_EXTREME_HOT)) And
       (Not HasLevelMod(*newLevel,#LEVELMOD_EXTREME_COLD))
      For i = 1 To \Size / 10
        If GetFreeTile(FreeTiles(), @Pos)
          SetTile( Pos\x, Pos\y, *newLevel, \FloorType, #FIELD_TRICKLE )
        EndIf
      Next
    EndIf
    
    
    ;Place some gamblers
    CompilerIf #DEBUG_SWITCH_GAMBLING
      For i = 0 To 3
        
        If GetFreeTile(FreeTiles(), @Pos)
          SetTile(Pos\x, Pos\y, *newLevel, \FloorType, #FIELD_GAMBLER, Random(250)+100)
        EndIf
        
      Next
    CompilerEndIf
    
    Protected ratio.f = 5 - (3.5 * \DungeonLevel) / 150
    
    ;Apply special level modifiers (if any)
    If HasLevelMod(*newLevel,#LEVELMOD_EXTREME_HOT)
      For i = 1 To MapSize(FreeTiles()) / ratio
        If GetFreeTile(FreeTiles(), @Pos)
          SetTile(Pos\x, Pos\y,*newLevel,\FloorType,#FIELD_FIRE2,  1 + \DungeonLevel / 15)
        EndIf
      Next
    EndIf
    
    If HasLevelMod(*newLevel,#LEVELMOD_EXTREME_COLD)
      For i = 1 To MapSize(FreeTiles()) / ratio
        If GetFreeTile(FreeTiles(), @Pos)
          SetTile(Pos\x, Pos\y,*newLevel,\FloorType,#FIELD_ICE)
        EndIf
      Next
    EndIf
    
    If HasLevelMod(*newLevel,#LEVELMOD_GIFTIGER_NEBEL)
      For i = 1 To MapSize(FreeTiles()) / ratio
        If GetFreeTile(FreeTiles(), @Pos)
          SetTile(Pos\x, Pos\y,*newLevel,\FloorType,#FIELD_POISONEOUS,  1 + \DungeonLevel / 10)
        EndIf
      Next
    EndIf
    
    If HasLevelMod(*newLevel,#LEVELMOD_GEHEIMTUEREN)
      j = 0
      For i = 1 To MapSize(FreeTiles()) / 4
        If GetFreeTile(FreeTiles(), @Pos)
          j + 1
          ;1/10 and all landing on the main tunnel get to be Illu walls
          If GetTileStat2(Pos\x, Pos\y, *newLevel) Or Random(9) = 0
            SetTile(Pos\x, Pos\y, *newLevel, \FloorType, #FIELD_ILLU_WALL_UNDETECTED, Random(99))
            ;SetTile(Pos\x, Pos\y, *newLevel, #FIELD_GRASS, #FIELD_PEDESTAL_EMPTY, Random(99))
          Else
            SetTile(Pos\x, Pos\y, *newLevel, \FloorType, #FIELD_SECRET_DOOR, Random(99))
            ;SetTile(Pos\x, Pos\y, *newLevel, #FIELD_GRASS, #FIELD_PEDESTAL_EMPTY, Random(99))
          EndIf
        EndIf  
      Next
      ;AddMessage(*CurrentPlayer, "illu walls planned:"+Str(i)+" set:"+Str(j), #COLOR_ORANGE)
    EndIf
        
  
  CompilerIf #DEBUG_SWITCH_PLACE_TRADER
    For i = 1 To 4
      If Not IsWall(*newLevel\Entrance\x + neighbour(i)\x, *newLevel\Entrance\y + neighbour(i)\y, *newLevel)
        SetTile(*newLevel\Entrance\x + neighbour(i)\x, *newLevel\Entrance\y + neighbour(i)\y, *newLevel, *newLevel\FloorType, #FIELD_TRADER1, CreateMerchant(#FIELD_TRADER1, 1, #False))
      EndIf
    Next i
  CompilerEndIf
  
    ; Place soome passage blockers (boulders,doors) on side passages
    ; do last as this eats up free tiles for the list which are not
    ; suitable for blocking tiles
    If \DungeonLevel > 3 And \LevelType = #LEVELTYPE_LABYRINTH
      For i = 1 To \DungeonLevel / 4 ;up to 1/4 of level
        If Random(99) < 30 ;with only 30% chance each
          LOG_DEBUG("placing passage blocker")
          Repeat
            If Not GetFreeTile(FreeTiles(), @Pos)
              Break 2
            EndIf
          Until PlaceDoor(Pos\x, Pos\y, *newLevel, #True)
        EndIf
      Next
    EndIf
    
    ; A Monster on every 12 Fields
    Protected MonsterCount.w
    MonsterCount = \Size*\Size / 12
    
    ;Extra many monster modifier? (double amount)
    If HasLevelMod(*newLevel, #LEVELMOD_MONSTERS)
      MonsterCount = MonsterCount * 2
    EndIf
    
    ;Prevent monsters from spawning around the entrance
    AddElement(*newLevel\NoSpawnZones())
    *newLevel\NoSpawnZones()\x = *newLevel\Entrance\x
    *newLevel\NoSpawnZones()\y = *newLevel\Entrance\y
    
    LOG_DEBUG("placing "+Str(MonsterCount)+" monsters")
    
    ; Place Monsters
    For i = 0 To MonsterCount ;1/4 of river level and 5/6 of archipelago are water monsters
      If ( \LevelType = #LEVELTYPE_ARCHIPEL And Random(5) > 0 ) Or ( (River=1) And Random(3) = 0 )
        ;make 10 % of water monsters non-lurkers 
        SpawnRandomMonster( *newLevel, GenerateRandomMonster(*newLevel\DungeonLevel, #RANDOM_WATER_MONSTER),#True,Random(9) )
      Else
        If \LevelType <> #LEVELTYPE_LABYRINTH And \LevelType <> #LEVELTYPE_ARCHIPEL
          SpawnRandomMonster( *newLevel, GenerateSpecialMonster(*newLevel\DungeonLevel, \LevelType) )
        Else
          SpawnRandomMonster( *newLevel, GenerateRandomMonster( *newLevel\DungeonLevel, #RANDOM_LAND_MONSTER ) )
        EndIf
      EndIf
    Next
    
    ;Remove the no spawn zone
    DeleteElement(*newLevel\NoSpawnZones())
  EndWith

EndProcedure


;------------------------------------------------------------------------------------------------------------------
;- ALGORITHM 1: RECURSIVE BACKTRACKER
;------------------------------------------------------------------------------------------------------------------

Procedure GenerateMaze(*Level.World)
  Protected x.w, y.w, i.w, j.w, newX.w, newY.w
  Protected Key$
  Protected NewMap OpenList.Position()
  Protected NewMap ClosedList.b()
  
  ;Recreate the distance matrix
  Protected Dim DistanceMatrix.w(*Level\Size, *Level\Size)
  
  ;fill the labyrinth with only walls
  For i = 0 To ArraySize(*Level\Tiles())
    *Level\Tiles(i)\Background = *Level\WallType
  Next i
  
  ;Add first node
  AddMapElement(OpenList(), Str(*Level\Entrance\x) + ":" + Str(*Level\Entrance\y))
  OpenList()\x = *Level\Entrance\x
  OpenList()\y = *Level\Entrance\y
  
  While MapSize( OpenList() )
    
    ;Get next node
    ResetMap( OpenList() )
    NextMapElement( OpenList() )
    x = OpenList()\x
    y = OpenList()\y
    Key$ = Str(x) + ":" + Str(y)
    
    ;Close this node
    AddMapElement(ClosedList(), Key$)
    DeleteMapElement(OpenList())
    
    Repeat
      Protected NextDirection.b
      
      ;Prevent adjacent edges
      If GetTileBackground(x+1, y, *Level) = *Level\FloorType And ( GetTileBackground(x-1, y-1, *Level) = *Level\FloorType Or GetTileBackground(x-1, y+1, *Level) = *Level\FloorType )
        Break
      EndIf
      If GetTileBackground(x-1, y, *Level) = *Level\FloorType And ( GetTileBackground(x+1, y-1, *Level) = *Level\FloorType Or GetTileBackground(x+1, y+1, *Level) = *Level\FloorType )
        Break
      EndIf
      If GetTileBackground(x, y+1, *Level) = *Level\FloorType And ( GetTileBackground(x-1, y-1, *Level) = *Level\FloorType Or GetTileBackground(x+1, y-1, *Level) = *Level\FloorType )
        Break
      EndIf
      If GetTileBackground(x, y-1, *Level) = *Level\FloorType And ( GetTileBackground(x-1, y+1, *Level) = *Level\FloorType Or GetTileBackground(x+1, y+1, *Level) = *Level\FloorType )
        Break
      EndIf
      
      ;Dig tile!
      GetTile(x, y, *Level)\Background = *Level\FloorType
      NextDirection = 0
      
      ;Explore surrounding tiles
      j = Random(3)
      For i = 1 To 4
        
        ;Wrap around
        j + 1
        If j > 4
          j = 1
        EndIf
                
        ;Coordinates for next node
        newX = x + neighbour(j)\x
        newY = y + neighbour(j)\y
        Key$ = Str(newX) + ":" + Str(newY)
        
        ;Is this node already closed?
        If FindMapElement(ClosedList(), Key$)
          Continue
        EndIf
        
        ;Node already exists in open list?
        If FindMapElement(OpenList(), Key$)
          AddMapElement(ClosedList(), Key$)
          DeleteMapElement(OpenList())
          Continue
        EndIf
        
        ;Not a valid tile to be dug?
        If GetTileBackground(newX, newY, *Level) <> *Level\WallType Or Not ValidLevelBounds(newX, newY, *Level)
          AddMapElement(ClosedList(), Key$)
          Continue
        EndIf
        
        ;Store cost to reach this tile
        DistanceMatrix(newX, newY) =  DistanceMatrix(x, y) + 1
        
        ;Is this where we will dig next?
        If Not NextDirection
          NextDirection = j
        Else
          ;Add it to the stack
          AddMapElement(OpenList(), Key$)
          OpenList()\x = newX
          OpenList()\y = newY
        EndIf        
           
      Next i
      
      ;Continue digging?
      If NextDirection
        x + neighbour(NextDirection)\x
        y + neighbour(NextDirection)\y
        
      ;Corridor end
      Else
        PlaceCorridorEndFeature(x, y, *Level)
      EndIf
      
    Until Not NextDirection
    
  Wend
  
  ;Place exit
  newX = *Level\Entrance\x
  newY = *Level\Entrance\y
  For x = 1 To *Level\Size - 1
    For y = 1 To *Level\Size - 1
      If TileIsEmpty(x, y, *Level) And DistanceMatrix(x, y) > DistanceMatrix(newX, newY)
        newX = x
        newY = y
      EndIf
    Next
  Next
  *Level\Exit\x = newX
  *Level\Exit\y = newY
  
  ;mark the main corridor for special usage
  NewList PathList.Position()
  AStar(*Level\Entrance\x, *Level\Entrance\y, *Level\Exit\x, *Level\Exit\y, *Level, PathList())
  ForEach PathList()
    GetTile(PathList()\x, PathList()\y, *Level)\stat2 = 1
  Next
  
EndProcedure


;------------------------------------------------------------------------------------------------------------------
;- ALGORITHM 2: BRUTE FORCE
;------------------------------------------------------------------------------------------------------------------

Procedure DigTunnel( x.w, y.w, main.b, *Level.World )
  Shared posX, posY
  Protected Direction.w
  Protected i.w
  Protected corridor_length.w = 0
  Dim directions.b(3)
  
  For i = 0 To 3
    directions(i) = i + 1
  Next i
 
  GetTile(x, y, *Level)\Background = *Level\FloorType
  GetTile(x, y, *Level)\stat2 = main
  
  RandomizeArray( directions() )

  For i = 0 To 3
    Protected xMod.w, yMod.w
    
    If Not ValidLevelBounds(x, y, *Level)
      Break
    EndIf

    Direction = directions(i)
    
    xMod = x + neighbour(Direction)\x + neighbour(Direction)\x
    yMod = y + neighbour(Direction)\y + neighbour(Direction)\y
    
    ;Try to dig 2 tiles in that direction
    If ValidLevelBounds(xMod, yMod, *Level) And GetTile(xMod, yMod, *Level)\Background = *Level\WallType      
      
      GetTile(x + neighbour(Direction)\x, y + neighbour(Direction)\y, *Level)\Background = *Level\FloorType
      GetTile(x + neighbour(Direction)\x, y + neighbour(Direction)\y, *Level)\stat2 = main
      
      GetTile(xMod, yMod, *Level)\Background = *Level\FloorType
      GetTile(xMod, yMod, *Level)\stat2 = main
      
      ;new position, reset direction counter
      x = xMod
      y = yMod
      i = 0
      corridor_length + 1
      ;Randomize direction
      RandomizeArray( directions() )
    EndIf
    
  Next i
    
  If Not main And GetTile(x, y, *Level)\Background = *Level\FloorType
    PlaceCorridorEndFeature(x, y, *Level)
  EndIf
  
  posX = x
  posY = y
  ProcedureReturn corridor_length
EndProcedure

; ---------------------------------------------------------------------------------------

Procedure GenerateOldMaze(*newLevel.World)
  Protected count.w, i.w, j.w, ok.b
  Protected x.w, y.w, tunnel_length.w
  
  Shared posX, posY
  
  LOG_DEBUG("Generating OLD maze algorithm")
  
  With *newLevel
    
    Repeat
      count + 1
      
      ;Reset labyrinth
      For i = 0 To ArraySize(\Tiles())
        \Tiles(i)\Background = \WallType
        \Tiles(i)\Foreground = 0
        \Tiles(i)\stat1 = 0
        \Tiles(i)\stat2 = 0
        If \Tiles(i)\Item
          RemoveItem(\Tiles(i)\Item)
          \Tiles(i)\Item = #Null
        EndIf
      Next i
      
      ; Dig tunnel
      tunnel_length = DigTunnel(\Entrance\x, \Entrance\y, #True, *newLevel)
      ok = #True          
      If  tunnel_length <= \Size
        ok = #False
      EndIf
      \Exit\y = posY
      \Exit\x = posX
      
      If Abs(\Exit\x - \Entrance\x) < \Size / 3 And Abs(\Exit\y - \Entrance\y) < \Size / 3
        ok = #False
      EndIf
      LOG_VERBOSE(Str(ok)+" tunnel length: "+Str(tunnel_length)+" xdif: "+Str(Abs(\Exit\x - \Entrance\x))+" ydif: "+Str(Abs(\Exit\y - \Entrance\y)) )
      
    Until ok Or count >= 25
    
    Protected x_i.w,x_dir.w,x_offset.w
    If \Entrance\x = 1
      x_dir = 1
      x_offset = 0
    Else
      x_dir = -1
      x_offset = \Entrance\x + 1
    EndIf
    
    Protected y_i.w,y_dir.w,y_offset.w
    If \Entrance\y = 1
      y_dir = 1
      y_offset = 0
    Else
      y_dir = -1
      y_offset = \Entrance\y + 1
    EndIf
    
    ;For x = \Entrance\x To end_x Step step_x
    For x_i = 1 To \Size  Step 2
      x = x_dir * x_i + x_offset
      For y_i = 1 To \Size  Step 2
        y = y_dir * y_i + y_offset
        
        If GetTileBackground(x, y, *newLevel) = \WallType
          Protected graben.b = #False
          
          If y > 1
            If GetTileBackground(x,y-2, *newLevel) = \FloorType
              SetTile(x,y-1,*newLevel,\FloorType)
              graben = 1
            EndIf
          EndIf
          
          If graben = 0 And x < \Size - 1
            If GetTileBackground(x+2,y, *newLevel)= \FloorType
              SetTile(x+1,y,*newLevel,\FloorType)
              graben = 1
            EndIf
          EndIf
          
          If graben = 0 And y < \Size - 1
            If GetTileBackground(x,y+2, *newLevel)= \FloorType
              SetTile(x,y+1,*newLevel,\FloorType)
              graben = 1
            EndIf
          EndIf
          
          If graben = 0 And x > 1
            If GetTileBackground(x-2,y, *newLevel) = \FloorType
              SetTile(x-1,y,*newLevel,\FloorType)
              graben = 1
            EndIf
          EndIf
          
          If graben
            DigTunnel(x, y, #False, *newLevel)
          EndIf
        EndIf
      Next
    Next
    
    ;Is entrance blocked?
    ok = #False    
    For i = 1 To 4
      If Not IsWall(\Entrance\x + neighbour(i)\x, \Entrance\y + neighbour(i)\y, *newLevel)
        ok = #True      ;We found a way out
      EndIf
    Next
    
    ;If no way out found, we force one
    If Not ok
      For i = 1 To 4
        x = \Entrance\x
        y = \Entrance\y
        
        ;Dig in all directions until we hit the edge of the map or a opening
        While ValidLevelBounds(x, y, *newLevel) And IsBlindCorridor(x, y, *newLevel)
          x + neighbour(i)\x
          y + neighbour(i)\y
          SetTile(x, y, *newLevel, \FloorType)
        Wend
      Next
      
    EndIf
    
  EndWith
  
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 127
; FirstLine = 106
; Folding = ----
; EnableXP
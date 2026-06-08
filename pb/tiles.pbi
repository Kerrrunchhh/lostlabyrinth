;
; ------------------------------------------------------------
;
;   tiles.pbi
;   Procedures for tiles in the labyrinth
;
; ------------------------------------------------------------
;

; ---------------------------------------------------------------------------------------
;Access to a single tile macro
Macro GetTile( XPOSITION, YPOSITION, LEVEL )
  LEVEL\Tiles( ( (XPOSITION) * (LEVEL\Size+1) ) + (YPOSITION) )
EndMacro

; ---------------------------------------------------------------------------------------
;Gets the monster from the specified tile
Procedure GetTileMonster( x.w, y.w, *Level.World )
  If Not ValidLevelBounds(x, y, *Level)
    ProcedureReturn #Null
  EndIf
  
  ProcedureReturn GetTile(x, y, *Level)\Monster  
EndProcedure

; ---------------------------------------------------------------------------------------
;Get attribute1 from tile
Procedure GetTileStat1( x.w, y.w, *Level.World )
  
  If Not ValidLevelBounds(x, y, *Level)
    ProcedureReturn 0
  EndIf 
  
  ProcedureReturn GetTile(x, y, *Level)\Stat1
  
EndProcedure

; ---------------------------------------------------------------------------------------
;Get attribute2 from tile
Procedure GetTileStat2( x.w, y.w, *Level.World )
  
  If Not ValidLevelBounds(x, y, *Level)
    ProcedureReturn 0
  EndIf
  
  ProcedureReturn GetTile(x, y, *Level)\Stat2
  
EndProcedure

; ---------------------------------------------------------------------------------------
Procedure TileIsEmpty(x.w, y.w, *Level.World)
    
  ;Everything outside the map is not empty
  If Not ValidLevelBounds(x, y, *Level)
    ProcedureReturn #False
  EndIf
  
  ;Allow no foreground tiles
  If GetTile(x, y, *Level)\Foreground
    ProcedureReturn #False
  EndIf
  
  ;Background tile must be free
  If fields(GetTile(x, y, *Level)\Background)\block_walk
    ProcedureReturn #False
  EndIf
  
  ;All ready!
  ProcedureReturn #True
EndProcedure

; ---------------------------------------------------------------------------------------
;Returns #True if the specified tile blocks movement
Procedure TileIsImpassable(x.w, y.w, *Level.World)
  Protected Foreground.a
  
  ;Everything outside the map is impassable
  If Not ValidLevelBounds(x, y, *Level)
    ProcedureReturn #True
  EndIf
  
  ;Check if background blocks movement
  If fields( GetTile(x, y, *Level)\Background )\block_walk
    ProcedureReturn fields( GetTile(x, y, *Level)\Background )\block_walk
  EndIf
    
  ;Check if foreground blocks movement
  If fields( GetTile(x, y, *Level)\Foreground )\block_walk
    ProcedureReturn fields( GetTile(x, y, *Level)\Foreground )\block_walk
  EndIf
  
  ;Nothing blocks movement!
  ProcedureReturn #False
EndProcedure

; ---------------------------------------------------------------------------------------
;Gets the background type of the specified tile in the specified level. Coordinates outside the Map
;will always return as walls
Procedure.a GetTileBackground(x.w, y.w, *Level.World)
  
  ;Everything outside the map is a wall
  If Not ValidLevelBounds(x, y, *Level)
    ProcedureReturn *Level\WallType
  EndIf
  
  ;Return the tile background
  ProcedureReturn GetTile(x, y, *Level)\Background
EndProcedure

; ---------------------------------------------------------------------------------------
;Gets the foreground type of the specified tile in the specified level. Coordinates outside the Map
;will always return as empty foreground
Procedure.a GetTileForeground(x.w, y.w, *Level.World)
  
  ;Everything outside the map has no foreground
  If Not ValidLevelBounds(x, y, *Level)
    ProcedureReturn 0
  EndIf
  
  ;Return the tile foreground
  ProcedureReturn GetTile(x, y, *Level)\Foreground
EndProcedure

; ---------------------------------------------------------------------------------------
;Changes one single tile in the specified level. Coordinates outside the map are simply ignored
Procedure SetTile(x.w, y.w, *Level.World, Background.a, Foreground.a = 0, attribute1.w = 0, attribute2.w = 0)
  Protected *Tile.laby_tile = GetTile(x, y, *Level)
  
  CompilerIf #DEBUG_TILES_PLACEMENT
    LOG_DEBUG("placing " + fields(Background)\hash + "(" + fields(Foreground)\hash + ") on: x:" + Str(x) + "/y:" + Str(y))
  CompilerEndIf  
  
  ;Outside the map bounds?
;   If Not ValidLevelBounds(x, y, *Level)
;     ProcedureReturn
;   EndIf
  
  If Foreground <> 0 And Not fields(Foreground)\IsForeground
    LOG_WARNING("setting invalid foreground tile: " + fields(Foreground)\hash)
    ProcedureReturn
  EndIf
  
  If fields(Background)\IsForeground
    LOG_WARNING("setting invalid background tile: " + fields(Background)\hash )
    ProcedureReturn
  EndIf
  
  ;Now set the actual tile
  If Background > 0
    *Tile\Background = Background
  EndIf
  *Tile\Foreground = Foreground
  *Tile\stat1 = attribute1
  *Tile\stat2 = attribute2
  
  ;Tile creates a no spawn zone?
  If fields(Foreground)\NoSpawnZone
    AddElement(*Level\NoSpawnZones())
    *Level\NoSpawnZones()\x = x
    *Level\NoSpawnZones()\y = y
  EndIf

EndProcedure  

; ---------------------------------------------------------------------------------------
;Removes monster from the specified tile and frees any associated memory
Procedure RemoveMonster( x.w, y.w, *Level.World )
  
  Protected *Monster.monster_type = GetTileMonster(x, y, *Level)
  Protected dx.w, dy.w
  
  ;Nothing to remove?
  If Not *Monster
    ProcedureReturn
  EndIf
  
  ;Remove all children for big monsters
  If *Monster\mainmonster = #Null And monster(*Monster\number)\MonsterSize\x + monster(*Monster\number)\MonsterSize\y > 2
    For dx = 0 To monster(*Monster\number)\MonsterSize\x-1
      For dy = 0 To monster(*Monster\number)\MonsterSize\y-1
        If dx <> 0 Or dy <> 0
          RemoveMonster(x+dx, y+dy, *Level)
        EndIf
      Next
    Next
  EndIf
  
  ;Remove monster pointer
  GetTile(x, y, *Level)\Monster = #Null
  
  ;Free memory
  FreeMemory( *Monster )
  
EndProcedure

; ------------------------------------------------------------------------------------------
;Returns a pointer to the item on the specified tile (or #Null if there is none)
Procedure GetTileItem(x.w, y.w, *Level.World)
  If Not ValidLevelBounds(x, y, *Level)
    ProcedureReturn #Null
  EndIf
  
  ProcedureReturn GetTile(x, y, *Level)\Item
EndProcedure

; ---------------------------------------------------------------------------------------
;Places the specified item on the specified tile. 
;WARNING: Do not place items on existing items!!!
Procedure TileSetItem(x.w, y.w, *Level.World, *Item.item_type )
    
  ;Place new item!
  GetTile(x, y, *Level)\Item = *Item
  
EndProcedure

; ---------------------------------------------------------------------------------------
;Removes any item on the specified tile from the game
Procedure TileRemoveItem( x.w, y.w, *Level.World )
  Protected *OldItem.item_type = GetTile(x, y, *Level)\Item
  
  ;Remove old item!
  If *OldItem
    RemoveItem(*OldItem)
    
    ;Set null pointer
    GetTile(x, y, *Level)\Item = #Null
  EndIf
  
  
EndProcedure

; ------------------------------------------------------------------------------------------
; check if field is suitable for item placement
Procedure TileIsFreeForItem(x.w, y.w, *Level.World, CheckMonster.b = #True)
  Protected *Tile.laby_tile
  
  ;Inside the map?
  If Not ValidLevelBounds(x, y, *Level)
    ProcedureReturn #False
  EndIf
  
  ;Get pointer
  *Tile = GetTile(x, y, *Level)
  
  ;Already an item there?
  If *Tile\item
    ProcedureReturn #False
  EndIf
  
  ;Is there a monster standing there?
  If *Tile\monster <> #Null And CheckMonster
    ProcedureReturn #False
  EndIf
  
  ;Dont place items on walls
  If fields(*Tile\Background)\block_walk
    ProcedureReturn #False
  EndIf
  
  ;Now check if the tile is flagged as blocked
  If fields(*Tile\Background)\block_item
    ProcedureReturn #False
  EndIf
  
  ;Check any foreground tile preventing items as well
  If *Tile\Foreground
    If fields(*Tile\Foreground)\block_item Or fields(*Tile\Foreground)\block_walk
      ProcedureReturn #False
    EndIf
  EndIf
  
  ;All clear!
  ProcedureReturn #True
EndProcedure


; --------------------------------------------------------------------------------
Procedure.b TileIsFreeForMonster( x.w, y.w, *Level.World, WaterMonster.b = #False)
  Protected i.w
  Protected *Tile.laby_tile
  
  ;Cant be moved through?
  If TileIsImpassable(x, y, *Level)
    ProcedureReturn #False
  EndIf
  
  ;Get tile pointer
  *Tile = GetTile(x, y, *Level)
  
  ;On water tile?
  If WaterMonster <> fields(*Tile\Background)\Water
    ProcedureReturn #False
  EndIf
  
  ;Blocks spawning?
  If fields(*Tile\Background)\block_spawn Or (*Tile\Foreground And fields(*Tile\Foreground)\block_spawn)
    ProcedureReturn #False
  EndIf
  
  ;Not on any players
  ForEach PlayerList()

    ;If PlayerList()\Dungeon <> *Level\DungeonID
    ;  PrintN("Pdung: "+Str(PlayerList()\Dungeon)+" Ldung: "+Str(*Level\DungeonID))
    ;EndIf

    If PlayerList()\status <> #PLAYERSTATUS_ALIVE Or 
       PlayerList()\Dungeon <> *Level\DungeonID Or 
       PlayerList()\Level <> *Level\LevelID
      Continue
    EndIf
    
    If x = PlayerList()\character_x And y = PlayerList()\character_y
      ProcedureReturn #False
    EndIf
  Next
  
  ;Not on a existing monster
  If GetTileMonster(x, y, *Level)
    ProcedureReturn #False
  EndIf
  
  ;All free!
  ProcedureReturn #True
  
EndProcedure


; --------------------------------------------------------------------------------------------------------------

Procedure IsWall( x.w, y.w, *Level.World )
  
  ;Everything outside the labyrinth is wall
  If Not ValidLevelBounds(x, y, *Level)
    ProcedureReturn #True
  EndIf
  
  ProcedureReturn fields( GetTile(x, y, *Level)\Background )\block_walk
EndProcedure

; --------------------------------------------------------------------------------
;This clears everything that is on the specified tile
Procedure ClearTile(x.w, y.w, *Level.World, RemoveMonster.b = #False)
  Protected *Tile.laby_tile = GetTile(x, y, *Level)
  Protected Foreground.w = *Tile\Foreground
  
  ;Do we need to remove a no spawn zone?
  If fields(Foreground)\NoSpawnZone
    ForEach *Level\NoSpawnZones()
      If *Level\NoSpawnZones()\x = x And *Level\NoSpawnZones()\y = y
        DeleteElement( *Level\NoSpawnZones() )
        Break
      EndIf
    Next
  EndIf
  
  ;Remove any monster?
  If RemoveMonster
    RemoveMonster(x, y, *Level)
  EndIf
  
  ;Now clear it!
  *Tile\Foreground = 0
  *Tile\stat1 = 0
  *Tile\stat2 = 0

   If fields(Foreground)\block_los
     los_matrix(-1,-1) ;clear los matrix
   EndIf

EndProcedure

; ---------------------------------------------------------------------------------------
;Returns True if the specified tile is a water tile
Procedure.b TileIsWater(x.w, y.w, *Level.World)
  Protected testfeld.w = GetTileBackground(x, y, *Level)
  
  If fields(testfeld)\water
    ProcedureReturn #True
  Else
    ProcedureReturn #False
  EndIf
  
EndProcedure

; ------------------------------------------------------------------------------------------
;Returns if the specified tile is a treasure type tile
Procedure TileIsTreasure(x.w, y.w, *Level.World)
  Protected Foreground.a
  Protected Background.a
  
  ;Is this inside the level?
  If Not ValidLevelBounds(x, y, *Level)
    ProcedureReturn #False
  EndIf
  
  ;Background is treasure?
  Background = GetTile(x, y, *Level)\Background
  If Background = #FIELD_WATER_GOLD Or Background = #FIELD_WATER_GREEN_CHEST Or Background = #FIELD_WATER_CHEST
    ProcedureReturn #True
  EndIf
  
  ;Foreground is treasure?
  Foreground = GetTile(x, y, *Level)\Foreground
  If Foreground <> #FIELD_GOLD And Foreground <> #FIELD_GREENCHEST1 And Foreground <> #FIELD_GREENCHEST2 And Foreground <>  #FIELD_HIDDEN_TREASURE And Foreground <> #FIELD_CHEST And Foreground <> #FIELD_HIDDEN_TREASURE2 And Foreground <> #FIELD_BLUECHEST1 And Foreground <> #FIELD_BLUECHEST2
    ProcedureReturn #False
  EndIf
  
  ProcedureReturn #True
EndProcedure

; ------------------------------------------------------------------------------------------

; Fields that block our sight
Procedure.b TileBlocksSight(x.w, y.w, *Level.World)
  If ValidLevelBounds(x,y,*Level)
    If fields( GetTileBackground(x,y, *Level) )\block_los Or fields( GetTileForeground(x,y, *Level) )\block_los
      ProcedureReturn #True
    Else
      ProcedureReturn #False
    EndIf
  Else
    ProcedureReturn #True
  EndIf
EndProcedure

; ---------------------------------------------------------------------------------------
Procedure IsBlindCorridor(x.w, y.w, *Level.World)
  Protected corridors.b = 0
  Protected i.i
  
  ;Check each direction
  For i = 1 To 4
    
    ;Can we walk this way?
    If Not TileIsImpassable(x+neighbour(i)\x, y+neighbour(i)\y, *Level) 
      corridors + 1
      
      ;1 way to go at most!
      If corridors > 1
        ProcedureReturn #False
      EndIf
    EndIf
    
  Next i
  
  ProcedureReturn #True
EndProcedure


; ---------------------------------------------------------------------------------------
;Swaps the position of two tiles and all it's contents (items, monsters, etc.)
Procedure SwapTiles( srcX.w, srcY.w, dstX.w, dstY.w, *Level.World )
    
  ;Update monster position
  Protected *MonsterA.monster_type = GetTileMonster(srcX, srcY, *Level)
  If *MonsterA
    *MonsterA\x = dstX
    *MonsterA\y = dstY
    move_trigger(srcX, srcY, *Level, dstX, dstY)
  EndIf
  Protected *MonsterB.monster_type = GetTileMonster(dstX, dstY, *Level)
  If *MonsterB
    *MonsterB\x = srcX
    *MonsterB\y = srcY
    move_trigger(dstX, dstY, *Level, srcX, srcY)
  EndIf
  
  ;Swap the two tiles
  Swap GetTile(srcX, srcY, *Level)\Foreground,  GetTile(dstX, dstY, *Level)\Foreground
  Swap GetTile(srcX, srcY, *Level)\Background,  GetTile(dstX, dstY, *Level)\Background
  Swap GetTile(srcX, srcY, *Level)\stat1,       GetTile(dstX, dstY, *Level)\stat1
  Swap GetTile(srcX, srcY, *Level)\stat2,       GetTile(dstX, dstY, *Level)\stat2
  Swap GetTile(srcX, srcY, *Level)\monster,     GetTile(dstX, dstY, *Level)\monster
  Swap GetTile(srcX, srcY, *Level)\Item,        GetTile(dstX, dstY, *Level)\Item
  
EndProcedure

; ------------------------------------------------------------------------------------------------------------------
Procedure GetExitTileID( LevelType.b )
  Select LevelType
      
    Case #LEVELTYPE_WORLD_MAP
      ProcedureReturn #FIELD_STAIRS_UP
      
    Case #LEVELTYPE_ARCHIPEL
      ProcedureReturn #FIELD_TELEPORTER_ARCHIPELAGO
      
    Case #LEVELTYPE_DESERT
      ProcedureReturn #FIELD_TELEPORTER_DESERT
      
    Case #LEVELTYPE_FOREST
      ProcedureReturn #FIELD_TELEPORTER_FOREST
      
    Case #LEVELTYPE_HALL_OF_THE_DEAD
      ProcedureReturn #FIELD_TELEPORTER_HALL_UNDEAD
      
    Case #LEVELTYPE_HALL_OF_ILLUSIONS
      ProcedureReturn #FIELD_TELEPORTER_HALL_ILLUSIONS
      
    Case #LEVELTYPE_SWAMP
      ProcedureReturn #FIELD_TELEPORTER_SWAMP
      
    Case #LEVELTYPE_ICE_CAVERN
      ProcedureReturn #FIELD_TELEPORTER_ICECAVERN
      
    Case #LEVELTYPE_LAVA_CAVERN
      ProcedureReturn #FIELD_TELEPORTER_LAVACAVERN
      
    Case #LEVELTYPE_GOBLIN_LAIR
      ProcedureReturn #FIELD_TELEPORTER_GOBLINCAVE
      
    Case #LEVELTYPE_SPIDERLAIR
      ProcedureReturn #FIELD_TELEPORTER_SPIDERLAIR
      
    Case #LEVELTYPE_THIEVES_NEST
      ProcedureReturn #FIELD_STAIRS_DOWN
      
    Case #LEVELTYPE_CAVES
      ProcedureReturn #FIELD_TELEPORTER_CAVES
  
  EndSelect

  ;Default
  ProcedureReturn #FIELD_STAIRS_DOWN
EndProcedure

; ------------------------------------------------------------------------------------------------------------------
;gives the biggest neighbour index having the same distance as the parameter
;thus producing nice symmetrical circle formed areas
Procedure.l NeighbourRoundUp( offset.l )

  If offset > max_neighbour_offset
    ProcedureReturn max_neighbour_offset
  EndIf

  Protected result.l = offset

  ;round up to multiple of 4 as distance steps grow by 4 or 8
  If (offset & %11) ;<-not a multiple
    result = 4 + offset - (offset & %11)
  EndIf

  Protected distance.l = neighbour(result)\x * neighbour(result)\x + neighbour(result)\y * neighbour(result)\y

  While neighbour(result+4)\x * neighbour(result+4)\x + 
        neighbour(result+4)\y * neighbour(result+4)\y = distance
    result = result + 4
  Wend

  ProcedureReturn result
      
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 250
; FirstLine = 229
; Folding = -----
; EnableXP
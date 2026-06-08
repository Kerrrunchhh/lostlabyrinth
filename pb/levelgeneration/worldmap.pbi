Structure GeoMapTile
  HeightMap.i         ;How high above sea level?
  Biome.b             ;The biome of this tile
EndStructure

Enumeration
  #BIOME_TEMPRATE
  #BIOME_COLD
  #BIOME_DESERT
  #BIOME_SWAMP
  #BIOME_DOOM
EndEnumeration

; -------------------------------------------------------------------------------------
;This procedure generates an GeoMap
Procedure HeightmapDivider ( Array GeoMap.GeoMapTile(2) , X.f , Y.f , Width.f , Height.f , C1.f , C2.f , C3.f , C4.f )
  
  Protected Edge1.f
  Protected Edge2.f
  Protected Edge3.f
  Protected Edge4.f
  Protected Middle.f
  
  Protected NewWidth.f = Width / 2
  Protected NewHeight.f = Height / 2
  
  Protected Displacement . f
  Protected Weight . f
  
  If Width > 1 Or Height > 1
    
    Displacement = ( Random ( 1 ) - 0.5 ) * ( ( NewWidth + NewHeight ) / ( ArraySize(GeoMap(), 1) + ArraySize(GeoMap(), 2) ) * 3 )
    
    Middle = ( C1 + C2 + C3 + C4 ) / 4 + Displacement
    
    Edge1 = ( C1 + C2 ) / 2
    Edge2 = ( C2 + C3 ) / 2
    Edge3 = ( C3 + C4 ) / 2
    Edge4 = ( C4 + C1 ) / 2
    
    If Middle < 0.0
      Middle = 0.0
    ElseIf Middle > 1.0
      Middle = 1.0
    EndIf
    
    HeightmapDivider ( GeoMap() , X , Y , NewWidth , NewHeight , C1 , Edge1 , Middle , Edge4 )
    HeightmapDivider ( GeoMap() , X + NewWidth , Y , NewWidth , NewHeight , Edge1 , C2 , Edge2 , Middle )
    HeightmapDivider ( GeoMap() , X + NewWidth , Y + NewHeight , NewWidth , NewHeight , Middle , Edge2 , C3 , Edge3 )
    HeightmapDivider ( GeoMap() , X , Y + NewHeight , NewWidth , NewHeight , Edge4 , Middle , Edge3 , C4 )
    
  Else
    Weight = ( C1 + C2 + C3 + C4 ) / 4
    GeoMap(Int(x), Int(y))\HeightMap = Limit(Weight * 255, 0, 255)
  EndIf
  
EndProcedure


; -------------------------------------------------------------------------------------
;Used for generating mountain ranges around the edges of the map
Procedure HeightMapEdge(xPos.w, yPos.w, width.w, height.w, *World.World, Array GeoMap.GeoMapTile(2))
  Protected x.w, y.w
  
  For x = xPos To width
    For y = yPos To height
      
      ;Hard edge (always impassable)
      If Random(100) < 25 Or x < #HALF_MATRIX_SIZE Or y < #HALF_MATRIX_SIZE Or x >= *World\Size-#HALF_MATRIX_SIZE Or y >= *World\Size-#HALF_MATRIX_SIZE
        GeoMap(x, y)\HeightMap = 255
        
        ;Soft edge (sometimes impassable)
      ElseIf GeoMap(x, y)\HeightMap  > 90
        GeoMap(x, y)\HeightMap = Max(90, GeoMap(x, y)\HeightMap + Random(255-GeoMap(x, y)\HeightMap)) 
      EndIf
      
    Next
  Next
  
EndProcedure


; ---------------------------------------------------------------------------------------
Procedure PlaceRandomTerrainFeature(x.w, y.w, *World.World)
  Protected TileID.w = GetTileBackground(x, y, *World)
  
  Select TileID
      
      ;Beach
    Case #FIELD_BEACH
      If Random(100) < 25
        TileID = #FIELD_ROCK_PILE
        SetTile(x, y, *World, #FIELD_BEACH, TileID)
      EndIf
      
      ;Grass tile (lowlands)
    Case #FIELD_LOW_GRASS
      Select Random(4)
        Case 0
          TileID = #FIELD_PINE_TREE
          
        Case 1
          TileID = #FIELD_PLANT
          
        Case 2
          TileID = #FIELD_TREE_SMALL
          
        Case 3
          TileID = #FIELD_OAK_TREE
          
        Case 4
          TileID = #FIELD_DEAD_TREE
          
      EndSelect
      SetTile(x, y, *World, #FIELD_LOW_GRASS, TileID)
      
      ;Grass tile (hills)
    Case #FIELD_GRASS
      
      Select Random(7)
        Case 0
          TileID = #FIELD_PINE_TREE
          
        Case 1
          TileID = #FIELD_PLANT
          
        Case 2
          TileID = #FIELD_GRASS_STONE
          
        Case 3
          TileID = #FIELD_OAK_TREE
          
        Case 4
          TileID = #FIELD_DEAD_TREE
          
        Case 5
          TileID = #FIELD_TREE_SMALL
          
        Case 6
          TileID = #FIELD_ROCK_PILE
          
        Case 7
          TileID = #FIELD_ROCK
          
      EndSelect
      SetTile(x, y, *World, #FIELD_GRASS, TileID )
      
      ;Snow tile  
    Case #FIELD_SNOW
      Select Random(3)
        Case 0
          If Random(1)
            TileID = #FIELD_SKELETON
          Else
            TileID = #FIELD_SNOWY_OAK
          EndIf
          
        Case 1
          TileID = #FIELD_ICE
          
        Case 2
          TileID = #FIELD_SNOWY_PINE_TREE
          
        Case 3
          TileID = #FIELD_SNOWY_OAK
          
      EndSelect
      SetTile(x, y, *World, #FIELD_SNOW, TileID)
      
      
      ;Desert tile
    Case #FIELD_SAND1
      Select Random(6)
        Case 0
          TileID = #FIELD_SAND2
          
        Case 1
          TileID = #FIELD_SAND3
          
        Case 2
          TileID = #FIELD_SAND4
          
        Case 3
          TileID = #FIELD_SAND_HILL
          
        Case 4
          TileID = #FIELD_KAKTUS1
          
        Case 5
          TileID = #FIELD_KAKTUS2
          
        Case 6
          If Random(1)
            TileID = #FIELD_SKELETON2
          Else
            TileID = #FIELD_SAND2
          EndIf
      EndSelect
      SetTile(x, y, *World, #FIELD_SAND1, TileID)
      
      
      ;Doom Waste
    Case #FIELD_DOOM_WASTE
      Select Random(4)
          
        Case 0
          TileID = #FIELD_DEAD_TREE
          
        Case 1
          TileID = #FIELD_SKELETON2
          
        Case 2
          TileID = #FIELD_ROCK_PILE
          
        Case 3
          TileID = #FIELD_ROCK
          
        Case 4
          TileID = #FIELD_MOUNTAINS
          
      EndSelect
      SetTile(x, y, *World, #FIELD_DOOM_WASTE, TileID)
      
  EndSelect
  
  
EndProcedure


; ---------------------------------------------------------------------------------------
;Places a single biome tile. Uses heightmap to determine what type of tile it should place
Procedure PlaceBiomeTile(x.w, y.w, *World.World, BiomeType.b, Array GeoMap.GeoMapTile(2))
  Protected TileID.w, Floor.w
  
  Select BiomeType
      
      ;Temprate
    Case #BIOME_TEMPRATE
      Select GeoMap(x, y)\HeightMap
          
          ;Sea Level
        Case 0 To 63
          TileID = #FIELD_WATER
          
          ;Water edge
        Case 64 To 70
          TileID = #FIELD_DARK_BEACH
          
          ;Beach
        Case 71 To 89
          TileID = #FIELD_BEACH
          
          ;Lowland
        Case 90 To 199
          TileID = #FIELD_LOW_GRASS
          
          ;Hills
        Case 200 To 239
          TileID = #FIELD_GRASS
          
          ;Mountains
        Case 240 To 255
          TileID = #FIELD_MOUNTAINS
          Floor = #FIELD_GRASS
          
      EndSelect
      
      ;Cold  
    Case #BIOME_COLD
      Select GeoMap(x, y)\HeightMap
          
          ;Sea Level
        Case 0 To 46
          TileID = #FIELD_WATER
          
          ;Beach Level (glacier)
        Case 47 To 65
          TileID = #FIELD_FROZEN_WATER
          
          ;Beach to snow
        Case 66 To 89
          Floor = #FIELD_FROZEN_WATER
          TileID = #FIELD_SNOWY_TRANSITION1 + Random(1)
          
          ;Ground
        Case 90 To 239
          TileID = #FIELD_SNOW
          
          ;Mountains
        Case 240 To 255
          TileID = #FIELD_MOUNTAINS
          Floor = #FIELD_SNOW
      EndSelect
      
      ;Desert
    Case #BIOME_DESERT
      Select GeoMap(x, y)\HeightMap
          
          ;Sea Level
        Case 0 To 63
          TileID = #FIELD_WATER
          
          ;Beach
        Case 64 To 75
          TileID = #FIELD_DARK_BEACH
          
          ;Ground
        Case 76 To 240
          TileID = #FIELD_SAND1
          
          ;Sandy mountains
        Case 240 To 255
          TileID = #FIELD_SAND_HILL
          
      EndSelect
      
      ;Doom Lands
    Case #BIOME_DOOM
      Select GeoMap(x, y)\HeightMap
        ;Sea Level
        Case 0 To 63
          TileID = #FIELD_WATER
          
        ;Beach
        Case 64 To 100
          TileID = #FIELD_DARK_BEACH
            
        ;Ground
        Case 101 To 189
          TileID = #FIELD_DOOM_WASTE
          
        ;Lava
        Case 190 To 240
          TileID = #FIELD_LAVA
          
        ;Sandy mountains
        Case 240 To 255
          TileID = #FIELD_MOUNTAINS
          Floor = #FIELD_DOOM_WASTE
      EndSelect
  EndSelect
  
  ;Now place the tile
  SetTile(x, y, *World, Floor, TileID, BiomeType)
EndProcedure


; ---------------------------------------------------------------------------------------
;Places a whole biome at the specified coordinates
Procedure PlaceBiome(xPos.w, yPos.w, Radius.w, BiomeType.b, *World.World, Array GeoMap.GeoMapTile(2) )
  Protected x.w, y.w, BiomeRadius.w, BiomeThreshold.w
  
  BiomeRadius = Radius                              ;Everything inside this radius is transition between this biome and any other
  BiomeThreshold = BiomeRadius - (BiomeRadius/10)   ;Everything inside this radius is truly part of the biome (10%)
  
  ;Translate GeoMap into LostLaby tiles
  For x = xPos - BiomeRadius To xPos+BiomeRadius
    For y = yPos - BiomeRadius To yPos+BiomeRadius
      Protected a.w, b.w      
      a = x - xPos
      b = y - yPos
      
      ;Inside biome area?
      If a*a + b*b <= BiomeThreshold*BiomeThreshold
        GeoMap(x, y)\Biome = BiomeType
        PlaceBiomeTile(x, y, *World, BiomeType, GeoMap())
        
        ;Inside transition area?
      ElseIf a*a + b*b <= BiomeRadius*BiomeRadius
        Protected TileID.w = GetTileBackground(x, y, *World)
        GeoMap(x, y)\Biome = BiomeType
        
        If Not fields(TileID)\block_walk And Not fields(TileID)\IsForeground
          Select BiomeType
            Case #BIOME_COLD
              SetTile(x, y, *World, TileID, #FIELD_SNOWY_TRANSITION1 + Random(1))
              
            Case #BIOME_DESERT, #BIOME_DOOM
              SetTile(x, y, *World, #FIELD_DARK_BEACH, TileID )
              
          EndSelect
        EndIf
      EndIf
      
    Next
  Next
  
EndProcedure

Procedure SpawnRandomWorldmapMonster(*World.World)
  Protected TileID, x, y, MonsterID
  
  ;Safeguard
  MonsterID = #INVALID_MONSTER_ID
  
  ;Get a free tile to spawn the monster on
  Repeat
    x = Random(*World\Size-#MATRIX_SIZE)+#HALF_MATRIX_SIZE
    y = Random(*World\Size-#MATRIX_SIZE)+#HALF_MATRIX_SIZE
    TileID = GetTile(x, y, *World)\Background
  Until TileIsFreeForMonster(x, y, *World, fields(TileID)\Water)
  
  
  ;Water monster
  If fields(TileID)\Water
    MonsterID = GenerateSpecialMonster(*World\DungeonLevel, #LEVELTYPE_ARCHIPEL)
    
    ;Hide monster under water
    SetTile(x, y, *World, #FIELD_WATER, #FIELD_WATERMONSTER, MonsterID, #MONSTERSTATUS_NORMAL)
    
  ;Land monster
  Else
  
    ;Determine what Biome this is in
    Select GetTile(x, y, *World)\stat1
    
      Case #BIOME_TEMPRATE
        Select (Random(6)+1)
          Case  1: monsterID = GetMonsterIDByName("monsters/darkwolf/")
          Case  2: monsterID = GetMonsterIDByName("monsters/fox/")
          Case  3: monsterID = GetMonsterIDByName("monsters/giantferret/")
          Case  4: monsterID = GetMonsterIDByName("monsters/giantrat/")
          Case  5: monsterID = GetMonsterIDByName("monsters/giantcrow/")
          Case  6: monsterID = GetMonsterIDByName("monsters/giantsnail/")
          Case  7: monsterID = GetMonsterIDByName("monsters/brigand/")
        EndSelect
        
      Case #BIOME_COLD
        MonsterID = GenerateSpecialMonster(*World\DungeonLevel, #LEVELTYPE_ICE_CAVERN)
        
      Case #BIOME_DESERT
        MonsterID = GenerateSpecialMonster(*World\DungeonLevel, #LEVELTYPE_DESERT)
        
      Case #BIOME_DOOM
        Select (Random(7)+1)
          Case  1: monsterID = GetMonsterIDByName("monsters/zombie/")
          Case  2: monsterID = GetMonsterIDByName("monsters/evileye/")
          Case  3: monsterID = GetMonsterIDByName("monsters/tombshadow/")
          Case  4: monsterID = GetMonsterIDByName("monsters/demonman/")
          Case  5: monsterID = GetMonsterIDByName("monsters/demonman_knight/")
          Case  6: monsterID = GetMonsterIDByName("monsters/demonman_mage/")
          Case  7: monsterID = GetMonsterIDByName("monsters/demonman_thief/")
          Case  8: monsterID = GetMonsterIDByName("monsters/firedemon/")
        EndSelect
        
    EndSelect
  
    ;Spawn the monster now!
    If MonsterID > 0
      SpawnMonster(x, y, *World, MonsterID, #PB_Default, #MONSTERSTATUS_NORMAL, 0, 0, #True)
    EndIf
  
  EndIf

EndProcedure

; ---------------------------------------------------------------------------------------
Procedure GenerateRandomBiome(*World.World, Size.w, BiomeType.b, List BiomeList.Circle(), Array GeoMap.GeoMapTile(2))      
  Protected x.w, y.w, xd.w, yd.w, radii.w
  
  ;Give up after a while... we do not want biomes smaller than 20 tiles in radius
  If Size < 20
    ProcedureReturn
  EndIf
  
  ;Randomize position
  Repeat
    x = Size + Random(*World\Size-Size*2)
    y = Size + Random(*World\Size-Size*2)
  Until GeoMap(x, y)\Biome = #BIOME_TEMPRATE And GetTile(x, y, *World)\Background <> #FIELD_WATER   ;TODO: can cause endless loop here!
  
  ;Check collision with other Biomes
  ForEach BiomeList()
    xd = BiomeList()\x - x
    yd = BiomeList()\y - y
    radii = BiomeList()\radius + Size
    
    ;Collision?
    If xd*xd + yd*yd < radii*radii
      GenerateRandomBiome(*World, Size - 1, BiomeType, BiomeList(), GeoMap())   ;try again with a slightly smaller biome
      ProcedureReturn
    EndIf
  Next
  
  ;Place the biome!
  PlaceBiome(x, y, Size, BiomeType, *World, GeoMap())
  AddElement(BiomeList())
  BiomeList()\x = x
  BiomeList()\y = y
  BiomeList()\radius = Size
  
EndProcedure

; ---------------------------------------------------------------------------------------
;Implements procedural terrain generation for a world map
Procedure GenerateWorldMap( *World.World )
  Protected x.w, y.w, i.w
  Protected Dim GeoMap.GeoMapTile(*World\Size, *World\Size)
  Protected TileID.w, Floor.w, DungeonID.w
  Protected NewList BiomeList.Circle()
  Protected.f TopLeft, TopRight, BottomLeft, BottomRight
  
  ;Loading screen
  LoadingScreen("Generating Worldmap", "Calculating heightmap...")
  
  *World\FloorType = #FIELD_EMPTY
  *World\WallType = #FIELD_MOUNTAINS
  
  ;This is the big outdoor map
  *World\Outdoor = #True
  *World\LevelType = #LEVELTYPE_WORLD_MAP
  *World\Music = #MUSIC_LASTSUN
  
  ;This prevents the world from being almost entirely mountain or sea
  Repeat
    TopLeft = Random(1)
    TopRight = Random(1)
    BottomLeft = Random(1)
    BottomRight = Random(1)
  Until TopLeft + TopRight + BottomLeft + BottomRight < 4 And TopLeft + TopRight + BottomLeft + BottomRight > 0
  
  ;Create the GeoMap
  HeightmapDivider(GeoMap(), 0, 0, *World\Size, *World\Size, TopLeft, TopRight, BottomLeft, BottomRight)
  
  ;Create edges around the world
  HeightMapEdge(0, 0, *World\Size, #MATRIX_SIZE, *World, GeoMap())                        ;Top
  HeightMapEdge(0, 0, #MATRIX_SIZE, *World\Size, *World, GeoMap())                        ;Left
  HeightMapEdge(*World\Size-#MATRIX_SIZE, 0, *World\Size, *World\Size, *World, GeoMap())  ;Right
  HeightMapEdge(0, *World\Size-#MATRIX_SIZE, *World\Size, *World\Size, *World, GeoMap())  ;Bottom
  
  ;First generate the whole world in a temperate Biome
  For x = 0 To *World\Size
    For y = 0 To *World\Size
      PlaceBiomeTile(x, y, *World, #BIOME_TEMPRATE, GeoMap())
    Next y
    
    ;Display progress
    If x & 1
      LoadingScreen("Generating Worldmap", "Generating terrain... " + Str( (100.0/*World\Size) * x) + "%")
    EndIf
  Next x
  
  
  LoadingScreen("Generating Worldmap", "Placing Biomes...")
  
  ;Generate Biomes
  GenerateRandomBiome(*World, 30, #BIOME_COLD, BiomeList(), GeoMap())
  GenerateRandomBiome(*World, 30, #BIOME_DESERT, BiomeList(), GeoMap())
  GenerateRandomBiome(*World, 30, #BIOME_DOOM, BiomeList(), GeoMap())
  
  
  LoadingScreen("Generating Worldmap", "Filling the world with objects...")
  
  ;Spice up with some random features
  For i = 0 To (*World\Size * *World\Size)/8
    PlaceRandomTerrainFeature(Random(*World\Size), Random(*World\Size), *World)
  Next
  
  ;Place some dungeons (about 1 every 800 tiles)
  For i = 0 To (*World\Size * *World\Size) / 800
    Protected DungeonTile.w
    Protected *NewLevel.World
    
    Repeat
      x = #MATRIX_SIZE + Random(*World\Size-#MATRIX_SIZE*2)
      y = #MATRIX_SIZE + Random(*World\Size-#MATRIX_SIZE*2)
      TileID = GetTileBackground(x, y, *World)
    Until fields(TileID)\block_walk = #False And fields(TileID)\IsForeground = #False
    
    ;Randomize dungeon type
    DungeonTile = #FIELD_NIGHTMARE_CRYPT_ENTRANCE + Random(4)
    DungeonID = GenerateRandomDungeon(DungeonTile)
 
    SetTile(x, y, *World, TileID, DungeonTile)
  Next
  
  ;Place some towns (about 1 every 2000 tiles) and only on temprate biomes
  For i = 0 To (*World\Size * *World\Size) / 2000
    Repeat
      x = #MATRIX_SIZE + Random(*World\Size-#MATRIX_SIZE*2)
      y = #MATRIX_SIZE + Random(*World\Size-#MATRIX_SIZE*2)
      TileID = GetTileBackground(x, y, *World)
    Until fields(TileID)\block_walk = #False And fields(TileID)\IsForeground = #False And GeoMap(x, y)\Biome = #BIOME_TEMPRATE
    
    DungeonID = GenerateRandomDungeon(#FIELD_TOWN_ENTRANCE)
    SetTile(x, y, *World, GetTile(x,y,*World)\Background, #FIELD_TOWN_ENTRANCE, DungeonID)
  Next
  
  
  ;Fill it up with some monsters (1 every 100 tiles)
  For i = 0 To (*World\Size * *World\Size) / 100
    SpawnRandomWorldmapMonster(*World)
  Next
  
 ;Move players to a safe location
  Repeat
    x = #MATRIX_SIZE + Random(*World\Size-#MATRIX_SIZE*2)
    y = #MATRIX_SIZE + Random(*World\Size-#MATRIX_SIZE*2)
  Until Not GetTile(x, y, *World)\Foreground And GeoMap(x,y)\Biome = #BIOME_TEMPRATE
  
  *World\Entrance\x = x
  *World\Entrance\y = y
  *World\Exit\x = x
  *World\Exit\y = y
  
  ForEach PlayerList()
    PlayerList()\character_x = x
    PlayerList()\character_y = y
    PlayerList()\Level = *World\LevelID
    PlayerList()\Dungeon = *World\DungeonID
  Next
  
  ProcedureReturn *World
EndProcedure

; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 441
; FirstLine = 414
; Folding = --
; EnableXP
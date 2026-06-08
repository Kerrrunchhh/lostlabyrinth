;
; ------------------------------------------------------------
;
;   archpielgo.pbi
;   Archpielgo level generation algorithm.
;
; ------------------------------------------------------------
;
Macro CheckMimic(hash)
  If Not FindMapElement(Game\ExtinctMonsters(), hash) And
     *newLevel\DungeonLevel >= Monster(GetMonsterIDByName(hash))\minlevel
    AddElement(AllowedMimics())
    AllowedMimics() = GetMonsterIDByName(hash)
  EndIf
EndMacro

#CELL_SIZE = 8
Procedure GenerateArchpielgo( *newLevel.World )
  Protected i.l, j.l, x.w, y.w, counter.w
  Protected Width.w, Height.w, TileID.w
  
  With *newLevel
    \WallType = #FIELD_WATER
    \FloorType = #FIELD_GRASS
    \Music = #MUSIC_ANCIENT
    \Outdoor = #True
    
    ;fill everything with water
    For i = 0 To ArraySize(\Tiles())
      \Tiles(i)\Background = #FIELD_WATER
    Next
    
    Protected islands.w = 0
    Protected GridSize.w = (*newLevel\Size / #CELL_SIZE) 
    ;PrintN("archipelago grid: "+Str(GridSize)+"x"+Str(GridSize))
    Protected island_ratio.l = 60 + Random(20) ;60-80% 70% avg.
    Dim island_array.b(GridSize*GridSize-1)
    For i = 1 To (GridSize*GridSize*(100-island_ratio)) / 100
      island_array(i) = #True ;mark non-islands
    Next i
    RandomizeArray(island_array())
    
    NewList AllowedMimics.w()
    
    CheckMimic("monsters/mimic/")
    CheckMimic("monsters/mimic_blue/")
    CheckMimic("monsters/mimic_green/")
    
    ;Place islands
    For i = 0 To GridSize -1
      For j = 0 To GridSize -1
        Protected xOffset.w, yOffset.w, xPos.w, yPos.w
        Protected *Tile.laby_tile
        
        If island_array(i+j*GridSize)
          Continue
        EndIf
        
        islands+1
        
        ;Randomize width and height (minimum 3x3)
        Width = 3 + Random(#CELL_SIZE-5)
        Height = 3 + Random(#CELL_SIZE-5)
        xPos = 1 + Random(#CELL_SIZE-Width-2)
        yPos = 1 + Random(#CELL_SIZE-Height-2)
        
        ;Fill room with grass tiles
        For xOffset = 0 To Width
          For yOffset = 0 To Height
            
            ;Determine edges
            If xOffset = 0 And yOffset = 0
              TileID = #FIELD_ISLAND1
            ElseIf xOffset = Width And yOffset = 0
              TileID = #FIELD_ISLAND2
            ElseIf xOffset = 0 And yOffset = Height
              TileID = #FIELD_ISLAND3
            ElseIf xOffset = Width And yOffset = Height
              TileID = #FIELD_ISLAND4
            Else
              TileID = #FIELD_GRASS
            EndIf
            
            GetTile(#CELL_SIZE*i + xOffset + xPos, #CELL_SIZE*j + yOffset + yPos, *newLevel)\Background = TileID
          Next yOffset
        Next xOffset
        
        ;Populate island with interesting stuff (0-4 items per island)
        For counter = 1 To Random(4)
          xOffset = xPos + Random(Width)
          yOffset = yPos + Random(Height)
          
          *Tile = GetTile(#CELL_SIZE*i + xOffset, #CELL_SIZE*j + yOffset, *newLevel)
          
          ;Randomize feature
          Select Random(11)
              
            ;Random chest
            Case 0
              Select Random(99)
                  
                Case 0 To 39
                  *Tile\Foreground = #FIELD_CHEST
                  *Tile\stat1 = GenerateMundaneTreasure(\DungeonLevel)
                  
                Case 40 To 69
                  *Tile\Foreground = #FIELD_BLUECHEST1
                  *Tile\stat1 = GenerateUncommonTreasure(\DungeonLevel)
                  
                Case 70 To 84
                  *Tile\Foreground = #FIELD_BLUECHEST2
                  *Tile\stat1 = GenerateUncommonTreasure(\DungeonLevel)
                  
                Case 85 To 94
                  *Tile\Foreground = #FIELD_GREENCHEST1
                  *Tile\stat1 = GenerateMagicTreasure(\DungeonLevel)
                  
                Case 95 To 99
                  *Tile\Foreground = #FIELD_GREENCHEST2
                  *Tile\stat1 = GenerateMagicTreasure(\DungeonLevel)
                  
              EndSelect      
              
            ;Rock pile
            Case 1
              *Tile\Foreground = #FIELD_ROCK_PILE
              
            ;Unmarked grave
            Case 2
              *Tile\Foreground = #FIELD_UNMARKED_GRAVE
              If Random(99) < 50
                *Tile\stat2 = GenerateMagicTreasure(\DungeonLevel)
                If Random(99) < 20
                  *Tile\stat1 = #FIELD_GREENCHEST2
                Else
                  *Tile\stat1 = #FIELD_GREENCHEST1
                EndIf
              Else
                If Random(99) < 50
                  *Tile\stat1 = #FIELD_CHEST
                  *Tile\stat2 = GenerateMundaneTreasure(\DungeonLevel)
                Else
                  *Tile\stat1 = #FIELD_GOLD
                  *Tile\stat2 = 0
                EndIf
              EndIf
        
              
            ;Skeleton
            Case 3 To 4
              *Tile\Foreground = RandomBones()
              If Random(99) < 25
                *Tile\stat1 = GenerateRandomMonster(\DungeonLevel, #RANDOM_BONE_LURKER_MONSTER)
              EndIf
              
            ;Bush
            Case 5 To 7
              *Tile\Foreground = #FIELD_PLANT
              
            ;Campfire
            Case 8
              *Tile\Foreground = #FIELD_CAMPFIRE
              
            ;Gold
            Case 9 
              *Tile\Foreground = #FIELD_GOLD
              
            ;Hut
            Case 10
              *Tile\Foreground = #FIELD_HUT
              
            ;Mimic!
            Case 11
              If ListSize(AllowedMimics())
                SelectElement(AllowedMimics(),Random(ListSize(AllowedMimics())-1))
                *Tile\Foreground = AllowedMimics()
              EndIf
          EndSelect

        Next counter
    
      Next j
    Next i
    
    ;PrintN("archipelago islands: "+Str(islands))
    
    ;Place underwater stuff
    For i = 1 To \DungeonLevel
      counter = 0
      
      Repeat
        x = Random(\Size-3) + 2
        y = Random(\Size-3) + 2
        counter = counter + 1
      Until (GetTile(x, y, *newLevel)\Background = #FIELD_WATER And Not GetTile(x, y, *newLevel)\Foreground) Or counter > 500
      
      If counter <= 500
        Select (Random(4))
            
          Case 0
            If Random(100) < 80
              SetTile(x,y,*newLevel, #FIELD_WATER_CHEST, 0, GenerateMundaneTreasure(*newLevel\DungeonLevel))
            Else
              SetTile(x,y,*newLevel, #FIELD_WATER_GREEN_CHEST, 0, GenerateMagicTreasure(*newLevel\DungeonLevel))
            EndIf
            
          Case 1 To 2
            SetTile(x, y, *newLevel, 0,  #FIELD_WATER_SKELETON)
            ;SetTile(x.w, y.w, *Level.World, Background.a, Foreground.a = 0, attribute1.w = 0, attribute2.w = 0)
          Case 3 To 4
            SetTile(x, y, *newLevel, #FIELD_WATER_GOLD)
            
        EndSelect
        
      EndIf
    Next
    
    ;5/6 of archipelago are water monsters
    For i = 0 To \Size*\Size / 12 
      If Random(5)
        ;make 10 % of water monsters non-lurkers 
        SpawnRandomMonster( *newLevel, GenerateRandomMonster(*newLevel\DungeonLevel, #RANDOM_WATER_MONSTER),#True, Random(9) )
      Else
        SpawnRandomMonster( *newLevel, GenerateRandomMonster( *newLevel\DungeonLevel, #RANDOM_LAND_MONSTER ) )
      EndIf
    Next    
    
    ;PrintN("archipelago Entry: ")
    ;Place entrance on an island
    counter = 0
    Repeat
      \Entrance\x = 1 + Random(\Size-2)
      \Entrance\y = 1 + Random(\Size-2)
      counter + 1
      If counter > 500 ;failsave abort: place entrance anywhere
        Break
      EndIf
    Until GetTile(\Entrance\x, \Entrance\y, *newLevel)\Background = #FIELD_GRASS And
          (Not GetTile(\Entrance\x, \Entrance\y, *newLevel)\Foreground)
    
    ;PrintN("archipelago Exit: ")
    ;Place exit on a random island that is far away enough
    counter = 0
    Repeat
      \Exit\x = 1 + Random(\Size-2)
      \Exit\y = 1 + Random(\Size-2)
      counter + 1
      If counter > 500 ;failsave abort: place exit in a random corner
        Select Random(3)
          Case 0: 
            \Exit\x = \Size
            \Exit\y = \Size
          Case 1: 
            \Exit\x = \Size
            \Exit\y = 1
          Case 2: 
            \Exit\x = 1
           \Exit\y = \Size
          Case 3
            \Exit\x = 1
            \Exit\y = 1
        EndSelect
        Break
      EndIf
    Until GetTile(\Exit\x, \Exit\y, *newLevel)\Background = #FIELD_GRASS  And
          (Not GetTile(\Exit\x, \Exit\y, *newLevel)\Foreground) And
          Abs(\Exit\x - \Entrance\x) + Abs(\Entrance\y - \Exit\y) > \Size / 2
    
  EndWith
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 48
; FirstLine = 6
; Folding = -
; EnableXP
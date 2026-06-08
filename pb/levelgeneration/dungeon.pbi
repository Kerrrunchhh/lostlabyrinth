

; ------------------------------------------------------------------------------------------------------------------
Procedure GenerateGridDungeon(*newLevel.World)
  Protected NrOfRooms.w, i.w, x.w, y.w, Width.w, Height.w, j.w, k.w
  Protected GridSize.w = (*newLevel\Size / #CELL_SIZE) - 1
  
  ;Divide map into 8x8 cells
  Protected Dim RoomSize.Position(GridSize, GridSize)
  Protected Dim CellUsed.a(GridSize, GridSize)
  
  *NewLevel\FloorType = #FIELD_FLOOR1
  *newLevel\WallType = #FIELD_WALL2
  
  ;Fill dungeon with walls
  For i = 0 To (*newLevel\Size+1) * (*newLevel\Size+1)
    *newLevel\Tiles(i)\Background = *newLevel\WallType
    *newLevel\Automap(i) = #True
  Next i
  
  ;Part 1: Build some corridors  
  Protected ExploreNode.Position
  Protected NewList OpenCells.Position()
  Protected Dim ClosedCells.b(GridSize, GridSize)

  AddElement(OpenCells())
  OpenCells()\x = Random(GridSize)
  OpenCells()\y = Random(GridSize)
  
  Repeat
    ;Select random node
    SelectElement( OpenCells(), Random(ListSize(OpenCells()) - 1) )
    x = OpenCells()\x
    y = OpenCells()\y
    DeleteElement(OpenCells())
    
    ;Explore surrounding nodes
    i = Random(3) + 1
    k = 0
    For k = 1 To 4
      
      i+1
      If i > 4
        i = 1
      EndIf
      
      ExploreNode\x = x + neighbour(i)\x
      ExploreNode\y = y + neighbour(i)\y
      If ExploreNode\x >= 0 And ExploreNode\x <= GridSize And ExploreNode\y >= 0 And ExploreNode\y <= GridSize
        If ClosedCells(ExploreNode\x, ExploreNode\y) < 2
          AddElement(OpenCells())
          OpenCells()\x = ExploreNode\x
          OpenCells()\y = ExploreNode\y
          
          ;Place corridor
          For j = 0 To #CELL_SIZE
            SetTile(x*#CELL_SIZE + neighbour(i)\x*j + #CELL_SIZE/2-2, y*#CELL_SIZE + neighbour(i)\y*j + #CELL_SIZE/2-2, *newLevel, *newLevel\FloorType)
          Next j
          
          ClosedCells(ExploreNode\x, ExploreNode\y) + 1
          ClosedCells(x, y) + 1
          
          If ClosedCells(x, y) > 2 Or Random(100) > 50
            Break
          EndIf
        EndIf
      EndIf
    Next k
    
  Until Not ListSize(OpenCells())

  ;Part 2: Place Rooms
  LOG_VERBOSE("floortype: " + Str(*newLevel\FloorType))
  For x = 0 To GridSize
    For y = 0 To GridSize
      If ClosedCells(x, y)                                    ;is there a corridor here?
        If Random(100) > 30 Or ClosedCells(x, y) = 1          ;70% are rooms
          ;Randomize width and height (minimum 2x2)
          Width = 2 + Random(#CELL_SIZE-4)
          Height = 2 + Random(#CELL_SIZE-4)   
          
          ;Fill room with floor tiles
          For j = 0 To Width
            For k = 0 To Height
              GetTile(#CELL_SIZE*x + j, #CELL_SIZE*y + k, *newLevel)\Background = *newLevel\FloorType
            Next k
          Next j    
        EndIf
      EndIf      
    Next y
  Next x
  
  ;Set entrance
  Repeat
    x = Random(*newLevel\Size)
    y = Random(*newLevel\Size)
  Until TileIsEmpty(x, y, *newLevel)
  *newLevel\Entrance\x = x
  *newLevel\Entrance\y = y
  
  ;Set exit far away from entrance
  Repeat
    x = Random(*newLevel\Size)
    y = Random(*newLevel\Size)
  Until TileIsEmpty(x, y, *newLevel)
  *newLevel\Exit\x = x
  *newLevel\Exit\y = y
  
  ;Spawn some random monsters
  For i = 0 To 50
    SpawnRandomMonster(*newLevel, GenerateRandomMonster(*newLevel\DungeonLevel, #RANDOM_LAND_MONSTER))
  Next i
  
EndProcedure
; IDE Options = PureBasic 5.00 Beta 8 (Windows - x64)
; CursorPosition = 72
; FirstLine = 52
; Folding = -
; EnableXP

Global NewMap OpenNodes.Position()      ;Valid for digging
Global NewMap ClosedNodes.Position()    ;Locked nodes, cannot be explored or digged
Global Dim DistanceMatrix.w(1, 1)       ;To calculate where the exit should be placed

; ------------------------------------------------------------------------------------------------------------------
Macro MapHasKey( MAPLIST, XVAL, YVAL )
  FindMapElement( MAPLIST, Str(XVAL) + " " + Str(YVAL) )
EndMacro

; ------------------------------------------------------------------------------------------------------------------
Procedure AddToClosed( x.w, y.w )
  ;Key
  Protected Key$ = Str(x) + " " + Str(y) 
  
  ;Add to closed
  ClosedNodes(Key$)\x = x
  ClosedNodes(Key$)\y = y
  
  ;Remove from open
  DeleteMapElement(OpenNodes(), Key$)
  
EndProcedure

; ------------------------------------------------------------------------------------------------------------------

Procedure AddToOpen( x.w, y.w )
  ;Key
  Protected Key$ = Str(x) + " " + Str(y) 
  
  ;Add to the open list
  AddMapElement( OpenNodes(), Key$ )
  OpenNodes()\x = x
  OpenNodes()\y = y
  
EndProcedure

; ------------------------------------------------------------------------------------------------------------------

Procedure ExploreNode( *Parent.Position, OffsetX.w, OffsetY.w, *Level.World, List ValidList.Position() )
  Protected x.w, y.w, i.w
  x = *Parent\x + OffsetX
  y = *Parent\y + OffsetY
  
  ;Is it already closed? Then we have nothing to do
  If Not ValidLevelBounds(x, y, *Level) Or MapHasKey(ClosedNodes(), x, y) Or GetTile(x, y, *Level)\Background = *Level\FloorType
    ProcedureReturn #False
  EndIf
  
  ;If it already has been visited by another node, then we close it now
  If MapHasKey(OpenNodes(), x, y)
    AddToClosed(x, y)
    ProcedureReturn #False
  EndIf
  
  ;An unvisited new node!
  AddToOpen(x, y)
  
  ;Valid candidate for further digging
  AddElement( ValidList() )
  ValidList()\x = x
  ValidList()\y = y
  
  ProcedureReturn #True
EndProcedure


; ------------------------------------------------------------------------------------------------------------------
Procedure DigTile( *Node.Position, *Level.World, AllowIslands.b = #False, NewCorridor.b = #False )
  Protected NewList ValidDirections.Position()
  Protected i.w, Direction.b
  Protected x.w, y.w
  
  ;Whatever happens, do not visit this tile again
  AddToClosed(*Node\x, *Node\y)
  
  ;We came from right
  If GetTileBackground(*Node\x+1, *Node\y, *Level) = *Level\FloorType
    If GetTileBackground(*Node\x-1, *Node\y+1, *Level) = *Level\FloorType Or GetTileBackground(*Node\x-1, *Node\y-1, *Level) = *Level\FloorType
      ProcedureReturn
    EndIf
    Direction = #MOVE_LEFT
    
    ;We came from left
  ElseIf GetTileBackground(*Node\x-1, *Node\y, *Level) = *Level\FloorType
    If GetTileBackground(*Node\x+1, *Node\y+1, *Level) = *Level\FloorType Or GetTileBackground(*Node\x+1, *Node\y-1, *Level) = *Level\FloorType
      ProcedureReturn
    EndIf
    Direction = #MOVE_RIGHT
    
    ;We came from up
  ElseIf GetTileBackground(*Node\x, *Node\y-1, *Level) = *Level\FloorType
    If GetTileBackground(*Node\x+1, *Node\y+1, *Level) = *Level\FloorType Or GetTileBackground(*Node\x-1, *Node\y+1, *Level) = *Level\FloorType
      ProcedureReturn
    EndIf
    Direction = #MOVE_DOWN
    
    ;We came from down
  ElseIf GetTileBackground(*Node\x, *Node\y+1, *Level) = *Level\FloorType
    If GetTileBackground(*Node\x+1, *Node\y-1, *Level) = *Level\FloorType Or GetTileBackground(*Node\x-1, *Node\y-1, *Level) = *Level\FloorType
      ProcedureReturn
    EndIf
    Direction = #MOVE_UP
    
    ;Disconnected island! Dont dig
  ElseIf Not AllowIslands
    ProcedureReturn
  EndIf

  ;Update distance to this tile to the entrance tile
  For i = 1 To 4
    x = *Node\x+neighbour(i)\x
    y = *Node\y+neighbour(i)\y
    If GetTileBackground(x, y, *Level) = *Level\FloorType
      If DistanceMatrix(x, y) + 1 > DistanceMatrix(*Node\x, *Node\y)
        DistanceMatrix(*Node\x, *Node\y) = DistanceMatrix(x, y) + 1
      EndIf
    EndIf      
  Next
  
  
  ;All is good. Dig this tile away and close it
;  If Not NewCorridor Or ValidLevelBounds(*Node\x + neighbour(Direction)\x, *Node\y + neighbour(Direction)\y, *Level)
    SetTile(*Node\x, *Node\y, *Level, *Level\FloorType)
;  EndIf
  

  ;Explore surrounding nodes
  For i = 1 To 4
    ExploreNode(*Node, neighbour(i)\x, neighbour(i)\y, *Level, ValidDirections())
  Next  

  ;Continue in same direction? (60% chance)
  If Random(100) > 40 And ValidLevelBounds(*Node\x + neighbour(Direction)\x, *Node\y + neighbour(Direction)\y, *Level) And Not MapHasKey(ClosedNodes(), *Node\x + neighbour(Direction)\x, *Node\y + neighbour(Direction)\y)
    Protected NextNode.Position
    NextNode\x = *Node\x + neighbour(Direction)\x
    NextNode\y = *Node\y + neighbour(Direction)\y
    DigTile( NextNode, *Level )

  ;Dig in a random new direction
  ElseIf ListSize(ValidDirections()) > 0
    SelectElement(ValidDirections(), Random( ListSize(ValidDirections())-1 ))
    DigTile( ValidDirections(), *Level )
  EndIf
    
EndProcedure

; ------------------------------------------------------------------------------------------------------------------
;Generates the entire Labyrinth level using the FMA algorithm
Procedure GenerateMaze( *Level.World)
  Protected StartNode.Position
  Protected x.w, y.w
  Protected i.l, j.l
  Protected SpecialLevel
  
  PrintN("Generating new maze algorithm")
  
  ;Recreate the distance matrix
  Global Dim DistanceMatrix.w(*Level\Size, *Level\Size)
  
  ;fill the labyrinth with only walls
  For i = 0 To ArraySize(*Level\Tiles())
    *Level\Tiles(i)\Background = *Level\WallType
  Next i
  
  ;Start with the first tile
  StartNode\x = *Level\Entrance\x
  StartNode\y = *Level\Entrance\y  
  AddToOpen(*Level\Entrance\x, *Level\Entrance\y)
  DigTile( OpenNodes(), *Level, #True, #True ) 
  
  ;While there are open nodes to dig, keep working!
  While MapSize( OpenNodes() )
    ResetMap( OpenNodes() )
    j = Random(MapSize(OpenNodes())-1)
    For i = 0 To j
      NextMapElement( OpenNodes() )
    Next
    
    DigTile( OpenNodes(), *Level, #False, #True ) 
  Wend
  
  ;Place special features
  For x = 0 To *Level\Size
    For y = 0 To *Level\Size
      
      If GetTile(x, y, *Level)\Foreground Or GetTile(x, y, *Level)\Background <> *Level\FloorType
        Continue
      EndIf
      
      ;Place doors
      If Random(100) <= 10 And x <> 0 And y <> 0 And x <> *Level\Size And y <> *Level\Size And *Level\LevelType <> #LEVELTYPE_SWAMP
        For i = 1 To 4
          Protected xPos.w = x + neighbour(i)\x
          Protected yPos.w = y + neighbour(i)\y
          
          ;Cant lead back to ourselves!
          If xPos+neighbour(i)\x = x And yPos+neighbour(i)\y = y
            Continue
          EndIf          
          
          PlaceDoor(xPos, yPos, *Level)          
        Next i
      EndIf
      
      ;Place various stash at corridor endings
      If Random(1) And IsBlindCorridor(x, y, *Level)
        PlaceCorridorEndFeature(x, y, *Level)
      EndIf
    Next y
  Next x
  
  ;Determine the Special Level for next level
  If *Level\DungeonLevel > 10 And Random(100) < 20
    SpecialLevel = 1 + Random(#NR_OF_LEVELTYPES-2)
  Else
    SpecialLevel = #LEVELTYPE_LABYRINTH
  EndIf
  
  ;Place exit
  Protected BestNode.Position
  CopyStructure( @StartNode, @BestNode, Position)
  For x = 1 To *Level\Size - 1
    For y = 1 To *Level\Size - 1
      If TileIsEmpty(x, y, *Level) And DistanceMatrix(BestNode\x, BestNode\y) < DistanceMatrix(x, y)
        BestNode\x = x
        BestNode\y = y
      EndIf
    Next
  Next
  *Level\Exit\x = BestNode\x
  *Level\Exit\y = BestNode\y
  
  
  ;mark the main corridor for special usage
  NewList PathList.Position()
  AStar(*Level\Entrance\x, *Level\Entrance\y, *Level\Exit\x, *Level\Exit\y, *Level, PathList())
  ForEach PathList()
    GetTile(PathList()\x, PathList()\y, *Level)\stat2 = 1
  Next
  
  ;Free memory
  ClearMap( OpenNodes() )
  ClearMap( ClosedNodes() )
  FreeArray( DistanceMatrix() )
EndProcedure
; IDE Options = PureBasic 5.00 Beta 8 (Windows - x64)
; CursorPosition = 155
; FirstLine = 153
; Folding = --
; EnableXP
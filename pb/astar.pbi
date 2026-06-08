;A* Pathfinding

; --------------------------------------------------------------------------------------

Procedure TileIsRoutable(x.w, y.w, *Level.World, *Player.character_data)
  Protected *Tile.laby_tile
  Protected MatrixX.w, MatrixY.w
  
  ;Outside the level?
  If Not ValidLevelBounds(x, y, *Level)
    ProcedureReturn #False
  EndIf
  
  ;Cannot pathfind into non-visible tiles
  MatrixX = #HALF_MATRIX_SIZE + x - *Player\character_x
  MatrixY = #HALF_MATRIX_SIZE + y - *Player\character_y
  If MatrixX < 0 Or MatrixY < 0 Or MatrixX > #MATRIX_SIZE Or MatrixY > #MATRIX_SIZE Or Not matrix(MatrixX, MatrixY)
    ProcedureReturn #False
  EndIf

  ;Get tile pointer
  *Tile = GetTile(x, y, *Level)
  
  ;Door?
  If *Tile\Foreground = #FIELD_DOOR2
    If PlayerHasEnchantment(*Player, #SPELL_DOOR_SMASH) Or *Player\SkillsKnown[#SKILL_SCHLOESSER_OEFFNEN]
      ProcedureReturn #True
    EndIf 
    ProcedureReturn #False
  EndIf
  
  ;Blocked?
  If ( TileIsImpassable(x, y, *Level) Or *Tile\Foreground = #FIELD_ILLU_WALL_UNDETECTED ) And
     Not ( PlayerHasEnchantment(*Player, #SPELL_WALL_WALK) Or  PlayerHasEnchantment(*Player, #SPELL_ETHERALNESS) )
    ProcedureReturn #False
  EndIf
  
  ;Summoned creatures cannot walk through red runes
  If *Player\creature_typ <> 0 And *Player\creature_typ <> #CREATURE_COMPANION And *Tile\Foreground = #FIELD_RUNE3
    ProcedureReturn #False
  EndIf
  
  ;All clear!
  ProcedureReturn #True
  
EndProcedure

; --------------------------------------------------------------------------------------


Procedure AStar(StartX.w, StartY.w, TargetX.w, TargetY.w, *Level.World, List PathList.Position(), *Player.character_data = #Null)
  Protected i.w, x.w, y.w
  NewList OpenList.NodeStructure()
  NewMap ClosedList.NodeStructure()
  NewMap DetectedNodes.b()
  
  ;Clear the path
  ClearList(PathList())
  
  ;Are we already at the goal?
  If StartX = TargetX And StartY = TargetY
    ProcedureReturn #True
  EndIf
  
  ;Dont waste resources trying to find an impossible path
  If (*Player And Not TileIsRoutable(TargetX, TargetY, *Level, *Player)) Or TileIsImpassable(TargetX, TargetY, *Level)
    ProcedureReturn #False
  EndIf
  
  ;Add first element to the open list
  AddElement( OpenList() )
  OpenList()\x = StartX
  OpenList()\y = StartY
  OpenList()\cost = 0
  OpenList()\parent_x = StartX
  OpenList()\parent_y = StartY
  
  While ListSize( openlist() )
    Protected NodeX.w
    Protected NodeY.w
    Protected Cost.w
    Protected Key$
    
    ;Get next node
    FirstElement(OpenList())
    NodeX = OpenList()\x
    NodeY = OpenList()\y
    Cost = OpenList()\cost
    Key$ = Str(NodeX) + "," + Str(NodeY)
    
    ;move node to closedlist, but only if this one is cheaper than any existing one
    If Not FindMapElement(ClosedList(), Key$) Or ClosedList()\cost > OpenList()\cost
      AddMapElement(ClosedList(), Key$)
      CopyStructure(OpenList(), ClosedList(), NodeStructure)
    EndIf

    ;Remove this node from open list
    DeleteElement(OpenList())
    
    ; We found the destination?
    If TargetX = NodeX And TargetY = NodeY
      ;AddElement(PathList())
      ;PathList()\x = NodeX
      ;PathList()\y = NodeY
      
      ;Build the path list through backtracking
      While (ClosedList()\x <> StartX Or ClosedList()\y <> StartY)
        ResetList(PathList())
        AddElement(PathList())
        PathList()\x = ClosedList()\x
        PathList()\y = ClosedList()\y
        
        ;Get parent of this node
        FindMapElement(ClosedList(), Str(ClosedList()\parent_x) + "," + Str(ClosedList()\parent_y))
      Wend
            
      ProcedureReturn #True
    EndIf
    
    ;Explore surrounding nodes
    For i = 1 To 4
      x = NodeX + neighbour(i)\x
      y = NodeY + neighbour(i)\y
      Key$ = Str(x)+","+Str(y)
      
      ;Skip closed nodes
      If FindMapElement(ClosedList(), Key$) Or FindMapElement(DetectedNodes(), Key$)
        Continue
      EndIf
      
      ;Dont visit this node again
      DetectedNodes(Str(x)+","+Str(y)) = #True
      
      ;Outside the level?
      If Not ValidLevelBounds(x, y, *Level)
        Continue
      EndIf

      ;Can we walk on this tile?
      If ( *Player And TileIsRoutable(x, y, *Level, *Player) ) Or ( Not *Player And Not TileIsImpassable(x, y, *Level) )
        AddElement( OpenList() )
        With OpenList()
          \x = x
          \y = y
          \cost = Cost + 10 * (iAbs(NodeX-x) + iAbs(NodeY-y)) ;manhattan distance always generates square corners in paths, for diagonal movement use euclidian distance instead (sqrt - slower)
          \parent_x = NodeX
          \parent_y = NodeY
        EndWith
      EndIf
      
    Next i

    ;Sort according to cost
    SortStructuredList(openlist(), #PB_Sort_Ascending, OffsetOf(NodeStructure\cost), #PB_Word)
  Wend
  
  LOG_DEBUG("Failed path from " + Str(StartX) + ", " + Str(StartY) + " to " + Str(TargetX) + ", " + Str(TargetY))
  
  ; No route To target
  ProcedureReturn #False
EndProcedure


; IDE Options = PureBasic 5.20 LTS (Windows - x64)
; CursorPosition = 153
; FirstLine = 101
; Folding = -
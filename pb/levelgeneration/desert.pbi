;
; ------------------------------------------------------------
;
;   desert.pbi
;   Desert level generation algorithm.
;
; ------------------------------------------------------------
;

Procedure GenerateDesert( *newLevel.World )
  Protected i.w, j.w, x.w, y.w
  
  With *newLevel
    
    ;Default values for deserts
    \WallType = #FIELD_SAND_HILL
    \FloorType = #FIELD_SAND1
    \Music = #MUSIC_ANGLOZULU
    \Outdoor = #True
    
    ;Fill whole level with sand
    For i = 0 To \Size
      For j = 0 To \Size
        SetTile(i, j, *newLevel,\FloorType)
      Next
    Next
    
    ;Place some palms
    For i = 0 To \Size / 3
      Repeat
        x = 2 + Random(\Size-4)
        y = 2 + Random(\Size-4)
      Until TileIsEmpty(x, y, *newLevel) And TileIsEmpty(x+1, y, *newLevel) And TileIsEmpty(x, y+1, *newLevel) And TileIsEmpty(x+1, y+1, *newLevel)
      
      SetTile(x, y,*newLevel, \FloorType, #FIELD_PALMTREE1)
      SetTile(x+1, y,*newLevel, \FloorType, #FIELD_PALMTREE2)
      SetTile(x, y+1,*newLevel, \FloorType, #FIELD_PALMTREE3)
      SetTile(x+1,y+1,*newLevel, \FloorType, #FIELD_PALMTREE4)
      
    Next
    
    ;Fill it with special features
    For i = 0 To \Size
      For j = 0 To \Size
        If TileIsEmpty(i, j, *newLevel)
          Select Random(13)
            Case 0 To 2 
              SetTile(i,j,*newLevel, #FIELD_SAND1)
            Case 3 To 5
              SetTile(i,j,*newLevel, #FIELD_SAND2)
            Case 6 To 8 
              SetTile(i,j,*newLevel, #FIELD_SAND3)
            Case 9 To 11
              SetTile(i,j,*newLevel, #FIELD_SAND4)
            Case 12: SetTile(i,j,*newLevel, \FloorType, #FIELD_KAKTUS1)
            Case 13: SetTile(i,j,*newLevel, \FloorType, #FIELD_KAKTUS2)
          EndSelect
        EndIf
      Next
    Next
    
    ;Place Skeletons
    For i = 0 To \DungeonLevel
      Protected undead.w
      
      Repeat
        x = Random(\Size)
        y = Random(\Size)
      Until TileIsEmpty(x, y, *newLevel)
      
        
      ;25% of all skeletons and bones are really bone lurkers
      undead = #False
      If Random(99) >= 75
        undead = GenerateRandomMonster(\DungeonLevel, #RANDOM_BONE_LURKER_MONSTER)
      EndIf
      
      ;Randomize the bones
      SetTile(x,y,*newLevel,\FloorType, RandomBones(), undead)
      
    Next i
    
    ; A Monster on every 12 Fields
    For i = 0 To \Size*\Size / 12
      SpawnRandomMonster( *newLevel, GenerateSpecialMonster(*newLevel\DungeonLevel, #LEVELTYPE_DESERT) )
    Next
    
    ;Place Entry
    Select Random(3)
      Case 0: 
        \Entrance\x = \Size
        \Entrance\y = \Size
      Case 1: 
        \Entrance\x = \Size
        \Entrance\y = 1
      Case 2: 
        \Entrance\x = 1
        \Entrance\y = \Size
      Case 3
        \Entrance\x = 1
        \Entrance\y = 1
    EndSelect
    
    ;Place Exit
    Repeat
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
    Until \Entrance\x <> \Exit\x Or \Entrance\y <> \Exit\y
    
    
    NewList PathList.Position()
    If Not AStar(\Entrance\x, \Entrance\y, \Exit\x, \Exit\y, *newLevel, PathList())
      LOG_WARNING("The desert level has blocked exit, so the entire level is being generated again")
      GenerateDesert(*newLevel)
    EndIf
    
  EndWith
  
EndProcedure

; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 63
; FirstLine = 47
; Folding = -
; EnableXP
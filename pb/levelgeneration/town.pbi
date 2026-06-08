

;visual stuff:
;cementary
;barrels
;trees
;farmfields
;market place (fountain, small traders)
;park (pond, flowers, small trees)
;roads


; ---------------------------------------------------------------------------------------
Procedure PlaceCementary(xPos.w, yPos.w, *Town.World)
  Protected x.w, y.w
  
  ;Place bushes around graveyard
  For x = 0 To 9
    GetTile(xPos+x, yPos, *Town)\Foreground = #FIELD_TREE_SMALL
    GetTile(xPos+10, yPos+x, *Town)\Foreground = #FIELD_TREE_SMALL
    GetTile(xPos, yPos+x, *Town)\Foreground = #FIELD_TREE_SMALL
    GetTile(xPos+x, yPos+9, *Town)\Foreground = #FIELD_TREE_SMALL
  Next
  
  ;Place tombstones
  For x = 1 To 4
    For y = 1 To 3
      SetTile(xPos + x*2, yPos + y*2, *Town, *Town\FloorType, #FIELD_HEADSTONE)
    Next
  Next
  
  ;Place roads
  For x = 2 To 8
    GetTile(xPos+x, yPos+3, *Town)\Background = #FIELD_DARK_BEACH
    GetTile(xPos+x, yPos+5, *Town)\Background = #FIELD_DARK_BEACH
  Next  
  For y = 3 To 11
    GetTile(xPos+5, yPos+y, *Town)\Background = #FIELD_DARK_BEACH
  Next
  
  ;Entrance to graveyard
  SetTile(xPos+5, yPos+9, *Town, #FIELD_DARK_BEACH)

EndProcedure

; ---------------------------------------------------------------------------------------
Procedure PlaceHouse( xPos.i, yPos.i, Width.w, Height.w, *Town.World )
  Protected x.i, y.i
  
  ;Roof (always 2 top tiles)
  For x = xPos To xPos+Width
    SetTile(x, yPos, *Town, #FIELD_RED_ROOF_TOP)
    SetTile(x, yPos+1, *Town, #FIELD_RED_ROOF_BOTTOM)
  Next x
  
  ;Walls
  For x = xPos To xPos+Width
    For y = yPos+2 To yPos + Height + 1
      SetTile(x, y, *Town, #FIELD_STONE_WALL)
    Next y
  Next x

  
  ;Window and doors
  SetTile(xPos+Width/2, yPos+Height+1, *Town, #FIELD_FLOOR1, #FIELD_DOOR2)
  ;SetTile(xPos+Width/2 - 2, yPos+Height+2, *Town, #FIELD_STONE_WALL_WINDOW)
  ;SetTile(xPos+Width/2 + 2, yPos+Height+2, *Town, #FIELD_STONE_WALL_WINDOW)
  
  ;Road to the door
  y = yPos+Height+2
  x = xPos+Width/2
  Repeat
    SetTile(x, y, *Town, #FIELD_DARK_BEACH)
    y + 1
  Until GetTile(x, y, *Town)\Background = #FIELD_DARK_BEACH
  
EndProcedure

; ---------------------------------------------------------------------------------------
Procedure PlaceFarmField(xPos.w, yPos.w, *Town.World)
  Protected x.w, y.w
  
  For x = 1 To 9
    For y = 1 To 9
      GetTile(xPos+x, yPos+y, *Town)\Background = #FIELD_FARM_LAND
    Next y
  Next x

EndProcedure

; ---------------------------------------------------------------------------------------
;Towns are divided into 3x3 blocks. This procedure generates the contents of 1 block
Procedure PlaceTownBlock(x.w, y.w, *Town.World)
  
  Select Random(2)
      
    Case 0
      PlaceHouse(x, y+2, 4 + 2*Random(3), 2+Random(2), *Town)
      
    Case 1
      PlaceCementary(x, y, *Town)
      
    Case 2
      PlaceFarmField(x, y, *Town)
      
  EndSelect
    
EndProcedure

; ---------------------------------------------------------------------------------------
Procedure GenerateTown( *Town.World )
  Protected x.w, y.w, i.w
  Protected NewList TownBlocks.s()
  
  *Town\FloorType = #FIELD_LOW_GRASS
  
  ;Build town block list
  ForEach MapsLoaded()
    If MapsLoaded()\Type = #MAPTYPE_TOWN_BLOCK
      AddElement(TownBlocks())
      TownBlocks() = MapKey(MapsLoaded())
    EndIf
  Next
  
  ;Fill everything with the correct ground type
  For i = 0 To (*Town\Size+1) * (*Town\Size+1)
    *Town\Tiles(i)\Background = *Town\FloorType
  Next
  
  ;Place roads
  For x = 0 To *Town\Size
    SetTile(x, 14, *Town, #FIELD_DARK_BEACH)
    SetTile(x, 29, *Town, #FIELD_DARK_BEACH)
    SetTile(x, 43, *Town, #FIELD_DARK_BEACH)
  Next
  For y = 14 To 42
    SetTile(14, y, *Town, #FIELD_DARK_BEACH)
    SetTile(29, y, *Town, #FIELD_DARK_BEACH)
  Next
  
  ;The town is divided into 3x3 blocks
  For x = 0 To 2
    For y = 0 To 2
      
      SelectElement(TownBlocks(), Random(ListSize(TownBlocks())-1) )
      InsertMap(x*15, y*15, MapsLoaded(TownBlocks()), *Town)
      
    Next
  Next
  
  *Town\Entrance\x = 1
  *Town\Entrance\y = 10
  *Town\Outdoor = #True
  *Town\Music = #MUSIC_ANCIENT
  
EndProcedure

; IDE Options = PureBasic 4.60 (Windows - x64)
; CursorPosition = 145
; FirstLine = 95
; Folding = -
; EnableXP
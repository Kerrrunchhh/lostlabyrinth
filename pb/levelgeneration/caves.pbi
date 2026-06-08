; ------------------------------------------------------------------------------------------------------------------
Procedure GenerateCaves(*Level.World)
  Protected Steps.w = 0
  Protected NrOfSteps.w = *Level\Size * *Level\Size / 2
  Protected x.w, y.w, Direction.w, i.w
  
  *Level\FloorType = #FIELD_CAVE2_EMPTY
  *Level\WallType = #FIELD_CAVE2_WALL
  *Level\Outdoor = #True
  
  ;Fill everything with walls
  For i = 0 To ArraySize(*Level\Tiles())
    *Level\Tiles(i)\Background = *Level\WallType
  Next i
  
  ;Initialize entrance
  Direction = Random(3) + 1
  x = Random(*Level\Size)
  y = Random(*Level\Size)
  *Level\Entrance\x = x
  *Level\Entrance\y = y
  
  ;Generate dungeon!
  Repeat
    Protected *Tile.laby_tile = GetTile(x, y, *Level)
    
    ;Dig tile
    If *Tile\Background = *Level\WallType
      SetTile(x, y, *Level, *Level\FloorType)
      Steps + 1
    EndIf
    
    ;dig in same direction or until we hit the edge
    While x + neighbour(Direction)\x < 0 Or x + neighbour(Direction)\x > *Level\Size Or y + neighbour(Direction)\y < 0 Or y + neighbour(Direction)\y > *Level\Size Or Random(99) < 15
      Direction = Random(3) + 1
    Wend
    
    ;Next step
    x + neighbour(Direction)\x
    y + neighbour(Direction)\y
    
  Until Steps > NrOfSteps

  *Level\Exit\x = -1
  *Level\Exit\y = -1
  ;set exit searching for wall in cardinal directions from last position
  Direction = Random(3) ;random , to remove directional bias
  For Steps = 1 to *Level\Size
    For i = 0 to 3
      Protected x2.w = x+Steps*neighbour(1+(Direction+i)%4)\x
      Protected y2.w = y+Steps*neighbour(1+(Direction+i)%4)\y
      If Not ValidLevelBounds(x2, y2, *Level)
        continue
      EndIf
      *Tile.laby_tile = GetTile(x2, y2, *Level)
      If *Tile\Background = *Level\WallType ;found a wall
        *Level\Exit\x = x2
        *Level\Exit\y = y2
        Break 2
      EndIf
    Next i
  Next Steps

  ;Found no walls in all 4 directions?
  ;then place in on a random border
  If *Level\Exit\x = -1
    Select Direction
      Case 0 ;upper border
        *Level\Exit\x = x
        *Level\Exit\y = 0
      Case 1 ;right border
        *Level\Exit\x = *Level\Size
        *Level\Exit\y = y
      Case 2 ;lower border
        *Level\Exit\x = x
        *Level\Exit\y = *Level\Size
      Default ;left border
        *Level\Exit\x = 0
        *Level\Exit\y = y
    EndSelect
  EndIf

  ;Fill with rocks every 8 tiles
  For i = 0 To (*Level\Size * *Level\Size) / 8
    Repeat
      x = Random(*Level\Size)
      y = Random(*Level\Size)
    Until Not GetTile(x, y, *Level)\Foreground
    SetTile(x, y, *Level, *Level\FloorType, #FIELD_ROCK)
  Next i
  
  ;Add some shrooms every 100 tiles
  For i = 0 To (*Level\Size * *Level\Size) / 100
    Repeat
      x = Random(*Level\Size)
      y = Random(*Level\Size)
    Until TileIsFreeForItem(x, y, *Level)
    TileSetItem(x, y, *Level, SpawnItem(GenerateRandomItem(#ITEMTYPE_MUSHROOM, #False, *Level\DungeonLevel)))
  Next i
  
  ;Add some skeletons every 64 tiles
  For i = 0 To (*Level\Size * *Level\Size) / 64
    Repeat
      x = Random(*Level\Size)
      y = Random(*Level\Size)
    Until TileIsEmpty(x, y, *Level)
    SetTile(x, y, *Level, *Level\FloorType, RandomBones())
  Next i
  
  
  ;Add some spiderwebs every 64 tiles
  For i = 0 To (*Level\Size * *Level\Size) / 64
    Repeat
      x = Random(*Level\Size)
      y = Random(*Level\Size)
    Until TileIsEmpty(x, y, *Level)
    SetTile(x, y, *Level, *Level\FloorType, #FIELD_NET)
  Next i
  
  ;Spawn a monster every 24 tiles
;   For i = 0 To (*Level\Size * *Level\Size) / 24
;     SpawnRandomMonster(*Level, GenerateSpecialMonster(*Level\DungeonLevel, *Level\LevelType) )
;   Next i
  
EndProcedure

; IDE Options = PureBasic 4.60 (Windows - x64)
; CursorPosition = 80
; FirstLine = 51
; Folding = -
; EnableXP
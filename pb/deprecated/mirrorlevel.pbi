
; ; ---------------------------------------------------------------------------------------
; ;Mirror the level horizontally
; Procedure LevelMirrorHorizontal( *Level.World )
;   
;   Protected i.w,j.w
;   
;   For i = 1 To *Level\Size / 2
;     For j = 1 To *Level\Size
;       SwapTiles(i, j, *Level\Size+1-i,j, *Level)      
;     Next
;   Next
;   
;   ;Loop through all tiles in level
;   For i = 1 To *Level\Size
;     For j = 1 To *Level\Size
;       
;       ;Update teleporters
;       If GetTileType(i, j, *Level) = #FIELD_TELEPORTER
;         GetTile(i, j, *Level)\stat1 = *Level\Size + 1 - GetTile(i, j, *Level)\stat1
;       EndIf
;       
;     Next
;   Next
;   
;   ;Update all rooms
;   ForEach *Level\RoomList()
;     *Level\RoomList()\x = (-1 * *Level\RoomList()\x) + *Level\Size - 8
;   Next
;   
;   ;Update exit and entrance
;   *Level\Entrance\x = *Level\Size
;   *Level\Exit\x = *Level\Size + 1 - *Level\Exit\x
;   
; EndProcedure
; 
; ; ---------------------------------------------------------------------------------------
; ;Mirror the level vertically
; Procedure LevelMirrorVertical( *Level.World )
;   
;   Protected i.w,j.w
;   
;   For i = 1 To *Level\Size
;     For j = 1 To *Level\Size / 2
;       SwapTiles(i, j, i, *Level\Size + 1 - j, *Level)
;     Next
;   Next
;   
;   ;Loop through all tiles in level
;   For i = 1 To *Level\Size
;     For j = 1 To *Level\Size
;       
;       ;Update teleporters
;       If GetTileType(i, j, *Level) = #FIELD_TELEPORTER
;         GetTile(i, j, *Level)\stat2 = *Level\Size + 1 - GetTile(i, j, *Level)\stat2
;       EndIf      
;     Next
;   Next
;   
;   ;Update rooms
;   ForEach *Level\RoomList()
;     *Level\RoomList()\y = (-1* *Level\RoomList()\y) + *Level\Size - 8 ; roomsize
;   Next
;   
;   ;Update exit
;   *Level\Entrance\y = *Level\Size
;   *Level\Exit\y = *Level\Size + 1 - *Level\Exit\y
;   
; EndProcedure
; 
; 
; ; ---------------------------------------------------------------------------------------
; ;Mirror the whole level diagonally
; Procedure LevelMirrorDiagonally( *Level.World )
;   
;   Protected i.w,j.w,k.w
;   
;   j = 1
;   k = 1
;   Repeat
;     i = 1 + k
;     Repeat
;       SwapTiles( i, j, j, i, *Level)
;       i = i + 1
;     Until i > *Level\Size
;     k = k + 1
;     j = j + 1
;   Until j > *Level\Size
;   
;   ;Loop through the entire level
;   For i = 1 To *Level\Size
;     For j = 1 To *Level\Size
;       
;       ;Update teleporters
;       If GetTileType(i, j, *Level) = #FIELD_TELEPORTER
;         Swap GetTile(i, j, *Level)\stat1, GetTile(i, j, *Level)\stat2
;       EndIf
;     Next
;   Next
;   
;   ;Now update rooms
;   ForEach *Level\RoomList()
;     Swap *Level\RoomList()\x, *Level\RoomList()\y
;   Next
;   
;   ;Update exit location
;   Swap *Level\Exit\x, *Level\Exit\y
;   
; EndProcedure

    
    ;Mirror the level to randomize it even more, do last!
;     If \SpecialLevel <> #SPECIALLEVEL_ARCHIPEL And \SpecialLevel <> #SPECIALLEVEL_WUESTE
;       Select( Random(7)+1 )
;         Case 1: 
;           ; Nothing
;         Case 2: 
;           LevelMirrorDiagonally(*newLevel)
;         Case 3: 
;           LevelMirrorVertical(*newLevel)
;         Case 4: 
;           LevelMirrorDiagonally(*newLevel)
;           LevelMirrorVertical(*newLevel)
;         Case 5: 
;           LevelMirrorHorizontal(*newLevel)
;         Case 6: 
;           LevelMirrorDiagonally(*newLevel)
;           LevelMirrorHorizontal(*newLevel)
;         Case 7: 
;           LevelMirrorVertical(*newLevel)
;           LevelMirrorHorizontal(*newLevel)
;         Case 8: 
;           LevelMirrorDiagonally(*newLevel)
;           LevelMirrorVertical(*newLevel)
;           LevelMirrorHorizontal(*newLevel)
;       EndSelect
;     EndIf


;     ; Make sure that there is an exit
;     Protected ExitFound.b = #False
;     For x = 1 To \Size
;       For y = 1 To \Size
;         If GetTileType(x, y, *newLevel) = #FIELD_EXIT
;           ExitFound = #True
;           Break 2
;         EndIf
;       Next
;     Next      
;     
;     ;Do we need to create the exit?
;     If Not ExitFound
;       NewList ValidExitList.Position()
;       
;       ;Find valid places for an exit
;       For x = 1 To \Size
;         For y = 1 To \Size
;           If GetTileType(x, y, *newLevel) = \FloorType
;             
;             ;We would only like blind corridors
;             If IsBlindCorridor(x, y, *newLevel)
;               AddElement( ValidExitList() )
;               ValidExitList()\x = x
;               ValidExitList()\y = y
;             EndIf
;             
;           EndIf
;         Next
;       Next
;       
;       Protected success.b = #False
;       
;       ;Pick the exit that is furthest away from the entrance
;       If Not success
;         Protected bestDist.w = 0
;         \Exit\x = \Size - 1
;         \Exit\y = \Size - 1
;         ForEach ValidExitList()
;           Protected dist.w = Abs(ValidExitList()\x - \Entrance\x) + Abs(ValidExitList()\y - \Entrance\y)
;           If bestDist < dist
;             bestDist = dist
;             \Exit\x = ValidExitList()\x
;             \Exit\y = ValidExitList()\y
;           EndIf
;         Next
;       EndIf
;       
;       ;Now actually place the exit tile
;       SetTile(\Exit\x, \Exit\y, *newLevel, #FIELD_EXIT)
;       
;       ;Free resources
;       FreeList( ValidExitList() )
;     EndIf
    
    ;Make sure the Exit is reachable, this is done by checking if any of the surrounding tiles is a floor tile
;     If \SpecialLevel <> #SPECIALLEVEL_ARCHIPEL
;       
;       If GetTileType(\Exit\x-1, \Exit\y, *newLevel) <> \FloorType And GetTileType(\Exit\x+1, \Exit\y, *newLevel) <> \FloorType And GetTileType(\Exit\x, \Exit\y-1, *newLevel) <> \FloorType And GetTileType(\Exit\x, \Exit\y+1, *newLevel) <> \FloorType
;         ;Dig in all directions!
;         If GetTileType(x-1, y, *newLevel) = \WallType
;           SetTile(x-1, y, *newLevel,\FloorType)
;         EndIf
;         If GetTileType(x+1, y, *newLevel) = \WallType
;           SetTile(x+1, y, *newLevel,\FloorType)
;         EndIf
;         If GetTileType(x, y-1, *newLevel) = \WallType
;           SetTile(x, y-1, *newLevel,\FloorType)
;         EndIf
;         If GetTileType(x, y+1, *newLevel) = \WallType
;           SetTile(x, y+1, *newLevel, \FloorType)
;         EndIf
;       EndIf
;       
;     EndIf


; IDE Options = PureBasic 4.60 Beta 1 (Windows - x64)
; CursorPosition = 215
; FirstLine = 155
; EnableXP
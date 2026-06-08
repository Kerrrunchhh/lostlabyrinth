; Routines for maps
; --------------------------------------------------------------------------------------

; --------------------------------------------------------------------------------------
; Marks a tile on the automap as explored or unexplored
Procedure SetAutomapTileExplored( x.w, y.w, *Level.World, Explored.b )
  If ValidLevelBounds(x,y,*Level)
    Protected Index.w = x * (*Level\Size+1) + y
    ;Do the update
    If *Level\Automap(Index) < Explored
      *Level\Automap(Index) = Explored
    EndIf
  EndIf
EndProcedure

; --------------------------------------------------------------------------------------
;Returns #True if the specified tile is explored
Procedure.b AutomapTileIsExplored( x.w, y.w, *Level.World )
  
  ;Anything outside the level is not explored
  If Not ValidLevelBounds( x, y, *Level )
    ProcedureReturn #False
  EndIf
  
  ProcedureReturn *Level\Automap(x * (*Level\Size+1) + y)
EndProcedure
; --------------------------------------------------------------------------------------
; Marks player tile and 4 direct neighbours for walked on map mode
Procedure UpdateWalkAutomap(*Player.character_data)
  Protected i.w, x.w, y.w
  Protected *Level.World = PlayerGetInLevel(*Player)
  
  For i = 0 To 8
    x = *Player\character_x+neighbour(i)\x
    y = *Player\character_y+neighbour(i)\y
    
    ;Make sure that the coordinates are within bounds
    If Not ValidLevelBounds(x, y, *Level)
      Continue
    EndIf
    
    ;mark only wall tiles and the one we stand on
    ;so black floor means we did not walk this tile
    If (Not TileIsImpassable(x, y, *Level)) And i And 
       (Not GetTileForeground(x, y, *Level) = #FIELD_ILLU_WALL_UNDETECTED)
      Continue
    EndIf
  
    SetAutomapTileExplored( x, y, *Level, 2 )
  Next
EndProcedure


; --------------------------------------------------------------------------------------
; Prozcedure that draws all maps

Procedure DisplayAutomap(mode.w)
  ; 0 standard (tiles as seen)
  ; 1 walk path (tiles somebody stepped on)
  ; 2 kartograph
  ; 3 starsight
  ; 4 sense earth
  ; 5 find nexus
  ; 6 find sanktum
  ; 7 find exit (talk to animals)
  
  Protected i.w
  Protected x.b, y.b
  Protected xx.w, gridsizeX.w = 30,gridsizeY.w = 29
  Protected level_up_exists.b, level_down_exists.b, change_level.b = 0  
  Protected get_out.w = 0
  Protected drag_x.w = 0
  Protected drag_y.w = 0
  Protected x_akt.w = *CurrentPlayer\character_x - gridsizeX/2
  Protected y_akt.w = *CurrentPlayer\character_y - gridsizeY/2
  Protected d_startx = x_akt
  Protected d_starty = y_akt
  Protected unaware.w = *CurrentPlayer\SkillsKnown[#SKILL_UNAUFMERKSAM]
  
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)

  level_up_exists = #False
  If FindMapElement(Game\DungeonList(*Level\DungeonID)\LevelList(), Str(*Level\LevelID-1))
    level_up_exists = #True
  EndIf
  level_down_exists = #False
  If FindMapElement(Game\DungeonList(*Level\DungeonID)\LevelList(), Str(*Level\LevelID+1))
    level_down_exists = #True
  EndIf
  
  If (mode < 2) And *CurrentPlayer\SkillsKnown[#SKILL_SPELUNKER]
    SetAutomapTileExplored( *Level\Exit\x, *Level\Exit\y, *Level, 2 )
  EndIf
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ClearScreen(0)
    
    ; #PB_Key_M
    If LabyKeyPressed(#PB_Key_M)
      get_out = 1
    EndIf
    
    If mode < 3 Or #DEBUG_SWITCH_DEVELOPER_MODE ;level change only allowed for normal automaps, not starsight and such
 
      If DoButton(#BUTTON_UP, #POS_BUTTON_LEV_HOCH_X, #POS_BUTTON_LEV_HOCH_Y, #PB_Key_PageUp, level_up_exists, "", 0, 0, 100) Or (MouseInput\z > 0 And level_up_exists)
        change_level = -1
      EndIf

      If DoButton(#BUTTON_DOWN, #POS_BUTTON_LEV_RUNTER_X, #POS_BUTTON_LEV_RUNTER_Y, #PB_Key_PageDown, level_down_exists, "", 0, 0, 100) Or (MouseInput\z < 0 And level_down_exists)
        change_level = 1
      EndIf
        

      If change_level = -1
        *Level = Game\DungeonList(*Level\DungeonID)\LevelList(Str(*Level\LevelID-1))
        x_akt= *Level\Size/2 -gridsizeX/2
        y_akt= *Level\Size/2 -gridsizeY/2
        level_up_exists = #False
        If FindMapElement(Game\DungeonList(*Level\DungeonID)\LevelList(), Str(*Level\LevelID-1))
          level_up_exists = #True
        EndIf
        level_down_exists = #True
        change_level = 0
      ElseIf change_level = 1
        *Level = Game\DungeonList(*Level\DungeonID)\LevelList(Str(*Level\LevelID+1))
        x_akt= *Level\Size/2 -gridsizeX/2
        y_akt= *Level\Size/2 -gridsizeY/2
        level_down_exists = #False
        If FindMapElement(Game\DungeonList(*Level\DungeonID)\LevelList(), Str(*Level\LevelID+1))
          level_down_exists = #True
        EndIf
        level_up_exists = #True
        change_level = 0
      EndIf
    
      ;two keys for mode switch allowed:space,shift
      If DoButton(#BUTTON_MAPMODE_SEEN+mode, #POS_BUTTON_MODE_X, #POS_BUTTON_MODE_Y, #PB_Key_Space, #True) Or LabyKeyPressed(#PB_Key_LeftShift)
        mode + 1
        If #DEBUG_SWITCH_DEVELOPER_MODE ;access to mapskill and star sight for dev mode
          If mode > 3
            mode = 0
          EndIf
        ElseIf mode > 2 Or (Not *CurrentPlayer\SkillsKnown[#SKILL_KARTOGRAPHIE] And mode > 1)
          mode = 0
        EndIf
        *CurrentPlayer\MapMode = mode
      EndIf

    EndIf ;mode < 3
    
    If DoButton(#BUTTON_LEFT, #POS_BUTTON_CENTER_X-40, #POS_BUTTON_CENTER_Y, #PB_Key_Left, Bool(x_akt > -21), "", 0, 0, 100)
      x_akt = x_akt - 1
    EndIf
    
    If DoButton(#BUTTON_RIGHT, #POS_BUTTON_CENTER_X+40, #POS_BUTTON_CENTER_Y, #PB_Key_Right, Bool(x_akt < *Level\Size), "", 0, 0, 100)
      x_akt = x_akt + 1
    EndIf
    
    If DoButton(#BUTTON_UP, #POS_BUTTON_CENTER_X, #POS_BUTTON_CENTER_Y-40, #PB_Key_Up, Bool(y_akt > -21), "", 0, 0, 100)
      y_akt = y_akt - 1
    EndIf
    
    If DoButton(#BUTTON_DOWN, #POS_BUTTON_CENTER_X, #POS_BUTTON_CENTER_Y+40, #PB_Key_Down, Bool(y_akt < *Level\Size), "", 0, 0, 100)
      y_akt = y_akt + 1
    EndIf
    
    If DoButton(#BUTTON_CENTER, #POS_BUTTON_CENTER_X, #POS_BUTTON_CENTER_Y, #PB_Key_Return, #True)
      *Level = PlayerGetInLevel(*CurrentPlayer)
      x_akt= *Level\Size/2 -gridsizeX/2
      y_akt= *Level\Size/2 -gridsizeY/2
    EndIf
    
    If DoButton(#BUTTON_SMALL_ABORT, #POS_MAP_EXIT_X, #POS_MAP_EXIT_Y, #PB_Key_Escape, #True)
      get_out = 1
    EndIf
    
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      MouseInput\RightButton_wait_release = 1
      get_out = 1
    EndIf 
    
    If something_changed
      
      ;draw each tile
      For y = 0 To gridsizeY
        For x = 0 To gridsizeX
          
          ;Outside the map?
          If Not ValidLevelBounds(x_akt+x, y_akt+y, *Level)
            DrawSmallTile(*Level\WallType, 0, x, y, 0, 0, *Level)
            Continue
          EndIf
          
          If mode >= 2 Or (AutomapTileIsExplored(x + x_akt, y + y_akt, *Level) > mode)
            Protected tile.w = GetTile(x + x_akt, y + y_akt, *Level)\Foreground
            Protected bg.w = GetTile(x + x_akt, y + y_akt, *Level)\Background
            
            ;Cartography does not show movable features
            If mode = 2 And Not fields(tile)\LevelLink
              Select tile
                Case  #FIELD_DOOR2,#FIELD_OPEN_DOOR
                  tile = #FIELD_DOOR2
                Case  #FIELD_ROCK,#FIELD_STAIRS_DOWN,#FIELD_STAIRS_UP,#FIELD_SHAFT,#FIELD_TREE1,#FIELD_TREE2,#FIELD_TREE3,#FIELD_TREE4,#FIELD_TREE5,#FIELD_TREE6
                  ;do nothing (show these)
                Case  #FIELD_SECRET_DOOR,#FIELD_DOOR1,#FIELD_ILLU_WALL_UNDETECTED
                  tile = *Level\WallType
                Default;all else is not visible in cartography mode
                  tile = 0
              EndSelect
            EndIf
            
            ; other modes show only walls and the tile they want to find
            If mode > 3 And Not IsWall(x + x_akt, y + y_akt, *Level)
              If mode = 4
                tile = 0
              EndIf
              If mode = 5 And tile <> #FIELD_NEXUS
                tile = 0
              EndIf
              If mode = 6 And tile <> #FIELD_SANKTUM
                tile = 0
              EndIf
              If mode = 7 And Not fields(tile)\LevelLink
                tile = 0
              EndIf
            EndIf
            
            CompilerIf #DEBUG_SWITCH_LABYRINTH_GENERATION ;mark 
              If bg = *Level\FloorType And GetTileStat2(x + x_akt, y + y_akt, *Level) = 1
                bg = #FIELD_WOOD_FLOOR
              EndIf
            CompilerEndIf
            
            If mode = 2 ;(rooms always un-revieled)
              ForEach *Level\RoomList()
                If x+x_akt >= *Level\RoomList()\x And x+x_akt < *Level\RoomList()\x+8 And y+y_akt >= *Level\RoomList()\y And y+y_akt < *Level\RoomList()\y+8
                  tile = #FIELD_QUESTIONMARK
                EndIf
              Next
            EndIf
           
            ;do not show undetected traps
            If fields(tile)\IsTrap And GetTileStat2(x + x_akt, y + y_akt, *Level) > -1
              tile = 0 
            EndIf

            DrawSmallTile(bg, tile, x, y, 0, 0, *Level)
            
            If mode = 3 ; starsight shows monsters and items too
              Protected *Item.item_type = GetTileItem(x + x_akt, y + y_akt, *Level)
              If *Item
                draw_item(*Item\ItemID, x, y, 0, 0, unaware, #True)
              EndIf
              
              Protected *Monster.monster_type = GetTileMonster(x + x_akt, y + y_akt, *Level)
              If *Monster
                DrawMonster(x, y, 0, 0, *Monster, #True)
              EndIf
            EndIf
            
            ; Charactere darstellen
            If mode <> 2 ; no chars on static cartography map
              
              ;Draw each player
              ForEach PlayerList()
                
                ;Do not draw inactive players
                If Not PlayerList()\Status = #PLAYERSTATUS_ALIVE
                  Continue
                EndIf
                
                ;skip player which are in a different dungeon or level
                If PlayerGetInLevel(PlayerList()) <> *Level
                  Continue
                EndIf

                
                ;Is the player on the screen?
                If x + x_akt = PlayerList()\character_x And y + y_akt = PlayerList()\character_y
                  DrawPlayer(PlayerList(), x*16, y*16, PlayerList()\face, 0, 0, 0, #True)
                EndIf
                
              Next              

              ;highlight exits              
              If fields(tile)\LevelLink ;And ( ElapsedMilliseconds() % 1000 < 500)
                DrawSmallTile(0,#FIELD_RED_FRAME, x, y, 0, 0, *Level)
              EndIf

            EndIf

            
          EndIf
          
        Next
      Next
      
      
      ;laby_rahmen()
      ;DrawPlayerStatus(#True)
      
      MyDrawText(#POS_BUTTON_LEV_HOCH_X+32,#POS_BUTTON_LEV_HOCH_Y+35,"Lv." + Str(*Level\DungeonLevel),RGB(255,255,255),0,#ALIGN_RIGHT) 
      
      ; on map (dragging)
      If MouseInput\x > 0 And MouseInput\x < 16*gridsizeX And MouseInput\y > 0 And MouseInput\y < 16*gridsizeY
        If MouseInput\LeftButton
          If drag_x
            x_akt = d_startx + (drag_x-MouseInput\x)/16
            If x_akt < -20
              x_akt = -20
            EndIf
            If x_akt >*Level\Size -1
              x_akt = *Level\Size -1
            EndIf
            y_akt = d_starty + (drag_y-MouseInput\y)/16
            If y_akt < -20
              y_akt = -20
            EndIf
            If y_akt > *Level\Size -1
              y_akt = *Level\Size -1
            EndIf
          Else
            drag_x = MouseInput\x
            drag_y = MouseInput\y
            d_startx = x_akt
            d_starty = y_akt
          EndIf
        Else
          drag_x = 0
        EndIf
      Else
        drag_x = 0
      EndIf
      
      end_screen()
    EndIf ; something_changed
    
  Until get_out = 1
  
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 306
; FirstLine = 288
; Folding = -
; EnableXP
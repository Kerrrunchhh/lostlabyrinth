;
; ------------------------------------------------------------
;
;   rooms.pbi
;   This file contains various procedures for generating all the
;   special rooms that can be found in the Labyrinth
;
; ------------------------------------------------------------
;

;NOTE: monsters need to be loaded before this is called
Procedure LoadMaps()

  Protected NewList gamedir.directory_struct()
  Protected *entry.directory_struct
  Protected *laby_rooms.MapTemplate
  Protected i
  
  CompilerIf Not Defined(ONLY_CHECKSUM, #PB_Constant)
  LoadingScreen("Loading rooms...")
  CompilerEndIf
  
  ;Scan folders
  If Options\load_modded_maps
    LoadMapList(#MAPTYPE_ROOM, #True, gamedir())
  EndIf
  LoadMapList(#MAPTYPE_ROOM, #False, gamedir())
  
  If Options\load_modded_maps
    LoadMapList(#MAPTYPE_TOWN_BLOCK, #True, gamedir())
  EndIf
  LoadMapList(#MAPTYPE_TOWN_BLOCK, #False, gamedir())
  
  If Options\load_modded_maps
    LoadMapList(#MAPTYPE_LEVEL, #True, gamedir())
  EndIf
  LoadMapList(#MAPTYPE_LEVEL, #False, gamedir())
    
  ;Now load each map
  ForEach gamedir()
    Protected RoomName$
    
    ;Open text file and get name
    OpenPreferences(gamedir()\name +  "/map.txt")
    RoomName$ = ReadPreferenceString("name", "Unnamed")
    ClosePreferences()
    
    ;Already loaded room with this name?
    If FindMapElement( MapsLoaded(), RoomName$ )
      Continue
    EndIf
    
    ;Load the room
    LoadOneMap(MapsLoaded(RoomName$), gamedir()\name, gamedir()\Type)
  Next
  
  CompilerIf Defined(ONLY_CHECKSUM, #PB_Constant)
    ProcedureReturn
  CompilerEndIf

  ;Build random room table
  ForEach MapsLoaded()
    If MapsLoaded()\Type <> #MAPTYPE_ROOM
      Continue
    EndIf
    
    ;We place staff piece rooms manually
    If MapsLoaded()\ContainsStaffPiece
      Continue
    EndIf
    
    For i = 1 To MapsLoaded()\Multiplier
      RandomRoomTable( ArraySize(RandomRoomTable())) = MapsLoaded()\name
      ReDim RandomRoomTable( ArraySize(RandomRoomTable()) + 1 )
    Next
  Next
  
  ReDim RandomRoomTable( ArraySize(RandomRoomTable()) - 1 )
  SortArray(RandomRoomTable(),#PB_Sort_Ascending)
  
  If Options\MulticoreEnabled
    LOG_DEBUG("Room loading finished!")
  EndIf
  

  CompilerIf #DEBUG_SWITCH_ROOMS
    LOG_DEBUG("nr of loaded maps:" + Str(MapSize(MapsLoaded())))
    ForEach MapsLoaded()
      LOG_DEBUG(MapsLoaded()\name)
    Next
  CompilerEndIf  
EndProcedure

; ---------------------------------------------------------------------------------------
;Places a room in a random place in the specified level
Procedure PlaceRoom(*Level.World, nr_in_level.w)
  
  Protected counter.w, x.w,y.w,i.w,j.w
  Protected *Room.room_type
  
  Repeat
    Protected free.b = #False
    
    ;Randomize room position (even numbers only)
    x = 3 + Random(*Level\Size-12)
    If x & 1
      x - 1
    EndIf
    y = 3 + Random(*Level\Size-12)
    If y & 1
      y - 1
    EndIf
    
    ;Make sure the area is free! (rooms are always 8x8)
    For i = 1 To #DEFAULT_ROOM_SIZE
      For j = 1 To #DEFAULT_ROOM_SIZE
        Protected Foreground.w = GetTile(x+i, y+j, *Level)\Foreground
        Protected Background.w = GetTile(x+i, y+j, *Level)\Background
        
        ;Require at least 1 floor tile to be connected with the room
        If Not free And Not fields(Background)\block_walk And (Not Foreground Or fields(Foreground)\block_walk)
          free = #True
        EndIf
        
        ;Dont place on exit or entrance
        If (*Level\Exit\x = x+i And *Level\Exit\y = y+j) Or (*Level\Entrance\x = x+i And *Level\Entrance\y = y+j)
          free = #False
          Break 2
        EndIf
        
        ;Dont place rooms over water or indestructible tiles
        If (Foreground And fields(Foreground)\Indestructible) Or fields(Background)\water
          free = #False
          Break 2
        EndIf
        
      Next j
    Next i
    
    ;Failed to place room after 50 tries?
    If counter >= 50
      ProcedureReturn #Null
    EndIf
    
    counter + 1
  Until free
  
  ;Add new room to the list
  *Room = AddElement( *Level\RoomList() )
  *Room\nr_in_level = nr_in_level
  *Room\visions = #True
  
  ;Set position
  *Room\x = x+1
  *Room\y = y+1
  
  ;Fill room with question marks
  For i = 1 To #DEFAULT_ROOM_SIZE
    For j = 1 To #DEFAULT_ROOM_SIZE
      SetTile(i+x, j+y, *Level, *Level\floortype, #FIELD_QUESTIONMARK, 0, *Room\nr_in_level)
      TileRemoveItem(i+x, j+y, *Level) ;remove items
    Next
  Next
  
  ProcedureReturn *Room
  
EndProcedure

; --------------------------------------------------------------------------------------
Procedure RevealRoom( *Room.room_type, *Level.World )

  ;Loop through every tile
  Protected i.b, j.b
  
  For i = 1 To #DEFAULT_ROOM_SIZE
    For j = 1 To #DEFAULT_ROOM_SIZE
      ;mark the rooms fields as unknown on the automap
      SetAutomapTileExplored( *Room\x + i, *Room\y + j, *Level, #False )
      
      ;Replace the question mark tiles with normal floor tiles
      ClearTile(i+*Room\x, j+*Room\y, *Level, #True)
     Next
  Next

EndProcedure

; --------------------------------------------------------------------------------------
;A message displaying what is in the specified room
Procedure DescribeRoomContent( RoomType$ )
  Protected *Room.MapTemplate
  Protected x.w, y.w
  
  ;Make sure room exists
  If Not FindMapElement(MapsLoaded(), RoomType$)
    LOG_WARNING("Error, unknown room! (" + RoomType$ + ")")
    ProcedureReturn
  EndIf  
  
  ;Get pointer
  *Room = MapsLoaded(RoomType$)
  LabyPlaySound(#SOUND_CHAOS)
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    If something_changed
      ClearScreen(0)
      DisplayTransparentSprite(#SPRITE_BG_LORE, 15, 15)
      draw_plain_frame(#PB_Default)
      MyDrawText(320, 20, GetString(skills(#SKILL_VISIONEN)\hash + "_name" ) + " (" + GetString( *Room\path + "/name" ) + ")", RGB(0, 255, 255), 0, #ALIGN_CENTER)
      
      ;Room description
      MyDrawText(330, 50, GetString( *Room\path + "/text" ), RGB(255, 255, 255), 260)
      
      ;OK Button
      If DoButton(#BUTTON_OK, 500, 400, #PB_Key_Return)
        Break
      EndIf
      
      ;Draw the room
      For x = 0 To *Room\Size-1
        For y = 0 To *Room\Size-1
          Protected *Tile.laby_tile = GetMapTile(x, y, *Room)
          
          ;draw tile
          DrawTile(*Tile\Background, *Tile\Foreground, x, y, #ROOMTILES_X+32, #ROOMTILES_Y, #True)
          
          ;draw monster
          If *Tile\Monster
            DrawMonster(x, y, #ROOMTILES_X+32, #ROOMTILES_Y, *Tile\Monster)
          EndIf
          
          ;draw item
          If *Tile\Item 
            draw_item(*Tile\Item\ItemID, x, y, #ROOMTILES_X+32, #ROOMTILES_Y, *CurrentPlayer\SkillsKnown[#SKILL_UNAUFMERKSAM])
          EndIf
        Next y
      Next x
      
      ;draw special fields
      ForEach *Room\special()
        Protected sprite_x = *Room\special()\field - 1
        Protected sprite_y = sprite_x / 10
        sprite_x = sprite_x % 10
        ClipSprite(#SPRITE_SPECIAL, sprite_x * 32, sprite_y * 32, 32, 32)
        DisplayTransparentSprite(#SPRITE_SPECIAL, *Room\special()\x*32-96+#ROOMTILES_X+64, *Room\special()\y*32-64+#ROOMTILES_Y)
      Next
      
      end_screen()
    EndIf
    
  ForEver
  
EndProcedure
; --------------------------------------------------------------------------------------
Procedure.s SelectList( Array RoomNames.s(1), FirstSelect$ = "" )
  Protected selected.i = 0,first.i
  Protected i.i,y.i,StartIndex.i,EndIndex.i
  For i = 0 To ArraySize(RoomNames())
    If RoomNames(i) = FirstSelect$
      selected = i
      first = i
      Break
    EndIf
  Next i
  
  Repeat
    ReadInput()
    StartIndex = Max(0,selected-12)
    If selected > ArraySize(RoomNames()) - 13
      StartIndex = ArraySize(RoomNames()) - 24
    EndIf
    EndIndex = StartIndex+24
    ClearScreen(RGB(0,0,0))
    y = 0
    For i = StartIndex To EndIndex
      If i = selected
        MyFrameBox(0,y,639,20,RGB(255,255,0))
      EndIf
      If i = first
        MyDrawText(319,y,RoomNames(i),RGB(64,255,64),0,#ALIGN_CENTER)
      Else
        MyDrawText(319,y,RoomNames(i),RGB(192,192,192),0,#ALIGN_CENTER)
      EndIf
      y = y + 19
    Next i
    If LabyKeyPressed(#PB_Key_Up,75)
      selected = Max(0,selected-1)
    EndIf
    If LabyKeyPressed(#PB_Key_Down,75)
      selected = Min(selected+1,ArraySize(RoomNames()))
    EndIf
    Delay(16)
    end_screen()
  Until LabyKeyPressed(#PB_Key_Return)
  
  ProcedureReturn RoomNames(selected)
  
EndProcedure

; --------------------------------------------------------------------------------------
Procedure ExploreRoom( *Room.room_type )
  
  Shared xmod, ymod
  Protected i.w, j.w, x.w, y.w, floor.w, stat1.w
  Protected *act_room.MapTemplate
  Protected monsterid.w, trapid.w
  Protected *Monster.monster_type
  Protected *MainMonster.monster_type
  Protected soundid.i
  
  ;Get pointer to current level
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)

  ;Exploration points
  ScoreEvent(*CurrentPlayer, #SCORE_ROOM_EXPLORED)
  
  CompilerIf #DEBUG_SWITCH_ROOMTEST
    Dim Rooms.s(0)
    i = 0
    ForEach MapsLoaded()
      
      ;Is this a room?
      If MapsLoaded()\Type <> #MAPTYPE_ROOM
        Continue
      EndIf
      
      If Rooms(i) <> ""
        i = i + 1
        ReDim Rooms(i)
      EndIf
      Rooms(i) = MapsLoaded()\name
      
    Next
    SortArray(Rooms(),#PB_Sort_Ascending)
    
    ;*Room\Type$ = SelectList(RandomRoomTable(),*Room\Type$)
    *Room\Type$ = SelectList(Rooms(),*Room\Type$)
  CompilerEndIf

  
  *act_room = FindMapElement(MapsLoaded(), *Room\Type$)
  If Not *act_room
    LOG_ERROR("Could not find map: " + *Room\Type$)
    ProcedureReturn
  EndIf
  
  ;Display picture
  If IsSprite(*act_room\SpriteID)
    LOG_DEBUG("Room Screen: "+*act_room\path)
    DisplayEventScreen(*act_room\SpriteID, GetString( *act_room\path + "/text" ), *act_room\SoundID, color_table(*act_room\message_color) )
  EndIf
  
  ;Place the room
  InsertMap(*Room\x, *Room\y, *act_room, *Level)
  los_matrix(-1,-1) ; clear LOS chache
  
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 57
; FirstLine = 17
; Folding = --
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
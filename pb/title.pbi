Macro ResetBackgroundLevel()
  
  ;Empty lists
  ClearMap(OpenList())
  ClearMap(ClosedList())
  Dim BgMonster.w(21, 16)
  NrOfMonsters = 0
  NrOfFeatures = 0
  
  ;Fill dungeon with walls
  For x = 1 To 21
    For y = 1 To 16
      Background(x, y)\Background = #FIELD_WALL
      Background(x, y)\Foreground = 0
    Next y
  Next x
  
  ;Set starting node
  NodeX = 3 + Random(17)
  NodeY = 3 + Random(12)
  AddMapElement(OpenList(), Str(NodeX)+","+Str(NodeY))
  OpenList()\x = NodeX
  OpenList()\y = NodeY
  Background(NodeX, NodeY)\Foreground = #FIELD_STAIRS_UP
  
EndMacro

Global Dim BgMonster.w(21, 16)
Procedure RenderBackground(ForceReset.b, MaxLevelOfMonsters.w)
  
  Protected x.w, y.w, NodeX.w, NodeY.w, Key$ , i.w, j.w, ValidTile.b
  Static NextTime.i
  Static Dim Background.laby_tile(21, 16)
  Static NewMap ClosedList()
  Static NewMap OpenList.Position()
  Static NrOfMonsters.w, NrOfFeatures.w = -1
  Static LevelOfMonsters.w = 1
  
  If NrOfFeatures = -1 Or ForceReset
    ResetBackgroundLevel()
    NextTime = ElapsedMilliseconds() - 1
  EndIf
  
  Protected actTime.i = ElapsedMilliseconds()
  
  If actTime - NextTime > 0
    NextTime = ElapsedMilliseconds() + 50
    
    If MapSize( OpenList() )
      
      ;Select random node
      ResetMap(OpenList())
      j = Random(MapSize(OpenList())-1)
      For i = 0 To j
        NextMapElement(OpenList())
      Next

      
      If OpenList()
        NodeX = OpenList()\x
        NodeY = OpenList()\y
        
        ;Add this node to closed list
        Key$ = Str(NodeX) + "," + Str(NodeY)
        AddMapElement(ClosedList(), Key$)
        DeleteMapElement(OpenList(), Key$)
        
        ;Prevent corner tiles
        ValidTile = #True
        If NodeX > 0 And NodeY > 0 And NodeX < 21 And NodeY < 16
          x = NodeX
          y = NodeY
          
          If Background(x-1, y-1)\Background <> #FIELD_WALL And Background(x, y-1)\Background = #FIELD_WALL And Background(x-1, y)\Background = #FIELD_WALL
            ValidTile = #False
          EndIf
          
          If Background(x-1, y+1)\Background <> #FIELD_WALL And Background(x, y+1)\Background = #FIELD_WALL And Background(x-1, y)\Background = #FIELD_WALL
            ValidTile = #False
          EndIf
          
          If Background(x+1, y-1)\Background <> #FIELD_WALL And Background(x, y-1)\Background = #FIELD_WALL And Background(x+1, y)\Background = #FIELD_WALL
            ValidTile = #False
          EndIf
          
          If Background(x+1, y+1)\Background <> #FIELD_WALL And Background(x, y+1)\Background = #FIELD_WALL And Background(x+1, y)\Background = #FIELD_WALL
            ValidTile = #False
          EndIf
        EndIf
        
        If ValidTile
        
          ;Dig this tile
          Background(NodeX, NodeY)\Background = #FIELD_EMPTY
          
          ;Explore surrounding nodes
          i = 1 + Random(3)
          For j = 1 To 4
            i + 1
            If i > 4
              i = 1
            EndIf
            x = neighbour(i)\x + NodeX
            y = neighbour(i)\y + NodeY
            Key$ = Str(x)+","+Str(y)
            
            ;Nodes we visit twice are closed
            If FindMapElement(OpenList(), Key$)
              AddMapElement(ClosedList(), Key$)
              DeleteMapElement(OpenList(), Key$)
              Continue
            EndIf
            
            If x > 2 And y > 2 And x <= 20 And y <= 15
              If Not FindMapElement(ClosedList(), Key$)
                AddMapElement(OpenList(), Key$)
                OpenList()\x = x
                OpenList()\y = y
              EndIf
            EndIf
          Next j
        
        EndIf
        
      EndIf
      
    Else
      
      ;Place features
      If NrOfFeatures < 14
        Repeat 
          x = 3 + Random(17)
          y = 3 + Random(12)
        Until Background(x, y)\Background = #FIELD_EMPTY And Not Background(x, y)\Foreground
        
        Select NrOfFeatures
          Case 0
            Background(x, y)\Foreground = #FIELD_SKELETON
          Case 1
            Background(x, y)\Foreground = #FIELD_BONES1
          Case 2
            Background(x, y)\Foreground = #FIELD_CHEST
          Case 3
            Background(x, y)\Foreground = #FIELD_TRADER1
          Case 4
            Background(x, y)\Foreground = #FIELD_BONES2
          Case 5
            Background(x, y)\Foreground = #FIELD_BONES3
          Case 6
            Background(x, y)\Foreground = #FIELD_SANKTUM
          Case 7
            Background(x, y)\Foreground = #FIELD_NEXUS
          Case 8
            Background(x, y)\Foreground = #FIELD_GOLD
          Case 9
            Background(x, y)\Foreground = #FIELD_NAILPIT
          Case 10
            Background(x, y)\Foreground = #FIELD_BLUECHEST1
          Case 11
            Background(x, y)\Foreground = #FIELD_RUNE1
          Case 12
            Background(x, y)\Foreground = #FIELD_SKELETON2
          Case 13
            Background(x, y)\Foreground = #FIELD_STAIRS_DOWN
        EndSelect
        
        NrOfFeatures + 1
        ;next even in 250 ms
        NextTime = ElapsedMilliseconds() + 250

      ElseIf NrOfMonsters < 20
        Repeat 
          x = 3 + Random(17)
          y = 3 + Random(12)
        Until Background(x, y)\Background <> #FIELD_WALL And Not BgMonster(x, y)
        BgMonster(x, y) = GenerateRandomMonster(LevelOfMonsters, #RANDOM_LAND_MONSTER)
        NrOfMonsters + 1
        If NrOfMonsters = 20
          NextTime = ElapsedMilliseconds() + 2500 ;long timeout
        Else
          NextTime = ElapsedMilliseconds() + 125
        EndIf
      Else
        ResetBackgroundLevel()
        LevelOfMonsters + 5 
        If LevelOfMonsters > MaxLevelOfMonsters
          LevelOfMonsters = 1
        EndIf
      EndIf
      
    EndIf
  EndIf
  
  ;Draw background level
  For x = 1 To 21
    For y = 1 To 16
      DrawTile(Background(x, y)\Background, Background(x, y)\Foreground, x, y, 0, 0)
      If BgMonster(x, y)
        ClipSprite(monster(BgMonster(x, y))\sprite, 0, 0, 32, 32)
        DisplayTransparentSprite(monster(BgMonster(x, y))\sprite, x*32-64, y*32-64)
      EndIf
    Next y
  Next x
  
EndProcedure

Procedure DoMainMenu()
  
  Dim position.l(7)
  position(1)=#POS_START
  position(2)=#POS_languages
  position(3)=#POS_HILFE
  position(4)=#POS_HIGHSCORE
  position(5)=#POS_CREDITS
  position(6)=#POS_LOAD
  position(7)=#POS_ENDE
  
  Protected pos_aktuell.l = 0
  Protected xxx.w, i.w
  Protected x_moddy.b = 2
  Protected start.w = 0
  Protected show_select_gamemode.b
  Protected over_single_player.b, over_join_game.b, over_create_server.b
  Protected Architecture$
  
  CompilerIf #PB_Compiler_Processor = #PB_Processor_x86
    Architecture$ = " (32-bit) "
  CompilerElse
    Architecture$ = " (64-bit) "
  CompilerEndIf
  
  
  ;Play title music
  LabyPlayMusic(#MUSIC_ARCHONS, #False)

  read_highscores()
  Protected MaxMonsterLevel.w = 1 ;deepest monster to display in title
  Protected j.w
  For j = 1 To 4
    For i = 1 To 30
      If hscores(i,j)\level > MaxMonsterLevel
        MaxMonsterLevel = hscores(i,j)\level
      EndIf
    Next i
  Next j
  If MaxMonsterLevel > 150
    MaxMonsterLevel = 150
  EndIf

  ;workaround for broken spell icons bug
  DrawSpellIcon(30, 30, #SPELL_MOONLIGHT, 1)
  
  ;Reset the background
  RenderBackground(#True, MaxMonsterLevel)

  Repeat
    ReadInput()
    ClearScreen(0)

    RenderBackground(#False, MaxMonsterLevel)
    
    ;Extended version logo
    CompilerIf #EXTENDED_VERSION
      DisplayTransparentSprite(#SPRITE_EXTENDED, 310, 145)
    CompilerEndIf
    
    ; Draw the game logo
    ClipSprite(#SPRITE_TILESET_SPLASH3, 0, 0, 640, 175)
    DisplayTransparentSprite(#SPRITE_TILESET_SPLASH3, 0, 10)
    
    ; Keyboard Shortcuts
    ; #PB_Key_Right
    If LabyKeyPressed(#PB_Key_Right, 150)
      pos_aktuell = pos_aktuell + 1
      If pos_aktuell > 7
        pos_aktuell = 1
      EndIf
      MouseLocate(position(pos_aktuell)+20,#POS_Y+20)
    EndIf
    
    ; #PB_Key_Left
    If LabyKeyPressed(#PB_Key_Left, 150)
      pos_aktuell = pos_aktuell - 1
      If pos_aktuell < 1
        pos_aktuell = 7
      EndIf
      MouseLocate(position(pos_aktuell)+20,#POS_Y+20)
    EndIf
    
    If LabyKeyPressed(#PB_Key_Return) And Not MouseInput\LeftButton_wait_release
      MouseInput\LeftButton = #True
    EndIf
    
    If DoButton(#BUTTON_SKILLS, #POS_START, #POS_Y, #PB_Key_S)
      start = 1
      
      ;Begin new game
      GameState = #GAMESTATE_NEW_GAME
    EndIf

    If DoButton(#BUTTON_EMPTY, #POS_languages, #POS_Y, #PB_Key_L)
      LanguageSelectionScreen()
    EndIf
    DisplayTransparentSprite(Translations(language)\flag,#POS_languages+2, #POS_Y + 11 )
    
    If DoButton(#BUTTON_HELP, #POS_HILFE, #POS_Y, #PB_Key_F1)
      hilfe(#True)
    EndIf
    
    If DoButton(#BUTTON_HIGHSCORE, #POS_HIGHSCORE, #POS_Y, #PB_Key_H)
      show_highscore()
    EndIf
    
    If DoButton(#BUTTON_CREDITS, #POS_CREDITS, #POS_Y, #PB_Key_C)
      show_credits()
    EndIf
    
    If DoButton(#BUTTON_OPTIONS, #POS_LOAD, #POS_Y, #PB_Key_F9)
      DoOptionsScreen(#True)
    EndIf
    
    If DoButton(#BUTTON_EXIT, #POS_ENDE, #POS_Y, #PB_Key_Q)
      GameState = #GAMESTATE_EXIT
    EndIf
    
    ;Game information
    MyDrawText(#POS_START+280, 220, GetString("MESSAGE_1074") + #PROGRAMVERSION + Architecture$ + "- " + #LASTCHANGE, RGB(255, 255, 0), 0, #ALIGN_CENTER)
    MyDrawText(#POS_START+280, 240, "http://www.lostlabyrinth.com", RGB(255, 10, 10), 0, #ALIGN_CENTER)
    
    MyDrawText(#POS_START+280, 270, GetString("MESSAGE_1075"), RGB(255, 255, 255), 0, #ALIGN_CENTER)
    MyDrawText(#POS_START+280, 290, "Markus D�bele (" + GetString("MESSAGE_1114") + ")", RGB(255, 255, 255), 0, #ALIGN_CENTER)
    MyDrawText(#POS_START+280, 310, "Bernd Edler (" + GetString("MESSAGE_1115") + ")", RGB(255, 255, 255), 0, #ALIGN_CENTER)
    MyDrawText(#POS_START+280, 330, "Johan Jansen (" + GetString("MESSAGE_1115") + ")", RGB(255, 255, 255), 0, #ALIGN_CENTER)
    MyDrawText(#POS_START+280, 350, "Richard Braakman (" + GetString("MESSAGE_1115") + " - " + GetString("MESSAGE_1116") + ")", RGB(255, 255, 255), 0, #ALIGN_CENTER)
    
    MyDrawText(0, 0, "Lost Labyrinth � 2004-2026", RGB(255, 255, 255))
    
    ;Start new game
    MyDrawText(#POS_START+20, #POS_Y+50, GetString("MESSAGE_0106"), RGB(255, 255, 255), 0, #ALIGN_CENTER)
    MyDrawText(#POS_START+16, #POS_Y+65, "(S)", RGB(255, 255, 255), 0, #ALIGN_CENTER)

    ;Change language
    MyDrawText(#POS_languages+16, #POS_Y+50, Translations(language)\selfname$, RGB(255, 255, 255), 0, #ALIGN_CENTER)
    MyDrawText(#POS_languages+16, #POS_Y+65, "(L)", RGB(255, 255, 255), 0, #ALIGN_CENTER)
    
    ;Highscore
    MyDrawText(#POS_HIGHSCORE+16, #POS_Y+50, GetString("MESSAGE_0109"), RGB(255, 255, 255), 0, #ALIGN_CENTER)
    MyDrawText(#POS_HIGHSCORE+16, #POS_Y+65, "(H)", RGB(255, 255, 255), 0, #ALIGN_CENTER)
    
    ;Credits
    MyDrawText(#POS_CREDITS+16, #POS_Y+50, GetString("MESSAGE_0110"), RGB(255, 255, 255), 0, #ALIGN_CENTER)
    MyDrawText(#POS_CREDITS+16, #POS_Y+65, "(C)", RGB(255, 255, 255), 0, #ALIGN_CENTER)
    
    ;Help
    MyDrawText(#POS_HILFE+16, #POS_Y+50, GetString("MESSAGE_0067"), RGB(255, 255, 255), 0, #ALIGN_CENTER)
    MyDrawText(#POS_HILFE+16, #POS_Y+65, "(F1)", RGB(255, 255, 255), 0, #ALIGN_CENTER)
    
    ;Options 
    MyDrawText(#POS_LOAD+16, #POS_Y+50, GetString("MESSAGE_0076"), RGB(255, 255, 255), 0, #ALIGN_CENTER)
    MyDrawText(#POS_LOAD+16, #POS_Y+65, "(F9)", RGB(255, 255, 255), 0, #ALIGN_CENTER)
    
    ;Quit
    MyDrawText(#POS_ENDE+16, #POS_Y+50, GetString("MESSAGE_0111"), RGB(255, 255, 255), 0, #ALIGN_CENTER)
    MyDrawText(#POS_ENDE+16, #POS_Y+65, "(Q)", RGB(255, 255, 255), 0, #ALIGN_CENTER) 

    ;testing
    ;DisplayRGBFilter(100, 100, 200, 50, 0, 0, 128)

    end_screen()
    
  Until GameState <> #GAMESTATE_MAIN_MENU
  
  
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 224
; FirstLine = 171
; Folding = -
; Markers = 256
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby_2.8.2.exe
; DisableDebugger
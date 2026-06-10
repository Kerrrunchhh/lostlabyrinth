;
; ------------------------------------------------------------
;
;   magic.pbi
;   Routines for magic, spells and enchantments
;
; ------------------------------------------------------------
;

Structure SpellEntry
  SpellID.w
  Name.s
  Level.b
EndStructure

; -------------------------------------------------------------------------------
Procedure SpawnExplosion(*Player.character_data, xPos.w, yPos.w, Amount.w = 2, Graphic.w = #FIELD_FIRE3, Size.b = 1)
  Protected x.w, y.w, i.i
  
  For i = 5 To 8
    If IsOnScreen(xPos+neighbour(i)\x*Size, yPos+neighbour(i)\y*Size, *CurrentPlayer)
      ;Explosion
      LabyPlaySound(#SOUND_FIREBALL)
  
      ;Draw the explosion
      For x = -Size To Size
        For y = -Size To Size
          DrawTile(0, Graphic, 6 + xPos-*CurrentPlayer\character_x+x, 6 + yPos-*CurrentPlayer\character_y+y, 32, 32)
        Next y
      Next x
      
      EndScreenDelay(Options\delay_animation)
      
      Break
    EndIf
  Next i
  
  
  If Not *Player ;caused by monster
    ;Damage all players in the explosion
    ForEach PlayerList()
      ;skip dead players
      If PlayerList()\Status <> #PLAYERSTATUS_ALIVE Or Not PlayersOnSameLevel(PlayerList(), *CurrentPlayer)
        Continue
      EndIf
    
      ;Is he inside the explosion?
      If PlayerList()\character_x >= xPos-1 And PlayerList()\character_x <= xPos+1 And PlayerList()\character_y >= yPos-1 And PlayerList()\character_y <= yPos+1
        DamagePlayer(PlayerList(), Amount, #DAMAGE_TYPE_FIRE, #ROD_EXPLOSION)
      EndIf
    
    Next
  EndIf
  
  ;Now do all monsters
  For x = -Size To Size
    For y = -Size To Size
      If ValidLevelBounds( xPos+x, yPos+y, PlayerGetInLevel(*CurrentPlayer) )
        DamageTile(xPos+x, yPos+y, PlayerGetInLevel(*CurrentPlayer), Amount, #DAMAGE_TYPE_FIRE, #False)
      EndIf
    Next
  Next
EndProcedure


; -------------------------------------------------------------------------------
Procedure SpawnRay(*Player.character_data, xPos.w, yPos.w, xDir.w, yDir.w, Amount.w, Graphic.w = #FIELD_SNOW)
  Protected x_r.w = xPos - *Player\character_x
  Protected y_r.w = yPos - *Player\character_y
  Protected i.w, player.w
  
  LabyPlaySound(#SOUND_WIND)
  
  For i = 1 To xdir*x_r + ydir*y_r
    DrawTile(0, Graphic, 6 + i*xdir, 6 + i*ydir, 32, 32)
  Next
  
  EndScreenDelay(Options\delay_animation)
  
  ;Damage all players in the explosion
  ForEach PlayerList()
    
    ;skip dead players
    If PlayerList()\Status <> #PLAYERSTATUS_ALIVE Or Not PlayersOnSameLevel(*Player, PlayerList())
      Continue
    EndIf
    
    ;Is he inside line of fire?
    For i = 1 To xdir*x_r + ydir*y_r
      If PlayerList()\character_x = *Player\character_x+i*xdir And PlayerList()\character_y = *Player\character_y+i*ydir
        DamagePlayer(PlayerList(), 2, #DAMAGE_TYPE_ICE, #ROD_FREEZING)
      EndIf
    Next
    
  Next
  
  ;Damage monsters
  For i = 1 To xdir*x_r + ydir*y_r
    DamageTile(*Player\character_x+i*xdir, *Player\character_y+i*ydir, PlayerGetInLevel(*Player), Amount, #DAMAGE_TYPE_ICE)
  Next
EndProcedure

; --------------------------------------------------------------------------------------------
Procedure TeleportPlayer(*Player.character_data, xPosition.w, yPosition.w, LevelID.w, DungeonID.w)
  Protected j.w, i.w
  
  ;Play LabyPlaySound effect while spell effects are animating
  LabyPlaySound(#SOUND_SUCCESS)
  
  ;Redraw screen before the teleport
  laby_screen()
  
  ;Glimmering effect when entering the old porter
  sternchen(156,156,4)
  
  ;Teleport player to anchor
  *Player\character_x = xPosition
  *Player\character_y = yPosition
  *Player\Dungeon = DungeonID
  *Player\Level = LevelID
  
  ;Redraw screen after the teleport
  laby_screen()
  
  ;Glimmering effect when exiting the new porter
  sternchen(156,156,4)
EndProcedure


; --------------------------------------------------------------------------------------------
Procedure.b CastAnchorSpell(*Player.character_data, xPosition.w, yPosition.w, *Level.World)
  Protected Success.b = #False, Selected.b
  Protected.i x, y, i, j, k
  Protected Title$
  
  ;Build title string
  Title$ = GetString( spells(#SPELL_CREATE_ANCHOR)\hash + "_name" ) + "?"
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ;Keyboard input for the options buttons
    OptionKeyboard(1)
    
    ;Right mousebutton to abort
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      MouseInput\RightButton_wait_release = #True
      Break
    EndIf
    
    If something_changed
      Protected *AnchorLevel.World
      
      ClearScreen(0)
      draw_plain_frame()
      MyFrontColor(RGB(255,255,255))  ;white
      
      ;Title text + icon
      MyDrawText(320, 25, Title$, #PB_Default, 0, #ALIGN_CENTER)
      
      ;Background
      DisplayTransparentSprite(#SPRITE_TILESET_FSI30, 452-SpriteWidth(#SPRITE_TILESET_FSI30)/2, 75)
      
      ;Abort button (N key)
      If DoButton(#BUTTON_ABORT, #POS_NAME_EXIT_BUTTON_X, #POS_NAME_EXIT_BUTTON_Y, #PB_Key_N)
        Break
      EndIf
      
      x = 20
      y = 150
      
      ;Place teleporter Exit?
      If DoOptionsButton(x, y, GetString("MESSAGE_0634"), "", Selected, 0)
        
        With *Player\AnchorExit
          
          ;First destroy old exit if needed
          If \Valid
            *AnchorLevel.World = Game\DungeonList(\DungeonID)\LevelList(Str(\LevelID))
            If GetTile(\Pos\x, \Pos\y, *AnchorLevel)\Foreground = #FIELD_ANCHOR_EXIT
              ClearTile(\Pos\x, \Pos\y, *AnchorLevel)
            EndIf  
          EndIf
        
          ;Place new exit
          SetTile(xPosition, yPosition, *Level, GetTile(xPosition, yPosition, *Level)\Background, #FIELD_ANCHOR_EXIT, 0, *Player\PlayerID)
          \Valid = #True
          \DungeonID = *Level\DungeonID
          \LevelID = *Level\LevelID
          \pos\x = xPosition
          \pos\y = yPosition
        EndWith
        
        Success = #True
        Break
      EndIf
      DrawTile(0, #FIELD_ANCHOR_EXIT, 0, 0, x+#OPTION_BUTTON_WIDTH, y+72) 
      y + 32
      
      ;Exit current position
      MyFrontColor(RGB(128,128,128))
      If *Player\AnchorExit\Valid
        MyDrawText(x, y, Game\DungeonList(*Player\AnchorExit\DungeonID)\DungeonName + " " + GetString("MESSAGE_0525") + " " + Str(*Player\AnchorExit\LevelID))
      Else
        MyDrawText(x, y, GetString("MESSAGE_0633"))
      EndIf
      y + 40
      
      
      ;Place teleporter Entrance?
      If DoOptionsButton(x, y, GetString("MESSAGE_0634"), "", Selected, 1)
        
        With *Player\AnchorEntrance
          
          ;First destroy old entrance if needed
          If \Valid
            *AnchorLevel.World = Game\DungeonList(\DungeonID)\LevelList(Str(\LevelID))
            If GetTile(\Pos\x, \Pos\y, *AnchorLevel)\Foreground = #FIELD_ANCHOR_ENTRANCE
              ClearTile(\Pos\x, \Pos\y, *AnchorLevel)
            EndIf  
          EndIf
        
          ;Place new entrance
          SetTile(xPosition, yPosition, *Level, GetTile(xPosition, yPosition, *Level)\Background, #FIELD_ANCHOR_ENTRANCE, 0, *Player\PlayerID)
          \Valid = #True
          \DungeonID = *Level\DungeonID
          \LevelID = *Level\LevelID
          \pos\x = xPosition
          \pos\y = yPosition
        EndWith
        
        Success = #True
        Break
      EndIf
      DrawTile(0, #FIELD_ANCHOR_ENTRANCE, 0, 0, x+#OPTION_BUTTON_WIDTH, y+72) 
      y + 32
      
      ;Entrance current position
      MyFrontColor(RGB(128,128,128))
      If *Player\AnchorEntrance\Valid
        MyDrawText(x, y, Game\DungeonList(*Player\AnchorEntrance\DungeonID)\DungeonName + " " + GetString("MESSAGE_0525") + " " + Str(*Player\AnchorEntrance\LevelID))
      Else
        MyDrawText(x, y, GetString("MESSAGE_0633"))
      EndIf
      y + 40
      
      end_screen()
    EndIf ; something_changed
    
  ForEver
  
  ProcedureReturn Success
  
EndProcedure

; --------------------------------------------------------------------------------------------
Procedure GenocideMonster( MonsterID.w )
  Protected Success.b, Status.b
  Protected.i x, y, i, k
  Protected Title$
  
  ;Build title string
  Title$ = GetString( spells(#SPELL_GENOCIDE)\hash + "_name" ) + " " + GetString( monster(MonsterID)\hash ) + "?"
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ;Right mousebutton to abort
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      MouseInput\RightButton_wait_release = #True
      status = 1
    EndIf
    
    If something_changed
      
      ClearScreen(0)
      draw_plain_frame()
      MyFrontColor(RGB(255,255,255))  ;white
      
      ;Title text + icon
      MyDrawText(320, 25, Title$, #PB_Default, 0, #ALIGN_CENTER)
      DisplayTransparentSprite(monster(MonsterID)\sprite, 320 - MyTextWidth(Title$)/2 - 32, 15)
      
      ;Background
      DisplayTransparentSprite(#SPRITE_TILESET_END, 425-SpriteWidth(#SPRITE_TILESET_END)/2, 75)
      
      ;Abort button (N key)
      If DoButton(#BUTTON_ABORT, #POS_NAME_EXIT_BUTTON_X - 125, #POS_NAME_EXIT_BUTTON_Y, #PB_Key_N)
        Status = 1
      EndIf
      
      ;OK button (Y key)
      If DoButton(#BUTTON_OK, #POS_NAME_EXIT_BUTTON_X, #POS_NAME_EXIT_BUTTON_Y, #PB_Key_Y)
        Status = 2
      EndIf
      
      ;Draw all monsters that are already extinct
      x = 32
      y = 75
      
      MyDrawText(x, y, GetString("MESSAGE_0839"), RGB(255, 50, 50))
      y + 32
      
      ForEach Game\ExtinctMonsters()
        Protected ExtinctMonsterID.w = Game\ExtinctMonsters()
        DisplayTransparentSprite(monster(ExtinctMonsterID)\sprite, x, y)
        MyDrawText(x + SpriteWidth(monster(ExtinctMonsterID)\sprite), y, GetString(monster(ExtinctMonsterID)\hash ))
        y + 32
        
        If y > 450
          y = 75
          x + 150
        EndIf
      Next
      
      end_screen()
    EndIf ; something_changed
    
  Until status > 0
  
  ;Try to genocide?
  If status = 2
    
    ;Tell what happens
    LabyPlaySound(#SOUND_HOWL)
    AddMessage(*CurrentPlayer, GetString(monster(MonsterID)\hash) + GetString("MESSAGE_0838"), #COLOR_RED)
    
    Protected mimic.w
    Select monster( MonsterID )\hash
      Case "monsters/mimic/"
        mimic = #FIELD_MIMIC
      Case "monsters/mimic_blue/"
        mimic = #FIELD_MIMIC_BLUE
      Case "monsters/mimic_green/"
        mimic = #FIELD_MIMIC_GREEN
      Default
        mimic = 0
    EndSelect
        
    ;Loop through every level and remove the monster from game
    For i = 1 To ArraySize( Game\DungeonList() )
      
      ForEach Game\DungeonList(i)\LevelList()
        Protected *Monster.monster_type
        Protected *Level.World = Game\DungeonList(i)\LevelList()
        Protected Key$
        LoadingScreen("Exterminating dungeon: " + Game\DungeonList(*Level\DungeonID)\DungeonName, "Level " + Str(*Level\DungeonLevel))
        
        With *Level
          For k = 0 To \Size * \Size
            *Monster = \Tiles(k)\Monster
            If *Monster And *Monster\number = MonsterID
              RemoveMonster(*Monster\x, *Monster\y, *Level)
            EndIf
          Next k

          ;special mimic code because mimic starts as a tile type
          If mimic 
            For k = 0 To \Size * \Size
              If \Tiles(k)\foreground = mimic
                \Tiles(k)\foreground = 0
              EndIf
            Next k
          EndIf 
        EndWith
        
      Next Game\DungeonList(i)\LevelList()
    Next i
    
    ;Now make them extinct!
    Key$ = monster(MonsterID)\hash
    Game\ExtinctMonsters(Key$) = MonsterID
    
    ;also remove those monsters from inside the temporal rift
    ForEach TemporalRift()
      If TemporalRift()\Monster\number = MonsterID
        DeleteElement(TemporalRift())
      EndIf
    Next
    Success = #True
  EndIf
  
  ProcedureReturn Success
  
EndProcedure

; --------------------------------------------------------------------------------------------
Procedure PlayerGetSpellWeaving(*Player.character_data)
  
  Shared item_spell
  
  If item_spell > 0
    ProcedureReturn 1
  EndIf

  ;Make sure value is between 1 and 9
  *Player\spellweaving = Limit(*Player\spellweaving, 1, 9)    
  
  ProcedureReturn *Player\spellweaving
  
EndProcedure
; --------------------------------------------------------------------------------------------
Procedure resists_banish(monsterID)
  
 If MonsterHasTrait(monsterID, #MONSTERABILITY_BOSSMONSTER) Or
   (monster(monsterID)\banishResistance > 99)
   ProcedureReturn #True
 EndIf
 
 If monster(monsterID)\banishResistance > 0
   If (99-MyRand(#CHANCE_MONSTER_RESIST,99)) < monster(monsterID)\banishResistance
     ProcedureReturn #True
   EndIf
 EndIf
 
  ProcedureReturn #False
  
EndProcedure


; --------------------------------------------------------------------------------------------
Macro banish_monster(type)
  If select_field(#LOS_NORMAL, #PB_Any, #SELECT_MONSTER_DIRECT)
    blocked = 0
    los()            ; gibt blocked zurueck
    If blocked = 0
      special = GetCastSuccess(spell)
      If special
        *Monster.monster_type = GetTileMonster(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
        
        If *Monster
          If MonsterHasType( *Monster\number, type )
            If resists_banish(*Monster\number)
              nachricht7( ReplaceString(GetString("MESSAGE_banish_resisted"), "#m", GetString(monster(*Monster\number)\hash)), #COLOR_RED)
            Else
            
              ;humaniods get special spell effect
              If type = #TYPE_HUMAN
                LabyPlaySound(#SOUND_DEATHMAGIC)
              
                ;spell effect
                For i = 0 To 8
                  RenderScene()
                  ClipSprite(#SPRITE_TILESET_FX, i*31, 6*31, 32, 32)
                  DisplayTransparentSprite(#SPRITE_TILESET_FX, 160+spell_x*32, 160+spell_y*32)
                  EndScreenDelay(Options\delay_animation)
                Next
              
              Else
                LabyPlaySound(#SOUND_CHAOS)
                sternchen(160+spell_x*32,160+spell_y*32,3)
              EndIf
            
              KillMonster(*Monster)
            EndIf
          Else
            ;Wrong monster type
            Select(type)
              Case #TYPE_ANIMAL:  message("MESSAGE_0189",#COLOR_BLUE)
              Case #TYPE_HUMAN:   message("MESSAGE_0887",#COLOR_BLUE)
              Case #TYPE_UNDEAD:  message("MESSAGE_0190",#COLOR_BLUE)
              Case #TYPE_PLANT:   message("MESSAGE_0601",#COLOR_BLUE)
              Case #TYPE_GHOST:   message("MESSAGE_0602",#COLOR_BLUE)
              Default: message("MESSAGE_1049", #COLOR_BLUE)
            EndSelect
          EndIf
        Else
          message("MESSAGE_0600", #COLOR_BLUE)
        EndIf
      EndIf
    Else
      message("MESSAGE_0233", #COLOR_BLUE)
    EndIf
  EndIf
EndMacro

; ------------------------------------------------------------------------------------------

Procedure PlayerHasSpellSchool(*Player.character_data, School.b)
  
  ;Check between the normal schools of magic
  Select School
    Case #SCHOOL_BASIC
      ProcedureReturn Bool(Not *Player\SkillsKnown[#SKILL_KEINE_BASISMAGIE])     ;return not equals true
      
    Case #SCHOOL_EARTH 
      ProcedureReturn *Player\SkillsKnown[#SKILL_ERDMAGIE] | *Player\SkillsKnown[#SKILL_ELEMENTARMAGIE]
      
    Case #SCHOOL_FIRE 
      ProcedureReturn *Player\SkillsKnown[#SKILL_FEUERMAGIE] | *Player\SkillsKnown[#SKILL_ELEMENTARMAGIE]
      
    Case #SCHOOL_WATER
      ProcedureReturn *Player\SkillsKnown[#SKILL_WASSERMAGIE] | *Player\SkillsKnown[#SKILL_ELEMENTARMAGIE]
      
    Case #SCHOOL_AIR
      ProcedureReturn *Player\SkillsKnown[#SKILL_LUFTMAGIE] | *Player\SkillsKnown[#SKILL_ELEMENTARMAGIE]
      
    Case #SCHOOL_BLACK
      ProcedureReturn *Player\SkillsKnown[#SKILL_SCHWARZE_MAGIE]
      
    Case #SCHOOL_DRUID
      ProcedureReturn *Player\SkillsKnown[#SKILL_DRUIDENMAGIE]
      
    Case #SCHOOL_STAR
      ProcedureReturn *Player\SkillsKnown[#SKILL_STERNENMAGIE]
      
    Case #SCHOOL_WHITE
      ProcedureReturn *Player\SkillsKnown[#SKILL_WEISSE_MAGIE]
      
    Case #SCHOOL_BARD
      ProcedureReturn *Player\SkillsKnown[#SKILL_ZAUBERLIEDER]
      
    Case #SCHOOL_ILLUSION
      ProcedureReturn *Player\SkillsKnown[#SKILL_ILLUSIONSMAGIE]
      
    Case #SCHOOL_HIGH
      ProcedureReturn *Player\SkillsKnown[#SKILL_HOHE_MAGIE]
      
    Case #SCHOOL_WITCH
      ProcedureReturn *Player\SkillsKnown[#SKILL_HEXEREI]
      
    Case #SCHOOL_WARLOCK
      ProcedureReturn *Player\SkillsKnown[#SKILL_WARLOCK]
      
    Case #SCHOOL_TIME
      ProcedureReturn *Player\SkillsKnown[#SKILL_TIME_MAGIC]
      
    Case #SCHOOL_SUMMON
      ProcedureReturn *Player\SkillsKnown[#SKILL_BESCHWOERER]

    Case #SCHOOL_FREE
      ProcedureReturn *Player\SkillsKnown[#SKILL_FREIE_MAGIE]
      
    Case #SCHOOL_SCROLL
      ProcedureReturn *Player\SkillsKnown[#SKILL_SCROLLORE]
      
    Case #SCHOOL_ALL, #SCHOOL_FAVOURITE
      ProcedureReturn #True
      
  EndSelect
  
  ProcedureReturn #False
EndProcedure

; --------------------------------------------------------------------------------------------
Procedure botch(SpellID.w)
  Protected j.w, i.w
  Protected amount.w
  
  LabyPlaySound(#SOUND_BOTCH)
  message("MESSAGE_0979",#COLOR_BLUE)
  For j = 1 To 3
    For i = 0 To 7
      RenderScene()
      ClipSprite(#SPRITE_TILESET_FX, i*31, 7*31+4, 31, 31)
      DisplayTransparentSprite(#SPRITE_TILESET_FX, 160, 160)
      EndScreenDelay()
    Next
  Next
  ; lvl:  1, 2 ->  1 + 0 + 0-1 = 1 - 2
  ; lvl:  3, 4 ->  1 + 1 + 0-2 = 2 - 4
  ; lvl:  5, 6 ->  1 + 1 + 0-3 = 2 - 5
  ; lvl:  7, 8 ->  1 + 2 + 0-4 = 3 - 7
  ; lvl:  9,10 ->  1 + 2 + 0-5 = 3 - 8
  ; lvl: 11,12 ->  1 + 3 + 0-6 = 4 - 10
  ; lvl: 13,14 ->  1 + 3 + 0-7 = 4 - 11
  ; lvl: 15 ->     1 + 4 + 0-8 = 5 - 13
  Protected rng_select = #CHANCE_SPELL_01 - 1 + spells(SpellID)\level
  If spells(SpellID)\school = -1 ;special spells might have uncommon level values
    rng_select = #CHANCE_SPELL_01
  EndIf
  
  If MyRand(rng_select,1)
    ;damge player  
    amount = 1 + (spells(SpellID)\level+1) /4  + MyRand(rng_select,(spells(SpellID)\level+1) /2)
    DamagePlayer( *CurrentPlayer, amount, #DAMAGE_TYPE_TRUE, #ROD_BOTCH )
  Else
    ;reduce cast ability
    LabyPlaySound(#SOUND_HUH)
    amount = *CurrentPlayer\SpellsKnown[SpellID] & 127
    amount = Min(amount, 10) ;success rate - 10 , stop at 0
    *CurrentPlayer\SpellsKnown[SpellID] - amount
    message("MESSAGE_Botch2",#COLOR_RED)
  EndIf
EndProcedure

; ------------------------------------------------------------------------------------------------------------------
;Convert a spell school number to the appropiate skill it belongs to
Procedure SchoolToSkill(School.b)
  
  Select School
      
    Case #SCHOOL_AIR
      ProcedureReturn #SKILL_LUFTMAGIE
      
    Case #SCHOOL_BARD
      ProcedureReturn #SKILL_ZAUBERLIEDER
      
    Case #SCHOOL_BLACK
      ProcedureReturn #SKILL_SCHWARZE_MAGIE
      
    Case #SCHOOL_DRUID
      ProcedureReturn #SKILL_DRUIDENMAGIE
      
    Case #SCHOOL_EARTH
      ProcedureReturn #SKILL_ERDMAGIE
      
    Case #SCHOOL_FIRE
      ProcedureReturn #SKILL_FEUERMAGIE
      
    Case #SCHOOL_HIGH
      ProcedureReturn #SKILL_HOHE_MAGIE
      
    Case #SCHOOL_ILLUSION
      ProcedureReturn #SKILL_ILLUSIONSMAGIE
      
    Case #SCHOOL_STAR
      ProcedureReturn #SKILL_STERNENMAGIE
      
    Case #SCHOOL_SUMMON
      ProcedureReturn #SKILL_BESCHWOERER
      
    Case #SCHOOL_TIME
      ProcedureReturn #SKILL_TIME_MAGIC
      
    Case #SCHOOL_WARLOCK
      ProcedureReturn #SKILL_WARLOCK
      
    Case #SCHOOL_WATER
      ProcedureReturn #SKILL_WASSERMAGIE
      
    Case #SCHOOL_WHITE
      ProcedureReturn #SKILL_WEISSE_MAGIE
      
    Case #SCHOOL_WITCH
      ProcedureReturn #SKILL_HEXEREI
      
    Case #SCHOOL_FREE
      ProcedureReturn #SKILL_FREIE_MAGIE
      
    Case #SCHOOL_SCROLL
      ProcedureReturn #SKILL_SCROLLORE
      
      ;No skill associated with this school (#SCHOOL_ALL or #SCHOOL_BASIC for example)
    Default
      ProcedureReturn #False
      
  EndSelect
  
EndProcedure

; ------------------------------------------------------------------------------------------
Procedure.s GetSchoolName(School.b, GetLanguage.b = #PB_Default)
  
  ;Get default language?
  If GetLanguage = -1
    GetLanguage = language
  EndIf
  
  ;Return message
  Select School
      
    Case #SCHOOL_ALL
      ProcedureReturn Translations(GetLanguage)\hashmap("MESSAGE_0146")
      
    Case #SCHOOL_BASIC
      ProcedureReturn Translations(GetLanguage)\hashmap("MESSAGE_0885")
      
    Case #SCHOOL_FAVOURITE
      ProcedureReturn Translations(GetLanguage)\hashmap("MESSAGE_0774")
      
    Default
      ProcedureReturn GetString(skills(SchoolToSkill(School))\hash + "_name" )
      
  EndSelect
  
EndProcedure

; ------------------------------------------------------------------------------------------
Procedure DrawSpellSchoolIcon(School.b, x.w, y.w, Selected.b)
  Protected ClipX.w, ClipY.w
  
  ;Determine clipping
  Select School
      
    Case #SCHOOL_AIR
      ClipX = 0*19
      
    Case #SCHOOL_ALL
      ClipX = 1*19
      
    Case #SCHOOL_BARD
      ClipX = 2*19
      
    Case #SCHOOL_BASIC
      ClipX = 3*19
      
    Case #SCHOOL_BLACK
      ClipX = 4*19
      
    Case #SCHOOL_DRUID
      ClipX = 5*19
      
    Case #SCHOOL_EARTH
      ClipX = 6*19
      
    Case #SCHOOL_FIRE
      ClipX = 7*19
      
    Case #SCHOOL_HIGH
      ClipX = 8*19
      
    Case #SCHOOL_ILLUSION
      ClipX = 9*19
      
    Case #SCHOOL_STAR
      ClipX = 10*19
      
    Case #SCHOOL_WARLOCK
      ClipX = 11*19
      
    Case #SCHOOL_WATER
      ClipX = 12*19
      
    Case #SCHOOL_WHITE
      ClipX = 13*19
      
    Case #SCHOOL_WITCH
      ClipX = 14*19
      
    Case #SCHOOL_SCROLL
      ClipX = 15*19
      
    Case #SCHOOL_SUMMON
      ClipX = 16*19
      
    Case #SCHOOL_FAVOURITE
      ClipX = 17*19
      
    Case #SCHOOL_FREE
      ClipX = 18*19
      
    Case #SCHOOL_TIME
      ClipX = 19*19

    Default ;no valid school
      ProcedureReturn #False
  EndSelect
  
  ;Highlight yellow?
  If Selected
    ClipY = 15
  EndIf
  
  ;Now draw the sprite
  ClipSprite(#SPRITE_ICONS, ClipX, ClipY, 16, 16)
  DisplayTransparentSprite(#SPRITE_ICONS, x, y)
  
EndProcedure

; ------------------------------------------------------------------------------------------

Procedure DescribeSpell(*Player.character_data, x.w, y.w, SpellID.w, MaxWidth.w)
  Protected manacost.w = GetSpellCost(*Player, SpellID)
  Protected xadd.w = MaxWidth-50
  Protected CanCastSpell.b = #True
  Protected Color.l
  Protected Type$
  Protected *Level.World = PlayerGetInLevel(*Player)
  
  ClipSprite(#SPRITE_CLEANER, 0, 0, MaxWidth, 370)
  DisplayTransparentSprite(#SPRITE_CLEANER, x, y)
  
  ;White text
  MyFrontColor(RGB(255,255,255))
  
  ;Spell name is red if we cant cast it
  If *Player\Mana < manacost And IsValidCastLimit(*Player, SpellID, *Level)
    Color = RGB(255, 0, 0)
  Else
    Color = RGB(255, 255, 100)
  EndIf
  
  ;Spell name
  MyDrawText(x, y, GetString( spells(SpellID)\hash + "_name" ), Color)
  y + 15
  
  ;Spell description
  MyDrawText(x+32, y, GetString( spells(SpellID)\hash + "_text" ), #PB_Default, MaxWidth-32)
  Protected t_h.w = Max(MyTextHeight(GetString( spells(SpellID)\hash + "_text" ),MaxWidth-32),32)
  DrawSpellIcon(x, y-16+t_h/2, SpellID, 0)
  y + t_h
  
  ;Spell Level
  Type$ = GetSchoolName(spells(SpellID)\school) + " " + Str(spells(SpellID)\level)
  MyDrawText(x, y, GetString("PLAYER_STAT_10"), RGB(255,255,255))
  DrawSpellSchoolIcon(spells(SpellID)\school, x+xadd-MyTextWidth(Type$)+10, y, #False)
  MyDrawText(x+xadd-MyTextWidth(Type$)+30, y, Type$, RGB(255,255,255))
  y + 15
  
  ;Mana cost
  If *Player\Mana < manacost
    MyFrontColor(RGB(255,0,0))      ;red
  EndIf
  MyDrawText(x,y,GetString("MESSAGE_0101"))
  MyDrawText(x+xadd,y,Str(spells(SpellID)\cost) +" ("+ Str(manacost) +")")
  
  ;White text
  MyFrontColor(RGB(255,255,255))
  
  ;Power Level
  y = y + 15
  MyDrawText(x,y,GetString("MESSAGE_0091"))
  MyDrawText(x+xadd,y,Str(*Player\Power_score) +" ("+ Str(PlayerGetSpellPower(*Player, SpellID)) +")")
  
  ;Duration
  y = y + 15
  MyDrawText(x,y,GetString("MESSAGE_0102"))
  If spells(SpellID)\duration = #META_MAGIC
    MyDrawText(x+xadd,y,"1*")
  ElseIf spells(SpellID)\duration = #ENDLESS
    MyDrawText(x+xadd,y,GetString("MESSAGE_0951"))
  ElseIf spells(SpellID)\duration = 0
    MyDrawText(x+xadd,y,"---")
  Else
    Protected duration.w = spells(SpellID)\duration*PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
    If PlayerHasEnchantment(*Player, #SPELL_EXTEND_2)
      duration = duration * 2
    EndIf
    
    If *Player\SkillsKnown[#SKILL_BESTAENDIGKEIT]
      duration = duration * 2
    EndIf
    
    If *Player\SkillsKnown[#SKILL_KURZE_MAGIE]
      duration = duration / 2
    EndIf
    
    If PlayerHasCurse(*Player, #CURSE_DER_TANIS)
      duration = duration / 2
    EndIf
    MyDrawText(x+xadd,y,Str(spells(SpellID)\duration) +" ("+ Str(duration) +")")
  EndIf
  
  ;Spell chance
  y + 15
  MyDrawText(x,y,GetString("MESSAGE_0103"))
  MyDrawText(x+xadd,y,Str(PlayerGetCastChance(*Player, SpellID)))
  
  ;Max castings per level  
  If spells(SpellID)\MaxCastPerLevel
    Protected ActualSpellLimit.s
    y + 15
    
    ;Only display real cast limit if we are actually ingame
    If *Player And *Level
      
      ;red text if no casts are left this level
      If *Player Or Not IsValidCastLimit(*Player, SpellID, *Level)
        Color = RGB(255, 255, 255)
      Else
        Color = RGB(255, 0, 0)
      EndIf
      
      ;Display actual value
      Protected Key$ = Str(SpellID) + ":" + Str(*Level\DungeonID) + ":" + Str(*Level\DungeonLevel)
      Protected castcount.w = 0
      If FindMapElement(*Player\SpellLimit(),Key$)
        castcount = *Player\SpellLimit(Key$)
      EndIf

      If spells(SpellID)\MaxCastPerLevel <= #GLOBAL_SPELL_LIMIT
        MyDrawText(x, y, GetString("MESSAGE_1045"), Color, MaxWidth-50)
        ActualSpellLimit = Str(- spells(SpellID)\MaxCastPerLevel + castcount)
        MyDrawText(x+xadd,y,Str(- spells(SpellID)\MaxCastPerLevel) + " (" + ActualSpellLimit + ")", Color)
      Else
        MyDrawText(x, y, GetString("MESSAGE_1098"), Color, MaxWidth-50)
        ActualSpellLimit = Str(spells(SpellID)\MaxCastPerLevel - castcount)
        MyDrawText(x+xadd,y,Str(spells(SpellID)\MaxCastPerLevel) + " (" + ActualSpellLimit + ")", Color)
      EndIf
      
    
    ;Not inside a level... display default max
    Else
      If spells(SpellID)\MaxCastPerLevel <= #GLOBAL_SPELL_LIMIT
        ActualSpellLimit = Str(- spells(SpellID)\MaxCastPerLevel)
        MyDrawText(x, y, GetString("MESSAGE_1045"), Color, MaxWidth-50)
      Else
        ActualSpellLimit = Str(spells(SpellID)\MaxCastPerLevel)  
        MyDrawText(x, y, GetString("MESSAGE_1098"), Color, MaxWidth-50)
      EndIf
      MyDrawText(x+xadd,y,ActualSpellLimit, Color)    
      
    EndIf
  EndIf
  
  ;Attack spell that deals damage?
  If spells(SpellID)\attack Or spells(SpellID)\area 
    Protected MinDamage.w, MaxDamage.w
    
    ;Figure out damage for single target
    If Not spells(SpellID)\area 
      
      Select(spells(SpellID)\min_damage)
        Case 1: MinDamage = PlayerGetSpellPower(*Player, SpellID)
        Case 2: MinDamage = PlayerGetSpellPower(*Player, SpellID) + 1
        Case 3: MinDamage = PlayerGetSpellPower(*Player, SpellID) + 2
        Case 4: MinDamage = PlayerGetSpellPower(*Player, SpellID) * 2
        Case 5: MinDamage = PlayerGetSpellPower(*Player, SpellID) * 3
        Case 6: MinDamage = PlayerGetSpellPower(*Player, SpellID) * 4
        Default: MinDamage = PlayerGetSpellPower(*Player, SpellID)
      EndSelect
      
      Select(spells(SpellID)\max_damage)
        Case 1: MaxDamage = PlayerGetSpellPower(*Player, SpellID) + 2
        Case 2: MaxDamage = PlayerGetSpellPower(*Player, SpellID) * 2
        Case 3: MaxDamage = PlayerGetSpellPower(*Player, SpellID) * 2 + 1
        Case 4: MaxDamage = PlayerGetSpellPower(*Player, SpellID) * 2 + 2
        Case 5: MaxDamage = PlayerGetSpellPower(*Player, SpellID) * 3
        Case 6: MaxDamage = PlayerGetSpellPower(*Player, SpellID) * 4
        Case 7: MaxDamage = PlayerGetSpellPower(*Player, SpellID) * 6
        Default: MaxDamage = PlayerGetSpellPower(*Player, SpellID) + 2
      EndSelect
      
      ;Damage for area spells
    Else
      Select (spells(SpellID)\min_damage)
        Case 1: MinDamage = PlayerGetSpellPower(*Player, SpellID)
        Case 2: MinDamage = PlayerGetSpellPower(*Player, SpellID) * 2
        Case 3: MinDamage = PlayerGetSpellPower(*Player, SpellID) * 3
        Default: MinDamage = PlayerGetSpellPower(*Player, SpellID)
      EndSelect
      
      Select (spells(SpellID)\max_damage)
        Case 1: MaxDamage = PlayerGetSpellPower(*Player, SpellID) * 2
        Case 2: MaxDamage = PlayerGetSpellPower(*Player, SpellID) * 3
        Case 3: MaxDamage = PlayerGetSpellPower(*Player, SpellID) * 4
        Default: MaxDamage = PlayerGetSpellPower(*Player, SpellID) * 2
      EndSelect
    EndIf
    
    ;Apply weaving
    MinDamage * PlayerGetSpellWeaving(*Player)
    MaxDamage * PlayerGetSpellWeaving(*Player)
    
    ;Write damage
    y + 35
    MyDrawText(x, y,GetString("MESSAGE_0088"))
    MyDrawText(x+xadd, y, Str(MinDamage) + "-" + Str(MaxDamage))
  EndIf
  
  
  ;Summoning spell?
  If spells(SpellID)\summoning
    Protected SpellPower.w = PlayerGetSpellPower(*Player, SpellID)
    Protected BonusFactor.f
    
    ;+10% HP per spell point
    BonusFactor = 1.0 + (SpellPower / 10.0)       
    
    y + 35
    MyDrawText(x, y, GetString("PLAYER_STAT_4") + " " + Str(Int(creature(spells(SpellID)\summoning)\LifePoints * BonusFactor)) )
    y + 15
    MyDrawText(x, y, GetString("PLAYER_STAT_1") + " " + Str(creature(spells(SpellID)\summoning)\Attack + SpellPower/3))
    y + 15 
    MyDrawText(x, y, GetString("MESSAGE_0088") + " " + Str(creature(spells(SpellID)\summoning)\schaden_min*BonusFactor) + "-" + Str(creature(spells(SpellID)\summoning)\schaden_max*BonusFactor))
    y + 15
    MyDrawText(x, y, GetString("PLAYER_STAT_5") + " " + Str(creature(spells(SpellID)\summoning)\Speed+ SpellPower/3))
    
    If spells(SpellID)\summoning = #CREATURE_STARFEARIE
      y + 15
      MyDrawText(x, y, GetString("MESSAGE_0761"))
    EndIf
    If spells(SpellID)\summoning = #CREATURE_DRAGON
      y + 15
      MyDrawText(x, y, GetString("MESSAGE_0762"))
    EndIf
  EndIf
  
  ;Shapechanging?
  If spells(SpellID)\shapechanging
    Protected schutz_min, schutz_max, akt_maxspeed, akt_schleichen, sicht 
    Protected LifePercent$, Strength$, Dexterity$
    
    Select SpellID
      Case #SPELL_BATSHAPE,#SPELL_BATSHAPE_VAMPIRE:
        schutz_min = 0
        schutz_max = 4
        akt_maxspeed = 10
        akt_schleichen = 70
        sicht = 8
        LifePercent$ = "-66%"
        Dexterity$ = "+6"
        Strength$ = "-8"
      Case #SPELL_WOLFSHAPE:
        schutz_min = 1
        schutz_max = 6
        akt_maxspeed = 10
        sicht = 5
        LifePercent$ = "+0%"
        Dexterity$ = "+4"
        Strength$ = "+2"
      Case #SPELL_BIRDSHAPE:
        schutz_min = 0
        schutz_max = 5
        akt_maxspeed = 14
        akt_schleichen = 70
        sicht = 7
        LifePercent$ = "-66%"
        Dexterity$ = "+4"
        Strength$ = "-8"
      Case #SPELL_CATSHAPE:
        schutz_min = 1
        schutz_max = 6
        Dexterity$ = "+8"
        Strength$ = "-4"
        akt_maxspeed = 10
        akt_schleichen = 70
        sicht = 6
        LifePercent$ = "-50%"
      Case #SPELL_DRAGONSHAPE:
        schutz_min = 3
        schutz_max = 12
        akt_maxspeed = 5
        akt_schleichen = 0
        sicht = 4
        LifePercent$ = "+300%"
        Dexterity$ = "-5"
        Strength$ = "+20"
    EndSelect
    
    y + 35
    MyDrawText(x, y, GetString("MESSAGE_0757") + LifePercent$)
    y + 15
    MyDrawText(x ,y, GetString("MESSAGE_0087") + " " + Str(schutz_min) + "-" + Str(schutz_max))
    y + 15
    MyDrawText(x, y, GetString("PLAYER_STAT_2")+ " " + Dexterity$ + " " + GetString("PLAYER_STAT_3") + " " + Strength$)
    y + 15
    MyDrawText(x, y, GetString("MESSAGE_0574") + ": " + Str(akt_schleichen) + "% " + GetString("MESSAGE_0760") + Str(sicht))
  EndIf
  
EndProcedure

; ------------------------------------------------------------
;makes adjustments required when ending certain enchantments
; -------------------------------------------------------------
Procedure DeleteEnchantment( *Player.character_data )
; 
  Protected adjustLife.b = #True
  Select *Player\Enchantments()\SpellID
      Case #SPELL_BATSHAPE,#SPELL_BIRDSHAPE
        *Player\Lifepoints = *Player\Lifepoints * 3
      Case #SPELL_CATSHAPE:
        *Player\Lifepoints = *Player\Lifepoints * 2
      Case #SPELL_DRAGONSHAPE:
        *Player\Lifepoints = *Player\Lifepoints / 4
      Default
        adjustLife.b = #False
  EndSelect

  If adjustLife
    PushListPosition(*Player\Enchantments())
    *Player\Enchantments()\SpellID = 0
    *Player\Lifepoints = limit(*Player\Lifepoints,1,PlayerGetMaxLife(*Player))
    PopListPosition(*Player\Enchantments())
  EndIf

  DeleteElement(*Player\Enchantments())

EndProcedure

; --------------------------------------------------------------------------------------------
;Terminates (ends) all active enchantments with the specified source
;If SpellID is #PB_Any, any spell that has no permanent duration will be terminated
;If Source is #PB_Any, enchantments from any source are terminated
Procedure TerminateEnchantment(SpellID.w, Source.w = #PB_Any, *Player.character_data = #Null)
  
  If Not *Player
    *Player = *CurrentPlayer
  EndIf
  ;Loop through each active enchantment
  ForEach *Player\Enchantments()
    With *Player\Enchantments()
      ;Is source correct?
      If (source = #PB_Any) Or (\Source = source)
        
        ;Is SpellID correct?
        If (\SpellID = SpellID) Or (SpellID = #PB_Any And \source = 0)
          DeleteEnchantment(*Player)
        EndIf
        
      EndIf
    EndWith
  Next
  
EndProcedure

; --------------------------------------------------------------

Procedure Spraygrafik(radius,dauer)
  
  Protected z.w = 5*32+15
  Protected i.w, j.w, k.w, color.l
  
  For i=1 To dauer
    MyBox(0,0,32*11,32*11,RGB(0,0,0))
    RenderScene()
    k = Random(9)
      For j=0 To 170 Step 10
        Select Random(3)
          Case 0: color = RGB(255,0,0)
          Case 1: color = RGB(0,255,0)
          Case 2: color = RGB(0,0,255)
          Case 3: color = RGB(255,255,0)
        EndSelect
        ;LineXY(z,z,z+Sin(j)*radius,z+Cos(j)*radius)
        ZoomSprite(#SPRITE_USED_FIELD, radius*2, 2)
        RotateSprite(#SPRITE_USED_FIELD, j+k, #PB_Absolute)
        DisplayTransparentSprite(#SPRITE_USED_FIELD, 7, z, 128, color)
      Next
    EndScreenDelay()
  Next
  
  ;Reset rotation
  RotateSprite(#SPRITE_USED_FIELD, 0, #PB_Absolute)

  MyBox(0,0,32*11,32*11,RGB(0,0,0))
  RenderScene()

EndProcedure

; --------------------------------------------------------------------------------------------
;Returns 0 on a fail, 1 on success and 2 on special success
Procedure GetCastSuccess( SpellID.w )
  
  Shared item_spell
  
  Protected botchfactor.b = 1
  Protected successfactor.b = 1
  Protected okay.b
  Protected spellchance.b = PlayerGetCastChance(*CurrentPlayer, SpellID)
  Protected basechance.b = *CurrentPlayer\SpellsKnown[SpellID] & 127
  
  ;casting with items improves spell ability (can be changed by moving this behind item_spell check)
  If basechance < 100 
    If *CurrentPlayer\SpellsKnown[SpellID] & #L_SCROLL
      ;scroll lore and free magic spells need longer training
      ;base chance 50 + 1x -> 50=x till 100% reached
      *CurrentPlayer\SpellsKnown[SpellID] + Min( 1, 100 - basechance )
    Else
      ;base chance 50 + 5x -> 10=x till 100% reached
      *CurrentPlayer\SpellsKnown[SpellID] + Min( 5, 100 - basechance )
    EndIf
  EndIf
  
  If item_spell ;no special success nor botching item spells
    ProcedureReturn 1
  EndIf

   
  Protected rng_select = #CHANCE_SPELL_01 - 1 + spells(SpellID)\level
  If spells(SpellID)\school = -1 ;special spells might have uncommon level values
    rng_select = #CHANCE_SPELL_01
  EndIf

  If spellchance > 99
    okay = #True
  Else
    If get_chance(rng_select) < spellchance
      ;only use get_chance if needed, to prevent skipping low values deliberately
      okay = #True
    EndIf
  EndIf
  
  ;sorcery halves the chance to botch a spell
  If *CurrentPlayer\SkillsKnown[#SKILL_SORCERY]
    botchfactor = 2
  EndIf
  
  ;Magic Training doubles chance for special success
  If *CurrentPlayer\SkillsKnown[#SKILL_MAGIELEHRE]
    successfactor = 2
  EndIf
  
  If okay ;casting successful
    If myRand(rng_select,2000*botchfactor -1) < max( 1, 21 - PlayerGetLuck(*CurrentPlayer) ) ;small chance of botching a spell remains still
      botch(SpellID)                                                ;1% with luck 1 down to 1/20 % with luck 20
      ProcedureReturn 0
    EndIf
    
    ;Special success?
    If spells(SpellID)\weavable ;only applies to spells with power scaling ability
      If MyRand(rng_select,199) < (5 + PlayerGetLuck(*CurrentPlayer)) * successfactor  ;special success
        message("MESSAGE_0737",#COLOR_GREEN)
        animate_special_success()
        ProcedureReturn 2
      EndIf
    EndIf
  Else
    If myRand(rng_select,200*botchfactor -1) < Max(1, 21-PlayerGetLuck(*CurrentPlayer)) ;chance to botch a spell is 10 times higher if it failed anyway
      botch(SpellID)                                          ;10 % with luck = 1 down to 10/20 = 0.5 % with luck 20
    Else ;normal spell failure
      LabyPlaySound(#SOUND_HUH)
      message("MESSAGE_0048",#COLOR_BLUE)
    EndIf
  EndIf
  
  ProcedureReturn okay
  
EndProcedure

; --------------------------------------------------------------------------------------------
Procedure attackspell(SpellID.w, *Player.character_data, AttackAnimation.w, SoundID.w, DamageType.b)
  Protected *Level.World = PlayerGetInLevel(*Player)
  Protected special.w = -1, i.w, j.w
  Shared spell_x, spell_y
  
  Protected select_mode.b = #SELECT_MONSTER_TILE
  If DamageType = #DAMAGE_TYPE_MAGIC
    select_mode = #SELECT_MONSTER_DIRECT
  EndIf
  If select_field(#LOS_NORMAL, #PB_Any, select_mode)
    special = GetCastSuccess(SpellID)
    If special > 0
      LabyPlaySound(SoundID)
      
      ;Animation
      If DamageType = #DAMAGE_TYPE_AIR
        For j = 1 To 5
          For i = 1 To 2
            RenderScene()
            ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40-40, 40, 39, 39)
            DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156+spell_x*32, 156+spell_y*32)
            EndScreenDelay()
          Next
        Next
      Else
        animate_projectile(AttackAnimation)
      EndIf
      
      ;Deal damage
      DamageTile(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level, damage(SpellID, special), DamageType, #True)
    EndIf
  EndIf
  
  ProcedureReturn special
EndProcedure

; --------------------------------------------------------------------------------------------
Procedure attack_area(SpellID.w, *Player.character_data, soundID.w, Effect.w, TargetEntireLevel.b, DamageType.b)
  Protected special.w = GetCastSuccess(SpellID)
  Protected actual_power.w, x.w, y.w, x1.w, x2.w, y1.w, y2.w
  Protected *Monster.monster_type
  Protected *Level.World = PlayerGetInLevel(*Player)
  Protected min_damage.w, max_damage.w
  
  If Not special
    ProcedureReturn special
  EndIf
  
  actual_power = special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)

  
  LabyPlaySound(soundID)
  
  ;Paint screen with AoE
  RenderScene()
  If Effect = 9999
    spraygrafik(8*21,10)
  ElseIf Effect = 9998
    y = 5
    For x = 1 To 20
      ;First clear sceen
      ClearScreen(0)
      
      ;Draw labyrinth
      RenderScene( y , y )
      y = - y
      ClipSprite(#SPRITE_CLEANER, 0, 0, 32, 11*32)
      DisplayTransparentSprite(#SPRITE_CLEANER, 11*32 , 0)
      ClipSprite(#SPRITE_CLEANER, 0, 0, 11*32, 32)
      DisplayTransparentSprite(#SPRITE_CLEANER, 0 , 11*32 )
      
      ;Draw the mainscreen GUI
      RenderGUI(#False, #False)
      
      ;Finish frame
      read_mouse()                        ;read input to allow mouse movement while moving
      EndScreenDelay(Options\delay_animation2*2)
    Next
  Else
    For y=1 To #MATRIX_SIZE-1
      For x=1 To #MATRIX_SIZE-1
        DrawTile(0, Effect, x, y, 1, 1)
      Next
    Next
  EndIf
  EndScreenDelay(Options\delay_animation)
  
  ;Repaint screen
  ClearScreen(0)
  RenderScene()
  RenderGUI(#False, #False)
  EndScreenDelay()
  
  ;Target whole level or only the screen?
  If TargetEntireLevel
    x1 = 0
    x2 = *Level\Size
    y1 = 0
    y2 = *Level\Size
  Else
    x1 = Max(*Player\character_x - 5, 0)
    x2 = Min(*Player\character_x + 5, *Level\Size)
    y1 = Max(*Player\character_y - 5, 0)
    y2 = Min(*Player\character_y + 5, *Level\Size)
  EndIf
  
  ;print("X:"+Str(anfang_x+*Player\character_x)+"-"+Str(ende_x+*Player\character_x)+" Y:"+Str(anfang_y+*Player\character_y)+"-"+Str(ende_y+*Player\character_y))
  ; Schaden
  Select (spells(SpellID)\min_damage)
    Case 1: min_damage.w = actual_power
    Case 2: min_damage.w = actual_power*2
    Case 3: min_damage.w = actual_power*3
    Default: min_damage.w = actual_power
  EndSelect
  Select (spells(SpellID)\max_damage)
    Case 1: max_damage.w = actual_power*2
    Case 2: max_damage.w = actual_power*3
    Case 3: max_damage.w = actual_power*4
    Default: max_damage.w = actual_power*2
  EndSelect
  
  ;Damage all tiles and any monsters on them
  For x = x1 To x2
    For y = y1 To y2
      Protected damage.w
      ;Now deal damage to the tile and anything on it
      damage = min_damage + myRand(#RNG_PLAYER_DAMAGE,max_damage-min_damage)
      DamageTile(x, y, *Level, damage, DamageType)
    Next
  Next
  
  ProcedureReturn special
EndProcedure

; --------------------------------------------------------------------------------------------
Procedure terminate_meta_magic()
  
  ForEach *CurrentPlayer\Enchantments()
    If *CurrentPlayer\Enchantments()\Duration = #META_MAGIC
      DeleteElement( *CurrentPlayer\Enchantments() )
    EndIf
  Next
  
EndProcedure
; --------------------------------------------------------------------------------------------
Procedure no_timestop(*Player.character_data)
  
  If PlayerHasEnchantment(*Player,#SPELL_TIMESTOP)
    message("MESSAGE_no_songs", #COLOR_RED)
    ProcedureReturn(#False)  
  EndIf

  ProcedureReturn(#True)  

EndProcedure

; -----------------------------------------------------------------------------
Procedure.f duration_factor()
  Protected factor.f = 1

  If spell_active(#SPELL_EXTEND_2) > 0
    factor = factor * 2
  EndIf
      
  If *CurrentPlayer\SkillsKnown[#SKILL_BESTAENDIGKEIT]
    factor = factor * 2
  EndIf
      
  If *CurrentPlayer\SkillsKnown[#SKILL_KURZE_MAGIE]
    factor = factor / 2
  EndIf
      
  If PlayerHasCurse(*CurrentPlayer, #CURSE_DER_TANIS)
    factor = factor / 2
  EndIf

  ProcedureReturn factor
EndProcedure

; --------------------------------------------------------------------------------------------
Procedure new_active_spell(SpellID.w, staerke.w, dauer.w, source.w = 0, *Player.character_data = #Null)
  Shared item_spell
  Protected *Enc.ActiveEnchantment
  
  If Not *Player
    ;PRintN("null pointer in  new_active_spell")
    *Player = *CurrentPlayer
  EndIf
  
  If source = 0 And item_spell > 0 ;mark item spells so they act differently for extend
    source = -1
  EndIf

  ;Figure out the duration for this spell
  If (dauer <> #ENDLESS) And (dauer <> #META_MAGIC)
    dauer = dauer * duration_factor()
  EndIf
  If SpellID = #SPELL_TIMESTOP
    dauer = Min(dauer,30) ;hard cap limit for balance reasons
  EndIf
  If SpellID = #SPELL_BATSHAPE_VAMPIRE
    SpellID = #SPELL_BATSHAPE
  EndIf
    
  ;remove existing enchantments if needed
  ForEach *Player\Enchantments()
    With *Player\Enchantments()
      
      ;duplicate spell ? -> simply reset duration
      If \SpellID = SpellID And \Source = source
        ;DeleteEnchantment(*Player)
        ;Continue
        \Duration = dauer
        ProcedureReturn
      EndIf
      
      ;Only allow 1 light spell at the time
      If spells(SpellID)\Light And spells(\SpellID)\Light
        DeleteElement( *Player\Enchantments() )
        Continue
      EndIf
      
      ;Only allow 1 shapechange at the time
      If spells(SpellID)\shapechanging And spells(\SpellID)\shapechanging
        ;PrintN(spells(\SpellID)\hash+" -> "+spells(SpellID)\hash)
        DeleteEnchantment(*Player)
        Continue
      EndIf
      
      ;Only allow 1 enchant creature spell
      If SpellID >= #SPELL_ENHANCE_CREATURE_1 And SpellID <= #SPELL_ENHANCE_CREATURE_4
        If \SpellID >= #SPELL_ENHANCE_CREATURE_1 And \SpellID <= #SPELL_ENHANCE_CREATURE_4
          DeleteElement( *Player\Enchantments() )
          Continue
        EndIf
      EndIf

      ;those two effects are exclusive
      If ( SpellID = #SPELL_ILLUSION And \SpellID = #SPELL_INVISIBILITY ) Or
         ( \SpellID = #SPELL_ILLUSION And SpellID = #SPELL_INVISIBILITY )
        DeleteElement( *Player\Enchantments() )
        Continue
      EndIf
      
    EndWith
  Next
  
  ;Now add the new enchantment
  *Enc = AddElement( *Player\Enchantments() )
  *Enc\SpellID = SpellID
  *Enc\Power = staerke
  *Enc\Source = source
  *Enc\Duration = dauer
  
  If SpellID = #SPELL_ILLUSION ;illusion does not work with sneaking
    *Player\schleichen = 0
  EndIf
  
  Select SpellID ;life adjustments
    Case #SPELL_BATSHAPE,#SPELL_BIRDSHAPE
      *Player\Lifepoints = *Player\Lifepoints / 3
    Case #SPELL_CATSHAPE
      *Player\Lifepoints = *Player\Lifepoints / 2
    Case #SPELL_DRAGONSHAPE
      *Player\Lifepoints = *Player\Lifepoints * 4
  EndSelect

  GenerateEffectList(*Player)
EndProcedure

; --------------------------------------------------------------------------------------------
Procedure CreatureGetSummoner(*Creature.character_data)
  
  ;Are we not a creature?
  If Not *Creature\creature_typ
    ProcedureReturn *Creature
  EndIf
  
  ;Loop through players to find our master
  ForEach PlayerList()
    
    ;Skip other creatures
    If PlayerList()\creature_typ
      Continue
    EndIf
    
    ;Is this player our master?
    If *Creature\PlayerID =  PlayerList()\PlayerID
      ProcedureReturn PlayerList()
    EndIf
    
  Next    
    
  ;Should never happen unless we do not have a summoner
  LOG_WARNING("Could not find summoner for creature!")
  ProcedureReturn *Creature  
EndProcedure
 
; --------------------------------------------------------------------------------------------
Procedure SummonCreature(*Summoner.character_data, typ.w, SpellPower.w)
  
  Shared spell_x, spell_y
  Protected i.w, j.w
  Protected scroll_known.w
  Protected *Creature.character_data = #Null
  Protected *current_save.character_data = *CurrentPlayer

  ForEach PlayerList()
    If PlayerList()\PlayerID = *Summoner\PlayerID And PlayerList()\creature_typ
      *Creature = PlayerList()
      ;blank status vars
      *Creature\Hunger = 0
      *Creature\Durst = 0
      *Creature\krankheit = 0
      *Creature\krankheitdauer = 0
      *Creature\poison = 0
      *Creature\verhungern = 0
      *Creature\verdursten = 0
      *Creature\betrunken = 0
      ;FillMemory(*Creature, SizeOf(character_data_savefile), 0, #PB_Byte) ; <- no worky this way
      Break
    EndIf
  Next

  If Not *Creature
    ;Summon new creature and place it after the active player
    ChangeCurrentElement(PlayerList(), *Summoner)
    *Creature = SpawnPlayer(*Summoner\PlayerID, creature(typ)\number)
    ChangeCurrentElement(PlayerList(), *Summoner)
  EndIf

  *CurrentPlayer = *Creature

  If Not *Creature
    LOG_ERROR("SpawnPlayer returned NULL!")
    End
  EndIf

  *Creature\creature_typ = typ
  
  ;Empty quickbar
  For j = #MAX_QUICKBAR To 0 Step -1
    *Creature\QuickbarRow = j*10 
    For i = 0 To #MAX_QUICKBAR
      SetQuickbarSlot(*Creature, i, #QUICKBAR_EMPTY, #Null)
    Next i
  Next j

  *Creature\LifePoints = creature(typ)\LifePoints
  *Creature\MaxLifePoints = creature(typ)\LifePoints
  *Creature\Attack = creature(typ)\Attack
  *Creature\Strength = creature(typ)\Strength
  *Creature\Dexterity = creature(typ)\Dexterity
  *Creature\Perception = creature(typ)\Perception
  *Creature\Luck_score = creature(typ)\Luck
  *Creature\Power_score = creature(typ)\Power
  *Creature\Circle = creature(typ)\Circle
  *Creature\Mana = creature(typ)\Mana
  *Creature\MaxMana = creature(typ)\Mana
  *Creature\creature_schaden_min = creature(typ)\schaden_min
  *Creature\creature_schaden_max = creature(typ)\schaden_max
  *Creature\Speed = creature(typ)\Speed
  *Creature\MaxSpeed = creature(typ)\Speed
  *Creature\character_x = *Summoner\character_x + spell_x
  *Creature\character_y = *Summoner\character_y + spell_y
  *Creature\Level = *Summoner\Level
  *Creature\Dungeon = *Summoner\Dungeon
  *Creature\Statistics\LevelsExplored = *Summoner\Statistics\LevelsExplored
  *Creature\Statistics\CharacterLevel = *Summoner\Statistics\CharacterLevel
  *Creature\face = 2
  *Creature\status = #PLAYERSTATUS_ALIVE
  *Creature\magic_resistance = creature(typ)\magic_resistance
  *Creature\poison_resistance = creature(typ)\poison_resistance
  *Creature\fire_resistance = creature(typ)\fire_resistance
  *Creature\cold_resistance = creature(typ)\cold_resistance
  *Creature\lightning_resistance = creature(typ)\lightning_resistance
  
  
  If typ = #CREATURE_DOPPELGANGER
    *Creature\Apperance = *Summoner\Apperance
    *Creature\MaxLifepoints = *Summoner\MaxLifepoints
    *Creature\Lifepoints = *Summoner\MaxLifepoints
    *Creature\Dexterity = *Summoner\Dexterity
    *Creature\Strength = *Summoner\Strength
    *Creature\MaxSpeed = *Summoner\MaxSpeed
    *Creature\Speed = *Summoner\MaxSpeed
    *Creature\Perception = *Summoner\Perception
    *Creature\Luck_score = *Summoner\Luck_score
  Else
    *Creature\Apperance = creature(typ)\graphic
    
    ;Gain stat boost from spellpower!
    If SpellPower
      Protected BonusFactor.f
      
      ;+20% HP, Mana and Damage bonus per spell point
      BonusFactor = 1.0 + (SpellPower / 5.0)
      *Creature\MaxLifepoints = Int(*Creature\MaxLifepoints * BonusFactor)
      *Creature\Lifepoints = Int(*Creature\Lifepoints * BonusFactor)
      *Creature\LifeLimit = *Creature\MaxLifepoints
      *Creature\MaxMana = Int(*Creature\MaxMana * BonusFactor)
      *Creature\Mana = Int(*Creature\Mana * BonusFactor)
      *Creature\creature_schaden_min * BonusFactor
      *Creature\creature_schaden_max * BonusFactor
      
      ;Gain +1 to all stats for every 2 spell power
      *Creature\Attack + SpellPower/2
      *Creature\Dexterity + SpellPower/2
      *Creature\Strength + SpellPower/2
      *Creature\MaxSpeed + SpellPower/2
      *Creature\Speed + SpellPower/2
      *Creature\Perception + SpellPower/2
      *Creature\Luck_score + SpellPower/2
      *Creature\Power_score + SpellPower/2
      
    EndIf
  EndIf
  
  *Creature\Name = GetString(creature(typ)\hash+"_name") + " ("+*Summoner\Name+")"
  *Creature\light = creature(typ)\light
  
  ;for now only unapply items until we can properly drop them for dead creatures
  For i = 1 To #BACKPACK_LIMIT 
    If Not *Creature\inventory[i]
      Continue
    EndIf
    
    *Creature\Inventory[i]\Equipped = #False
  Next
  
  ;Clear effects and other lists
  ClearList( *Creature\Enchantments() )
  ClearList( *Creature\CurseList() )
  ClearList( *Creature\OldTurns() )
  ;ClearMap( *Creature\SpellLimit() ) ;keep that

  If *Summoner\SkillsKnown[#SKILL_BESCHWOERER] And (creature(typ)\number <> #CREATURE_COMPANION)
    For i = 0 To #NR_OF_ITEMS - 1
      *Creature\know_item[i] = *Summoner\know_item[i]
    Next i
  Else
    For i = 0 To #NR_OF_ITEMS - 1
      *Creature\know_item[i] = 0
    Next i
  EndIf
 
  For i = 0 To 2
    If creature(typ)\duration_effects[i] > 0
      new_active_spell(creature(typ)\duration_effects[i],1,#ENDLESS,999, *Creature)
    EndIf
  Next
  
  reset_skills(*Creature)
  For i = 0 To 19
    If creature(typ)\skills[i] > 0
      AddSkill(*Creature, creature(typ)\skills[i],1)
    EndIf
  Next
  For i = 1 To #NR_OF_SKILLS ;all REAL summoned creatures inherit skills if caster IS real summoner
    If *Summoner\SkillsKnown[i]
      If (skills(i)\pet_transferable = #True) And *Summoner\SkillsKnown[#SKILL_BESCHWOERER] And
         (creature(typ)\number <> #CREATURE_COMPANION)
        *Creature\SkillsKnown[i] = #True
      ElseIf skills(i)\pet_transferable = 2;forced transfer
        *Creature\SkillsKnown[i] = #True
      EndIf
    EndIf
  Next
  
  InitializePlayer(*Creature)
  
  If *Creature\SkillsKnown[#SKILL_ARCANE_WRITINGS] Or *Creature\SkillsKnown[#SKILL_SCROLLORE]
    scroll_known = #L_SCROLLNAME
  Else
    scroll_known = 0
  EndIf
  For i = 1 To #NR_OF_SPELLS
    If spells(i)\school = #SCHOOL_BARD
      *Creature\SpellsKnown[i]  = 100 | scroll_known
    Else
      *Creature\SpellsKnown[i]  = 50 | scroll_known
    EndIf
  Next

  *Creature\QuickbarRow = 0 
  For i = 0 To 2
    If creature(typ)\spells[i] > 0
      *Creature\SpellsKnown[creature(typ)\spells[i]] = (100 | scroll_known) | #L_FREE
       Protected skillpos.w = 0
       For skillpos = 1 To #MAX_QUICKBAR * 10
         If *Creature\Quickbar[skillpos]\type = #QUICKBAR_EMPTY
           SetQuickbarSlot(*Creature, skillpos, #QUICKBAR_SPELL, creature(typ)\spells[i])
           Break
         EndIf
       Next skillpos
    EndIf
  Next
  
  *CurrentPlayer = *current_save
  
  ProcedureReturn *Creature
  
EndProcedure

; -----------------------------------------------------------------------------
Procedure GetSpellCost(*Player.character_data, SpellID.w)
  
  Protected TotalCost.w = spells(SpellID)\cost
  
  ;Syphon spell reduces mana cost
  If PlayerHasEnchantment(*Player, #SPELL_SYPHON)
    TotalCost =  TotalCost - (TotalCost / 3)
  EndIf
  
  If *Player\SkillsKnown[#SKILL_ALTE_MAGIE] And TotalCost > 1
    TotalCost = TotalCost - 1
  EndIf
  
  ;Summoners halve cast cost for summons
  If *Player\SkillsKnown[#SKILL_BESCHWOERER] And spells(SpellID)\summoning > 0
    TotalCost = ( TotalCost + 1 ) / 2
  EndIf
  
  If spells(SpellID)\weavable And *Player\SkillsKnown[#SKILL_ZAUBERWEBEN]
    TotalCost = TotalCost + (PlayerGetSpellWeaving(*Player) - 1)
  EndIf
  
  ProcedureReturn TotalCost
  
EndProcedure

; -----------------------------------------------------------------------------
Procedure CheckMonsterMagicResist( *monster.monster_type )
  
  If *monster
    If Not spell_active(#SPELL_PENETRATION)
      If (100-get_chance(#CHANCE_MONSTER_RESIST)) < monster(*monster\number)\magicResistance
        
        If IsOnScreen(*Monster\x, *Monster\y, *CurrentPlayer)
          message("MESSAGE_0312", #COLOR_BLUE)
        EndIf
        
        ProcedureReturn #True
      EndIf
    EndIf
  EndIf
  
  ProcedureReturn #False
EndProcedure

; -----------------------------------------------------------------------------
;Damages a tile and any monsters on it. Will also snuff out fire and melt ice blocks, etc.
Procedure DamageTile(x.w, y.w, *Level.World, Amount.w, Type.w, Magic.b = #True)

  If Not ValidLevelBounds(x, y, *Level)
    ProcedureReturn
  EndIf

  Protected *Monster.monster_type = GetTileMonster(x, y, *Level)
  Protected TileID.w
  
  If GetTile(x, y, *Level)\Foreground = 0
    TileID = GetTile(x, y, *Level)\Background
  Else
    TileID = GetTile(x, y, *Level)\Foreground
  EndIf
  
  ;Randomize damage type?
  If Type = #PB_Any
    Select MyRand(#RNG_PLAYER_DAMAGE,4)
      Case 0
        Type = #DAMAGE_TYPE_FIRE
      Case 1
        Type = #DAMAGE_TYPE_ICE
      Case 2
        Type = #DAMAGE_TYPE_LIGHTNING
      Case 3
        Type = #DAMAGE_TYPE_MAGIC
      Case 4
        Type = #DAMAGE_TYPE_POISON
      Case 5
        Type = #DAMAGE_TYPE_TRUE
    EndSelect
  EndIf
  
  ;Debug info
  LOG_VERBOSE("--DAMAGE TILE--")
  LOG_VERBOSE("Type:" + Str(Type))
  LOG_VERBOSE("Amount:" + Str(Amount))
  LOG_VERBOSE("TileID:" + Str(TileID))
  
  ;Damage any monster on the tile
  If *Monster And ( Not Magic Or Not CheckMonsterMagicResist(*Monster) )
    DamageMonster( *CurrentPlayer, *Monster, Amount, Type, #ENCHANT_MAGIC )
  EndIf
  
  ;Do we damage the tile too?
  If Amount > 3
    Select Type
        
        ;Melt ice blocks and spiderwebs
      Case #DAMAGE_TYPE_FIRE
        If fields(TileID)\DestroyedByFire
          If TileID = #FIELD_ICE
            Destroy_Iceblock(x, y, *Level)
          ElseIf TileID = #FIELD_FROZEN_WATER
            GetTile(x, y, *Level)\Background = #FIELD_WATER
          Else
            ClearTile(x, y, *Level)
          EndIf
          ;laby_screen()
        EndIf
        
        ;Snuff out fire
      Case #DAMAGE_TYPE_ICE, #DAMAGE_TYPE_WATER
        If fields(TileID)\DestroyedByCold
          ;LabyPlaySound(#SOUND_SPLASH)
          ClearTile(x, y, *Level)
          ;LabyDelay(Options\delay_animation)
          ;laby_screen()
        EndIf
        
        ;Blow away poison clouds
      Case #DAMAGE_TYPE_AIR, #DAMAGE_TYPE_FLY
        If fields(TileID)\DestroyedByAir
          ClearTile(x, y, *Level)    
          ;laby_screen()
        EndIf
        
    EndSelect
  EndIf
  
EndProcedure

; -----------------------------------------------------------------------------

Procedure stop_songs()
  
  ForEach *CurrentPlayer\Enchantments()
    If Spells(*CurrentPlayer\Enchantments()\SpellID)\school = #SCHOOL_BARD
      DeleteElement( *CurrentPlayer\Enchantments() )
    EndIf
  Next
  
EndProcedure

; -----------------------------------------------------------------------
;Returns the power level of the specified enchantment (or 0 if it doesn't exist)
Procedure Disrupt_Invisibility(*Player.character_data)  
  
  ForEach *Player\Enchantments()
    With *Player\Enchantments()
      If \SpellID = #SPELL_INVISIBILITY
        \Power = 2
      EndIf
    EndWith
  Next
  
EndProcedure

; -----------------------------------------------------------------------
;Returns the power level of the specified enchantment (or 0 if it doesn't exist)
Procedure PlayerHasEnchantment(*Player.character_data, SpellID.w, SetDuration.w = 0)  
  
  ForEach *Player\Enchantments()
    With *Player\Enchantments()
      If \SpellID = SpellID
        If SetDuration
          \Duration = SetDuration
        EndIf
        If \Power = 0
          ProcedureReturn 1      ;in case some spell was active with power 0
        Else
          ProcedureReturn \Power
        EndIf
      EndIf
    EndWith
  Next
  
  ProcedureReturn #False
  
EndProcedure

; -----------------------------------------------------------------------------

Procedure get_enchant_creature()
  Protected i.w
  
  Protected *Summoner.character_data = CreatureGetSummoner(*CurrentPlayer)
  
  ForEach *Summoner\Enchantments()
    With *Summoner\Enchantments()
      
      If      \SpellID = #SPELL_ENHANCE_CREATURE_1
        ProcedureReturn 1
      ElseIf \SpellID = #SPELL_ENHANCE_CREATURE_2
        ProcedureReturn 2
      ElseIf \SpellID = #SPELL_ENHANCE_CREATURE_3
        ProcedureReturn 3
      ElseIf \SpellID = #SPELL_ENHANCE_CREATURE_4
        ProcedureReturn 4
      EndIf
      
    EndWith
  Next
  
  
  ProcedureReturn 0
  
EndProcedure

; -----------------------------------------------------------------------------

Procedure sog()
  
  Shared spell_x, spell_y
  Protected i.w, j.w
  
  For j = 1 To 5
    For i = 1 To 4
      RenderScene()
      If i = 1
        ClipSprite(#SPRITE_TILESET_ANIMATIONEN, 80, 40, 39, 39)
      EndIf
      If i = 2
        ClipSprite(#SPRITE_TILESET_ANIMATIONEN, 120, 40, 39, 39)
      EndIf
      If i = 3
        ClipSprite(#SPRITE_TILESET_ANIMATIONEN, 1, 80, 39, 39)
      EndIf
      If i = 4
        ClipSprite(#SPRITE_TILESET_ANIMATIONEN, 40, 80, 39, 39)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156+spell_x*32, 156+spell_y*32)
      EndScreenDelay()
    Next
  Next
  
EndProcedure

; -------------------------------------------------------------------------

Procedure faechergrafik(color1.l = -1, color2.l = -1)
  
  Protected a.w = 1
  Protected s.w = 5
  Protected i.w

  If color1 = -1
    color1 = RGB(128,128,128)
  EndIf

  If color2 = -1
    color2 = color1
  EndIf

  Dim colors.l (1)

  colors(0) = color1
  colors(1) = color2
  
  While 32*6>a*s
    RenderScene()
    For i=1 To a
      ;StartDrawing(ScreenOutput())
      ;DrawingMode(1)
      ;FrontColor(RGB(255,255,255))
      ;LineXY (32*6-15-i*s,32*6-15-i*s,32*6-15+i*s,32*6-15-i*s)
      ;LineXY (32*6-15+i*s,32*6-15-i*s,32*6-15+i*s,32*6-15+i*s)
      ;LineXY (32*6-15+i*s,32*6-15+i*s,32*6-15-i*s,32*6-15+i*s)
      ;LineXY (32*6-15-i*s,32*6-15+i*s,32*6-15-i*s,32*6-15-i*s)
      ;StopDrawing()
      MyFrameBox(32*6-15-i*s,32*6-15-i*s, 2*i*s, 2*i*s, colors(i % 2) )
    Next
    EndScreenDelay(Options\delay_animation2/2)
    a=a+1
  Wend
  
EndProcedure

; -------------------------------------------------------------------------------

Procedure animate_special_success()
  Protected i.w, j.w
  
  LabyPlaySound(#SOUND_SPECIAL_SUCCESS)
  For j = 1 To 2
    For i = 1 To 8
      RenderScene()
      ClipSprite(#SPRITE_TILESET_FX, i*31-31, 8*31+9, 31, 31)
      DisplayTransparentSprite(#SPRITE_TILESET_FX, 160, 160)
      EndScreenDelay(Options\delay_animation2/2)
    Next
  Next
  
EndProcedure

; -------------------------------------------------------------------------------

Procedure rain()
  Protected i.w, j.w
  
  For i = 1 To 7
    For j = 1 To 3
      RenderScene()
      Select(j)
        Case 1:  ClipSprite(#SPRITE_RAIN1, 0, 0, 335, 335)
          DisplayTransparentSprite(#SPRITE_RAIN1, 16, 16)
        Case 2:  ClipSprite(#SPRITE_RAIN2, 0, 0, 335, 335)
          DisplayTransparentSprite(#SPRITE_RAIN2, 16, 16)
        Case 3:  ClipSprite(#SPRITE_RAIN3, 0, 0, 335, 335)
          DisplayTransparentSprite(#SPRITE_RAIN3, 16, 16)
      EndSelect
      EndScreenDelay()
    Next
  Next
  
EndProcedure

; -------------------------------------------------------------------------------
;Returns #True if player knows and can cast this spell
Procedure PlayerCanCastSpell(*Player.character_data, SpellID.w)
  
  ;Learned it through scroll lore?
  If *Player\SpellsKnown[SpellID] & #L_MASQ
    ProcedureReturn #True
  EndIf
  
  ;See if we have gained it through a spell school skill
  If spells(SpellID)\level <= *Player\circle And (#EXTENDED_VERSION Or Not spells(SpellID)\ExendedOnly)
    
    ;Everything with a summoning component is automatically a summoning spell
    If (spells(SpellID)\summoning Or spells(SpellID)\school = #SCHOOL_SUMMON) And *Player\SkillsKnown[#SKILL_BESCHWOERER]
      ProcedureReturn #True
    EndIf
    
    ;Check if player has access to school
    ProcedureReturn PlayerHasSpellSchool(*Player, spells(SpellID)\school)
    
  EndIf
  
  ProcedureReturn #False
EndProcedure

; -------------------------------------------------------------------------------

Procedure spellweaving(weavable.w)
  Protected i.w
  Protected Enabled.b
  
  ;Make sure value is between 1 and 9
  *CurrentPlayer\spellweaving = Limit(*CurrentPlayer\spellweaving, 1, 9)    
  
  ; Numpad
  For i = 1 To 9
    If LabyKeyPressed(numpadkey(i))
      *CurrentPlayer\spellweaving = i
      UpdateQuickbarSpells(*CurrentPlayer) ;grey or not
    EndIf
  Next
  
  If *CurrentPlayer\spellweaving < 9 : Enabled = #True : Else : Enabled = #False : EndIf
  If DoButton(#BUTTON_UP, 40, 370, #PB_Key_Add, Enabled, "", 0, 0, 100)
    *CurrentPlayer\spellweaving + 1
    UpdateQuickbarSpells(*CurrentPlayer) ;grey or not
  EndIf
  
  If *CurrentPlayer\spellweaving > 1 : Enabled = #True : Else : Enabled = #False : EndIf
  If DoButton(#BUTTON_DOWN, 40, 405, #PB_Key_Subtract, Enabled, "", 0, 0, 100)
    *CurrentPlayer\spellweaving - 1
    UpdateQuickbarSpells(*CurrentPlayer) ;grey or not
  EndIf
  
  Protected temp_color.l = RGB(255,255,255)
  Protected tmpstr.s = Str(*CurrentPlayer\spellweaving)+" ("
  If weavable
    temp_color = RGB(255,255,0)
    tmpstr = tmpstr + GetString("PLAYER_STAT_9") + " " + Str(*CurrentPlayer\spellweaving * PlayerGetSpellPower(*CurrentPlayer, 0)) + ")"
  Else
    temp_color = RGB(150,150,150)
    tmpstr = tmpstr+"-)"
  EndIf
  MyDrawText(75, 350, GetString(skills(#SKILL_ZAUBERWEBEN)\hash + "_name" ) + ": " + tmpstr, temp_color)
  MyDrawText(75, 370, GetString(skills(#SKILL_ZAUBERWEBEN)\hash + "_text" ), RGB(255, 255, 255), 300)
  
  DrawSkillIcon(0, 370, #SKILL_ZAUBERWEBEN)

 temp_color = RGB(128,255,128)
 If MouseInput\X > 74 And MouseInput\X < 32*11 And MouseInput\Y > 409 And MouseInput\Y < 425
   temp_color = RGB(255,255,0)
   If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = #False
     MouseInput\LeftButton_wait_release = #True
     *CurrentPlayer\weaving_reset_mode + 1
     If *CurrentPlayer\weaving_reset_mode > #WEAVING_RESET_AFTER_USE
       *CurrentPlayer\weaving_reset_mode = #WEAVING_RESET_OFF
     EndIf
   EndIf
 EndIf

  Select *CurrentPlayer\weaving_reset_mode
    Case #WEAVING_RESET_OFF
      tmpstr = GetString("MESSAGE_0959")
    Case #WEAVING_RESET_END_TURN
      tmpstr = GetString("MESSAGE_0272")
    Case #WEAVING_RESET_AFTER_USE
      tmpstr = GetString("MESSAGE_0282")
  EndSelect
  MyDrawText(75, 410, GetString("MESSAGE_0271") + tmpstr, temp_color,300)
  
EndProcedure

; ------------------------------------------------------------------------------------------

Procedure los(no_tunnel.b = 0)
  
  Shared spell_x, spell_y, blocked
  Protected x.w, y.w, i.w, mzauber.w
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  
  If spell_x <> 0 And spell_y <> 0   ; Nur Horizontal oder Vertikal erlaubt
    ProcedureReturn #False
  EndIf

  blocked = 0
  If spell_x < -1    ; links vom character
    x = *CurrentPlayer\character_x + spell_x + 1
    y = *CurrentPlayer\character_y
    For i = x To *CurrentPlayer\character_x - 1
      If TileBlocksSight(x, y, *Level)
        blocked = 1
      EndIf
      x = x + 1
    Next
  EndIf
  If spell_x > 1    ; rechts vom character
    x = *CurrentPlayer\character_x + 1
    y = *CurrentPlayer\character_y
    For i = x To *CurrentPlayer\character_x + spell_x - 1
      If TileBlocksSight(x,y, *Level)
        blocked = 1
      EndIf
      x = x + 1
    Next
  EndIf
  If spell_y < -1    ; oberhalb vom character
    x = *CurrentPlayer\character_x
    y = *CurrentPlayer\character_y + spell_y + 1
    For i = y To *CurrentPlayer\character_y - 1
      If TileBlocksSight(x,y,*Level)
        blocked = 1
      EndIf
      y = y + 1
    Next
  EndIf
  If spell_y > 1   ; unterhalb vom character
    x = *CurrentPlayer\character_x
    y = *CurrentPlayer\character_y + 1
    For i = y To *CurrentPlayer\character_y + spell_y - 1
      If TileBlocksSight(x,y,*Level)
        blocked = 1
      EndIf
      y = y + 1
    Next
  EndIf
  
  If spell_active(#SPELL_TUNNEL) > 0 And no_tunnel = 0
    blocked = 0
  EndIf
  
  ProcedureReturn blocked
  
EndProcedure

Procedure exptest(result.b)
  LOG_DEBUG("result: "+Str(result))
EndProcedure


; ------------------------------------------------------------------------------------------
Procedure CastSpell()
  Static HideDescription.b = #False
  Protected SpellID.w, SpellListOffset.w, SchoolFilter.b = *CurrentPlayer\SchoolFilter
  Protected RebuildSpellList.b = #True, DragSpellID.w, KeyboardIndex.w, i.w, SpellsDrawn.b, ForceRedraw.b
  Protected NewList SpellList.SpellEntry()
  Protected old_describe_mouse.w, old_describe_keyboard.w, describe_spell.w, spell_color.l
  
  ;no spellcasting while charging
  If *CurrentPlayer\charge > 0
    ProcedureReturn 0
  EndIf
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ;Get all spells we can cast
    If RebuildSpellList
      something_changed = #True
      RebuildSpellList = #False
      ClearList(SpellList())
      
      ;Loop through every spell
      For SpellID = 1 To #NR_OF_SPELLS-1
        If PlayerCanCastSpell(*CurrentPlayer, SpellID)
          Protected AddSpell.b = #False
          
          ;School filter?
          If SchoolFilter = #SCHOOL_ALL
            AddSpell = #True
          ElseIf spells(SpellID)\school = SchoolFilter 
            AddSpell = #True
          ElseIf (SchoolFilter = #SCHOOL_FAVOURITE And *CurrentPlayer\SpellsKnown[SpellID] & #L_FAVOURITE) ;Favourite spell?
            AddSpell = #True
          ElseIf (SchoolFilter = #SCHOOL_FREE And *CurrentPlayer\SpellsKnown[SpellID] & #L_MASQ = #L_FREE) ;Free magic?
            AddSpell = #True
          ElseIf (SchoolFilter = #SCHOOL_SCROLL And *CurrentPlayer\SpellsKnown[SpellID] & #L_MASQ = #L_SCROLL) ;Scroll lore?
            AddSpell = #True
          ElseIf (SchoolFilter = #SCHOOL_SUMMON And spells(SpellID)\summoning) ;summoner
            AddSpell = #True
          EndIf
          
          If AddSpell
            AddElement(SpellList())
            SpellList()\SpellID = SpellID
            SpellList()\Level = spells(SpellID)\level
            SpellList()\Name = GetString( spells(SpellID)\hash + "_name" )
          EndIf
        EndIf
      Next SpellID
      
      ;Sort spell list
      If *CurrentPlayer\sorting_style
        SortStructuredList(SpellList(), #PB_Sort_Ascending, OffsetOf(SpellEntry\Name), #PB_String)
      Else
        SortStructuredList(SpellList(), #PB_Sort_Ascending, OffsetOf(SpellEntry\Level), #PB_Byte)
      EndIf
      
      ;Select first element with keyboard
      KeyboardIndex = *CurrentPlayer\CastSpellPosition
      
      ;Get position from last time
      SpellListOffset = Limit(KeyboardIndex-20, 0, ListSize(SpellList())-20)
    EndIf
    
    ;Shift keys hide or show description
    ;If LabyKeyPressed(#PB_Key_LeftShift) Or LabyKeyPressed(#PB_Key_RightShift)
    ;  HideDescription ! #True
    ;EndIf
    
    ;Allow keyboard to select spells
    If LabyKeyPressed(#PB_Key_Down, 50) And ( KeyboardIndex < ListSize(SpellList()) -1 ) 
      KeyboardIndex =  KeyboardIndex + 1
      something_changed = #True
    EndIf
    If LabyKeyPressed(#PB_Key_Up, 50) And KeyboardIndex > 0
      KeyboardIndex = KeyboardIndex - 1
      something_changed = #True
    EndIf
    
    ;Cast spell
    If LabyKeyPressed(#PB_Key_Return) And ListSize(SpellList()) > KeyboardIndex
      SelectElement(SpellList(), KeyboardIndex)
      PlayerCastSpell(*CurrentPlayer, SpellList()\SpellID, #False)
      Break
    EndIf
    
    ;Favourite selected spell
    If LabyKeyPressed(#PB_Key_F) And ListSize(SpellList()) > KeyboardIndex
      SelectElement(SpellList(), KeyboardIndex)
      *CurrentPlayer\SpellsKnown[SpellList()\SpellID] ! #L_FAVOURITE
    EndIf
    
    ;Hotkeys to select quickspells
    If ListSize(SpellList()) > KeyboardIndex
      SelectElement(SpellList(), KeyboardIndex)
      For i = 1 To 10
        If LabyKeyPressed(Fkey(i)) Or LabyKeyPressed(numkey(i))
          SetQuickbarSlot(*CurrentPlayer, i, #QUICKBAR_SPELL, SpellList()\SpellID)      
        EndIf
      Next
    EndIf
    
    ;Select spell school with keyboard
    If LabyKeyPressed(#PB_Key_Left, 100)
      Repeat
        SchoolFilter -1
        If SchoolFilter < 0
          SchoolFilter = #NR_OF_SPELL_SCHOOLS+3
        EndIf
      Until PlayerHasSpellSchool(*CurrentPlayer, SchoolFilter)
      RebuildSpellList = #True
      *CurrentPlayer\CastSpellPosition = 0
    EndIf
    If LabyKeyPressed(#PB_Key_Right, 100)
      Repeat
        SchoolFilter = (SchoolFilter + 1) % (#NR_OF_SPELL_SCHOOLS+4)
      Until PlayerHasSpellSchool(*CurrentPlayer, SchoolFilter)
      RebuildSpellList = #True
      *CurrentPlayer\CastSpellPosition = 0
    EndIf
    
    ;Abort casting
    If (MouseInput\RightButton And Not MouseInput\RightButton_wait_release) Or LabyKeyPressed(#PB_Key_C)
      MouseInput\RightButton_wait_release = #True
      Break
    EndIf
    
    If something_changed Or ForceRedraw
      Protected x.w, y.w
      Protected Suffix$
      
      ;Redraw screen
      ForceRedraw = #False
      ClearScreen(0)
      ;RenderScene()
      laby_rahmen() 
      RenderQuickbar(*CurrentPlayer, Bool( 0 = DragSpellID) ) 

      ;EndTurn can become #True through quickbar
      If *CurrentPlayer\EndTurn
        Break
      EndIf
      
      ; Remove leftover frames
      ClipSprite(#SPRITE_CLEANER, 0, 0, 260, 464)
      DisplayTransparentSprite(#SPRITE_CLEANER, 365, 0)
      ClipSprite(#SPRITE_CLEANER, 0, 0, 335, 15)
      DisplayTransparentSprite(#SPRITE_CLEANER, 15, 365)
      ;ClearMessageWindow()    
      
      
      ;Draw spell school icons
      x = 368
      y = 5
      For i = 0 To #NR_OF_SPELL_SCHOOLS+3   ;+3 for free magic, scroll lore and favourite (meta-schools)
        If PlayerHasSpellSchool(*CurrentPlayer, i)
          
          If i = SchoolFilter
            DrawSpellSchoolIcon(i, x, y, #True)
          Else
            DrawSpellSchoolIcon(i, x, y, #False)
            
            ;Click icon?
            If Not DragSpellID And MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
              If MouseInput\x > x And MouseInput\x < x+16 And MouseInput\y > y And MouseInput\y < y+16
                MouseInput\LeftButton_wait_release = #True
                SchoolFilter = i
                RebuildSpellList = #True
                *CurrentPlayer\CastSpellPosition = 0
              EndIf
            EndIf
          EndIf
          
          x + 16
          If x > 620
            x = 368
            y + 16
          EndIf          
        EndIf
      Next
      
      ;Draw buttons
      Protected Enabled.b
      If DoButton(#BUTTON_PAGE_UP, #POS_BUTTON_SPELLIST_HOCH_X, #POS_BUTTON_SPELLIST_HOCH_Y-64, #PB_Key_PageUp, SpellListOffset ! 0, "", 0, 0, 150)
        SpellListOffset = Max(SpellListOffset - 10, 0)
        KeyboardIndex = Max(KeyboardIndex-10, 0 )
        ForceRedraw = #True
      EndIf
      If DoButton(#BUTTON_UP, #POS_BUTTON_SPELLIST_HOCH_X, #POS_BUTTON_SPELLIST_HOCH_Y-32, #PB_Key_Up, SpellListOffset ! 0, "", 0, 0, 100) Or
         (MouseInput\z > 0) Or (KeyboardIndex < SpellListOffset)
        SpellListOffset = Max(SpellListOffset - 1, 0)
        If SpellListOffset+20 <= KeyboardIndex
          KeyboardIndex = SpellListOffset+19
        EndIf
        ForceRedraw = #True
      EndIf
      If SpellListOffset+20 < ListSize(SpellList()) : Enabled = #True : Else : Enabled = #False : EndIf
      If DoButton(#BUTTON_DOWN, #POS_BUTTON_SPELLIST_RUNTER_X, #POS_BUTTON_SPELLIST_RUNTER_Y-32, #PB_Key_Down, Enabled, "", 0, 0, 100) Or
         (MouseInput\z < 0) Or (KeyboardIndex-19 > SpellListOffset)
        If ListSize(SpellList()) > 20
          SpellListOffset = Min(SpellListOffset + 1, ListSize(SpellList()) - 20)
        EndIf
        If SpellListOffset > KeyboardIndex
          KeyboardIndex = SpellListOffset
        EndIf
        ForceRedraw = #True
      EndIf
      If DoButton(#BUTTON_PAGE_DOWN, #POS_BUTTON_SPELLIST_RUNTER_X, #POS_BUTTON_SPELLIST_RUNTER_Y, #PB_Key_PageDown, Enabled, "", 0, 0, 150)
        If ListSize(SpellList()) > 20
          SpellListOffset = Min(SpellListOffset + 10, ListSize(SpellList()) - 20)
        EndIf
        KeyboardIndex = Min( KeyboardIndex+10, ListSize(SpellList())-1 )
        ForceRedraw = #True
      EndIf
      
      ;Sort button
      If *CurrentPlayer\sorting_style = 1 And DoButton(#BUTTON_SORT_NUMBER, #POS_BUTTON_sort_x, #POS_BUTTON_sort_y, #PB_Key_S)
        *CurrentPlayer\sorting_style = 0
        RebuildSpellList = #True
      ElseIf *CurrentPlayer\sorting_style = 0 And  DoButton(#BUTTON_SORT_NAME, #POS_BUTTON_sort_x, #POS_BUTTON_sort_y, #PB_Key_S)  
        *CurrentPlayer\sorting_style = 1
        RebuildSpellList = #True
      EndIf
      
      ;Abort button
      If DoButton(#BUTTON_SMALL_ABORT, #POS_BUTTON_ESC_x, #POS_BUTTON_ESC_y, #PB_Key_Escape)
        Break
      EndIf
      
      
      ;Choose spell text and current filter
      y + 16
      Suffix$ = " (" + GetSchoolName(SchoolFilter) + ")"
      MyDrawText(370, y, GetString("MESSAGE_0100") + Suffix$, RGB(255,255,0))  
      
      ;Set offset
      If SpellListOffset > 0
        SelectElement(SpellList(), SpellListOffset-1)
      Else
        ResetList(SpellList())
      EndIf
      
      ;Draw all spells
      x = 368+14
      y + 25
      SpellsDrawn = 0
      ;describe_spell = 0
      While NextElement( SpellList() ) And (SpellsDrawn < 20)
        ;Spell icon
        DrawSpellIcon(x, y, SpellList()\SpellID, 1)
        
        ;Mouse over?
        If MouseInput\x > x And MouseInput\y > y And MouseInput\y < y + 20 And MouseInput\x < x + 150
          
          ;Drag spell?
          If MouseInput\LeftButton And Not DragSpellID And Not MouseInput\LeftButton_wait_release
            DragSpellID = SpellList()\SpellID
            
            ;Cast spell?
          ElseIf Not MouseInput\LeftButton And DragSpellID = SpellList()\SpellID And MouseInput\x > 400 And Not MouseInput\LeftButton_wait_release
            MouseInput\LeftButton_wait_release = #True
            PlayerCastSpell(*CurrentPlayer, SpellList()\SpellID, #False)
            Break 2
          EndIf
          
          If old_describe_mouse <> SpellList()\SpellID
            old_describe_mouse = SpellList()\SpellID
            describe_spell = SpellList()\SpellID
          EndIf
          spell_color = RGB(0, 0, 255)
        ElseIf KeyboardIndex = ListIndex(SpellList())
          ;If Not HideDescription
            If old_describe_keyboard <> SpellList()\SpellID
              old_describe_keyboard = SpellList()\SpellID
              describe_spell = SpellList()\SpellID
            EndIf
          ;EndIf
          spell_color = RGB(0, 255, 0)
        Else
          spell_color = RGB(255, 255, 255)
        EndIf
        MyFrontColor(spell_color)
        
        ;Check if this spell is in the quickbar
        Suffix$ = ""
        For i = 0 To #MAX_QUICKBAR
          If *CurrentPlayer\Quickbar[i + *CurrentPlayer\QuickbarRow]\Type = #QUICKBAR_SPELL And *CurrentPlayer\Quickbar[i + *CurrentPlayer\QuickbarRow]\Content = SpellList()\SpellID
            Suffix$ = " (" + Str(i) + ")"
            Break
          EndIf
        Next i

        ;Name
        MyDrawText(x+16, y, SpellList()\Name + Suffix$)
        
        ;Favourite spell?
        If *CurrentPlayer\SpellsKnown[SpellList()\SpellID] & #L_FAVOURITE
          ClipSprite(#SPRITE_ICONS, 326+18, 52, 10, 8)
        Else
          ClipSprite(#SPRITE_ICONS, 326, 52, 10, 8)
        EndIf
        DisplayTransparentSprite(#SPRITE_ICONS, x-14, y+4)     
        
        ;Select favourite spell
        If MouseInput\LeftButton And Not DragSpellID And Not MouseInput\LeftButton_wait_release
          If MouseInput\x > x - 14 And MouseInput\x < x - 4 And MouseInput\y > y And MouseInput\y < y + 20
            MouseInput\LeftButton_wait_release = #True
            *CurrentPlayer\SpellsKnown[SpellList()\SpellID] ! #L_FAVOURITE
          EndIf
        EndIf
        
        SpellsDrawn + 1
        y + 20
      Wend
      If describe_spell And SpellsDrawn
        DescribeSpell(*CurrentPlayer, 0, 0, describe_spell, 350)
      EndIf
      
      ; LP/MP
      MyDrawText(410, 450, GetString("MESSAGE_0878") + Str(*CurrentPlayer\Lifepoints) + "/" + Str(PlayerGetMaxLife(*CurrentPlayer)), RGB(247,36,61))
      MyDrawText(530, 450, GetString("MESSAGE_0879") + Str(*CurrentPlayer\Mana) + "/" + Str(PlayerGetMaxMana(*CurrentPlayer)), RGB(130,125,250))
      
      ;Spell Weaving
      If *CurrentPlayer\SkillsKnown[#SKILL_ZAUBERWEBEN]
        
        If ListSize(SpellList()) > KeyboardIndex
          SelectElement(SpellList(), KeyboardIndex)
          spellweaving(spells(SpellList()\SpellID)\weavable)
        Else
          spellweaving(#Null)
        EndIf
      EndIf
      
      ;Place spell on quickbar?
      If Not MouseInput\LeftButton And DragSpellID
        
        If MouseInput\x > 23 And MouseInput\y > 447 And MouseInput\x < 23+32*#MAX_QUICKBAR And MouseInput\y < 447+32
          Protected s.b
          x = 23
          
          ;Find out to which slot
          For s = 1 To #MAX_QUICKBAR
            If MouseInput\x > x And MouseInput\x < x+32
              SetQuickbarSlot(*CurrentPlayer, s, #QUICKBAR_SPELL, DragSpellID)
              RenderQuickbar(*CurrentPlayer, #False)
              Break
            EndIf
            x + 32
          Next
          
        EndIf
        ;Disable drag mode
        DragSpellID = #Null
      EndIf
      
      ;Finished with this frame!
      end_screen(0, 0, DragSpellID)
    EndIf
    
  ForEver
  
  ;Remember our position for next time
  *CurrentPlayer\CastSpellPosition = KeyboardIndex
  *CurrentPlayer\SchoolFilter = SchoolFilter
  
EndProcedure

; ------------------------------------------------------------------------------------------------------------------
Procedure damage(spell.w, special.w)
  Protected new_min_damage.w, new_max_damage.w
  
  Select(spells(spell)\min_damage)
    Case 1: new_min_damage = PlayerGetSpellPower(*CurrentPlayer, spell)
    Case 2: new_min_damage = PlayerGetSpellPower(*CurrentPlayer, spell)+1
    Case 3: new_min_damage = PlayerGetSpellPower(*CurrentPlayer, spell)+2
    Case 4: new_min_damage = PlayerGetSpellPower(*CurrentPlayer, spell)*2
    Case 5: new_min_damage = PlayerGetSpellPower(*CurrentPlayer, spell)*3
    Case 6: new_min_damage = PlayerGetSpellPower(*CurrentPlayer, spell)*4
    Default: new_min_damage = PlayerGetSpellPower(*CurrentPlayer, spell)
  EndSelect
  Select(spells(spell)\max_damage)
    Case 1: new_max_damage = PlayerGetSpellPower(*CurrentPlayer, spell)+2
    Case 2: new_max_damage = PlayerGetSpellPower(*CurrentPlayer, spell)*2
    Case 3: new_max_damage = PlayerGetSpellPower(*CurrentPlayer, spell)*2+2
    Case 4: new_max_damage = PlayerGetSpellPower(*CurrentPlayer, spell)*2+4
    Case 5: new_max_damage = PlayerGetSpellPower(*CurrentPlayer, spell)*3
    Case 6: new_max_damage = PlayerGetSpellPower(*CurrentPlayer, spell)*4
    Case 7: new_max_damage = PlayerGetSpellPower(*CurrentPlayer, spell)*6
    Default: new_max_damage = PlayerGetSpellPower(*CurrentPlayer, spell)
  EndSelect
  new_min_damage = new_min_damage * special * PlayerGetSpellWeaving(*CurrentPlayer)
  new_max_damage = new_max_damage * special * PlayerGetSpellWeaving(*CurrentPlayer)
  
  ProcedureReturn new_min_damage + myRand(#RNG_PLAYER_DAMAGE,new_max_damage-new_min_damage)
  
EndProcedure

; ------------------------------------------------------------------------------------------------------------------
;Returns #True if the player has the appropiate skills to learn the specified spell
Procedure.b PlayerCanLearnSpell(SpellID.w, *Player.character_data)
  
  ;Everything with a summoning component is automatically a summoning spell
  If (spells(SpellID)\summoning Or spells(SpellID)\school = #SCHOOL_SUMMON) And *Player\SkillsKnown[#SKILL_BESCHWOERER]
    ProcedureReturn #True
  EndIf
  
  ;Extended version only spell?
  If spells(SpellID)\ExendedOnly And Not #EXTENDED_VERSION
    ProcedureReturn #False
  EndIf
  
  ;No basic magic?
  If spells(SpellID)\school = #SCHOOL_BASIC
    
    If *Player\SkillsKnown[#SKILL_KEINE_BASISMAGIE]
      ProcedureReturn #False
    Else
      ProcedureReturn #True
    EndIf
    
  EndIf
  
  ;Elementary Magic?
  If *Player\SkillsKnown[#SKILL_ELEMENTARMAGIE] And (spells(SpellID)\school = #SCHOOL_FIRE Or spells(SpellID)\school = #SCHOOL_AIR Or spells(SpellID)\school = #SCHOOL_WATER Or spells(SpellID)\school = #SCHOOL_EARTH)
    ProcedureReturn #True
  EndIf
  
  ;Default check skill
  ProcedureReturn *Player\SkillsKnown[ SchoolToSkill(spells(SpellID)\school) ]
  
EndProcedure


; ------------------------------------------------------------------------------------------------------------------

; Free Magic
Procedure SelectFreeMagic(*Player.character_data)
  
  ; Show list for election
  Protected selected_spell.w, SpellID.w, LearnSpell.w
  Protected i.w, x.w, y.w
  Protected NewList SpellList.SpellEntry()
  
  something_changed = #True
  MouseInput\LeftButton_wait_release = #True  

  ;Loop through every spell
  For SpellID = 1 To #NR_OF_SPELLS-1
    If spells(SpellID)\level = *Player\circle And spells(SpellID)\school <> #SCHOOL_BARD And spells(SpellID)\school > 0
      If Not PlayerCanCastSpell(*Player, SpellID) And (#EXTENDED_VERSION Or Not spells(SpellID)\ExendedOnly)
        AddElement(SpellList())
        SpellList()\SpellID = SpellID
        SpellList()\Level = spells(SpellID)\level
        SpellList()\Name = GetString( spells(SpellID)\hash + "_name" )
      EndIf
    EndIf
  Next SpellID
  
  ; no suitable spells found?
  If ListSize(SpellList()) = 0
    ProcedureReturn
  EndIf
  
  ;Sort spell list
  If *Player\sorting_style
    SortStructuredList(SpellList(), #PB_Sort_Ascending, OffsetOf(SpellEntry\Name), #PB_String)
  Else
    SortStructuredList(SpellList(), #PB_Sort_Ascending, OffsetOf(SpellEntry\Level), #PB_Byte)
  EndIf  
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ; #PB_KEY_RETURN
    If LabyKeyPressed(#PB_Key_Return)
      SelectElement(SpellList(), selected_spell)
      LearnSpell = SpellList()\SpellID
    EndIf
    
    If something_changed     
      Protected DoKeyboardDescription.b = #True
      ClearScreen(0)
      draw_plain_frame(-1)
      
      ;Draw title
      MyDrawText(319, 25, *Player\name+ " " + GetString(skills(#SKILL_FREIE_MAGIE)\hash + "_name" ), RGB(255, 255,0), 0, #ALIGN_CENTER)
      MyDrawText(319, 40, GetString("MESSAGE_0593"), RGB(255,255,0), 0, #ALIGN_CENTER)
      DrawPlayer(*Player, 50, 25)
      
      ; Display spells
      x = 300
      y = 64
      i = 0
      ForEach SpellList()
        Protected temp_color.l = RGB(255,255,255)  ; white
        SpellID = SpellList()\SpellID
        
        ;Mouse over?
        If MouseInput\x > 200 And MouseInput\x < 460 And MouseInput\y >= y And MouseInput\y <= y + 20
          temp_color = RGB(1,1,255)  ; blue
          DescribeSpell(*Player, 20, 80, SpellID, 250)
          DoKeyboardDescription = #False
          
          ;Mouse click?
          If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
            MouseInput\LeftButton_wait_release = #True
            LearnSpell = SpellID
          EndIf
          
          ;Keyboard selection?
        ElseIf i = selected_spell
          temp_color = RGB(1,255,1)  ; green
        EndIf
        
        ;Draw spell
        DrawSpellIcon(x, y, SpellID, 1)
        MyDrawText(x+32, y, GetString( spells(SpellID)\hash + "_name" ) + " (" + GetSchoolName(spells(SpellID)\school) +")", temp_color)
        
        y + 20
        i + 1        
      Next
      
      ;Do keyboard selection spell description? (only if no mouse over)
      If DoKeyboardDescription
        SelectElement(SpellList(), selected_spell)
        DescribeSpell(*Player, 20, 80, SpellList()\SpellID, 250)
      EndIf
      
      ;Draw buttons
      If DoButton(#BUTTON_UP, #POS_BUTTON_SPELLIST_HOCH_X, #POS_BUTTON_SPELLIST_HOCH_Y, #PB_Key_Up, selected_spell ! 0, "", 0, 0, 100) Or MouseInput\z > 0
        If selected_spell > 0
          selected_spell - 1
        EndIf
      EndIf
      
      Protected Enabled.b = #False
      If selected_spell < ListSize(SpellList())-1 : Enabled = #True : EndIf
      If DoButton(#BUTTON_DOWN, #POS_BUTTON_SPELLIST_RUNTER_X, #POS_BUTTON_SPELLIST_RUNTER_Y, #PB_Key_Down, Enabled, "", 0, 0, 100) Or MouseInput\z < 0
        If selected_spell < ListSize(SpellList())-1
          selected_spell + 1
        EndIf
      EndIf
      
      end_screen()
    EndIf
    
  Until LearnSpell
  
  ;reduced base chance: 20% instead of 50%  (deactivated with grow reduction to 1%)
  *Player\SpellsKnown[LearnSpell] = ( *Player\SpellsKnown[LearnSpell] - 0 ) | #L_FREE
  message("MESSAGE_0483", #COLOR_PURPLE)
  LabyPlaySound(#SOUND_PAGEFLIP2)
  
EndProcedure

; ------------------------------------------------------------------------------------------
;Show a list of all spells in the game
Procedure ShowSpellCompendium()
  Protected x.w, y.w, i.w
  Protected SpellID.w, SchoolFilter.b = #SCHOOL_ALL, LevelFilter.b = 0
  Protected Color.l, NumberDrawn.b, SpellOffset.w, RebuildSpellList.b
  Protected NewList SpellList.SpellEntry()
  Protected *SelectedEntry.SpellEntry
  Protected *Player.character_data
  
  RebuildSpellList = #True
  something_changed = #True

  
  ;but only outside already running game
  If GameState <> #GAMESTATE_PLAYING Or Not *CurrentPlayer
    Protected TempPlayer.character_data
    TempPlayer\Mana = 100
    TempPlayer\Circle = 15
    TempPlayer\Power_score = 15
    TempPlayer\PowerLimit = 15
    TempPlayer\spellweaving = 1
    TempPlayer\Mousepointer = 1
    *Player = @TempPlayer
  Else
    *Player = *CurrentPlayer
  EndIf
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ;Use keyboard to select previous spell filter (left)
    If LabyKeyPressed(#PB_Key_Left)
      If SchoolFilter > 0
        SchoolFilter - 1
        RebuildSpellList = #True
      EndIf
    EndIf
    
    ;Use keyboard to select next spell filter (right)
    If LabyKeyPressed(#PB_Key_Right)
      If SchoolFilter < #NR_OF_SPELL_SCHOOLS - 1
        SchoolFilter + 1
        RebuildSpellList = #True
      EndIf
    EndIf
    
    If RebuildSpellList
      
      ;Reset values
      SpellOffset = 0
      ClearList(SpellList())
      
      For SpellID = 1 To #NR_OF_SPELLS
        ;Valid spell?
        If (spells(SpellID)\Level < 1) Or (spells(SpellID)\level > 15) Or (spells(SpellID)\school < 1)
          Continue
        EndIf
        
        ;Filter by school?
        If SchoolFilter <> #SCHOOL_ALL And spells(SpellID)\school <> SchoolFilter
          Continue
        EndIf
        
        If LevelFilter <> 0 And spells(SpellID)\level <> LevelFilter
          Continue
        EndIf
        
        ;Add spell to the list
        AddElement(SpellList())
        SpellList()\SpellID = SpellID
        SpellList()\Name = GetString( spells(SpellID)\hash + "_name" )
        SpellList()\Level = spells(SpellID)\level
      Next
      
      ;Sort by name
      If *Player\sorting_style = 0
        SortStructuredList(SpellList(), #PB_Sort_Ascending, OffsetOf(SpellEntry\Name), #PB_String)
        
        ;Sort by spell level
      Else
        SortStructuredList(SpellList(), #PB_Sort_Ascending, OffsetOf(SpellEntry\Level), #PB_Byte)
      EndIf
      
      FirstElement(SpellList())
      *SelectedEntry = SpellList()
      
      ;Finished rebuilding list
      RebuildSpellList = #False
      something_changed = #True
    EndIf
    
    ;Use keyboard to select next spell (key DOWN)
    If LabyKeyPressed(#PB_Key_Down,150)
      ChangeCurrentElement(SpellList(), *SelectedEntry)
      NextElement(SpellList())
      If SpellList()
        *SelectedEntry = SpellList()
        If SpellOffset < ListSize(SpellList()) - 18
          SpellOffset +1
        EndIf
      EndIf
      something_changed = #True
    EndIf
    
    ;Use keyboard to select previous spell (key UP)
    If LabyKeyPressed(#PB_Key_Up,150)
      ChangeCurrentElement(SpellList(), *SelectedEntry)
      PreviousElement(SpellList())
      If SpellList()
        *SelectedEntry = SpellList()
        If SpellOffset > 0
          SpellOffset -1
        EndIf
      EndIf
      something_changed = #True
    EndIf
    
    If something_changed
      Protected DownEnabled.b = #True
      Protected Selected.b = #False
      
      ClearScreen(0)
      draw_plain_frame()
      MyDrawText(320, 20, GetString("MESSAGE_0576"), RGB(255, 128, 255), 0, #ALIGN_CENTER)
      
      x = 20
      y = 85
      NumberDrawn = 0
      
      If SpellOffset >= ListSize(SpellList()) - 18
        DownEnabled = #False
      EndIf
      If DoButton(#BUTTON_DOWN, 220, 400, #Null, DownEnabled, "", 0, 0, 150) Or (MouseInput\z < 0 And DownEnabled)
        SpellOffset + 1
      EndIf
      
      If DoButton(#BUTTON_UP, 220, 350, #Null, SpellOffset ! 0, "", 0, 0, 150) Or (MouseInput\z > 0 And SpellOffset > 0)
        SpellOffset - 1
      EndIf
      
      ;Change sort mode button
      If *Player\sorting_style = 1
        If DoButton(#BUTTON_SORT_NAME, 575, 200, #PB_Key_S, #True)
          *Player\sorting_style = 0
          SortStructuredList(SpellList(), #PB_Sort_Ascending, OffsetOf(SpellEntry\Name), #PB_String)
        EndIf
      Else
        If DoButton(#BUTTON_SORT_NUMBER, 575, 200, #PB_Key_S, #True)
          *Player\sorting_style = 1
          SortStructuredList(SpellList(), #PB_Sort_Ascending, OffsetOf(SpellEntry\Level), #PB_Byte)
        EndIf
      EndIf
      
      ;Spell level icon
      ;ClipSprite(#SPRITE_ICONS, LevelFilter*15, 15*3, 15, 15)
      ;DisplaySprite(#SPRITE_ICONS, 20, 10)
      
      ;All Schools icon
      If SchoolFilter = #SCHOOL_ALL
        Selected = #True
      EndIf
      DrawSpellSchoolIcon(#SCHOOL_ALL, 20, 50, Selected)
      If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release And MouseInput\x > 20 And MouseInput\x < 20 + 15 And MouseInput\y > 50 And MouseInput\y < 50 + 15 And SchoolFilter <> i
        MouseInput\LeftButton_wait_release = #True
        SchoolFilter = #SCHOOL_ALL
        RebuildSpellList = #True
      EndIf
      
      ;School filter button
      For i = 1 To #NR_OF_SPELL_SCHOOLS-1
        
        If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release And MouseInput\x > 20+i*15 And MouseInput\x < 20+i*15 + 15 And MouseInput\y > 50 And MouseInput\y < 50 + 15 And SchoolFilter <> i
          MouseInput\LeftButton_wait_release = #True
          SchoolFilter = i
          RebuildSpellList = #True
        EndIf
        
        ;Is this school selected?
        If SchoolFilter = i
          Selected = #True
        Else
          Selected = #False
        EndIf
        
        DrawSpellSchoolIcon(i, 20 + i*15, 50, Selected)
      Next
      
      ;Draw school name
      MyDrawText(20, 65, GetSchoolName(SchoolFilter), RGB(255, 128, 0))
      
      ;Draw each spell
      If SpellOffset = 0
        FirstElement(SpellList())
      Else
        SelectElement(SpellList(), SpellOffset)      
      EndIf
      
      Repeat
        
        ;Default color is white
        Color = RGB(255, 255, 255)
        
        ;Mouse over?
        If MouseInput\y > y And MouseInput\y < y + 16 And MouseInput\x > x And MouseInput\x < x + 200
          Color = RGB(255, 255, 0)
          If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
            MouseInput\LeftButton_wait_release = #True
            *SelectedEntry = SpellList()
          EndIf
        EndIf
        
        ;Is this the selected spell?
        If SpellList() = *SelectedEntry
          Color = RGB(0, 255, 0)
        EndIf
        
        ;Draw spell icon and name
        DrawSpellIcon(x, y, SpellList()\SpellID, 1)
        MyDrawText(x + 20, y, Str(SpellList()\Level), Color)
        MyDrawText(x + 40, y, SpellList()\name, Color)
        
        ;Draw up to 18 spells
        NumberDrawn + 1
        If NumberDrawn > 18
          Break
        EndIf
        
        y + 20
      Until Not NextElement(SpellList())
      
      ;Describe the selected spell
      DescribeSpell(*Player, 250, 80, *SelectedEntry\SpellID, 300)
      
      ;Extended version only spell?
      If spells(*SelectedEntry\SpellID)\ExendedOnly
        CompilerIf #EXTENDED_VERSION
          Color = RGB(0, 255, 0)
        CompilerElse
          Color = RGB(255, 0, 0)
        CompilerEndIf
        MyDrawText(250, 65, GetString("MESSAGE_1032"), Color)
      EndIf
      
      ; Right mouse button
      If MouseInput\RightButton And Not MouseInput\RightButton_wait_release
        MouseInput\RightButton_wait_release = #True
        Break
      EndIf
      
      ;OK button (enter)
      If DoButton(#BUTTON_ABORT, 510, 425, #PB_Key_Return) Or LabyKeyPressed(#PB_Key_Escape)
        Break
      EndIf
      
      end_screen()
    EndIf
    
  ForEver

EndProcedure

; -------------------------------------------------------------------------------

Procedure CreateSpellReadme()
  Protected Dim outtext.s(17)
  Protected spaces.s = "                                                                          "
  Protected SchoolID.w,j.w,k.w, lang.w, spellfile.s, maxlen.w
  
  For lang = 0 To ArraySize(Translations())
    Select Translations(lang)\ID$
      Case "english":    spellfile.s = "./readme_spells.txt"
      Case "german":     spellfile.s = "./liesmich_zauber.txt"
      Case "spanish":    spellfile.s = "./leeme_hechizos.txt"
      Case "norwegian":  spellfile.s = "./lesmeg_formler.txt"
      Case "hungarian":  spellfile.s = "./olvassel_spells.txt"
      Case "polish":     spellfile.s = "./CzytajTo_Czary.txt"
      Case "french":     spellfile.s = "./lisezmoi_sortileges.txt"
      Default: spellfile.s = "./spells_"+Translations(lang)\ID$+".txt"
    EndSelect
    CreateFile(1,spellfile)
    For SchoolID = 1 To #NR_OF_SPELL_SCHOOLS - 1
      Protected schoolname.s = GetSchoolName(SchoolID, lang)
      
      ;start new row every 3 schools
      If SchoolID % 3 = 1 
        outtext(0) = "  "
        outtext(1) = "--"
        For j = 1 To 9
          outtext(j+1) = "0"+Str(j)
        Next
        For j = 10 To 15
          outtext(j+1) = Str(j)
        Next
      EndIf
      
      maxlen = Len(schoolname)
      For j = 1 To 15
        For k = 0 To #NR_OF_SPELLS-1
          If spells(k)\school = SchoolID And spells(k)\level = j
            Break
          EndIf
        Next
        If Len(GetString( spells(k)\hash + "_name" )) > maxlen
          maxlen = Len(GetString( spells(k)\hash + "_name" ))
        EndIf
      Next
      
      outtext(0) = outtext(0)+"  "+Mid(schoolname+spaces,1,maxlen)
      outtext(1) = outtext(1)+Mid("-------------------------------------------------",1,maxlen+2)
      For j = 1 To 15
        For k = 0 To #NR_OF_SPELLS-1
          If spells(k)\school = SchoolID And spells(k)\level = j
            Break
          EndIf
        Next
        outtext(j+1) = outtext(j+1)+"  "+Mid(GetString( spells(k)\hash + "_name" )+spaces,1,maxlen)
      Next
      If SchoolID % 3 = 0  Or SchoolID = #NR_OF_SPELL_SCHOOLS-1 ;start new row after 3 schools
        For j = 0 To #NR_OF_SPELL_SCHOOLS-1
          WriteStringN( 1 , outtext(j) )
        Next
        WriteStringN( 1 , " " ) ;empy line
        WriteStringN( 1 , " " ) ;empy line
      EndIf
    Next
    
    ;Print detailed spell descriptions
    WriteStringN( 1, #CRLF$ ) 
    For k = 0 To #NR_OF_SPELLS-1
      If spells(k)\level
        WriteStringN( 1, #CRLF$ ) 
        WriteStringN( 1, GetString( spells(k)\hash + "_name" ) ) 
        WriteStringN( 1, "----------------" ) 
        WriteStringN( 1, GetString( spells(k)\hash + "_text" ) ) 
      EndIf
    Next
    
    ;Finished with this file!
    CloseFile(1)
  Next
EndProcedure

; -------------------------------------------------------------------------------

Procedure EnchantWeaponSpell(*Weapon.item_type, power.w)
  Protected Selection.w, bit.w, x.w, y.w
  Protected selectedEnchantment.q
  
  something_changed = #True
  Selection = 1
  
  Repeat

    ;check if there is enough power left for an enchantment
    For bit = 1 To #NR_OF_ENCHANTS
      Protected Enchantment.q = 1 << bit
      Protected cost.w = enchantment_value(Str(Enchantment)) 
      ;Weapon already has this enchantment?
      If (*Weapon\Enchantments & Enchantment = 0) And (power >= cost)
        Enchantment = 0
        Break  
      EndIf                
    Next bit
    If Enchantment <> 0 ;no selectable enchantement left
      ProcedureReturn
    EndIf

    Repeat
      If Not ReadInput() : Continue : EndIf
    
      ; #PB_Key_Down
      If LabyKeyPressed(#PB_Key_Down, 100) Or MouseInput\z < 0
        If Selection < #NR_OF_ENCHANTS
          Selection + 1
        EndIf
      EndIf
    
      ; #PB_Key_Up
      If LabyKeyPressed(#PB_Key_Up, 100) Or MouseInput\z > 0
        If Selection > 1
          Selection - 1
        EndIf
      EndIf
        
      If something_changed
        ClearScreen(0)
        draw_plain_frame(-1)
        MyDrawText(100+35, 40, GetString("MESSAGE_0564"), RGB(255,255,255))
        MyDrawText(100+35, 60, GetString("MESSAGE_0091")+" "+Str(power), RGB(255,255,255))
      
       ; character icon
        DrawPlayer(*CurrentPlayer, 100, 60-35)
      
        ;Draw each valid enchantment
        y = 100
        x = 50
        Protected Valid_Selection.b = #False      

        For bit = 1 To #NR_OF_ENCHANTS
          Enchantment = 1 << bit
          cost = enchantment_value(Str(Enchantment)) 
                        
          ;Mouse selection
          If MouseInput\x >= x And MouseInput\x < x+300 And MouseInput\y > y And MouseInput\y < y+19
            If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
              MouseInput\LeftButton_wait_release = #True
              Selection = bit
            EndIf
          EndIf

          ;Is this one selected?
          If selection = bit
            MyFrameBox(x, y-3, 300, 20, RGB(255,255,0))
            selectedEnchantment = Enchantment
          EndIf
        
        ;Weapon already has this enchantment?
          Protected color.l
          If *Weapon\Enchantments & Enchantment Or power < cost
            color = RGB(80, 80, 80)
          Else
            color = RGB(80, 255, 80)
            If Enchantment = selectedEnchantment
              Valid_Selection = #True
            EndIf
          EndIf                
        
          ;Enchantment description
          MyDrawText( x+40, y, GetEnchantmentDescription(Enchantment,#True)+" ("+Str(cost)+")", Color)        
          If *Weapon\Enchantments & Enchantment
            MyDrawText( x, y, "+", Color)
          EndIf
          y + 20
        Next bit
            
        ;Describe what the weapon already has
        DisplayItemTooltip(*Weapon, 366, 212)
      
        ; Okay Button (#PB_Key_Return)      
        If DoButton(#BUTTON_OK, 32, 430, #PB_Key_Return, Valid_Selection)
        
          ;Sound effect
          LabyPlaySound(#SOUND_JINGLE)
        
          ;Apply actual enchant
          *Weapon\Enchantments | selectedEnchantment | #ENCHANT_MAGIC
 
          power = power - enchantment_value(Str(selectedEnchantment))
 
          Break

        EndIf

        If DoButton(#BUTTON_ABORT, 280, 430, #PB_Key_Escape)
          ProcedureReturn
        EndIf

        end_screen()
      EndIf
    ForEver  
  ForEver
      
EndProcedure

Procedure TemporalRiftSpawns()
  Protected *Level.World  = PlayerGetInLevel(*CurrentPlayer)
  Protected actlevel.w = *Level\DungeonLevel
  Protected turnmod.w = (*CurrentPlayer\PlayerID + *CurrentPlayer\Statistics\Turns) % 100
  Protected spawned.i = #False
  Protected i.w,x.w,y.w 

  ForEach TemporalRift()
    If actlevel >= TemporalRift()\minlevel And turnmod = TemporalRift()\turnindex
      For i = 1 To 800
        Protected j.w = i
        If i < 21 ;shuffle the first 20 tiles so monsters appear in different places
          j = 1 + ( i + TemporalRift()\turnindex ) % 20 
        EndIf
        x = *CurrentPlayer\character_x + neighbour(j)\x
        y = *CurrentPlayer\character_y + neighbour(j)\y
        If TileIsFreeForMonster( x, y, *Level, #False) Or TileIsFreeForMonster( x, y, *Level, #True)
          ;dim rift may place water monsters on dry land and vice versa
          spawned = #True
          If IsOnScreen(x, y, *CurrentPlayer)
            sternchen(160+neighbour(j)\x*32,160+neighbour(j)\y*32,3)
            LabyPlaySound(#SOUND_POP)
          EndIf
          TemporalRift()\Monster\x = x
          TemporalRift()\Monster\y = y
          GetTile(x,y,*Level)\Monster = TemporalRift()\Monster
          DeleteElement(TemporalRift())
          Break
        EndIf
      Next i
    EndIf
  Next

  If spawned
    renderscene()
    main_wait_release = #True
  EndIf

EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 359
; FirstLine = 313
; Folding = ---------
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
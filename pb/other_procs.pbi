;------------------------------------------------------------------------------------------------------------------
;Returns #True if the specified coordinates are inside the level, #False otherwise
Procedure.b ValidLevelBounds( x.w, y.w, *Level.World )
  
  ;If x < 1-with_borders Or y < 1-with_borders Or x > *Level\Size+with_borders Or y > *Level\Size+with_borders
  If x < 0 Or y < 0 Or x > *Level\Size Or y > *Level\Size
    ProcedureReturn #False
  Else
    ProcedureReturn #True
  EndIf
  
EndProcedure

;------------------------------------------------------------------------------------------------------------------
Macro PlayerHasExploredLevel(PLAYERID_NUM, LEVELPOINTER)
  ( LEVELPOINTER\PlayersExplored & (1 << PLAYERID_NUM) )
EndMacro

;------------------------------------------------------------------------------------------------------------------
Macro PlayersOnSameLevel(PLAYER_A, PLAYER_B)
  (PLAYER_A\Dungeon = PLAYER_B\Dungeon And PLAYER_A\Level = PLAYER_B\Level)
EndMacro

;--------------------------------------------------------------------------------------------------------------
Procedure MySeed(seed.l)
  Protected j.w, dump.l
  RandomSeed(seed)
  For j = 0 To 623+Random(99)
    dump = dump ! Random(#MAX_LONG)
  Next j
EndProcedure
;--------------------------------------------------------------------------------------------------------------
Procedure.l MyRand(seq_sel.w,range.l)
  ;return random value from [0..range]
  ;seq_sel: the sequence number (rng slot)
  Protected i.w, tmp.q, result.l
  
  seq_sel = seq_sel * 3
  ;F(n) = a1*F(n-1) + a2*F(n-2) + a3*F(n-3) mod Prime
  tmp = #RNG_A1 * Game\Seed\rng[seq_sel + 0]
  tmp = tmp % #SG_PRIME
  tmp = tmp + #RNG_A2 * Game\Seed\rng[seq_sel + 1]
  tmp = tmp % #SG_PRIME
  tmp = tmp + #RNG_A3 * Game\Seed\rng[seq_sel + 2]
  tmp = tmp % #SG_PRIME
  ;shift F(n-1) <- F(n)
  Game\Seed\rng[seq_sel + 2] = Game\Seed\rng[seq_sel + 1]
  Game\Seed\rng[seq_sel + 1] = Game\Seed\rng[seq_sel + 0]
  Game\Seed\rng[seq_sel + 0] = tmp

  ;apply range transformation
  tmp = ( tmp * (range + 1) ) / #SG_PRIME
  result = tmp

  ProcedureReturn result   

EndProcedure
;--------------------------------------------------------------------------------------------------------------
Macro rngswap(swap1,swap2)
  Swap Game\Seed\rng[swap1*3 + 0], Game\Seed\rng[swap2*3 + 0]
  Swap Game\Seed\rng[swap1*3 + 1], Game\Seed\rng[swap2*3 + 1]
  Swap Game\Seed\rng[swap1*3 + 2], Game\Seed\rng[swap2*3 + 2]
EndMacro

;--------------------------------------------------------------------------------------------------------------
Procedure get_chance (chance_type.w)
  
  ; returns successes from the appropiate buffers
  Protected result.w
  
  Select chance_type
      
      ;general percent chance
    Case #CHANCE_PERCENT 
      result = MyRand(#CHANCE_PERCENT,99) + 1
      
      ;50/50 chance (return #True or #False)
    Case #CHANCE_COINTOSS
      result = MyRand(#CHANCE_COINTOSS,1)
      
      ;1-6 next herb heal
    Case #CHANCE_HERBHEAL
      result = MyRand(#CHANCE_HERBHEAL,5) + 1
      
      ;1-6 next crysolit boost
    Case #CHANCE_CRYSOLITE
      result = MyRand(#CHANCE_CRYSOLITE,5) + 1
      
      ;1-3 next quality rating
    Case #CHANCE_POWERLEVEL
      result = MyRand(#CHANCE_POWERLEVEL,2) + 1
      
      ;1-100 chance for item to break or take damage
    Case #CHANCE_BREAKITEM
      result = MyRand(#CHANCE_BREAKITEM,99) + 1
      
      ;1-100 chance to resist spells, petrify, etc.
    Case #CHANCE_PLAYER_RESIST
      result = MyRand(#CHANCE_PLAYER_RESIST,99) + 1
      
    Case #CHANCE_MONSTER_RESIST
      result = MyRand(#CHANCE_MONSTER_RESIST,99) + 1

    Case #CHANCE_SNEAK
      result = MyRand(#CHANCE_SNEAK,99) + 1

      ;1-100 monster spawn chance
    Case #CHANCE_MONSTERSPAWN
      result = MyRand(#CHANCE_MONSTERSPAWN,99) + 1
      
      ;1-100 random treasure generation
    Case #CHANCE_TREASURE
      result = MyRand(#CHANCE_TREASURE,99) + 1
      
      ;1-100 fishing chance
    Case #CHANCE_FISHING
      result = MyRand(#CHANCE_FISHING,99)
      
      ;1-100 hit chance
    Case #CHANCE_ATTACK
      result = MyRand(#CHANCE_ATTACK,99) + 1
      
      ;1-100 chance to learn new lore
    Case #CHANCE_LORE
      result = MyRand(#CHANCE_LORE,99) + 1
      
      ;Random potion
    Case #CHANCE_ALCHEMY
      rngswap(#CHANCE_ALCHEMY,#CHANCE_TREASURE)
      result = GenerateRandomItem(#ITEMTYPE_POTION, #True, 1)
      rngswap(#CHANCE_ALCHEMY,#CHANCE_TREASURE)
      
      ;Random wand/staff
    Case #CHANCE_THAMATURUGY
      rngswap(#CHANCE_THAMATURUGY,#CHANCE_TREASURE)
      result = GenerateRandomItem(#ITEMTYPE_BASTON, #True,150)
      rngswap(#CHANCE_THAMATURUGY,#CHANCE_TREASURE)
      
      ;0-255 for generating random gold amount
    Case #CHANCE_GOLD
      result = MyRand(#CHANCE_GOLD,255)
      
      ;1-100 chance to see if the gods are pleased
    Case #CHANCE_GODS
      result = MyRand(#CHANCE_GODS,99) + 1
      
      ;Random SpellID for scrolls
    Case #CHANCE_SCROLL
      Protected sum.l = 0
      Protected target.l = MyRand(#CHANCE_SCROLL,scroll_chance_sum -1)
      For result = 1 To #NR_OF_SPELLS
        sum = sum + spells(result)\scroll_chance
        If sum > target
          Break
        EndIf
      Next result
      
      ;ItemID for the next boulder content
    Case #CHANCE_BOULDER
      Select MyRand(#CHANCE_BOULDER,99)
        Case 0 To 6 ; 7%
          rngswap(#CHANCE_BOULDER,#CHANCE_TREASURE)
          result = GenerateRandomItem(#ITEMTYPE_EMERALD, #True)
          rngswap(#CHANCE_BOULDER,#CHANCE_TREASURE)
          
        Case 7 To 26 ; 20%
          result = #OBJECT_STAHLKUGELN
          
        Default
          result = #OBJECT_STEINE            
      EndSelect
      
      ;1-100 chance to cast spell successfully
    Case #CHANCE_SPELL_01 To #CHANCE_SPELL_15
      result = MyRand(chance_type,99) + 1
      
      ;1-100 chance for critical hits
    Case #CHANCE_CRITICAL
      result = MyRand(#CHANCE_CRITICAL,99) + 1      
      
      ;0-99 chance to dodge
    Case #CHANCE_DODGE
      result = MyRand(#CHANCE_DODGE,99)

    Default
      LOG_WARNING("Trying to generate a unknown random number with GetChance(" + Str(chance_type) + ")")
      ProcedureReturn 0
      
  EndSelect
  
  ProcedureReturn result
  
EndProcedure
; --------------------------------------------------------------------------------
; creates a "random" hash value from [0..range]
; depending only on the given string and the game master seed
; thus producing "consistent unpredicability"
Procedure.q HashRand(hash.s,range.q)
  Protected current.q = range / 2
  Protected sha.s, i.i, digits.i 
  sha = StringSHA1("dfgrghy"+hash+"|"+Str(Game\Seed\MasterSeed))
  sha = UCase(sha) ;PB sha strings are lowercase
  For i = 1 To Len(sha) Step 4 ;hex string to number conversion
    digits = Val("$"+Mid(sha,i,4)) ;in chunks of 4 digits
    current = current << 16 ;shift
    current = current + digits
    current = current % (range+1)
  Next i
EndProcedure

; --------------------------------------------------------------------------------
; human readable string-number conversion using consonants and vocals alternating
; thus getting 32 bit values in 9 chars instead of 8 (hex)
; but the result is pronouncable and thus more easy to handle manually

Global ConversionChars$ = "abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTVWXYZ"
Global Vocals$ = "aeiou"
Global Consonants$ = "bcdfghjklmnpqrstvwxyz"

Procedure.s NumToString(number.q)
  Protected result$ = "", cc$ = Consonants$
  Protected pos.w
  While number
    pos = number % Len(cc$) + 1
    number = number / Len(cc$)
    result$ = Mid(cc$,pos,1) + result$
    If cc$ = Vocals$
      cc$ = Consonants$
    Else
      cc$ = Vocals$
    EndIf
  Wend
  ProcedureReturn result$
EndProcedure
; --------------------------------------------------------------------------------
Procedure.q StringToNum(InStr$)
  Protected result.q = 0, pos.w
  Protected digit$, i.i, cc$
  
  For i = 1 To Len(InStr$)
    digit$ = Mid(InStr$,i,1)
    cc$ = Vocals$
    pos = FindString(Vocals$,digit$)
    If pos = 0
      pos = FindString(Consonants$,digit$)
      If pos = 0
        ProcedureReturn -1
      EndIf
      cc$ = Consonants$
    EndIf
    result = result * Len(cc$)
    result = result + pos -1
  Next i
  ProcedureReturn result
EndProcedure
; --------------------------------------------------------------------------------
; human readable string-number conversion using a larger base than hex
; thus getting 32 bit values in 6 chars instead of 8

Procedure.s NumToString2(number.q)
  Protected result$ = "", pos.w
  While number
    pos = number % Len(ConversionChars$) + 1
    number = number / Len(ConversionChars$)
    result$ = Mid(ConversionChars$,pos,1) + result$
  Wend
  ProcedureReturn result$
EndProcedure
; --------------------------------------------------------------------------------
Procedure.q StringToNum2(InStr$)
  Protected result.q = 0, pos.w
  Protected digit$, i.i
  For i = 1 To Len(InStr$)
    digit$ = Mid(InStr$,i,1)
    pos = FindString(ConversionChars$,digit$)
    If pos = 0
      ProcedureReturn -1
    EndIf
    result = result * Len(ConversionChars$)
    result = result + pos -1
  Next i
  ProcedureReturn result
EndProcedure
; --------------------------------------------------------------------------------
;Math extensions

Procedure Min(num1.i, num2.i)
  
  If num1 > num2
    ProcedureReturn num2
  EndIf
  
  ProcedureReturn num1
  
EndProcedure

; --------------------------------------------------------------------------------

Procedure Max(num1.i, num2.i)
  
  If num1 < num2
    ProcedureReturn num2
  EndIf
  
  ProcedureReturn num1
  
EndProcedure
; --------------------------------------------------------------------------------

;about 100% faster than PureBasic's Abs which is meant for Double data type
Procedure iAbs (val.i)
  
  If val < 0
    ProcedureReturn -val
  EndIf
  
  ProcedureReturn val
  
EndProcedure
; --------------------------------------------------------------------------------

Procedure count_bits(val.u)
  
  Protected bits.i = 0
  
  While val
    bits = bits + ( val & 1 )
    val >> 1
  Wend
  
  ProcedureReturn bits
  
EndProcedure
; --------------------------------------------------------------------------------

Procedure show_invisible(*Player.character_data, *monster.monster_type)
  Protected xx.w = *monster\x - *Player\character_x
  Protected yy.w = *monster\y - *Player\character_y
  
  ; Unsichtbares Monster darstellen
  If MonsterHasTrait(*monster\number, #MONSTERABILITY_UNSICHTBAR)
    If IsOnScreen(*Monster\x, *Monster\y, *Player)
      DisplayTransparentSprite(GetTransculentSprite(monster(*monster\number)\sprite, 128), 160+xx*32, 160+yy*32)
    EndIf
  EndIf
  
EndProcedure

; --------------------------------------------------------------------------------------

Procedure AddMessage(*Player.character_data, Message$, Color.w)
  
  ;Limit to max number of messages
  If ListSize( Game\OldMessages() ) > #MAX_MESSAGES
    FirstElement( Game\OldMessages() )
    DeleteElement(Game\OldMessages() )
  EndIf
  
  ;Add the new message
  LastElement( Game\OldMessages() )
  AddElement( Game\OldMessages() )
  With Game\OldMessages()
    \color = Color
    \message = Message$
    \time = FormatDate("%hh:%ii:%ss", Date())
    If *Player
      \sprite = *Player\Apperance - 100 ; < 0 -> monster sprite
      If (*Player\creature_typ = #CREATURE_DOPPELGANGER) Or (*Player\creature_typ = 0) Or 
         (*Player\creature_typ = #CREATURE_COMPANION)
        \sprite = \sprite + 100 ; > 0 -> player sprite
      EndIf
    Else
      \sprite = 100 ;no sprite
    EndIf
  EndWith
  
EndProcedure

; --------------------------------------------------------------------------------------

; Write out a single message
Procedure message(text.s, farbe.w)
  
  AddMessage(*CurrentPlayer, GetString(text), farbe)
  EndScreenDelay(Options\delay_animation)
  
EndProcedure

; --------------------------------------------------------------------------------------

; Write out a single message consisting of 2 texts
Procedure message2(text1.s, text2.s, farbe.w)
  
  AddMessage(*CurrentPlayer, GetString(text1) + GetString(text2),farbe)
  EndScreenDelay(Options\delay_animation)
  
EndProcedure

; --------------------------------------------------------------------------------------

; Find/Steal Item
Procedure nachricht2(text.s, *Item.item_type)
  
  AddMessage(*CurrentPlayer, GetString(text) + " " + GetItemName(*Item), #COLOR_YELLOW)
  EndScreenDelay(Options\delay_animation)
  
EndProcedure

; --------------------------------------------------------------------------------------

; Find Gold
Procedure nachricht3(text1.s,anz.w,text2.s)
  
  Protected ausgabe.s = GetString(text1) + Str(anz) + GetString(text2)
  AddMessage(*CurrentPlayer, ausgabe,#COLOR_YELLOW)
  EndScreenDelay(Options\delay_animation)
  
EndProcedure

; --------------------------------------------------------------------------------------

; Monsterlore
Procedure.s nachricht5(text.s,mon.w)
  
  Protected ausgabe.s = GetString(text) + GetString(monster(mon)\hash)
  ProcedureReturn ausgabe
  
EndProcedure

; --------------------------------------------------------------------------------------

; Variable Text
Macro nachricht6(MESSAGEID, STRING) : GetString(MESSAGEID) + STRING : EndMacro

; --------------------------------------------------------------------------------------

; Eine Nachricht nach unten links schreiben
Procedure nachricht7(text.s,farbe.w)
  
  AddMessage(*CurrentPlayer, text,farbe)
  EndScreenDelay(Options\delay_animation)
  
EndProcedure

; --------------------------------------------------------------------------------------
;This makes the specified player travel 1 turn back in time
Procedure DoPlayerTimeTravel(*Player.character_data)
  Protected i.w
  
  ;First check if we can travel further back
  If ListSize( *Player\OldTurns() ) < 2
    message("MESSAGE_0048", #COLOR_RED)
    LabyPlaySound(#SOUND_BOTCH)
    ProcedureReturn
  EndIf
  
  LabyPlaySound(#SOUND_DEATHMAGIC)
  
  ;Fade out to white
  For i = 0 To 255 Step 4
    laby_screen(#False)
    DisplayRGBFilter(0, 0, 640, 480, i, i, i)
    EndScreenDelay()
  Next
  
  ;Go 1 turn back in time
  LastElement( *Player\OldTurns() )
  ;Remove the actual frame from history (we cannot travel forward)
  DeleteElement( *Player\OldTurns() )
  LastElement( *Player\OldTurns() )
  With *Player\OldTurns()
    *Player\character_x = \Pos\x
    *Player\character_y = \Pos\y
    
    *Player\Level = \LevelID
    *Player\Dungeon = \DungeonID
    
    *Player\lifepoints = \Life
    *Player\maxlifepoints = \MaxLife
    *Player\mana = \Mana
    *Player\maxmana = \MaxMana
    
    *Player\Durst = \Thirst
    *Player\Hunger = \Hunger
    *Player\poison = \Poison
    *Player\krankheit = \Disease
    *Player\krankheitdauer = \DiseaseDuration
    *Player\betrunken = \Drunk
    *Player\Face = \Facing
  EndWith
  GenerateStatchecksum(*Player, #True) ;set new checksum after legal stat change

  UpdateQuickbarSpells(*Player) ;grey or not
  GenerateEffectList(*Player)
  
  ;Fade in from white
  For i = 0 To 255 Step 4
    laby_screen(#False)
    DisplayRGBFilter(0, 0, 640, 480, 255-i, 255-i, 255-i)
    EndScreenDelay()
  Next
  
  ;Dont end the turn!
  *Player\EndTurn = #False
  
EndProcedure


; --------------------------------------------------------------------------------------

Procedure is_field_attackable(x.w, y.w, *Level.World)
  
  Protected attackable_field.b
  
  ;attack iceblocks and fire as well
  Select GetTileForeground(x, y, *Level)
    Case #FIELD_FIRE1:
      attackable_field = #True
    Case #FIELD_FIRE2:
      attackable_field = #True
    Case #FIELD_ICE:
      attackable_field = #True
;    Case #FIELD_ROCK
;      attackable_field = #True
    Default
      attackable_field = #False
  EndSelect
  
  ProcedureReturn attackable_field
  
EndProcedure

; --------------------------------------------------------------------------------------
;Checks if there is a line of vision between the two specified coordinates. An optional max range can be specified
Procedure.b CheckLineOfSight( srcX.w, srcY.w, targetX.w, targetY.w, *Level.World, maxRange.w = #PB_Any, last_tile_mode.b = #LOS_NORMAL )
  
  ;Protected attackable_field.b = #False
  
  ;Check if it is possible at all to have vision
  If srcX <> targetX And srcY <> targetY
    ProcedureReturn #False
  EndIf
  
  ;Check if target is within range (-1 means infinite)
  If maxRange <> #PB_Any And iAbs( srcX - targetX ) + iAbs( srcY - targetY ) > maxRange
    ProcedureReturn #False
  EndIf

  If last_tile_mode <> #LOS_IMPASSABLE_TILE And TileIsImpassable(targetX, targetY, *Level)
    ProcedureReturn #False
  EndIf
  
  ;Check if any tiles block vision
  If srcY = targetY
    ;Check X direction
    Protected x.w = targetX - srcX
    x = x - Sign(x)
    While iAbs(x) > 0
      
      ;Check tile
      If x <> targetX - srcX ;Or Not attackable_field
        If TileBlocksSight(srcX + x, srcY, *Level)
          ProcedureReturn #False
        EndIf
      EndIf
      
      ;Next tile
      x = x - Sign(x)
      
    Wend
  Else
    ;Check Y direction
    Protected y.w = targetY - srcY
    y = y - Sign(y)
    While iAbs(y) > 0    
      
      ;Check tile
      If y <> targetY - srcY ;Or Not attackable_field
        If TileBlocksSight(srcX, srcY + y, *Level)
          ProcedureReturn #False
        EndIf
      EndIf
      
      ;Next tile
      y = y - Sign(y)
    Wend
  EndIf
  
  ;We can see them alright
  ProcedureReturn #True
  
EndProcedure

Procedure matching_tile_select(select_mode.b, x.w, y.w, *Player.character_data, *Level.World) 
  Protected foreground = GetTileForeground(x, y, *Level)
  Protected background = GetTileBackground(x, y, *Level)
  Protected *Monster.monster_type = GetTileMonster(x, y, *Level)
  Protected i.w
  
  Select select_mode
    Case #SELECT_MONSTER_TILE,#SELECT_MONSTER_DIRECT
      If *Monster 
        If (Not MonsterHasTrait(*Monster\number, #MONSTERABILITY_UNSICHTBAR)) Or 
           PlayerHasEnchantment(*Player, #SPELL_VIEW_INVISIBLE) Or 
           PlayerHasEnchantment(*Player, #SPELL_GHOSTDANCE) Or 
           ( *Player\SkillsKnown[#SKILL_MONSTER_SPUEREN] )
          ProcedureReturn #True
        EndIf
      EndIf
    Case #SELECT_BONES
      If fields(foreground)\HasBones
        ProcedureReturn #True
      EndIf
    Case #SELECT_BOULDER
      If foreground = #FIELD_ROCK Or foreground = #FIELD_ICE
        ProcedureReturn #True
      EndIf
    Case #SELECT_DIG_SITE
      If foreground = #FIELD_HIDDEN_TREASURE2 Or foreground = #FIELD_UNMARKED_GRAVE
        ProcedureReturn #True
      EndIf
    Case #SELECT_WALL
      If background = *Level\WallType Or background = #FIELD_SECRET_DOOR
        ProcedureReturn #True
      EndIf
    Case #SELECT_LOCK
      If foreground = #FIELD_DOOR2 Or foreground = #FIELD_GREENCHEST1 Or foreground = #FIELD_BLUECHEST1 Or foreground = #FIELD_PORTCULIS2
        ProcedureReturn #True
      EndIf
    Case #SELECT_PLAYER
      ForEach PlayerList()
        If x = PlayerList()\character_x And y = PlayerList()\character_y And 
           PlayersOnSameLevel(*Player, PlayerList()); And PlayerList()\creature_typ = 0
          ProcedureReturn #True ;allow player spells to target creatures too
        EndIf
      Next
    Case #SELECT_CREATURE
      ForEach PlayerList()
        If x = PlayerList()\character_x And y = PlayerList()\character_y And
           PlayersOnSameLevel(*Player, PlayerList()) And PlayerList()\creature_typ <> 0
          ProcedureReturn #True
        EndIf
      Next
    Case #SELECT_RUNE
      If foreground = #FIELD_RUNE1 Or foreground = #FIELD_RUNE2 Or foreground = #FIELD_RUNE3
        ProcedureReturn #True
      EndIf
    Case #SELECT_WATER
      If background = #FIELD_WATER Or background = #FIELD_WATERMONSTER
        ProcedureReturn #True
      EndIf
    Case #SELECT_LAVA
      If background = #FIELD_LAVA
        ProcedureReturn #True
      EndIf
    Case #SELECT_TRAP
      If fields(foreground)\IsTrap And GetTileStat2(x, y, *Level) < 0 ;DETECTED traps only
        ProcedureReturn #True
      EndIf
    Case #SELECT_QUESTIONMARK
      If foreground = #FIELD_QUESTIONMARK
        ProcedureReturn #True
      EndIf
    Case #SELECT_COLLECTABLE
      If background = #FIELD_WATER_GOLD Or background = #FIELD_WATER_CHEST Or background = #FIELD_WATER_GREEN_CHEST
        ProcedureReturn #True
      EndIf
      If foreground = #FIELD_GOLD Or foreground = #FIELD_CHEST Or foreground = #FIELD_BLUECHEST2 Or foreground = #FIELD_GREENCHEST2
        ProcedureReturn #True
      EndIf
      If GetTileItem(x, y, *Level)
        ProcedureReturn #True
      EndIf
    Case #SELECT_FREE_TILE
      If fields(foreground)\block_walk = #False And fields(background)\block_walk = #False And *Monster = #Null
        ProcedureReturn #True
      EndIf
    Case #SELECT_NEXUS
      If foreground = #FIELD_NEXUS
        ProcedureReturn #True
      EndIf
    Case #SELECT_SANKTUM
      If foreground = #FIELD_SANKTUM
        ProcedureReturn #True
      EndIf
    Case #SELECT_ITEM_FREE
      If Not GetTileItem(x, y, *Level)
        ProcedureReturn #True
      EndIf
  EndSelect

ProcedureReturn #False

EndProcedure

; ------------------------------------------------------------------------------------------
Procedure select_field(CheckLOS.b = #LOS_NORMAL, MaxRange.b = #PB_Any, select_mode.b = #SELECT_MONSTER_TILE)
  
  Shared frame, spell_x, spell_y, xPos.w, yPos.w
  Protected raus.w = 0
  Protected i.w, j.w
  Protected Vision.b
  Static CursorFlash.b
  
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  
  ;Figure out how many tiles we can see
  Vision = 1 + PlayerGetVision(*CurrentPlayer)/32
  If *CurrentPlayer\SkillsKnown[#SKILL_MONSTER_SPUEREN]    ;monster sense allows us to target anything
    Vision = 4
  EndIf
  Vision = Min(Vision, 5)
  
  Protected no_tunnel.b = CheckLOS & #LOS_NOTUNNEL
  CheckLOS = CheckLOS & 63
  Protected distance.w = 9999  
  Protected myCheckLOS.b = #False
  If CheckLOS = #LOS_NORMAL Or CheckLOS = #LOS_IMPASSABLE_TILE
    myCheckLOS = #True
  EndIf

  If CheckLOS = #LOS_DIAGONAL ;free for any visible tile (instead only orthogonal)
    For i = -1 - Vision To 1 + Vision
      For j = -1 - Vision To 1 + Vision
        If matrix(#HALF_MATRIX_SIZE+i, #HALF_MATRIX_SIZE+j) > 1 Or *CurrentPlayer\SkillsKnown[#SKILL_MONSTER_SPUEREN]
          If matching_tile_select(select_mode, *CurrentPlayer\character_x + i, *CurrentPlayer\character_y + j, *CurrentPlayer, *Level)
            If i*i + j*j < distance ; found closer match
              spell_x = i
              spell_y = j
              distance = i*i + j*j
            EndIf
          EndIf
        EndIf
      Next j
    Next i
  Else ;normal orthogonal
    If PlayerHasEnchantment(*CurrentPlayer, #SPELL_TUNNEL) And Not no_tunnel
      myCheckLOS = #False
    EndIf
    ;check first if previous selected field is valid so cursor may stay in place then
    If Not matching_tile_select(select_mode, *CurrentPlayer\character_x + spell_x, *CurrentPlayer\character_y + spell_y, *CurrentPlayer, *LEvel)
      For j = 1 To 4 ;else, we look for matching tiles to auto-pre-select
        For i = 0 To Vision
          If matching_tile_select(select_mode, *CurrentPlayer\character_x + neighbour(j)\x*i, *CurrentPlayer\character_y + neighbour(j)\y*i, *CurrentPlayer, *Level)
            If i < distance ;found closer match
              spell_x = neighbour(j)\x*i
              spell_y = neighbour(j)\y*i
              distance = i
            EndIf
            Break
          EndIf
          If TileBlocksSight(*CurrentPlayer\character_x + neighbour(j)\x*i, *CurrentPlayer\character_y + neighbour(j)\y*i, *Level) And myCheckLOS
            Break
          EndIf
        Next
      Next
    EndIf
  EndIf
  
  Repeat

    If mouse_tile_clicked
      spell_x = mouse_tile_x - #HALF_MATRIX_SIZE +1
      spell_y = mouse_tile_y - #HALF_MATRIX_SIZE +1
      mouse_tile_clicked = #False
      Break
    EndIf

    If Not ReadInput() : Continue : EndIf
    
    If LabyKeyPressed(#PB_Key_Space) Or LabyKeyPressed(#PB_Key_Return) Or LabyKeyPressed(#PB_Key_F) Or LabyKeyPressed(#PB_Key_L) Or LabyKeyPressed(#PB_Key_A)
      raus = 1
    EndIf
    
    For i = 0 To 9 ;number keys
      If LabyKeyPressed(numkey(i))
        raus = 1
      EndIf
    Next
    
    ; #PB_Key_Up
    If LabyKeyPressed(#PB_Key_Up, 150)
      spell_y - 1
    EndIf
    
    ; #PB_Key_Down
    If LabyKeyPressed(#PB_Key_Down, 150)
      spell_y + 1
    EndIf
    
    ; #PB_Key_Left
    If LabyKeyPressed(#PB_Key_Left, 150)
      spell_x - 1
    EndIf
    
    ; #PB_Key_Right
    If LabyKeyPressed(#PB_Key_Right, 150)
      spell_x + 1
    EndIf
    
    ; #PB_Key_Escape
    If LabyKeyPressed(#PB_Key_Escape)
      ProcedureReturn #False
    EndIf
    
    ;Abort with mouse
    If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
      ProcedureReturn #False
    EndIf
    
    ;Clip to valid values
    spell_x = Limit(spell_x, -5, 5)
    spell_y = Limit(spell_y, -5, 5)
    
    ;If something_changed
    laby_screen(#False)
    
    Protected x.w = 30
    Protected y.w = 30
    Protected mouseclick.b = 0
    If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
      MouseInput\LeftButton_wait_release = 1
      mouseclick = 1
    EndIf
    If MouseInput\x <> MouseInput\x_old Or MouseInput\y <> MouseInput\y_old
      For i = 1 To 9
        For j = 1 To 9
          If MouseInput\x >= x + i * 32 - 32 And MouseInput\x <= x + i * 32 And MouseInput\y >=  y + j * 32 - 32 And MouseInput\y <= y + j * 32
            spell_x = i - 5
            spell_y = j - 5
          EndIf
        Next
      Next
    EndIf
    
    ; Display fieldname for cursor
    If matrix(#HALF_MATRIX_SIZE+spell_x, #HALF_MATRIX_SIZE+spell_y) > 1 ; tile is visible
      Protected *Item.item_type
      Protected Background.a = GetTileBackground(*CurrentPlayer\character_x + spell_x, *CurrentPlayer\character_y + spell_y, *Level)
      Protected Foreground.a = GetTileForeground(*CurrentPlayer\character_x + spell_x, *CurrentPlayer\character_y + spell_y, *Level)
      
      If fields(Foreground)\IsTrap And 
        ( GetTileStat2(*CurrentPlayer\character_x + spell_x, *CurrentPlayer\character_y + spell_y, *Level) > -1 )
        Foreground = 0 ;undetected trap
      ElseIf Foreground = #FIELD_SECRET_DOOR Or Foreground = #FIELD_ILLU_WALL_UNDETECTED
        Foreground = 0
        Background = #FIELD_WALL 
      EndIf
      Protected Description$
      
      ;Clear any existing messages first
      ClearMessageWindow()
      
      ;Tile
      If Foreground
        Description$ = GetString(fields(Background)\hash + "_name" ) + " (" + GetString(fields(Foreground)\hash + "_name" ) + ")"
      Else
        Description$ = GetString(fields(Background)\hash + "_name" )
      EndIf
      MyDrawText(25, #MESSAGES_POSY-15, Description$, RGB(255,255,255)) 
      
      ;Monster
      Protected *Monster.monster_type = GetTileMonster( *CurrentPlayer\character_x + spell_x, *CurrentPlayer\character_y + spell_y, *Level )
      If *Monster And ( MonsterHasTrait(*Monster\number, #MONSTERABILITY_UNSICHTBAR) = 0 Or
         PlayerHasEnchantment(*CurrentPlayer, #SPELL_VIEW_INVISIBLE) Or
         PlayerHasEnchantment(*CurrentPlayer, #SPELL_GHOSTDANCE) Or
         *CurrentPlayer\SkillsKnown[#SKILL_MONSTER_SPUEREN] )
        MyDrawText(25, #MESSAGES_POSY-30, GetString(monster(*Monster\number)\hash) , RGB(255,0,0)) 
      EndIf
      
      ;Item
      *Item = GetTileItem(*CurrentPlayer\character_x + spell_x, *CurrentPlayer\character_y + spell_y, *Level)
      If *Item
        MyDrawText(25, #MESSAGES_POSY-45, GetItemName(*Item) , RGB(255,255,0))
      EndIf
      
    EndIf
    
    ;Selection box
    If CheckLOS And (CheckLOS <> #LOS_DIAGONAL) And (spell_x And spell_y)
      ;draw red x if cursor is not orthogonal
      ClipSprite(#SPRITE_TILESET_LABYRINTH, 32, 24*32, 32, 32)
    Else
      ClipSprite(#SPRITE_TILESET_LABYRINTH, (CursorFlash/10)*32, 32, 32, 32)
    EndIf
    DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, 160+spell_x*32, 160+spell_y*32)
    
    CursorFlash + 2
    If CursorFlash > 40
      CursorFlash = 0
    EndIf
    
    end_screen()
    ;EndIf
    
  Until raus = 1 Or mouseclick = 1
  
  ;Calculate exact position of spell target
  xPos = *CurrentPlayer\character_x + spell_x
  yPos = *CurrentPlayer\character_y + spell_y
  
  ;Print selected coordinate?
  LOG_VERBOSE("select coord:"+Str(xPos)+","+Str(yPos))

  ;Do we need to check line of sight?
  If ( CheckLOS = #LOS_NORMAL Or CheckLOS = #LOS_IMPASSABLE_TILE ) And ( Not PlayerHasEnchantment(*CurrentPlayer, #SPELL_TUNNEL) Or no_tunnel)
    If Not CheckLineOfSight(*CurrentPlayer\character_x, *CurrentPlayer\character_y, xPos, yPos, *Level, MaxRange, CheckLOS)
      message("MESSAGE_0233",#COLOR_BLUE)
      ProcedureReturn #False
    EndIf
  EndIf

  If select_mode = #SELECT_MONSTER_DIRECT And Not matching_tile_select(select_mode, xPos, yPos, *CurrentPlayer, *Level)
    message("MESSAGE_0600",#COLOR_BLUE)
    ProcedureReturn #False ;only accept targeting visible monsters
  EndIf
  
  ProcedureReturn #True
  
EndProcedure

; --------------------------------------------------------------------------------------
;Returns #True if the specified position is on the current player's screen. #False otherwise
Procedure.b IsOnScreen(posX.w, posY.w, *Player.character_data)
  
  If (iAbs(posX - *Player\character_x) > #HALF_MATRIX_SIZE-2)
    ProcedureReturn #False
  EndIf
  
  If (iAbs(posY - *Player\character_y) > #HALF_MATRIX_SIZE-2)
    ProcedureReturn #False
  EndIf
  
  ProcedureReturn #True
  
EndProcedure

; --------------------------------------------------------------------------------
;This procedure initialize all static data. This should normally only be needed once on game startup
Procedure InitializeStaticResources(*Thread)
  init_creatures()  
  init_spells()
  InitializeSkills()
  InitializeItems() 
  InitializeFields()
  InitializeNeighbourTable()
  InitializeLOS()
EndProcedure

; --------------------------------------------------------------------------------------
;This animates the sprite into rising out of the ground
Procedure DoRiseAnimation(nr.w, SpriteID.i, landmode.w = 0)
  Protected columns.w, i.w, inhalt_x.w, inhalt_y.w, bit.w = 1, k.w, xmod_new.w, ymod_new.w
  
  ;Need to clip the sprite?
  If SpriteID = #SPRITE_TILESET_MONSTERANIM Or SpriteID = #SPRITE_TILESET_CHARACTER
    
    If nr <> 0
      nr - 1
    EndIf
    
    ;These are 8x8 sprite sheets
    inhalt_x = nr % 8
    inhalt_y = nr / 8
    
  EndIf
  
  ;Animate the sprite appearing out of the ground
  If landmode <> 0
    For i = 1 To 32
      RenderScene()
      bit = 1
      For k = 1 To 4
        If landmode & bit
          xmod_new = neighbour(k)\x
          ymod_new = neighbour(k)\y
          ClipSprite(SpriteID, inhalt_x * 32, inhalt_y * 32, 32, i)
          DisplayTransparentSprite(SpriteID, 160+xmod_new*32, 160+ymod_new*32+(32-i))
        EndIf
        bit = bit * 2
      Next
      EndScreenDelay()
    Next
  Else
    For i = 1 To 32
      RenderScene()
      ClipSprite(SpriteID, inhalt_x * 32, inhalt_y * 32, 32, i)    
      DisplayTransparentSprite(SpriteID, 160+xmod*32, 160+ymod*32+(32-i))
      EndScreenDelay()
    Next
  EndIf  
  
EndProcedure

; --------------------------------------------------------------------------------------
;Water monster rises
Procedure DoRiseAnimationWater(*Player.character_data, nr.i, watermode.w = 0)
  
  Shared xmod, ymod
  Protected  i.w, bit.w = 1, k.w, xmod_new.w, ymod_new.w
  Protected *Level.World = PlayerGetInLevel(*Player)
  
  ;Animate the sprite appearing out of the ground
  If watermode <> 0
    For i = 1 To 32
      RenderScene()
      bit = 1
      For k = 1 To 4
        If watermode & bit
          xmod_new = neighbour(k)\x
          ymod_new = neighbour(k)\y
          
          ; Water
          DrawTile(0, GetTileBackground(*Player\character_x+xmod_new, *Player\character_y+ymod_new, *Level), #HALF_MATRIX_SIZE+xmod_new, #HALF_MATRIX_SIZE+ymod_new, 0, 0)
          
          ;Draw the sprite
          ClipSprite(nr, 0, 0, 32, i)
          DisplayTransparentSprite(nr, 160+xmod_new*32, 160+ymod_new*32+(32-i))
        EndIf
        bit = bit * 2
      Next
      EndScreenDelay()
    Next
  Else
    For i = 1 To 32
      RenderScene()
      
      ; Water
      DrawTile(0, GetTileBackground(*Player\character_x+xmod, *Player\character_y+ymod, *Level), #HALF_MATRIX_SIZE+xmod, #HALF_MATRIX_SIZE+ymod, 0, 0)
      
      ;Draw the sprite
      ClipSprite(nr, 0, 0, 32, i)
      DisplayTransparentSprite(nr, 160+xmod*32, 160+ymod*32+(32-i))
      
      EndScreenDelay()
    Next
  EndIf  
  
EndProcedure


; ------------------------------------------------------------------------------------------

Procedure LabyDelay( time.l )
  
  If time <= 0
    ProcedureReturn
  EndIf

  ;Now sleep!
  Delay(time)
  
EndProcedure

; ----------------------------------------------------------------
;Display window reminding players to buy the extended version
Procedure ShowExtendedVersionReminder()
  something_changed = #True
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    If something_changed
      DisplayTransparentSprite(#SPRITE_EXTENDED_REMINDER, 0, 0)
      
      ;OK Button (hotkey escape)
      If DoButton(#BUTTON_OK, 550, 450, #PB_Key_Escape)
        Break
      EndIf
      
      ;"Buy" button (hotkey enter)
      If DoButton(#BUTTON_BLANK, 450, 450, #PB_Key_Return)
        RunProgram("http://www.lostlabyrinth.com/index.php?p=extended_version")
        Break
      EndIf
      draw_item(#OBJECT_BEUTEL_MIT_MUENZEN, 0, 0, 480+64, 450+64)
      
      ;White text
      MyFrontColor(RGB(255, 255, 255))
      
      ;Describe what this screen means
      MyDrawText(20, 170, GetString("MESSAGE_1102"), #PB_Default, 620)
      
      ;New monsters
      MyDrawText(80, 215, GetString("MESSAGE_1103"))
      
      ;New music and more savegames
      MyDrawText(80, 265, GetString("MESSAGE_0999"))
      
      ;New item, skills and spells
      MyDrawText(80, 315, GetString("MESSAGE_0984"), #PB_Default, 300)
      
      ;No reminder pages
      MyDrawText(80, 365, GetString("MESSAGE_0985"), #PB_Default, 300)
      
      ;Support further development!
      MyDrawText(80, 415, GetString("MESSAGE_0863"), #PB_Default, 550)
      
      end_screen()
    EndIf
    
  ForEver
  
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 252
; FirstLine = 211
; Folding = -------
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
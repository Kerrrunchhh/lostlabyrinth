;
; ------------------------------------------------------------
;
;   gambling.pbi
;   Contains the various functions for the gambling mini-games within
;   Lost Labyrinth. (currently not used)
; ------------------------------------------------------------
;
Macro myNot(number)
  Bool(Not number)
EndMacro

; --------------------------------------------------------------------------------------------
Procedure DrawGoldPile(x.w, y.w, Amount.l)
  Protected i.w, offset_x.w, offset_y.w
  
  ;No gold? Then nothing to draw
  If Amount = 0
    ProcedureReturn
  EndIf
  
  Repeat
    
    ;Bags of hundred gold pieces
    If Amount >= 1000
      draw_item(#OBJECT_BEUTEL_MIT_MUENZEN, 0, 0, x+offset_x+64, y+offset_y+64)
      Amount - 1000
      
    ElseIf Amount >= 100
      draw_item(#OBJECT_BEUTEL, 0, 0, x+offset_x+64, y+offset_y+64)
      Amount - 100
      
      ;Stacks of ten gold pieces
    Else
      DrawTile(0, #FIELD_GOLD, 0, 0, x+offset_x+64, y+offset_y+64)
      Amount - 10
    EndIf
    
    ;Figure out where to draw the next one
    offset_x + 20
    If offset_x > 140
      offset_x = 0
      offset_y + 20
    EndIf
  Until Amount < 1
  
EndProcedure

; --------------------------------------------------------------------------------------------

Procedure GetGamblingDie( PlayerRolls.b )
  Protected DieRoll.w = get_chance(#CHANCE_PERCENT)
  Protected Luck.b
  
  ;Let luck adjust roll for players
  If PlayerRolls
    Luck = PlayerGetLuck(*CurrentPlayer)
    DieRoll + Luck*2
    
    ;Luck skill gives a even bigger chance to win
    If *CurrentPlayer\SkillsKnown[#SKILL_GLUECK]
      DieRoll + 10
    EndIf
    
    ;Give computer a random advantage as well (depending on dungeon level)
  Else
    DieRoll + Min(30, 2 + PlayerGetInLevel(*CurrentPlayer)\DungeonLevel / 5)
  EndIf
  
  ;Generate a number from 1 to 6
  DieRoll = Limit(DieRoll / 16, 1, 6)
  
  ProcedureReturn DieRoll
EndProcedure

; --------------------------------------------------------------------------------------------

Procedure DrawDiceResult(x.w, y.w, DiceA.b, DiceB.b)
  ClipSprite(#SPRITE_TILESET_FX, (DiceA-1)*32, 15*32, 32, 32)
  DisplayTransparentSprite(#SPRITE_TILESET_FX, x, y)
  ClipSprite(#SPRITE_TILESET_FX, (DiceB-1)*32, 15*32, 32, 32)
  DisplayTransparentSprite(#SPRITE_TILESET_FX, x+40, y)
  
  MyDrawText(x+28, y+32, Str(DiceA+DiceB), RGB(250, 255, 255))
EndProcedure

; --------------------------------------------------------------------------------------------

Procedure DoDiceGamblingScreen( NpcGold.l )
  Protected PlayerDiceOne.b, PlayerDiceTwo.b, PlayerTotal.b
  Protected NpcDiceOne.b, NpcDiceTwo.b, NpcTotal.b
  Protected Wager.w, x.w, y.w, DiceState.b, Finished.b
  
  ;Force first time drawing
  something_changed = #True
  
  ;Default is wager 1 gold
  Wager = 1
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    ;Have both players rolled now?
    If NpcTotal And PlayerTotal
        
        ;Player wins
      If PlayerTotal > NpcTotal
        MyDrawText(300, 300, *CurrentPlayer\Name + " wins!", RGB(0, 255, 0), 0, #ALIGN_CENTER)
        PlayerGiveGold(*CurrentPlayer, Wager)
        NpcGold - Wager
        
        ;NPC wins!
      Else
        MyDrawText(300, 300, GetString(fields(#FIELD_GAMBLER)\hash + "_name" ) + " wins!", RGB(255, 0, 0), 0, #ALIGN_CENTER)
        PlayerLoseGold(*CurrentPlayer, Wager)
        LabyPlaySound(#SOUND_MISSED)
        NpcGold + (Wager*3)/4
      EndIf
      
      ;Wait before telling what happened
      EndScreenDelay(Options\delay_animation*15)
      
      NpcTotal = 0
      PlayerTotal = 0
      DiceState = 0
      something_changed = #True
    EndIf
    
    If something_changed Or DiceState

      ;Do background
      ClearScreen(0)      
      ClipSprite(#SPRITE_RAHMEN_LINKS, 0, 0, 17, 480)
      DisplayTransparentSprite(#SPRITE_RAHMEN_LINKS, 200, 20)
      DisplayTransparentSprite(#SPRITE_RAHMEN_LINKS, 400, 20)
      draw_plain_frame()
      
      ;Abort button
      If DoButton(#BUTTON_ABORT, 30, 430, #PB_Key_Escape, myNot(DiceState))
        Finished = #True
      EndIf
      
      ;OK Button
      If DoButton(#BUTTON_BLANK, 265, 330, #PB_Key_Return, myNot(DiceState)) Or DiceState
        
        Select DiceState
            
            ;Roll for the NPC
          Case 0
            ;roll for NPC
            NpcDiceOne = GetGamblingDie(#False)
            NpcDiceTwo = GetGamblingDie(#False)
            NpcTotal = NpcDiceOne + NpcDiceTwo
            DiceState = 1
            
            ;Roll for the player
          Case 1
            PlayerDiceOne = GetGamblingDie(#True)
            PlayerDiceTwo = GetGamblingDie(#True)
            PlayerTotal = PlayerDiceOne + PlayerDiceTwo
            
        EndSelect
        
        ;Draw Gray button
        DoButton(#BUTTON_BLANK, 265, 330, 0, #False)
        DoButton(#BUTTON_ABORT, 30, 430, 0, #False)
        
        ;"Roll" the dice
        LabyPlaySound(#SOUND_DICE_SHAKE)
        LabyDelay(Options\delay_animation*7)
        LabyPlaySound(#SOUND_DICE_ROLL)
      EndIf
      
      ;Draw dice on top of blank button
      ClipSprite(#SPRITE_TILESET_FX, 3*32, 15*32, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_FX, 295, 332)
      
      
      ;==================Draw player side===================
      x = 30
      y = 20
      DrawPlayer(*CurrentPlayer, x, y)      
      MyDrawText(x+32, y, *CurrentPlayer\Name, RGB(255, 255, 255))
      y + 50
      
      MyDrawText(x, y, GetString("MESSAGE_0883") + ": " + Str(GetPlayerGold(*CurrentPlayer)), RGB(255, 255, 0))
      y + 16
      DrawGoldPile(x, y, GetPlayerGold(*CurrentPlayer))
      y + 250
      
      If PlayerTotal
        DrawDiceResult(x+50, y, PlayerDiceOne, PlayerDiceTwo)
      EndIf
      
      y + 64
      MyDrawText(x, y, GetString("PLAYER_STAT_7") + " " + Str(PlayerGetLuck(*CurrentPlayer)), RGB(50, 255, 90))
      
      ;=================Draw wager side======================
      x = 230
      y = 20
      MyDrawText(x, y, "Bet", RGB(250, 150, 0))
      y + 74
      
      If DoButton(#BUTTON_LEFT, x + 45, y, #PB_Key_Left, myNot(DiceState), "", 0, 0, 150)
        Wager - GetPlayerGold(*CurrentPlayer) / 20
        LabyPlaySound(#SOUND_GOLD1)
      EndIf
      
      If DoButton(#BUTTON_RIGHT, x + 85, y, #PB_Key_Right, myNot(DiceState), "", 0, 0, 150)
        Wager + GetPlayerGold(*CurrentPlayer) / 20
        LabyPlaySound(#SOUND_GOLD1)
      EndIf
      
      ;Noone can bet more than they have!
      Wager = Limit(Wager, 1, NpcGold)
      Wager = Min(Wager, GetPlayerGold(*CurrentPlayer))
      
      MyDrawText(x, y-24, "Amount: " + Str(Wager), RGB(250, 150, 0))
      
      y + 32
      DrawGoldPile(x, y, Wager)
      
      ;====================Do NPC side=======================
      x = 430
      y = 20
      DrawTile(0, #FIELD_GAMBLER, 0, 0, x+64, y+64)
      MyDrawText(x+32, y, GetString(fields(#FIELD_GAMBLER)\hash), RGB(255, 255, 255))
      y + 50
      
      MyDrawText(x, y, GetString("MESSAGE_0156") + ": " + Str(NpcGold), RGB(255, 255, 0))
      y + 16
      DrawGoldPile(x, y, NpcGold)
      y + 250
      
      If NpcTotal
        DrawDiceResult(x+50, y, NpcDiceOne, NpcDiceTwo)
      EndIf      
      
      ;Finished with this frame
      If NpcTotal
        EndScreenDelay(0)
      Else
        end_screen()
      EndIf
    EndIf
    
  Until Finished Or NpcGold = 0 Or GetPlayerGold(*CurrentPlayer) = 0
  
  ;End turn
  ProcedureReturn NpcGold
EndProcedure

; --------------------------------------------------------------------------------------------

Procedure DoCardGamblingScreen( NpcGold.l )
  Protected PlayerTotal.b, NewList PlayerCards.b()
  Protected NpcTotal.b, NewList NpcCards.b()
  Protected Wager.l, x.w, y.w, Finished.b
  Protected ResetCardGame.b, NpcIsPlaying.b, AllowDoubleDown.b = #True
  
  ;Force first time drawing
  something_changed = #True
  
  ;Default is wager 1 gold
  Wager = 1
  
  Repeat
    Protected AllowWager.b
    
    If Not ReadInput() : Continue : EndIf
    
    
    If ResetCardGame
      ClearList(PlayerCards())
      ClearList(NpcCards())
      PlayerTotal = 0
      NpcTotal = 0
      ResetCardGame = #False
      NpcIsPlaying = #False
      If Not AllowDoubleDown
        Wager / 2                     ;Remove double down modifier
      EndIf
      AllowDoubleDown = #True
      
      Wager = Limit(Wager, 1, NpcGold/2)
      Wager = Min(Wager, GetPlayerGold(*CurrentPlayer)/2)
      something_changed = #True
      LabyPlaySound(#SOUND_CARD_SHUFFLE)
    EndIf
      
    If something_changed Or NpcIsPlaying
      
      ;Do background
      ClearScreen(0)      
      ClipSprite(#SPRITE_RAHMEN_LINKS, 0, 0, 17, 480)
      DisplayTransparentSprite(#SPRITE_RAHMEN_LINKS, 200, 20)
      DisplayTransparentSprite(#SPRITE_RAHMEN_LINKS, 400, 20)
      draw_plain_frame()
      
      ;Abort button
      If DoButton(#BUTTON_ABORT, 30, 430, #PB_Key_Escape, myNot(PlayerTotal))
        Finished = #True
      EndIf
      
      ;Deal Button
      If PlayerTotal < 13
        If DoButton(#BUTTON_BLANK, 270, 340, #PB_Key_Space, myNot(NpcIsPlaying))
          Protected Luck.b = PlayerGetLuck(*CurrentPlayer)
          
          ;Luck skill significantly increases chances
          If *CurrentPlayer\SkillsKnown[#SKILL_GLUECK]
            Luck + 5
          EndIf
    
          ;Draw a random card
          LabyPlaySound(#SOUND_CARD_FLIP)
          AddElement( PlayerCards() )
          PlayerCards() = Random(5) + 1
          
          ;Let player Luck modify his/her chances
          If Luck > 0
            If get_chance(#CHANCE_PERCENT) < Luck*3   ;3% per luck point to get automatic 13!
              If PlayerTotal + PlayerCards() > 13
                PlayerCards() = 13 - PlayerTotal
              EndIf
            EndIf
            
          ;Bad luck!
          Else
            If PlayerTotal >= 8
              PlayerCards() = 6
            EndIf
          EndIf
          
          PlayerTotal + PlayerCards()
        EndIf
        
        ;Draw card on top of blank button
        ClipSprite(#SPRITE_TILESET_FX, 4*32, 16*32, 32, 32)
        DisplayTransparentSprite(#SPRITE_TILESET_FX, 285, 339)
        ClipSprite(#SPRITE_TILESET_FX, 2*32, 16*32, 32, 32)
        DisplayTransparentSprite(#SPRITE_TILESET_FX, 300, 339)
        ClipSprite(#SPRITE_TILESET_FX, 1*32, 16*32, 32, 32)
        DisplayTransparentSprite(#SPRITE_TILESET_FX, 315, 339)
      EndIf
      
      ;Double down button
      If PlayerTotal >= 7 And PlayerTotal <= 10 And Not NpcIsPlaying
        If DoButton(#BUTTON_BLANK, 270, 380, #PB_Key_RightShift, AllowDoubleDown)
          Wager = Min(GetPlayerGold(*CurrentPlayer), Wager * 2)
          AllowDoubleDown = #False
          LabyPlaySound(#SOUND_GOLD)
        EndIf
        draw_item(#OBJECT_BEUTEL_MIT_MUENZEN, 0, 0, 300+64, 380+64)
      EndIf
      
      ;OK button
      If ListSize(PlayerCards())
        If DoButton(#BUTTON_OK, 270, 420, #PB_Key_Return, NpcIsPlaying ! 1)
          NpcIsPlaying = #True
          
          ;Redraw button as gray
          DoButton(#BUTTON_OK, 270, 420, 0, #False)
        EndIf
      EndIf
      
      If NpcIsPlaying
        LabyPlaySound(#SOUND_CARD_FLIP)
        AddElement( NpcCards() )
        NpcCards() = Random(5) + 1
        NpcTotal + NpcCards()
      EndIf

      ;==================Draw player side===================
      x = 30
      y = 20
      DrawPlayer(*CurrentPlayer, x, y)      
      MyDrawText(x+32, y, *CurrentPlayer\Name, RGB(255, 255, 255))
      y + 50
      
      MyDrawText(x, y, GetString("MESSAGE_0883") + Str(GetPlayerGold(*CurrentPlayer)), RGB(255, 255, 0))
      y + 16
      DrawGoldPile(x, y, GetPlayerGold(*CurrentPlayer))
      y + 175
      
      ;draw player cards
      ForEach PlayerCards()
        If x > 180
          y + 32
          x = 30
        EndIf
        ClipSprite(#SPRITE_TILESET_FX, (PlayerCards()-1)*32, 16*32, 32, 32)
        DisplayTransparentSprite(#SPRITE_TILESET_FX, x, y)
        x + 32
      Next
      
      x = 30
      y = 350
      MyDrawText(x, y, "Total: " + Str(PlayerTotal), RGB(255, 255, 255))
      y + 16
      MyDrawText(x, y, GetString("PLAYER_STAT_7") + " " + Str(PlayerGetLuck(*CurrentPlayer)), RGB(50, 255, 90))
      
      ;=================Draw wager side======================
      x = 230
      y = 20
      MyDrawText(x, y, "Bet", RGB(250, 150, 0))
      y + 74
      
      ;Find out if we are allowed to change wager now
      If PlayerTotal
        AllowWager = #False
      Else
        AllowWager = #True
      EndIf
      
      If DoButton(#BUTTON_LEFT, x + 45, y, #PB_Key_Left, AllowWager, "", 0, 0, 150)
        Wager - (GetPlayerGold(*CurrentPlayer)+NpcGold) / 40
        LabyPlaySound(#SOUND_GOLD1)
        
        ;Noone can bet more than they have!
        Wager = Limit(Wager, 1, NpcGold/2)
        Wager = Min(Wager, GetPlayerGold(*CurrentPlayer)/2)
      EndIf
      
      If DoButton(#BUTTON_RIGHT, x + 85, y, #PB_Key_Right, AllowWager, "", 0, 0, 150)
        Wager + (GetPlayerGold(*CurrentPlayer)+NpcGold) / 40
        LabyPlaySound(#SOUND_GOLD1)
        
        ;Noone can bet more than they have!
        Wager = Limit(Wager, 1, NpcGold/2)
        Wager = Min(Wager, GetPlayerGold(*CurrentPlayer)/2)
      EndIf
      
      
      MyDrawText(x, y-24, "Amount: " + Str(Wager), RGB(250, 150, 0))
      
      y + 32
      DrawGoldPile(x, y, Wager)
      y + 175
      
      ;Gambler busted?
      If NpcTotal > 13
        ResetCardGame = #True
        MyDrawText(x, y, GetString(fields(#FIELD_GAMBLER)\hash + "_name" ) + " BUSTED!", RGB(0, 255, 0))
        PlayerGiveGold(*CurrentPlayer, Wager)
        NpcGold - Wager
      
      ;Player lost?
      ElseIf PlayerTotal > 13
        ResetCardGame = #True
        MyDrawText(x, y, *CurrentPlayer\Name + " BUSTED!", RGB(255, 0, 0))
        PlayerLoseGold(*CurrentPlayer, Wager)
        NpcGold + (Wager*3)/4
        LabyPlaySound(#SOUND_MISSED)
        
      ;Gambler wins?
      ElseIf NpcIsPlaying And PlayerTotal <= NpcTotal
        ResetCardGame = #True
        MyDrawText(x, y, GetString(fields(#FIELD_GAMBLER)\hash + "_name" ) + " WINS!", RGB(255, 0, 0))
        PlayerLoseGold(*CurrentPlayer, Wager)
        NpcGold + (Wager*3)/4
        LabyPlaySound(#SOUND_MISSED)
      EndIf
      
      ;====================Do NPC side=======================
      x = 430
      y = 20
      DrawTile(0, #FIELD_GAMBLER, 0, 0, x+64, y+64)
      MyDrawText(x+32, y, GetString(fields(#FIELD_GAMBLER)\hash + "_name" ), RGB(255, 255, 255))
      y + 50
      
      MyDrawText(x, y, GetString("MESSAGE_0156") + ": " + Str(NpcGold), RGB(255, 255, 0))
      y + 16
      DrawGoldPile(x, y, NpcGold)
      y + 175
      
      ;draw NPC cards
      ForEach NpcCards()
        If x > 560
          y + 32
          x = 430
        EndIf
        ClipSprite(#SPRITE_TILESET_FX, (NpcCards()-1)*32, 16*32, 32, 32)
        DisplayTransparentSprite(#SPRITE_TILESET_FX, x, y)
        x + 32
      Next
      
      x = 430
      y = 350
      MyDrawText(x, y, "Total: " + Str(NpcTotal), RGB(255, 255, 255))
      y + 16
      
      ;====================Finished=======================
      
      ;Delay if something is happening
      If PlayerTotal > 13 Or NpcTotal > 13 Or ResetCardGame Or NpcIsPlaying
        EndScreenDelay(Options\delay_animation*5)
      Else
        end_screen()
      EndIf
        
    EndIf
    
  Until Finished Or NpcGold < 1 Or GetPlayerGold(*CurrentPlayer) < 1
  
  ;End turn
  ProcedureReturn NpcGold
EndProcedure
; IDE Options = PureBasic 5.22 LTS Beta 2 (Linux - x86)
; CursorPosition = 312
; FirstLine = 304
; Folding = --
; EnableXP
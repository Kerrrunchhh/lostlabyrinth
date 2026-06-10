
; -------------------------------------------------------------------------------------

Procedure laby_rahmen(skipdiv.w = 0, includeTopLeft.w = #False)
  
  If skipdiv = 0
    ClipSprite(#SPRITE_RAHMEN_WAAGRECHT, 0, 0, 640, 17)
    DisplayTransparentSprite(#SPRITE_RAHMEN_WAAGRECHT, 0, 350)
  ElseIf skipdiv = 2
    ClipSprite(#SPRITE_RAHMEN_WAAGRECHT, 0, 0, 11*32, 17)
    DisplayTransparentSprite(#SPRITE_RAHMEN_WAAGRECHT, 0, 350)
  EndIf
  
  ;ClipSprite(#SPRITE_RAHMEN_SCHMAL1, 0, 0, 274, 16)
  ;DisplaySprite(#SPRITE_RAHMEN_SCHMAL1, 350, 87)
  
  ClipSprite(#SPRITE_RAHMEN_MITTE, 0, 0, 17, 480)
  DisplayTransparentSprite(#SPRITE_RAHMEN_MITTE, 350, 0)
  
  ; Rahmen zeichnen
   If includeTopLeft
      ClipSprite(#SPRITE_RAHMEN_OBEN, 0, 0, 640, 17)
      DisplayTransparentSprite(#SPRITE_RAHMEN_OBEN, 0, 0)
      ClipSprite(#SPRITE_RAHMEN_LINKS, 0, 0, 17, 480)
      DisplayTransparentSprite(#SPRITE_RAHMEN_LINKS, 0, 0)
;   Else
;      ClipSprite(#SPRITE_RAHMEN_OBEN, 350, 0, 640, 17)
;      DisplaySprite(#SPRITE_RAHMEN_OBEN, 350, 0)
;      ClipSprite(#SPRITE_RAHMEN_LINKS, 0, 350, 17, 480)
;      DisplaySprite(#SPRITE_RAHMEN_LINKS, 0, 350)
   EndIf
  ClipSprite(#SPRITE_RAHMEN_UNTEN, 350, 0, 640, 17)
  DisplayTransparentSprite(#SPRITE_RAHMEN_UNTEN, 350, 464)
  ClipSprite(#SPRITE_RAHMEN_RECHTS, 0, 0, 17, 480)
  DisplayTransparentSprite(#SPRITE_RAHMEN_RECHTS, 624, 0)
  
EndProcedure

; --------------------------------------------------------------------------------------
;Show player variables

Procedure DrawPlayerStatus( skip_effects.b = 0, *Player.character_data = #Null )
  
  Shared matrix_pos_x, matrix_pos_y
  Protected i.w
  Protected x = 400
  Protected y = 0
  If *Player = #Null
    *Player = *CurrentPlayer
  EndIf
  Protected *Level.World = PlayerGetInLevel(*Player)
  
  ;ClipSprite(#SPRITE_CLEANER, 0, 0, 160, 55)
  ;DisplaySprite(#SPRITE_CLEANER, x, y)
  
  ;Correct some values, should in theory not be needed
  *Player\Lifepoints = Min(*Player\Lifepoints, PlayerGetMaxLife(*Player))
  *Player\Speed = Min(*Player\Speed, PlayerGetMaxSpeed(*Player))
    
  If Options\GraphicalLifeMana
    Protected pos.w
    
    If PlayerGetMaxLife(*Player) = *Player\Lifepoints
      ClipSprite(#SPRITE_MANA, 2*27, 0, 27, 50)
      DisplayTransparentSprite(#SPRITE_MANA, #POS_FLASCHE_X, #POS_FLASCHE_Y)
    Else
      pos = *Player\Lifepoints * 45 / PlayerGetMaxLife(*Player)
      ClipSprite(#SPRITE_MANA, 0, 0, 27, 50 - pos)
      DisplayTransparentSprite(#SPRITE_MANA, #POS_FLASCHE_X, #POS_FLASCHE_Y)
      If pos
        ClipSprite(#SPRITE_MANA, 2*27, 50-pos, 27, pos)
        DisplayTransparentSprite(#SPRITE_MANA, #POS_FLASCHE_X, #POS_FLASCHE_Y+50-pos)
      EndIf
    EndIf
    MyDrawText(#POS_FLASCHE_X-4,#POS_FLASCHE_Y+50,Str(*Player\Lifepoints) + "/" + Str(PlayerGetMaxLife(*Player)),RGB(247,36,61))
    
    If Not *Player\SkillsKnown[#SKILL_NO_MAGIC]
      If PlayerGetMaxMana(*Player) = *Player\Mana
        ClipSprite(#SPRITE_MANA, 27, 0, 27, 50)
        DisplayTransparentSprite(#SPRITE_MANA, #POS_FLASCHE_X+55, #POS_FLASCHE_Y)
      Else
        pos = (*Player\Mana * 45 / PlayerGetMaxMana(*Player))
        ClipSprite(#SPRITE_MANA, 0, 0, 27, 50 - pos)
        DisplayTransparentSprite(#SPRITE_MANA, #POS_FLASCHE_X+55, #POS_FLASCHE_Y)
        If pos
          ClipSprite(#SPRITE_MANA, 27, 50-pos, 27, pos)
          DisplayTransparentSprite(#SPRITE_MANA, #POS_FLASCHE_X+55, #POS_FLASCHE_Y+50-pos)
        EndIf
      EndIf
      MyDrawText(#POS_FLASCHE_X+53,#POS_FLASCHE_Y+50,Str(*Player\Mana) + "/" + Str(PlayerGetMaxMana(*Player)),RGB(130,125,250))
    EndIf
    
    MyDrawText(x+70,y+15,GetString("MESSAGE_0077"),RGB(239,131,44))
    MyDrawText(x+155,y+15,Str(*Player\Speed) + "/" + Str(PlayerGetMaxSpeed(*Player)),RGB(239,131,44))
    
    MyDrawText(x+70,y+30,GetString("MESSAGE_0525"),RGB(154,251,120))
    MyDrawText(x+155,y+30,Str(*Level\DungeonLevel),RGB(154,251,120))

    ClipSprite(#SPRITE_TILESET_ENCHANTMENTS,7*16,1*16,16,16)
    DisplayTransparentSprite(#SPRITE_TILESET_ENCHANTMENTS,x+70,y+45)
    MyDrawText(x+155,y+45,Str(*Player\arrow_count),RGB(255,128,1))
    
  Else
    MyDrawText(x,y,GetString("PLAYER_STAT_4"),RGB(247,36,61))
    MyDrawText(x+110,y,Str(*Player\Lifepoints) + "/" + Str(PlayerGetMaxLife(*Player)),RGB(247,36,61))
    
    MyDrawText(x,y+15,GetString("PLAYER_STAT_8"),RGB(130,125,250))
    MyDrawText(x+115,y+15,Str(*Player\Mana) + "/" + Str(PlayerGetMaxMana(*Player)),RGB(130,125,250))
    
    MyDrawText(x,y+30,GetString("MESSAGE_0077"),RGB(239,131,44))
    MyDrawText(x+115,y+30,Str(*Player\Speed) + "/" + Str(PlayerGetMaxSpeed(*Player)),RGB(239,131,44))
    
    MyDrawText(x,y+45,GetString("MESSAGE_0525"),RGB(154,251,120))
    MyDrawText(x+115,y+45,Str(*Level\DungeonLevel),RGB(154,251,120))
  EndIf
  
  ;Do step counter
  If *Player\Speed > 0 And *Player\Speed < Options\stepcounter And Not skip_effects
    Protected yclip.w = 7
    If *Player\Speed < Options\stepred
      yclip = 0
    EndIf
    If *Player\Speed > 9
      ClipSprite(#SPRITE_NUMBERS,(*Player\Speed / 10)*4, yclip, 4, 7)
      DisplayTransparentSprite(#SPRITE_NUMBERS,184,163)
      ClipSprite(#SPRITE_NUMBERS,(*Player\Speed % 10)*4, yclip, 5, 7)
      DisplayTransparentSprite(#SPRITE_NUMBERS,184+4,163)
    Else
      ClipSprite(#SPRITE_NUMBERS,(*Player\Speed)*4, yclip, 5, 7)
      DisplayTransparentSprite(#SPRITE_NUMBERS,184,163)
    EndIf
  EndIf
    
  DrawPlayer(*Player, 590, 20)
  
  ; skip drawing active magic effects for some screens
  If skip_effects > 0
    ProcedureReturn 0
  EndIf
  
  x = 370
  y = #POS_FLASCHE_Y+50 + 16

  Protected spell_terminated.b = #False
  Protected display_mode.b = *Player\effect_icon_mode
  Protected column_width = 256
  If display_mode
    column_width = 128
  EndIf

  With EffectList()
  ForEach EffectList()

    ;mouse over
    If MouseInput\x >= x And MouseInput\x <= x+column_width And MouseInput\y >= y And MouseInput\y <= y+15
      ;StartDrawing(ScreenOutput()) ;mark selected effect
      ;DrawingMode(#PB_2DDrawing_Default)
      ;Box(x-3, y, column_width , 16, RGB(50, 50, 50))
      ;StopDrawing()
      ClipSprite(#SPRITE_GREY_2,0,0,column_width,16)
      DisplayTransparentSprite(#SPRITE_GREY_2,x-3, y)

      If \mouseovertext$ <> "" ;Show enchantement description on mouse over
        ClearMessageWindow()
        ClipSprite(#SPRITE_CLEANER, 0, 0, 350, 17)
        DisplayTransparentSprite(#SPRITE_CLEANER, 0, 367-17)
        Select \sprite
          Case #SPRITE_TILESET_NEGATIVE_EFFECTS
            ClipSprite(#SPRITE_TILESET_NEGATIVE_EFFECTS, (\icon_number%10)*34, (\icon_number/10)*34, 32, 32)
            DisplayTransparentSprite(#SPRITE_TILESET_NEGATIVE_EFFECTS, 1, 368-15)
            MyDrawText(40, 375-15, \name , \textcolor)
          Case #SPRITE_TILESET_SPELLS
            DrawSpellIcon(1, 368-15, \icon_number, 0)
            MyDrawText(40, 375-15, \name , \textcolor)
          Case #SPRITE_TILESET_SKILLS
            ClipSprite(#SPRITE_TILESET_SKILLS, (\icon_number%10)*34, (\icon_number/10)*34, 32, 32)
            DisplayTransparentSprite(#SPRITE_TILESET_SKILLS, 1, 368-15)
        EndSelect
        MyDrawText(5, 400-15, \mouseovertext$, RGB(255, 255, 255), 345)
        If \type = #EFFECT_TYPE_SPELL And \endable = #True
          MyDrawText(5, 425, GetString("MESSAGE_0237") , RGB(255,255,0), 345)
        EndIf
      EndIf

      If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
        MouseInput\LeftButton_wait_release = #True
        *Player\effect_icon_mode ! 1 ;alternate display mode
      EndIf

      If MouseInput\RightButton And Not MouseInput\RightButton_wait_release
        MouseInput\RightButton_wait_release = #True
        If \type = #EFFECT_TYPE_SPELL And \endable = #True
          TerminateEnchantment(\icon_number, 0)
          spell_terminated = #True
        EndIf
      EndIf
    EndIf
    
    Protected NoFlash.b = #True
    
    Select \sprite
      Case #SPRITE_TILESET_NEGATIVE_EFFECTS
        ClipSprite(GetSmallSprite(#SPRITE_TILESET_NEGATIVE_EFFECTS), (\icon_number%10)*17, (\icon_number/10)*17, 16, 16)
        DisplayTransparentSprite(GetSmallSprite(#SPRITE_TILESET_NEGATIVE_EFFECTS), x, y)
        If (\icon_number = 6 Or \icon_number = 7 Or \icon_number = 39) And \textcolor = RGB(200,128,1)
          NoFlash = #False ;flash only when close to taking damage from hunger/thirst
        EndIf 
      Case #SPRITE_TILESET_ENCHANTMENTS
        ClipSprite(#SPRITE_TILESET_ENCHANTMENTS, (\icon_number%10)*16, (\icon_number/10)*16, 16, 16)
        DisplayTransparentSprite(#SPRITE_TILESET_ENCHANTMENTS, x, y)
      Case #SPRITE_TILESET_SPELLS
        DrawSpellIcon(x, y, \icon_number, 1)
        NoFlash = #False ;enable alarm flashing for all duration spells
      Case #SPRITE_TILESET_SKILLS
        ClipSprite(GetSmallSprite(#SPRITE_TILESET_SKILLS), (\icon_number%10)*17, (\icon_number/10)*17, 16, 16)
        DisplayTransparentSprite(GetSmallSprite(#SPRITE_TILESET_SKILLS), x, y)
    EndSelect

    Protected DurationString$
    Protected Name$

    MyFrontColor(\textcolor)
    If display_mode
      Name$ = ""
    Else
      Name$ = \name + " "
      MyDrawText(x+20, y, Name$ , \textcolor) 
    EndIf
    
    If \number
      DurationString$ = "("+Str(\number)+")"
      If \type = #EFFECT_TYPE_SPELL
        If \number = #ENDLESS
          DurationString$ = ""
        ElseIf \number = #META_MAGIC
          DurationString$ = "(1*)"
        EndIf
      EndIf
    Else
      DurationString$ = ""
    EndIf
    
    If DurationString$ ;let number blink in alarm for spells ending soon
      If NoFlash Or (\number < 1) Or (\number > 3) Or
         ((ElapsedMilliseconds()&$7fffffff)%1200) < 600 Or Options\SaveCpuCycles
        MyDrawText(x+20+MyTextWidth(Name$), y, DurationString$ , \textcolor)
      EndIf
    EndIf

    If display_mode ;2 column
      If x = 370
        x + column_width
      Else
        x = 370
        y + 16
      EndIf
    Else ;1 column
      y + 16
    EndIf

  Next
  EndWith

  If spell_terminated
    GenerateEffectList(*Player)
  EndIf

EndProcedure

  
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 244
; FirstLine = 212
; Folding = -
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
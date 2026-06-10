
; --------------------------------------------------------------------------------------
Procedure DisplaySpellsGained(*Player.character_data, Circle.b)
  Protected i.w, y.w
  
  Static NewList SpellsGained.w()
  Static LastCircle.w, *LastPlayer.character_data
  
  ;Clear area
  ClipSprite(#SPRITE_CLEANER, 0, 0, 260, 355)
  DisplayTransparentSprite(#SPRITE_CLEANER, 365, 110)
  
  ;Rebuild the list?
  If *LastPlayer <> *LastPlayer Or LastCircle <> Circle
    ClearList( SpellsGained() )
    *LastPlayer = *Player
    LastCircle = Circle
    
    ;Find out which spells we gain next level
    For i = 0 To #NR_OF_SPELLS
      
      ;Correct spell level?
      If spells(i)\level <> Circle
        Continue
      EndIf
      
      ;Can we learn it?
      If Not PlayerCanLearnSpell(i, *Player)
        Continue
      EndIf
      
      ;We will learn this spell!
      AddElement(SpellsGained())
      SpellsGained() = i
    Next
  EndIf
  
  ;Tell them what they gain
  y = 110
  MyDrawText(370, y, GetString("MESSAGE_0859"), RGB(255, 255, 0))
  y + 20
  
  ;Draw each spell gained
  ForEach SpellsGained()
    DrawSpellIcon(400, y, SpellsGained(), 1)
    MyDrawText(420, y, GetString(spells(SpellsGained())\hash + "_name" ), RGB(255, 255, 255))
    y + 16
  Next
  
  ;Free magic gives an unknown spell
  If *Player\SkillsKnown[#SKILL_FREIE_MAGIE]
    DrawSpellSchoolIcon(#SCHOOL_FREE, 400, y, #False)
    MyDrawText(420, y, "("+GetString(skills(#SKILL_FREIE_MAGIE)\hash + "_name" )+")", RGB(150, 150, 150))
  EndIf
  
EndProcedure

; --------------------------------------------------------------------------------------
;Level up!
Procedure draw_advancements( *Player.character_data )
  
  Shared mauszauber2, button_pushed
  Protected mouse_over.b, temp_color.l, DescribeAbility.b
  
  Protected x.i = 90
  Protected y.i = 92
  Protected th.i = 17
  
  ;Screen title
  MyDrawText(16+335/2,10,GetString("MESSAGE_0050")+" "+GetString("MESSAGE_0051"),RGB(255,255,255),0,#ALIGN_CENTER)
  
  Protected aktuell.w = 0
  
  ;Macro to draw a single skill, must be done in correct order for name to display correctly
  Macro DrawAbility( VALUE, MAXVALUE, GAIN )
    y = y + th
    mouse_over = #False
    aktuell + 1
    
    ;Use mouse to select this skill?
    If MouseInput\x > 25 And MouseInput\x < 350 And MouseInput\y >= y And MouseInput\y <= y + th
      mouse_over = #True
      DescribeAbility = aktuell
      If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
        MouseInput\LeftButton_wait_release = #True
        
        ;Only allow to level if we are less than the limit
        If VALUE < MAXVALUE
          mauszauber2 = aktuell
        EndIf
      EndIf
    EndIf
    
    ;Use keyboard to select this skill?
    If button_pushed And *Player\pos_experience = aktuell
      ;Only allow to level if we are less than the limit
      If VALUE < MAXVALUE
        mauszauber2 = aktuell
      EndIf     
    EndIf
    
    ;Draw ability info
    temp_color.l = RGB(255,255,255)  ; white
    If *Player\pos_experience = aktuell
      temp_color = RGB(1,255,1)  ; green
    EndIf
    If mouse_over
      temp_color = RGB(1,1,255)  ; blue
    EndIf
    If VALUE >= MAXVALUE
      temp_color = RGB(255,1,1)  ; red
    EndIf  
    MyDrawText(x,y,GetString("PLAYER_STAT_" + Str(aktuell)),temp_color)
    MyDrawText(x+135,y,Str(VALUE),temp_color)
    MyDrawText(x+165,y,"+" + Str(GAIN),temp_color)
    
  EndMacro
  
  MyFrameBox(x-10, y+th* *Player\pos_experience, 210, th+2, RGB(255,255,0))
  
  ;Attack
  DrawAbility( *Player\Attack, 150, 1 )
  
  ;Dexterity
  DrawAbility( *Player\Dexterity, *Player\DexterityLimit, 1 )
  
  ;Strength
  DrawAbility( *Player\Strength, *Player\StrengthLimit, 1 )
  
  ;Life
  DrawAbility( *Player\MaxLifepoints, *Player\LifeLimit, *Player\LifeGain )
  
  ;Speed
  DrawAbility( *Player\MaxSpeed, *Player\SpeedLimit, 1 )
  
  ;Perception
  DrawAbility( *Player\Perception, *Player\PerceptionLimit, 1 )
  
  ;Luck
  DrawAbility( *Player\Luck_score, *Player\LuckLimit, 1 )
  
  ;Only draw magic skills if we know any magic
  If Not *Player\SkillsKnown[#SKILL_NO_MAGIC]
    
    ;Mana
    DrawAbility( *Player\MaxMana, *Player\ManaLimit, *Player\ManaGain )
    
    ;Power
    DrawAbility( *Player\Power_score, *Player\PowerLimit, 1 )
    
    ;Circle
    DrawAbility( *Player\Circle, 15, 1 )
    
  EndIf
  
  ;Describe selected ability
  ClearMessageWindow()
  MyFrontColor( RGB(255,255,255) )
  If Not DescribeAbility
    DescribeAbility = *Player\pos_experience
  EndIf
  
  Select DescribeAbility
      
    ;Attack
    Case 1
      MyDrawText(20, 370, GetString("MESSAGE_0921"), RGB(255,0,0), 330)
      
    ;Dexterity
    Case 2
      MyDrawText(20, 370, GetString("MESSAGE_0922") + " " + GetString("MESSAGE_0923") + Str(*Player\DexterityLimit), RGB(0,200,50), 330)
      
    ;Strength
    Case 3
      MyDrawText(20, 370, GetString("MESSAGE_0924") + " " + GetString("MESSAGE_0925") + Str(*Player\StrengthLimit), RGB(205,133,63), 330)
      
    ;Life
    Case 4
      MyDrawText(20, 370,GetString("MESSAGE_0919") + Str(*Player\LifeLimit), RGB(247,36,61), 330)
      
    ;Speed
    Case 5
      MyDrawText(20, 370, GetString("MESSAGE_0926") + Str(*Player\SpeedLimit), RGB(30,144,255), 330)
      
    ;Perception
    Case 6
      MyDrawText(20, 370, GetString("MESSAGE_0927") + Str(*Player\PerceptionLimit), RGB(64, 224, 208), 330)
      
    ;Luck
    Case 7
      MyDrawText(20, 370, GetString("MESSAGE_0928") + Str(*Player\LuckLimit), RGB(255,255,0), 330)
      
    ;Mana
    Case 8  
      MyDrawText(20, 370, GetString("MESSAGE_0920") + Str(*Player\ManaLimit), RGB(130,125,250), 330)
      
    ;Spell Power
    Case 9
      MyDrawText(20, 370, GetString("MESSAGE_0929") + Str(*Player\PowerLimit), #PB_Default, 330)
      
    ;Spell Circle
    Case 10
      MyDrawText(20, 370, GetString("MESSAGE_0930"), RGB(148,0,211), 330)
      If *Player\Circle < 15
        DisplaySpellsGained(*Player, *Player\Circle + 1)
      EndIf
            
  EndSelect
  
EndProcedure

; ---------------------------------------------------------------

;Level up
Procedure DoLevelUpScreen( *Player.character_data )
  
  Shared mauszauber2, yplus, button_pushed
  something_changed = #True
  
  If Not PlayerHasCurse(*Player, #CURSE_NAMENLOS)   
    Protected freie.w = 0
    
    If *Player\pos_experience = 0
      *Player\pos_experience = 1
    EndIf
    
    Repeat
      If Not ReadInput() : Continue : EndIf
      
      ;No skill selected
      mauszauber2 = #False
      button_pushed = #False
      
      ; #PB_KEY_DOWN
      If LabyKeyPressed(#PB_Key_Down, 100) Or MouseInput\z < 0
        If ( Not *Player\SkillsKnown[#SKILL_NO_MAGIC] Or *Player\pos_experience < 7 ) And *Player\pos_experience < 10
          *Player\pos_experience = *Player\pos_experience + 1
        EndIf
      EndIf
      
      ; #PB_KEY_UP
      If LabyKeyPressed(#PB_Key_Up, 100) Or MouseInput\z > 0
        If *Player\pos_experience > 1
          *Player\pos_experience = *Player\pos_experience - 1
        EndIf
      EndIf
      
      ; #PB_KEY_Return
      If LabyKeyPressed(#PB_Key_Return)
        button_pushed = #True
      EndIf
      
      ; #PB_KEY_Space
      If LabyKeyPressed(#PB_Key_Space)
        button_pushed = #True
      EndIf
      
      ;Right mouse click
      If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
        MouseInput\RightButton_wait_release = 1
        button_pushed = #True
      EndIf
      
      If something_changed
        ClearScreen(0)
        DrawPlayerStatus(#True)
        ;RenderGUI(#False, #True, #True)

        ClipSprite(#SPRITE_TILESET_FSI2, 1, 1, 335, 335)
        DisplayTransparentSprite(#SPRITE_TILESET_FSI2, 16, 32)
        
        draw_advancements(*Player)
        
        end_screen()
      EndIf ; something_changed
      
      ;Have the players selected a skill to level yet?
      If mauszauber2
        
        ;Play level up LabyPlaySound
        LabyPlaySound(#SOUND_LEVELUP)

        GenerateStatchecksum(*Player, #False) ;check stats agains manipulation
        
        Select mauszauber2
          Case 1
            *Player\Attack = *Player\Attack + 1
          Case 2
            *Player\Dexterity = *Player\Dexterity + 1
          Case 3
            *Player\Strength = *Player\Strength + 1
          Case 4
            *Player\MaxLifepoints = *Player\MaxLifepoints + *Player\LifeGain
            *Player\Lifepoints = *Player\Lifepoints + *Player\LifeGain
          Case 5
            *Player\MaxSpeed = *Player\MaxSpeed + 1
          Case 6
            *Player\Perception = *Player\Perception + 1
          Case 7
            *Player\Luck_score = *Player\Luck_score + 1
          Case 8
            *Player\MaxMana = *Player\MaxMana + *Player\ManaGain
            *Player\Mana = *Player\Mana + *Player\ManaGain
          Case 9
            *Player\Power_score = *Player\Power_score + 1
          Case 10
            *Player\Circle = *Player\Circle + 1
            ;Free magic?
            LabyDelay(Options\delay_animation)
            If *Player\SkillsKnown[#SKILL_FREIE_MAGIE]
              SelectFreeMagic(*Player)
              freie = 1
            EndIf
        EndSelect
        
        GenerateStatchecksum(*Player, #True) ;set new checksum after legal stat change

        If Not freie
          ClipSprite(#SPRITE_CLEANER, 1, 1, 191, 155)
          DisplayTransparentSprite(#SPRITE_CLEANER, 88, 102)
          
          draw_advancements(*Player)
          EndScreenDelay(Options\delay_animation*2)
        EndIf
        
        Break
      EndIf
      
    ForEver
    
  EndIf
  
EndProcedure

; ---------------------------------------------------------------

Procedure GivePlayerLevelUp( *Player.character_data, LevelUpModifiers.b = #False )

  LOG_VERBOSE("GivePlayerLevelUp for *Player:" + Str(*Player))
  
  ;Only alive players
  If *Player\Status <> #PLAYERSTATUS_ALIVE
    ProcedureReturn
  EndIf
  
  ;Nameless curse prevents experience gain
  If PlayerHasCurse(*Player, #CURSE_NAMENLOS)
    namenlos()
    ProcedureReturn
  EndIf  
  
  GenerateStatchecksum(*Player, #False) ;check stats agains manipulation

  ;Increase character level by 1
  *Player\Statistics\CharacterLevel + 1
  
  GenerateStatchecksum(*Player, #True) ;recalculate after legal update
  
  ;Apply level up modifiers?
  If LevelUpModifiers
    
    ;Stupidity? (precents experience gain)
    If *Player\SkillsKnown[#SKILL_DUMM]
      *Player\dumm + 1
      If *Player\dumm > 4
        *Player\dumm = 0
        DisplayEventScreen(#SPRITE_TILESET_FSI1, GetString("MESSAGE_0125"),#SOUND_HUH)
        ProcedureReturn
      EndIf
    EndIf
    
    ;Carrying Udjat Eye?
    If *Player\udjat_ben = 1
      Protected HasUdjatEye.b, i.w
      
      For i = 1 To *Player\MaxInventory 
        If Not *Player\Inventory[i]
          Continue
        EndIf
        
        If *Player\Inventory[i]\ItemID = #OBJECT_UDJAT And *Player\Inventory[i]\Status > 0
          HasUdjatEye = i
        EndIf
      Next
      
      If HasUdjatEye
        *Player\udjat_ben = 0
        *Player\Inventory[HasUdjatEye]\status - 1
        nachricht7(GetString("MESSAGE_0062")+GetString("MESSAGE_0063"),#COLOR_GREEN)
        message("MESSAGE_0064",#COLOR_GREEN)
        
        GivePlayerLevelUp(*Player, #False)
      EndIf
    EndIf
    
    ;Wisdom? (Extra level up every 4 levels)
    If *Player\SkillsKnown[#SKILL_WEISHEIT]
      *Player\weisheit + 1
      If *Player\weisheit > 3
        *Player\weisheit = 0
        
        nachricht7(GetString("MESSAGE_0065")+GetString("MESSAGE_0063"),#COLOR_GREEN)
        message("MESSAGE_0064",#COLOR_GREEN)
        
        GivePlayerLevelUp(*Player, #False)
      EndIf
    EndIf
  EndIf
  
  ;Do actual experience gain now
  DoLevelUpScreen(*Player)
  
EndProcedure

; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 69
; FirstLine = 59
; Folding = -
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
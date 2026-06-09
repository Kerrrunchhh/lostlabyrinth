;
; ------------------------------------------------------------
;
;   skills.pbi
;   For handling the selection and usage of varous Skills
;
; ------------------------------------------------------------
;
Global Dim LockedSkills.b(#NR_OF_SKILLS)

; -------------------------------------------------------------------------------------
Structure SkillType
  Name$
  SkillID.w
EndStructure

; -------------------------------------------------------------------------------------


Procedure unlocken(welche.w)
  
  Protected i.w,j.w
  For i.w = 1 To ArraySize( ExclusiveSkills() )
    If ExclusiveSkills(i)\SkillID = skills(welche)\nummer
      For j.w = 0 To #NR_OF_SKILLS-1
        If ExclusiveSkills(i)\locked = skills(j)\nummer
          LockedSkills(j) - 1
        EndIf
      Next
    EndIf
  Next
  
EndProcedure


Procedure locken(welche.w)
  Protected iii.w,jjj.w
  
  ; skills locken
  For iii.w = 1 To ArraySize( ExclusiveSkills() )
    If ExclusiveSkills(iii)\SkillID = skills(welche)\nummer
      For jjj.w = 0 To #NR_OF_SKILLS-1
        If ExclusiveSkills(iii)\locked = skills(jjj)\nummer
          LockedSkills(jjj)  + 1
        EndIf
      Next
    EndIf
  Next
  
EndProcedure


Procedure AddSkill(*Player.character_data, SkillID.w, from_template.b = #False)
  
  ;Do we have enough skill points?
  If *Player\skill_points < skills(SkillID)\kosten And (Not from_template) And skills(SkillID)\kosten > 0
    ProcedureReturn
  EndIf
  
  ;Is this actually a skill?
  If Not skills(SkillID)\nummer
    ProcedureReturn
  EndIf
  
  ;Extended version only skill?
  If skills(SkillID)\ExtendedOnly And Not #EXTENDED_VERSION
    ProcedureReturn
  EndIf
  
  ;Dont pick locked skills
  If LockedSkills(SkillID)
    ProcedureReturn
  EndIf
  
  ;Cannibal and Undead requires Outcast
  If SkillID = #SKILL_CANNIBAL Or SkillID = #SKILL_VAMPIRISM
    If Not *Player\SkillsKnown[#SKILL_AUSGESTOSSEN]
      ProcedureReturn
    EndIf
  EndIf
  
  ;Vampirism also requires Forsaken
  If SkillID = #SKILL_VAMPIRISM And Not *Player\SkillsKnown[#SKILL_GOTTLOS]
    ProcedureReturn
  EndIf
  
  ;Now select this skill!
  If Not from_template
    *Player\skill_points =  *Player\skill_points - skills(SkillID)\kosten
  EndIf
  *Player\SkillsKnown[SkillID] = #True
  locken(SkillID)
  
EndProcedure


Procedure RemoveSkill(*Player.character_data, welche.w)
  
  If Not *Player\SkillsKnown[welche]
    ProcedureReturn
  EndIf
  
  If welche = #SKILL_AUSGESTOSSEN
    If Not *Player\SkillsKnown[#SKILL_CANNIBAL] And Not *Player\SkillsKnown[#SKILL_VAMPIRISM]
      *Player\SkillsKnown[welche] = #False
      *Player\skill_points + skills(welche)\kosten
      unlocken(welche)
    EndIf
  ElseIf welche = #SKILL_GOTTLOS
    If Not *Player\SkillsKnown[#SKILL_VAMPIRISM]
      *Player\SkillsKnown[welche] = #False
      *Player\skill_points + skills(welche)\kosten
      unlocken(welche)
    EndIf
  Else
    *Player\SkillsKnown[welche] = #False
    *Player\skill_points + skills(welche)\kosten
    unlocken(welche)
  EndIf
  
EndProcedure


Procedure preset_template(*Player.character_data, Template.w)
  
  Select (Template)
      
    Case #CLASS_WARRIOR: ;warrior
      AddSkill(*Player, #SKILL_NO_MAGIC, #True)
      AddSkill(*Player,#SKILL_HEILKUNDE, #True)
      AddSkill(*Player,#SKILL_CONSTITUTION, #True)
      AddSkill(*Player,#SKILL_RUNDSCHLAG, #True)
      AddSkill(*Player,#SKILL_FLINKE_ATTACKE, #True)
      AddSkill(*Player,#SKILL_DODGE, #True)
      AddSkill(*Player,#SKILL_SCHWERTKAMPF, #True)
      AddSkill(*Player,#SKILL_UEBERLEBEN, #True)
      AddSkill(*Player,#SKILL_COMBAT_TRAINING, #True)
      AddSkill(*Player,#SKILL_KAMPFTECHNIKEN, #True)
      AddSkill(*Player,#SKILL_KAMPF_IN_RUESTUNG, #True)
      
      template_list()\name = GetString("MESSAGE_0588")
      template_list()\icon = 27
      template_list()\Description = GetString("MESSAGE_1039")
      template_list()\ExtendedOnly = #False
      
    Case #CLASS_THIEF: ;thief
      AddSkill(*Player,#SKILL_GEWANDTHEIT, #True)
      AddSkill(*Player,#SKILL_DUELIST, #True)
      AddSkill(*Player,#SKILL_SCHLEICHEN, #True)
      AddSkill(*Player,#SKILL_PICK_POCKETS, #True)
      AddSkill(*Player,#SKILL_ASSASSINE, #True)
      AddSkill(*Player,#SKILL_SCHATZJAEGER, #True)
      AddSkill(*Player,#SKILL_SPELUNKER, #True)
      AddSkill(*Player,#SKILL_GLUECK, #True)
      AddSkill(*Player,#SKILL_SCHLOESSER_OEFFNEN, #True)
      AddSkill(*Player,#SKILL_HAENDLER, #True)
      ;AddSkill(*Player,#SKILL_MAGIESCHWAECHE, #True)
      AddSkill(*Player,#SKILL_NO_MAGIC, #True)
      AddSkill(*Player,#SKILL_FEILSCHEN, #True)
      
      template_list()\name = GetString("MESSAGE_0589")
      template_list()\icon = 10
      template_list()\Description = GetString("MESSAGE_1038")
      template_list()\ExtendedOnly = #False
      
    Case #CLASS_WHITE_MAGE; white mage
      AddSkill(*Player,#SKILL_MAGIELEHRE, #True)
      AddSkill(*Player,#SKILL_ZAUBERMACHT, #True)
      AddSkill(*Player,#SKILL_MANA, #True)
      AddSkill(*Player,#SKILL_SORCERY, #True)
      AddSkill(*Player,#SKILL_WEISSE_MAGIE, #True)
      AddSkill(*Player,#SKILL_FEUERMAGIE, #True)
      AddSkill(*Player,#SKILL_WASSERMAGIE, #True)
      AddSkill(*Player,#SKILL_DRUIDENMAGIE, #True)
      AddSkill(*Player,#SKILL_AKOLYTH, #True)
      AddSkill(*Player,#SKILL_GOETTIN_DER_WEISHEIT, #True)
      AddSkill(*Player,#SKILL_SCHWACH, #True)
      AddSkill(*Player,#SKILL_ARM, #True)
      AddSkill(*Player,#SKILL_KEINE_BASISMAGIE, #True)
      
      template_list()\name = GetString("MESSAGE_0590")
      template_list()\icon = 8
      template_list()\Description = GetString("MESSAGE_1040")
      template_list()\ExtendedOnly = #False
      
    Case #CLASS_ARCHER: ;archer
      AddSkill(*Player,#SKILL_HUNTER, #True)
      AddSkill(*Player,#SKILL_ACCURACY, #True)
      AddSkill(*Player,#SKILL_GEWANDTHEIT, #True)
      AddSkill(*Player,#SKILL_BOGENSCHIESSEN, #True)
      AddSkill(*Player,#SKILL_ZEN_BOGEN, #True)
      AddSkill(*Player,#SKILL_PFEILMACHER, #True)
      AddSkill(*Player,#SKILL_PRECISE_SHOT, #True)
      AddSkill(*Player,#SKILL_FALLENKUNDE, #True)
      AddSkill(*Player,#SKILL_WAHRNEHMUNG, #True)
      AddSkill(*Player,#SKILL_HEILKUNDE, #True)
      AddSkill(*Player,#SKILL_NO_MAGIC, #True)
      ;AddSkill(*Player,#SKILL_MAGIESCHWAECHE, #True)
      AddSkill(*Player,#SKILL_WURFWAFFEN, #True)
      
      template_list()\name = GetString("MESSAGE_0591")
      template_list()\icon = 13
      template_list()\Description = GetString("MESSAGE_0674")
      template_list()\ExtendedOnly = #False
      
    Case #CLASS_NECROMANCER: ;necromancer
      AddSkill(*Player,#SKILL_LEYKONTAKT, #True)
      AddSkill(*Player,#SKILL_MAGIELEHRE, #True)
      AddSkill(*Player,#SKILL_ZAUBERMACHT, #True)
      AddSkill(*Player,#SKILL_MANA, #True)
      AddSkill(*Player,#SKILL_SORCERY, #True)
      AddSkill(*Player,#SKILL_ALTE_MAGIE, #True)
      AddSkill(*Player,#SKILL_BLUTMAGIE, #True)
      AddSkill(*Player,#SKILL_SCHWARZE_MAGIE, #True)
      AddSkill(*Player,#SKILL_FEUERMAGIE, #True)
      AddSkill(*Player,#SKILL_ERDMAGIE, #True)
      AddSkill(*Player,#SKILL_WEISHEIT, #True)
      ;AddSkill(*Player,#SKILL_RINGMEISTERUNG, #True)
      AddSkill(*Player,#SKILL_SCHWACH, #True)
      AddSkill(*Player,#SKILL_ARM, #True)
      AddSkill(*Player,#SKILL_ZAUBERWEBEN, #True)
      AddSkill(*Player,#SKILL_CLUMSY, #True)
      AddSkill(*Player,#SKILL_VERUNSTALTET, #True)
      AddSkill(*Player,#SKILL_UNAUFMERKSAM, #True)
      AddSkill(*Player,#SKILL_VERFLUCHT, #True)
      AddSkill(*Player,#SKILL_GOTTLOS, #True)
      AddSkill(*Player,#SKILL_AUSGESTOSSEN, #True)
      AddSkill(*Player,#SKILL_KURZE_MAGIE, #True)
      AddSkill(*Player,#SKILL_VAMPIRISM, #True)
      
      template_list()\name = GetString("MESSAGE_0592")
      template_list()\icon = 7
      template_list()\Description = GetString("MESSAGE_1037")
      template_list()\ExtendedOnly = #False
      
      ;Extended version only classes
      CompilerIf #EXTENDED_VERSION
      Case #CLASS_MONK  ;Monk
        AddSkill(*Player,#SKILL_WAFFENLOSER_KAMPF, #True)
        AddSkill(*Player,#SKILL_DODGE, #True)
        AddSkill(*Player,#SKILL_VEGETARIAN, #True)
        AddSkill(*Player,#SKILL_COMBAT_TRAINING, #True)
        AddSkill(*Player,#SKILL_MAGIERESISTENZ, #True)
        AddSkill(*Player,#SKILL_WEISSE_MAGIE, #True)
        AddSkill(*Player,#SKILL_SWIFT, #True)
        AddSkill(*Player,#SKILL_WEISHEIT, #True)
        AddSkill(*Player,#SKILL_ARM, #True)
        AddSkill(*Player,#SKILL_NACHTSICHT, #True)
        AddSkill(*Player,#SKILL_NATIVE_MAGIE, #True)
        AddSkill(*Player,#SKILL_GOETTIN_DER_HEILUNG, #True)
        ;AddSkill(*Player,#SKILL_FAST_LEARNER, #True)
        AddSkill(*Player,#SKILL_KEINE_BASISMAGIE, #True)
        AddSkill(*Player,#SKILL_SCHWACHE_ARME, #True)
        AddSkill(*Player,#SKILL_CLUMSY, #True)
        AddSkill(*Player,#SKILL_DRUNKEN_MASTER, #True)
        AddSkill(*Player,#SKILL_MYSTISCHE_ATTACKE, #True)
        AddSkill(*Player,#SKILL_VERUNSTALTET, #True)
        AddSkill(*Player,#SKILL_MONSTER_SPUEREN, #True)
        
        template_list()\name = GetString("MESSAGE_0670")
        template_list()\Description = GetString("MESSAGE_0676")
        template_list()\icon = 9
        template_list()\ExtendedOnly = #True
        
      Case #CLASS_BARD  ;Bard
        AddSkill(*Player,#SKILL_MONSTERKUNDE, #True)
        AddSkill(*Player,#SKILL_BOGENSCHIESSEN, #True)
        AddSkill(*Player,#SKILL_FEILSCHEN, #True)
        AddSkill(*Player,#SKILL_DIPLOMACY, #True)
        AddSkill(*Player,#SKILL_GLUECK, #True)
        AddSkill(*Player,#SKILL_VETERAN, #True)
        AddSkill(*Player,#SKILL_NATIVE_MAGIE, #True)
        AddSkill(*Player,#SKILL_KURZE_MAGIE, #True)
        AddSkill(*Player,#SKILL_KARTOGRAPHIE, #True)
        AddSkill(*Player,#SKILL_ZAUBERLIEDER, #True)
        AddSkill(*Player,#SKILL_GEWANDTHEIT, #True)
        
        template_list()\name = GetString("MESSAGE_0671")
        template_list()\Description = GetString("MESSAGE_0675")
        template_list()\icon = 2
        template_list()\ExtendedOnly = #True
        
      Case #CLASS_BARBARIAN  ;Barbarian
        AddSkill(*Player,#SKILL_COMBAT_TRAINING, #True)
        AddSkill(*Player,#SKILL_STRENGTH, #True)
        AddSkill(*Player,#SKILL_BERSERKER, #True)
        AddSkill(*Player,#SKILL_BLUTRAUSCH, #True)
        AddSkill(*Player,#SKILL_BATTLELUST, #True)
        AddSkill(*Player,#SKILL_TOUGHNESS, #True)
        AddSkill(*Player,#SKILL_MAGIERESISTENZ, #True)
        AddSkill(*Player,#SKILL_GIFTRESISTENZ, #True)
        AddSkill(*Player,#SKILL_GEFAHREN_SPUEREN, #True)
        ;AddSkill(*Player,#SKILL_KLETTERN, #True)
        AddSkill(*Player,#SKILL_SCHWIMMEN, #True)
        AddSkill(*Player,#SKILL_STAEMMIG, #True)
        AddSkill(*Player,#SKILL_DUMM, #True)
        AddSkill(*Player,#SKILL_AUSGESTOSSEN, #True)
        AddSkill(*Player,#SKILL_ILLITERATE, #True)
        ;AddSkill(*Player,#SKILL_CLUMSY, #True)
        AddSkill(*Player,#SKILL_NO_MAGIC, #True)
        AddSkill(*Player,#SKILL_CANNIBAL, #True)
        AddSkill(*Player,#SKILL_CONSTITUTION, #True)
        
        
        template_list()\name = GetString("MESSAGE_0672")
        template_list()\Description = GetString("MESSAGE_1036")
        template_list()\icon = 11
        template_list()\ExtendedOnly = #True
        
      Case #CLASS_WIZARD  ;Wizard
        ;AddSkill(*Player,#SKILL_ALCHEMIE, #True)
        AddSkill(*Player,#SKILL_MAGIELEHRE, #True)
        AddSkill(*Player,#SKILL_MANA, #True)
        AddSkill(*Player,#SKILL_SCROLLORE, #True)
        AddSkill(*Player,#SKILL_HOHE_MAGIE, #True)
        AddSkill(*Player,#SKILL_ELEMENTARMAGIE, #True)
        AddSkill(*Player,#SKILL_ZAUBERMACHT, #True)
        AddSkill(*Player,#SKILL_LEYKONTAKT, #True)
        AddSkill(*Player,#SKILL_GIFTSCHWAECHE, #True)
        AddSkill(*Player,#SKILL_SCHWACH, #True)
        AddSkill(*Player,#SKILL_GOTTLOS, #True)
        
        template_list()\name = GetString("MESSAGE_0673")
        template_list()\icon = 1
        template_list()\Description = GetString("MESSAGE_1041")
        template_list()\ExtendedOnly = #True
        
      CompilerEndIf
      
  EndSelect
  
EndProcedure


Procedure lock_unique(PlayerID)
  Protected i.w
  For i = 1 To #NR_OF_SKILLS
    
    ForEach PlayerList()
      If PlayerList()\PlayerID = PlayerID
        Continue ;only lock unique skills from OTHER players
      EndIf
      If skills(i)\unique And PlayerList()\SkillsKnown[i]
        LockedSkills(i) + 1
      EndIf
    Next
    
  Next
  
EndProcedure


Procedure reset_skills(*Player.character_data)
  
  ;Unlock all skills
  Dim LockedSkills.b(#NR_OF_SKILLS)
  
  ;Remove all skills
  FillMemory(@*Player\SkillsKnown, #NR_OF_SKILLS, 0, #PB_Byte)
  
  *Player\skill_points = #NR_OF_STARTINGSKILLS
  lock_unique(*Player\PlayerID)
  
EndProcedure


Procedure player_to_template(*Player.character_data)
  Protected i.w
  For i = #NR_OF_SKILLS To 1 Step -1 ;go downward,so that disadvantages go first
    If skills(i)\nummer
      template_list()\skills[i] = *Player\SkillsKnown[i]
    Else
      template_list()\skills[i] = #False
    EndIf
  Next
  
EndProcedure


Procedure template_to_player(*Player.character_data)
  Protected i.w
  reset_skills(*Player)
  For i = #NR_OF_SKILLS To 1 Step -1 ;go downward,so that disadvantages go first
    If template_list()\skills[i] And skills(i)\nummer 
      AddSkill(*Player,i, #True)
      *Player\skill_points  = *Player\skill_points - skills(i)\kosten
    EndIf
  Next
  
EndProcedure


; ---------------------------------------------------------------------------------------------
Procedure load_templates()
  
  Protected j.w, i.w, header.b, file_version.b
  Protected tpl_count.w = -1
  Protected FileID.i = 1
  
  LastElement(template_list())
  
  ReadFile(FileID, LABY_ENVIRONMENT_PATH$ + "/templates.dat")
  If IsFile(FileID)
    If Not Eof(FileID) ;check for 0 bytes file which should not happen
      header = ReadByte(FileID)
      file_version  = ReadByte(FileID)
      If header = -1 And file_version = #TEMPLATE_VERSION ;check if proper template file format 
        tpl_count = ReadByte(FileID)
        
        ;Now load each template
        LastElement(template_list())
        For j = 1 To tpl_count
          AddElement(template_list())
          
          ;Load skills
          For i = #NR_OF_SKILLS To 1 Step -1 ;go downward,so that disadvantages go first
            template_list()\skills[i] = ReadByte(FileID)
          Next
          
          ;Name
          template_list()\name = ReadString(FileID)
          If template_list()\name = ""
            template_list()\name = GetString("MESSAGE_0113") + " " + Str(j) + "*"
          EndIf
          
          ;Description
          template_list()\Description = ReadString(FileID)
          
          ;Default icon
          template_list()\icon = ReadByte(FileID)
          template_list()\ExtendedOnly = ReadByte(FileID)
        Next
      EndIf
    EndIf
    
    ;All done!
    CloseFile(FileID)
  EndIf
  
  ;Generate a few skeleton templates if we did not manage to load any
  If tpl_count = -1
    Protected TempPlayer.character_data
    reset_skills(@TempPlayer)
    For i = 1 To 4
      AddElement(template_list())
      player_to_template(@TempPlayer)
      template_list()\name = GetString("MESSAGE_0113") + " " + Str(i) + "*"
      template_list()\ExtendedOnly = #EXTENDED_VERSION
      template_list()\icon = i
    Next
  EndIf
  
EndProcedure


; ---------------------------------------------------------------------------------------------
Procedure save_templates()
  
  Protected i.w
  Protected FileID.i = 1 
  CreateFile(FileID, LABY_ENVIRONMENT_PATH$ + "/templates.dat")
  If IsFile(FileID)
    WriteByte( FileID, -1 ) ;new type header
    WriteByte( FileID, #TEMPLATE_VERSION ) ; version number 
    WriteByte( FileID, ListSize(template_list()) ) ;number of templates
    
    ForEach template_list()
      For i = #NR_OF_SKILLS To 1 Step -1  ;go downward,so that disadvantages go first
        WriteByte(FileID, template_list()\skills[i])
      Next
      WriteStringN(FileID, template_list()\name)
      WriteStringN(FileID, template_list()\Description)
      WriteByte(FileID, template_list()\icon)
      WriteByte(FileID, template_list()\ExtendedOnly)
    Next
    
    ;Finished!
    CloseFile(FileID)
  Else
    LOG_WARNING("Could not save templates file!")
  EndIf
  
EndProcedure

; ---------------------------------------------------------------------------------------------
;Load template screen
Procedure LoadTemplateScreen(*Player.character_data)
  
  Protected TitleText$ = GetString("MESSAGE_0902")
  Protected pos.b = 0, oldPos.b = -1, scroll_offset.b = 0
  Protected selected.b = #False, back_button.b = #False, over_delete_button.b = #False
  Protected frame.w = 0, i.w, num.w, cnt.w
  Protected gogogo.b, ok_button.b, over_okaybutton.b, over_backbutton.b, over_downbutton.b, over_upbutton.b
  Protected FrameTime.i = ElapsedMilliseconds() + 200
  Protected x1.w, y1.w, x2.w, y2.w
  
  Protected *CurrentPlayerSave.character_data = *Player
  Protected TemplatePlayer.character_data
  
  *Player = @TemplatePlayer
  *Player\Mousepointer = *CurrentPlayerSave\Mousepointer
  
  ;Load default templates
  ClearList( template_list() )
  For i = 0 To #NUMBER_OF_CLASSES - 1
    reset_skills(*Player)
    AddElement(template_list())
    preset_template(*Player, i)
    player_to_template(*Player)
  Next
  
  ;PrintN("default templates: "+Str(ListSize(template_list())))
  ;Sort templates alphabetically
  SortStructuredList(template_list(), #PB_Sort_Ascending, OffsetOf(char_tpl\name), #PB_String)
  
  ;load the custom templates from disc
  load_templates()
  
  ;PrintN("all templates: "+Str(ListSize(template_list())))
  
  Repeat
    ReadInput()
    
    ;Animate the characters walking
    If ElapsedMilliseconds() - FrameTime > 0 
      FrameTime = ElapsedMilliseconds() + 200
      frame = frame ! 1
      something_changed = #True
    EndIf
    
    ;Selected new class?
    If oldPos <> pos
      SelectElement(template_list(), pos + scroll_offset)
      template_to_player(*Player)
      oldPos = pos
    EndIf     
    
    If something_changed
      Protected x.w, y.w
      
      ; #PB_Key_Down
      If LabyKeyPressed(#PB_Key_Down, 100) Or MouseInput\z < 0
        If pos < 6
          pos + 1
        ElseIf scroll_offset < ListSize(template_list()) - 7
          scroll_offset + 1
          oldPos = -1
        EndIf
      EndIf
      
      ; #PB_Key_Up
      If LabyKeyPressed(#PB_Key_Up, 100) Or MouseInput\z > 0
        If pos > 0
          pos - 1
        ElseIf scroll_offset > 0
          scroll_offset - 1
          oldPos = -1
        EndIf
      EndIf
      
      ; #PB_Key_Return
      If LabyKeyPressed(#PB_Key_Return) And gogogo = 0
        ok_button = #True
      EndIf
      
      ; #PB_Key_Escape
      If LabyKeyPressed(#PB_Key_Escape) And gogogo = 0
        back_button = #True
      EndIf
      
      ; #PB_Key_Delete
      If LabyKeyPressed(#PB_Key_Delete) And scroll_offset+pos >= #NUMBER_OF_CLASSES + 4
        SelectElement(template_list(), scroll_offset+pos)
        DeleteElement( template_list(), #True )
        pos - 1
      EndIf
      
      ;Is mouse over the okay button?
      If MouseInput\x > 529 And MouseInput\x < 616 And MouseInput\y > 419 And MouseInput\y < 449
        over_okaybutton = #True
        If MouseInput\LeftButton_wait_release = 0 And MouseInput\LeftButton
          MouseInput\LeftButton_wait_release = #True
          ok_button = #True
        EndIf
      Else
        over_okaybutton = #False
      EndIf
      
      ;Is mouse over the back button?
      If MouseInput\x > 529 And MouseInput\x < 616 And MouseInput\y > 389 And MouseInput\y < 419
        over_backbutton = #True
        If MouseInput\LeftButton_wait_release = 0 And MouseInput\LeftButton
          back_button = #True
          MouseInput\LeftButton_wait_release = #True
        EndIf
      Else
        over_backbutton = #False
      EndIf   
      
      ;Is mouse over the up scroll button?
      If MouseInput\x > 200 And MouseInput\x < 232 And MouseInput\y > 375 And MouseInput\y < 402
        over_downbutton = #True
        If MouseInput\LeftButton_wait_release = 0 And MouseInput\LeftButton
          MouseInput\LeftButton_wait_release = #True
          If scroll_offset < ListSize(template_list()) - 7
            scroll_offset + 1
            oldPos = -1
          EndIf
        EndIf
      Else
        over_downbutton = #False
      EndIf       
      
      ;Is mouse over the down scroll button?
      If MouseInput\x > 200 And MouseInput\x < 232 And MouseInput\y > 75 And MouseInput\y < 102
        over_upbutton = #True
        If MouseInput\LeftButton_wait_release = 0 And MouseInput\LeftButton
          MouseInput\LeftButton_wait_release = #True
          If scroll_offset > 0
            scroll_offset - 1
            oldPos = -1
          EndIf
        EndIf
      Else
        over_upbutton = #False
      EndIf
      
      ;Is mouse over the delete template button?
      If MouseInput\x > #POS_NAME_DELETE_BUTTON_X And MouseInput\x < #POS_NAME_DELETE_BUTTON_X+50 And MouseInput\y > #POS_NAME_DELETE_BUTTON_Y And MouseInput\y < #POS_NAME_DELETE_BUTTON_Y + 32
        over_delete_button = #True
        If MouseInput\LeftButton_wait_release = 0 And MouseInput\LeftButton And scroll_offset+pos >= #NUMBER_OF_CLASSES + 4
          MouseInput\LeftButton_wait_release = #True
          SelectElement(template_list(), scroll_offset+pos)
          DeleteElement( template_list(), #True )
          pos - 1
        EndIf
      Else
        over_delete_button = #False
      EndIf
      
      ;Start drawing!
      ClearScreen(0)
      draw_plain_frame()
      
      ;Draw title
      MyDrawText( 319, 25, TitleText$, RGB(255,255,1), 0, #ALIGN_CENTER )
      
      ;Draw classes
      x = 80
      y = 85
      num = 0
      SelectElement(template_list(), scroll_offset)
      Repeat
        If scroll_offset+num < #NUMBER_OF_CLASSES ;pre-made templates drawn yellow
          MyDrawText( x, y, template_list()\name, RGB(255,255,1) )
        ElseIf scroll_offset+num < #NUMBER_OF_CLASSES + 4 ;special "last time seleted" drawn blue
          MyDrawText( x, y, template_list()\name+" ("+Str(1+scroll_offset+num-#NUMBER_OF_CLASSES)+")", RGB(50,50,255) )
        Else ;normal user made templates in white
          MyDrawText( x, y, template_list()\name, RGB(255,255,255) )
        EndIf
        ClipSprite(#SPRITE_TILESET_CHARACTER, 128+frame*32, (template_list()\icon * 32) , 32, 32)
        DisplaySprite(#SPRITE_TILESET_CHARACTER, x-50, y-10)
        
        ;Mouse click this icon?
        If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
          If MouseInput\x >= x-50 And MouseInput\x <= x + 100 And MouseInput\y >= y - 5 And MouseInput\y <= y + 32
            MouseInput\LeftButton_wait_release = #True
            pos = (y - 85) / 50
          EndIf
        EndIf
        
        y + 50
        num + 1          
        
      Until num = 7 Or Not NextElement( template_list() )
      
      ;Selection box
      ;StartDrawing(ScreenOutput())
      ;FrontColor(RGB(255,255,1))
      ;x1.w = 27
      ;y1.w = 72+50*pos
      ;x2.w = x1+39
      ;y2.w = y1+39
      ;LineXY(x1,y1,x2,y1)
      ;LineXY(x1,y1,x1,y2)
      ;LineXY(x2,y2,x1,y2)
      ;LineXY(x2,y2,x2,y1)
      ;StopDrawing()
      MyFrameBox(27, 72+50*pos, 171, 39, RGB(255,255,0))
      
      ;Selected class skills
      Draw_skill_list(*Player, 240, 70, 24, #True)
      
      ;Do template description
      SelectElement(template_list(), scroll_offset+pos)
      MyDrawText( 415, 75, template_list()\Description, RGB(255, 255, 255), 200 , #ALIGN_LEFT)
      
      ;Do we need to do scrolling buttons?
      If ListSize( template_list() ) > 6
        
        ;Scroll up button
        If scroll_offset > 0
          If over_upbutton
            ClipSprite(#SPRITE_TILESET_BUTTONS5, 6*32, 0, 31, 31)
          Else
            ClipSprite(#SPRITE_TILESET_BUTTONS5, 4*32, 0, 31, 31)
          EndIf
        Else
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 14*32, 0, 31, 31)
        EndIf
        DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, 200, 75)
        
        ;Scroll down button
        If scroll_offset < ListSize(template_list()) - 7
          If over_downbutton
            ClipSprite(#SPRITE_TILESET_BUTTONS5, 7*32, 0, 31, 31)
          Else
            ClipSprite(#SPRITE_TILESET_BUTTONS5, 5*32, 0, 31, 31)
          EndIf
        Else
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 14*32, 32, 31, 31)
        EndIf
        DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, 200, 375)
        
      EndIf
      
      ; Okay Button 
      If over_okaybutton
        ;MyDrawText(30, 445, message_text(#nachrichten_tooltips+7,1+language), RGB(255, 255, 255))
        ClipSprite(#SPRITE_TILESET_BUTTONS2, 0, 0, 87, 32)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS2, 0, 31, 87, 32)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS2, #POS_NAME_EXIT_BUTTON_X, #POS_NAME_EXIT_BUTTON_Y)
      
      ; Back Button
      If over_backbutton
        ;MyDrawText(30, 445, message_text(#nachrichten_tooltips+6,1+language), RGB(255, 255, 255))
        ClipSprite(#SPRITE_TILESET_BUTTONS3, 0, 0, 87, 32)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS3, 0, 31, 87, 32)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS3, #POS_NAME_EXIT_BUTTON_X, #POS_NAME_EXIT_BUTTON_Y - 40)
      
      ;Display delete button tooltip
      If over_delete_button
        MyDrawText(30, 445, GetString("MESSAGE_0976"),RGB(255, 255, 255))
      EndIf
      
      ; delete Button (cant delete preset templates or default 4 templates)
      If scroll_offset+pos < #NUMBER_OF_CLASSES + 4
        ClipSprite(#SPRITE_TILESET_BUTTONS4, 1, 125, 45, 29)
      ElseIf over_delete_button
        ;tooltip = 976
        ClipSprite(#SPRITE_TILESET_BUTTONS4, 1, 1, 45, 29)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS4, 1, 32, 45, 29)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS4, #POS_NAME_DELETE_BUTTON_X, #POS_NAME_DELETE_BUTTON_Y)
      
      end_screen()
    EndIf ; something_changed
    
  Until ok_button Or back_button
  
  ;Restore active player
  *Player = *CurrentPlayerSave
  If ok_button
    SelectElement(template_list(), scroll_offset+pos)
    template_to_player(*Player)
    *Player\Apperance = template_list()\icon
    *Player\Name = template_list()\name
    
    ;Save in case any templates were deleted!
    cnt = 0
    ForEach template_list()
      
      ;Don't save the preset elements! (delete those from the list)
      If cnt >= #NUMBER_OF_CLASSES
        Break
      EndIf
      
      DeleteElement( template_list() )
      cnt + 1
    Next
    save_templates()
  EndIf
  
  If back_button
    ProcedureReturn #False
  EndIf
  
  ProcedureReturn #True
EndProcedure

; ---------------------------------------------------------------------------------------------
Procedure SaveTemplateScreen(*Player.character_data)
  
  Protected TitleText$ = GetString("MESSAGE_0901")
  Protected pos.b = 0, oldPos.b = -1, scroll_offset.b = 0
  Protected back_button.b = #False, over_delete_button.b = #False
  Protected frame.w = 0, warten.w = 0, akt_spieler_save.w
  Protected gogogo.b, ok_button.b, over_okaybutton.b, over_backbutton.b, over_downbutton.b, over_upbutton.b
  Protected FrameTime.l
  Protected num.w
  Protected x1.w, y1.w, x2.w, y2.w
  
  Protected *CurrentPlayerSave.character_data = *Player
  Protected TemplatePlayer.character_data
  
  *Player = @TemplatePlayer
  *Player\Mousepointer = *CurrentPlayerSave\Mousepointer
  
  ;load the custom templates from disc
  ClearList(template_list())
  load_templates()
  
  Repeat
    ReadInput()
    
    ;Animate the characters walking
    If FrameTime < ElapsedMilliseconds()
      FrameTime = ElapsedMilliseconds() + 200
      frame = frame ! 1
      something_changed = #True
    EndIf
    
    ;Selected new class?
    If oldPos <> pos And 4 + pos + scroll_offset < ListSize(template_list())
      SelectElement(template_list(), 4 + pos + scroll_offset)
      TemplatePlayer\Apperance = template_list()\icon
      template_to_player(*Player)
      oldPos = pos
    EndIf
    
    If something_changed
      Protected x.w, y.w
      
      ; #PB_Key_Down
      If LabyKeyPressed(#PB_Key_Down) Or MouseInput\z < 0
        If pos < Min( ListSize(template_list())-4, 6)
          pos + 1
        ElseIf scroll_offset < ListSize(template_list()) - 7
          scroll_offset + 1
          oldPos = -1
        EndIf
      EndIf
      
      ; #PB_Key_Up
      If LabyKeyPressed(#PB_Key_Up) Or MouseInput\z > 0
        If pos > 0
          pos - 1
        ElseIf scroll_offset > 0
          scroll_offset - 1
          oldPos = -1
        EndIf
      EndIf
      
      ; #PB_Key_Return
      If LabyKeyPressed(#PB_Key_Return) And gogogo = 0
        ok_button = #True
      EndIf
      
      ; #PB_Key_Escape
      If LabyKeyPressed(#PB_Key_Escape) And gogogo = 0
        back_button = #True
      EndIf
      
      ; #PB_Key_Delete
      If LabyKeyPressed(#PB_Key_Delete) And scroll_offset+pos+4 < ListSize(template_list())
        SelectElement(template_list(), scroll_offset+pos)
        DeleteElement( template_list(), #True )
      EndIf
      
      ;Is mouse over the okay button?
      If MouseInput\x > 529 And MouseInput\x < 616 And MouseInput\y > 419 And MouseInput\y < 449
        over_okaybutton = #True
        If MouseInput\LeftButton_wait_release = 0 And MouseInput\LeftButton
          MouseInput\LeftButton_wait_release = #True
          ok_button = #True
        EndIf
      Else
        over_okaybutton = #False
      EndIf
      
      ;Is mouse over the back button?
      If MouseInput\x > 529 And MouseInput\x < 616 And MouseInput\y > 389 And MouseInput\y < 419
        over_backbutton = #True
        If MouseInput\LeftButton_wait_release = 0 And MouseInput\LeftButton
          MouseInput\LeftButton_wait_release = #True
          back_button = #True
        EndIf
      Else
        over_backbutton = #False
      EndIf   
      
      ;Is mouse over the up scroll button?
      If MouseInput\x > 200 And MouseInput\x < 232 And MouseInput\y > 375 And MouseInput\y < 402
        over_downbutton = #True
        If MouseInput\LeftButton_wait_release = 0 And MouseInput\LeftButton
          MouseInput\LeftButton_wait_release = #True
          If scroll_offset < ListSize(template_list()) - 7
            scroll_offset + 1
            oldPos = -1
          EndIf
        EndIf
      Else
        over_downbutton = #False
      EndIf       
      
      ;Is mouse over the down scroll button?
      If MouseInput\x > 200 And MouseInput\x < 232 And MouseInput\y > 75 And MouseInput\y < 102
        over_upbutton = #True
        If MouseInput\LeftButton_wait_release = 0 And MouseInput\LeftButton
          MouseInput\LeftButton_wait_release = #True
          If scroll_offset > 0
            scroll_offset - 1
            oldPos = -1
          EndIf
        EndIf
      Else
        over_upbutton = #False
      EndIf      
      
      ;Is mouse over the delete template button?
      If MouseInput\x > #POS_NAME_DELETE_BUTTON_X And MouseInput\x < #POS_NAME_DELETE_BUTTON_X+50 And MouseInput\y > #POS_NAME_DELETE_BUTTON_Y And MouseInput\y < #POS_NAME_DELETE_BUTTON_Y + 32
        over_delete_button = #True
        If MouseInput\LeftButton_wait_release = 0 And MouseInput\LeftButton And scroll_offset+pos+4 < ListSize( template_list() )
          MouseInput\LeftButton_wait_release = #True
          SelectElement(template_list(), scroll_offset+pos+4)
          DeleteElement( template_list(), #True )
        EndIf
      Else
        over_delete_button = #False
      EndIf
      
      ;Start drawing!
      ClearScreen(0)
      draw_plain_frame()
      
      ;Draw title
      MyDrawText( 319, 25, TitleText$, RGB(255,255,1), 0, #ALIGN_CENTER )
      
      ;Draw classes
      x = 80
      y = 85
      num = 0
      SelectElement(template_list(), scroll_offset)
      Repeat
        
        ;Skip first 4 templates (last selected templates)
        If ListIndex( template_list() ) >= 4
          MyDrawText( x, y, template_list()\name )
          ClipSprite(#SPRITE_TILESET_CHARACTER, 128+frame*32, (template_list()\icon * 32) , 32, 32)
          DisplaySprite(#SPRITE_TILESET_CHARACTER, x-50, y-10)
          
          ;Mouse click this icon?
          If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
            If MouseInput\x >= x-50 And MouseInput\x <= x + 100 And MouseInput\y >= y - 5 And MouseInput\y <= y + 32
              MouseInput\LeftButton_wait_release = #True
              pos = (y - 85) / 50
            EndIf
          EndIf
          
          y + 50
          num + 1
        EndIf
        
      Until num = 6 Or Not NextElement( template_list() )
      
      ;New template button
      MyDrawText( x, y, GetString("MESSAGE_0904") )
      ClipSprite(#SPRITE_ELEMENTS, 32*6, 0, 32, 32)
      DisplaySprite(#SPRITE_ELEMENTS, x-50, y-10)
      
      ;Mouse click new template?
      If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
        If MouseInput\x >= x-50 And MouseInput\x <= x + 100 And MouseInput\y >= y - 5 And MouseInput\y <= y + 32
          MouseInput\LeftButton_wait_release = #True
          pos = (y - 85) / 50
        EndIf
      EndIf
      
      ;Selection box
      MyFrameBox(27, 72+50*pos, 180, 39, RGB(255,255,0))
      
      
      ;Selected class skills
      If 4 + pos + scroll_offset < ListSize(template_list())
        Draw_skill_list(*Player, 240, 70, 24, #True)
      EndIf
      
      ;Do template description
      If 4 + pos + scroll_offset < ListSize(template_list())
        SelectElement(template_list(), scroll_offset+pos)
        MyDrawText( 415, 75, template_list()\Description, RGB(255, 255, 255), 200 )
      Else
        MyDrawText( 415, 75, "Save to new template...", RGB(255, 255, 255), 200 )
      EndIf
      
      ;Do we need to do scrolling buttons?
      If ListSize( template_list() ) > 6
        
        ;Scroll up button
        If scroll_offset > 0
          If over_upbutton
            ClipSprite(#SPRITE_TILESET_BUTTONS5, 6*32, 0, 31, 31)
          Else
            ClipSprite(#SPRITE_TILESET_BUTTONS5, 4*32, 0, 31, 31)
          EndIf
        Else
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 14*32, 0, 31, 31)
        EndIf
        DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, 200, 75)
        
        ;Scroll down button
        If scroll_offset < ListSize(template_list()) - 7
          If over_downbutton
            ClipSprite(#SPRITE_TILESET_BUTTONS5, 7*32, 0, 31, 31)
          Else
            ClipSprite(#SPRITE_TILESET_BUTTONS5, 5*32, 0, 31, 31)
          EndIf
        Else
          ClipSprite(#SPRITE_TILESET_BUTTONS5, 14*32, 32, 31, 31)
        EndIf
        DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, 200, 375)
        
      EndIf
      
      ; Okay Button 
      If over_okaybutton
        ClipSprite(#SPRITE_TILESET_BUTTONS2, 0, 0, 87, 32)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS2, 0, 31, 87, 32)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS2, #POS_NAME_EXIT_BUTTON_X, #POS_NAME_EXIT_BUTTON_Y)
      
      ; Back Button
      If over_backbutton
        ClipSprite(#SPRITE_TILESET_BUTTONS3, 0, 0, 87, 32)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS3, 0, 31, 87, 32)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS3, #POS_NAME_EXIT_BUTTON_X, #POS_NAME_EXIT_BUTTON_Y - 40)
      
      ;Display delete button tooltip
      If over_delete_button
        MyDrawText(30, 445, GetString("MESSAGE_0976"),RGB(255, 255, 255))
      EndIf
      
      ; delete Button (cant delete preset templates or default 4 templates)
      If scroll_offset+pos+4 >= ListSize(template_list())
        ClipSprite(#SPRITE_TILESET_BUTTONS4, 1, 128, 45, 29)
      ElseIf over_delete_button
        ;tooltip = 976
        ClipSprite(#SPRITE_TILESET_BUTTONS4, 1, 1, 45, 29)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS4, 1, 32, 45, 29)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS4, #POS_NAME_DELETE_BUTTON_X, #POS_NAME_DELETE_BUTTON_Y)
      
      end_screen()
    EndIf ; something_changed
    
  Until ok_button Or back_button
  
  If ok_button
    SelectElement(template_list(), 4+scroll_offset+pos)
    
    ;Create new template?
    If 4+scroll_offset+pos >= ListSize( template_list() )
      LastElement( template_list() )
      AddElement( template_list() )
      template_list()\ExtendedOnly = #EXTENDED_VERSION
      template_list()\name = "New Unnamed Template"
      template_list()\icon = 1
      template_list()\Description = "Custom player template"
    EndIf
    
    ;Select default icon for  class
    *Player\Apperance = template_list()\icon
    SelectApperance(*Player, #True)
    template_list()\icon = TemplatePlayer\Apperance
    *CurrentPlayerSave\Apperance = template_list()\icon
    
    ;Restore active player
    *Player = *CurrentPlayerSave
    
    ;Save name
    template_list()\name = SelectPlayerNameScreen(*Player, #True )
    
    ;Now save!
    player_to_template(*Player)
    save_templates()
  Else
    *Player = *CurrentPlayerSave 
  EndIf
  
  If back_button
    ProcedureReturn #False
  EndIf
  
  ProcedureReturn #True
EndProcedure

; ---------------------------------------------------------------------------------------------
Procedure.l GetSkillColor(SkillType.b, Selected.b)
  Protected r.a, g.a, b.a
  
  ;Determine skill Color
  Select SkillType
    Case #SKILLTYPE_WAY_OF_THE_SWORD
      ; red
      r = 255
      g = 1
      b = 1
      
    Case #SKILLTYPE_WAY_OF_THE_BOW
      ; orange
      r = 255
      g = 128
      b = 1
      
    Case #SKILLTYPE_WAY_OF_MAGIC
      ; purple
      r = 255
      g = 1
      b = 255
      
    Case #SKILLTYPE_WAY_OF_SHADOW
      ; blue
      r = 20
      g = 20
      b = 255
      
    Case #SKILLTYPE_WAY_OF_THE_ADVENTURER
      ; green
      r = 1
      g = 255
      b = 1
      
    Case #SKILLTYPE_WAY_OF_THE_GODS
      ; turquise
      r = 1
      g = 255
      b = 255
      
    Case #SKILLTYPE_PERKS
      ; brown
      r = 130
      g = 115
      b = 32
      
    Case #SKILLTYPE_FLAWS
      ; grey
      r = 150
      g = 150
      b = 150
      
    Case #SKILLTYPE_QUIRKS
      ; dark brown
      r = 97
      g = 56
      b = 36
      
    Default
      ;yellow
      r = 255
      g = 255
      b = 0
  EndSelect
  
  If Selected
    r = Min(255, r + 80)
    g = Min(255, g + 80)
    b = Min(255, b + 80)
  EndIf
  
  ProcedureReturn RGB(r, g, b)
EndProcedure

; ---------------------------------------------------------------------------------------------
Procedure.l DrawSkillJewel(x.w, y.w, SkillType.b, Selected.b)
  Protected offset.b
  
  ;Determine skill Color
  Select SkillType
      
    Case #SKILLTYPE_WAY_OF_THE_SWORD
      ; red
      offset = 0
      
    Case #SKILLTYPE_WAY_OF_THE_BOW
      ; orange
      offset = 11
      
    Case #SKILLTYPE_WAY_OF_MAGIC
      ; purple
      offset = 1
      
    Case #SKILLTYPE_WAY_OF_SHADOW
      ; blue
      offset = 3
      
    Case #SKILLTYPE_WAY_OF_THE_ADVENTURER
      ; green
      offset = 2
      
    Case #SKILLTYPE_WAY_OF_THE_GODS
      ; turquise
      offset = 5
      
    Case #SKILLTYPE_PERKS
      ; brown
      offset = 6
      
    Case #SKILLTYPE_FLAWS
      ; grey
      offset = 4
      
    Case #SKILLTYPE_QUIRKS
      ; dark brown
      offset = 8
      
    Default
      offset = 9
      
  EndSelect
  
  ClipSprite(#SPRITE_TILESET_JEWELS, offset * 16, Selected * 33, 15, 15)
  DisplayTransparentSprite(#SPRITE_TILESET_JEWELS, x, y)

EndProcedure

; ---------------------------------------------------------------------------------------------
Procedure.s GetSkillTypeString(SkillType.b)
  
  Select SkillType
      
    Case #SKILLTYPE_WAY_OF_THE_ADVENTURER
      ProcedureReturn GetString("SKILL_Way_of_Adventure_name")
      
    Case #SKILLTYPE_WAY_OF_SHADOW
      ProcedureReturn GetString("SKILL_Way_of_Shadows_name")
      
    Case #SKILLTYPE_WAY_OF_THE_BOW
      ProcedureReturn GetString("SKILL_Way_of_the_Bow_name")
      
    Case #SKILLTYPE_WAY_OF_THE_GODS
      ProcedureReturn GetString("SKILL_Way_of_the_Gods_name")
      
    Case #SKILLTYPE_WAY_OF_MAGIC
      ProcedureReturn GetString("SKILL_Way_of_Magic_name")
      
    Case #SKILLTYPE_WAY_OF_THE_SWORD
      ProcedureReturn GetString("SKILL_Way_of_the_Sword_name")
      
    Case #SKILLTYPE_FLAWS
      ProcedureReturn GetString("SKILL_Flaws_name")
      
    Case #SKILLTYPE_PERKS
      ProcedureReturn GetString("SKILL_Perks_name")
      
    Case #SKILLTYPE_QUIRKS
      ProcedureReturn GetString("SKILL_Quirks_name")
      
    Default
      ProcedureReturn #Null$
      
  EndSelect
  
EndProcedure

; ---------------------------------------------------------------------------------------------

Procedure SelectSkills(*Player.character_data)
  Protected NewList SkillList.SkillType()
  Protected SkillID.w, SelectedSkill.w, LastSkillCount.w
  Protected x.w, y.w, i.w, SkillType.b  
  Protected skills_menu.w
  Protected titletext.s = GetString("MESSAGE_0114") + Str(*Player\PlayerID) + ") :"
  Protected back_button.b, ok_button.b
  
  ;load last used skill selection as pre-selection
  ClearList(template_list())
  load_templates()
  SelectElement(template_list(), (*Player\PlayerID-1))
  template_to_player(*Player)
  *Player\Name = template_list()\Name
  *Player\Apperance = template_list()\Icon
  ClearList(template_list())
  
  ;Build skill list
  For SkillID = 1 To #NR_OF_SKILLS
    AddElement(SkillList())
    SkillList()\SkillID = SkillID
    SkillList()\Name$ = GetString(skills(SkillID)\hash + "_name")    
  Next SkillID
  
  ;Sort skills alphabetically
  SortStructuredList(SkillList(), #PB_Sort_Ascending, OffsetOf(SkillType\Name$), #PB_String)
  
  lock_unique(*Player\PlayerID)
  skills_menu = 1
  
  Repeat
    If Not ReadInput() : Continue : EndIf
    
    If something_changed
      Protected count.w = 0
      Protected SelectionChanged.b = #False
      
      ClearScreen(0)
      draw_plain_frame(33)
      
      ;Title
      MyDrawText(319 , 17, Titletext, RGB(255,255,1) ,620,  #ALIGN_CENTER)

      ;Display remaining points
      MyDrawText(555, 50, GetString("MESSAGE_0093") + ": " + Str(*Player\skill_points), RGB(255,255,1))
      
      ;Show Page
      MyDrawText(572, 334, Str(skills_menu) + "/" + #NR_OF_SKILL_TYPES, RGB(255, 255, 255))
      
      ;Reset skills button
      If DoButton(#BUTTON_DELETE, #LOAD_TPL_X, #LOAD_TPL_Y-40, #PB_Key_D, #True, "MESSAGE_0900", 50, 445)
        LabyPlaySound(#SOUND_SELECT)
        reset_skills(*Player)
      EndIf
      
      ;OK button (#PB_Key_Space)
      If DoButton(#BUTTON_OK, 529, 389, #PB_Key_Space, Bool(*Player\skill_points >= 0))
        ok_button = #True
      EndIf
      
      ;Abort button
      If DoButton(#BUTTON_ABORT, 529, 419, #PB_Key_Escape)
        back_button = #True
      EndIf
      
      ;Left button
      If DoButton(#BUTTON_LEFT, 560, 350, #PB_Key_Left, Bool(skills_menu > 1), #Null$, 0, 0, 300) Or (skills_menu > 1 And MouseInput\z < 0)
        skills_menu - 1
        SelectedSkill = 0
      EndIf
      
      ;Right button
      If DoButton(#BUTTON_RIGHT, 595, 350, #PB_Key_Right, Bool(skills_menu < #NR_OF_SKILL_TYPES), #Null$, 0, 0, 300) Or (skills_menu < #NR_OF_SKILL_TYPES And MouseInput\z > 0)
        skills_menu + 1
        SelectedSkill = 0  
      EndIf
      
            
      ;Draw all selectable skills
      x = 40
      y = 40
      
      LastSkillCount = 0
      For SkillType = skills_menu To #NR_OF_SKILL_TYPES
        
        ;Insert page break?
        y + 20
        If y > 300
          x + 180
          y = 60
          
          ;No more room?
          If x > 450
            Break
          EndIf
        EndIf    
        
        ;Draw skill type name
        y + MyDrawText(x, y, GetSkillTypeString(SkillType), RGB(255, 255, 0), 150)
        
        ;Draw each skill
        ForEach SkillList()
          Protected Selected.b = #False, MouseClick.b = #False
          Protected Color.l
          Protected TextHeight.w
          
          ;Keep skills grouped by type
          If SkillType <> skills(SkillList()\SkillID)\gruppe
            Continue
          EndIf
          
          LastSkillCount + 1
          
          ;Is this skill selected?
          If count = SelectedSkill
            Color = RGB(255, 255, 255)
          Else
            Color = GetSkillColor(skills(SkillList()\SkillID)\gruppe, *Player\SkillsKnown[SkillList()\SkillID])
          EndIf
          
          ;Draw the gem
          If Not #EXTENDED_VERSION And skills(SkillList()\SkillID)\ExtendedOnly
            Color = RGB(128, 128, 128)
            DrawSkillJewel(x-20, y+2, -1, #True)     
          ElseIf LockedSkills(SkillList()\SkillID)
            Color = RGB(128, 128, 128)
            DrawSkillJewel(x-20, y+2, -1, #False)              
          Else
            DrawSkillJewel(x-20, y+2, skills(SkillList()\SkillID)\gruppe, *Player\SkillsKnown[SkillList()\SkillID])            
          EndIf
          
          ;Skill name
          TextHeight = MyDrawText(x, y, SkillList()\Name$, Color, 135)
          MyDrawText(x + 136, y, Str(skills(SkillList()\SkillID)\kosten), Color)
          
          ;Mouse over?
          If MouseInput\x > x-20 And MouseInput\y > y And MouseInput\x < x+120 And MouseInput\y < y+TextHeight And (MouseInput\x <> MouseInput\x_old Or MouseInput\y <> MouseInput\y_old Or MouseInput\LeftButton) And Not SelectionChanged
            
            ;Prevent this from triggering again
            SelectionChanged = #True
            
            If SelectedSkill <> count
              LabyPlaySound(#SOUND_MOUSE_OVER)
            EndIf
            
            SelectedSkill = count
            MouseClick = Bool(MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release)
          EndIf
                   
          ;Is this skill selected?
          If count = SelectedSkill
            Selected = #True
          Else
            Selected = #False
          EndIf
          
          ;Clicked?
          If Selected And (MouseClick Or LabyKeyPressed(#PB_Key_Return))
            MouseInput\LeftButton_wait_release = #True
            
            ;Extended only?
            If Not #EXTENDED_VERSION And skills(SkillList()\SkillID)\ExtendedOnly
              LabyPlaySound(#SOUND_OW)
              
            ;Locked?
            ElseIf LockedSkills(SkillList()\SkillID)
              LabyPlaySound(#SOUND_ERROR)
              
            ;Select it!
            ElseIf Not *Player\SkillsKnown[SkillList()\SkillID]
              AddSkill(*Player, SkillList()\SkillID)
              LabyPlaySound(#SOUND_SELECT)
              
            ;Unselect?
            Else
              RemoveSkill(*Player, SkillList()\SkillID)
              LabyPlaySound(#SOUND_SELECT)
            EndIf
          EndIf     
                    
          ;Description
          If Selected
            
            ;Skill Name
            MyDrawText(20, 400, SkillList()\Name$, GetSkillColor(skills(SkillList()\SkillID)\gruppe, #False))
            
            ;Skill cost
            MyDrawText(450, 400, GetString("MESSAGE_0851") + ": " + skills(SkillList()\SkillID)\kosten, RGB(255, 255, 0))
            
            ;Skill description
            MyDrawText(20, 420, GetString(skills(SkillList()\SkillID)\hash + "_text"), RGB(255, 255, 255), 500)
            
            ;show skills blocking this one
            If LockedSkills(SkillList()\SkillID)
              Protected blocked$ = #Null$
              For i = 1 To ArraySize(ExclusiveSkills())
                If ExclusiveSkills(i)\locked = SkillList()\SkillID
                  If *Player\SkillsKnown[ExclusiveSkills(i)\SkillID]
                    If blocked$ <> #Null$
                      blocked$ + ","
                    EndIf
                    blocked$ + " " + GetString(skills(ExclusiveSkills(i)\SkillID)\hash+"_name")
                  EndIf
                EndIf
              Next
              If blocked$ <> #Null$
                MyDrawText(320, 380, GetString("MESSAGE_0884") + blocked$, RGB(150, 150, 150), 450, #ALIGN_CENTER)
              EndIf
            EndIf

            ;Unique skill?
            If skills(SkillList()\SkillID)\unique
              Protected Unique$ = GetString("MESSAGE_0669")
              
              ForEach PlayerList()
                If PlayerList()\SkillsKnown[SkillList()\SkillID]
                  Unique$ + " (" + GetString("MESSAGE_0113")+ " " + PlayerList()\Name + ")"
                  Break
                EndIf
              Next
              
              MyDrawText(170, 400, Unique$, RGB(255, 255, 0))              
            EndIf

            ;Extended only?
            If skills(SkillList()\SkillID)\ExtendedOnly
              CompilerIf #EXTENDED_VERSION
                MyDrawText(220, 400, GetString("MESSAGE_1032"), RGB(0, 255, 0))
              CompilerElse
                MyDrawText(220, 400, GetString("MESSAGE_1032"), RGB(255, 0, 0))
              CompilerEndIf
            EndIf
            
            ;Skill icon
            DrawSkillIcon(420, 385, SkillList()\SkillID)
          EndIf
                    
          ;Draw selection box?
          If Selected
            MyFrameBox(x-22, y, 172, TextHeight, RGB(255,255,0))
          EndIf
          
          ;New line?
          y + TextHeight
          If y > 360
            x + 180
            y = 60
          EndIf
          
          ;No more room?
          If x > 450
            Break 2
          EndIf
          
          count + 1
        Next
      Next SkillType
      
      ;Set free locked skillpoints
      For i = 0 To #NR_OF_SKILLS
        If LockedSkills(i) And *Player\SkillsKnown[i]
          *Player\SkillsKnown[i] = #False
          *Player\skill_points + skills(i)\kosten
        EndIf
      Next

      ; load template button
      If DoButton(#BUTTON_LOAD_TEMPLATE, #LOAD_TPL_X, #LOAD_TPL_Y, #PB_Key_L, #True, "MESSAGE_0902", 50, 445)
        LoadTemplateScreen(*Player)
      EndIf
      
      ;save template button
      If DoButton(#BUTTON_SAVE_TEMPLATE, #SAV_TPL_X, #SAV_TPL_Y, #PB_Key_S, #True, "MESSAGE_0901", 50, 445)
        SaveTemplateScreen(*Player)
      EndIf
      
      ; Spellcompendium Button (#PB_KEY_G)
      If DoButton(#BUTTON_LIST_SPELLS, #LOAD_TPL_X, #LOAD_TPL_Y-160, #PB_Key_G, #True, "MESSAGE_0576", 50, 445)
        ShowSpellCompendium()
      EndIf
       
      ; #PB_Key_Down
      If LabyKeyPressed(#PB_Key_Down, 75)
        If SelectedSkill < LastSkillCount-1
          SelectedSkill + 1
          LabyPlaySound(#SOUND_MOUSE_OVER)
        ElseIf skills_menu < #NR_OF_SKILL_TYPES
          SelectedSkill = 0
          skills_menu + 1
          LabyPlaySound(#SOUND_MOUSE_OVER)
        EndIf
      EndIf
      
      ; #PB_Key_Up
      If LabyKeyPressed(#PB_Key_Up, 75)
        If SelectedSkill > 0
          SelectedSkill - 1
          LabyPlaySound(#SOUND_MOUSE_OVER)
        ElseIf skills_menu > 1
          skills_menu - 1
          SelectedSkill = count - 1
          LabyPlaySound(#SOUND_MOUSE_OVER)
        EndIf
      EndIf      
      
      end_screen()
    EndIf ; something_changed
    
    If ok_button
      ok_button = SelectApperance(*Player)
    EndIf
    
  Until ok_button Or back_button
  
  If back_button
    ProcedureReturn #False
  EndIf
  
  ProcedureReturn #True
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 524
; FirstLine = 478
; Folding = ----
; Markers = 1103
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; DisableDebugger
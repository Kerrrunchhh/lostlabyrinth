Procedure.s explain (was.w)
  Protected nr.s
  Select (was)
    Case #MONSTERABILITY_FLIEGT:
      nr = "MESSAGE_0349"
    Case #MONSTERABILITY_HINTERHALT:
      nr = "MESSAGE_0350"
    Case #MONSTERABILITY_GIFT:
      nr = "MESSAGE_0351"
    Case #MONSTERABILITY_NO_PICKPOCKET:
      nr = "MESSAGE_0352"
    Case #MONSTERABILITY_FERNKAMPF:
      nr = "MESSAGE_0353"
    Case #MONSTERABILITY_VERSTAERKUNG:
      nr = "MESSAGE_0354"
    Case #MONSTERABILITY_TROCKEN:
      nr = "MESSAGE_0355"
    Case #MONSTERABILITY_FEARIMMUNE:
      nr = "MESSAGE_0269"
    Case #MONSTERABILITY_CHARMIMMUNE:
      nr = "MESSAGE_0357"
    Case #MONSTERABILITY_DIEBSTAHL:
      nr = "MESSAGE_0358"
    Case #MONSTERABILITY_STEINFEST:
      nr = "MESSAGE_0361"
    Case #MONSTERABILITY_BLITZE:
      nr = "MESSAGE_0362"
    Case #MONSTERABILITY_REGENERATION:
      nr = "MESSAGE_0364"
    Case #MONSTERABILITY_UNVERWUNDBAR:
      nr = "MESSAGE_0365"
    Case #MONSTERABILITY_UNSICHTBAR:
      nr = "MESSAGE_0367"
    Case #MONSTERABILITY_FEUERATEM:
      nr = "MESSAGE_0368"
    Case #MONSTERABILITY_GIFTATEM:
      nr = "MESSAGE_0369"
    Case #MONSTERABILITY_VERSTEINERN:
      nr = "MESSAGE_0370"
    Case #MONSTERABILITY_FROSTATEM:
      nr = "MESSAGE_0371"
    Case #MONSTERABILITY_TODESBLICK:
      nr = "MESSAGE_0372"
    Case #MONSTERABILITY_HAT_SCHATZ:
      nr = "MESSAGE_0374"
    Case #MONSTERABILITY_HAT_MAG_SCHATZ:
      nr = "MESSAGE_0375"
    Case #MONSTERABILITY_RES_CRITICAL:
      nr = "MESSAGE_0376"
    Case #MONSTERABILITY_SLEEPIMMUNE:
      nr = "MESSAGE_0481"
    Case #MONSTERABILITY_UNIQUE:
      nr = "MESSAGE_0669"
    Case #MONSTERABILITY_WAFFEN_ZERSTOEREN:
      nr = "MESSAGE_0677"
    Case #MONSTERABILITY_RUESTUNG_ZERSTOEREN:
      nr = "MESSAGE_0678"
    Case #MONSTERABILITY_STEINE_WERFEN:
      nr = "MESSAGE_0821"
    Case #MONSTERABILITY_EXPLODIERT:
      nr = "MESSAGE_0822"
    Case #MONSTERABILITY_VERMEHREND:
      nr = "MESSAGE_0823"
    Case #MONSTERABILITY_ANSTECKEND:
      nr = "MESSAGE_0824"
    Case #MONSTERABILITY_WINDFEST:
      nr = "MESSAGE_0834"
    Case #MONSTERABILITY_BAD_LUCK_KILL:
      nr = "MESSAGE_0986"
    Case #MONSTERABILITY_DEAF:
      nr = "MESSAGE_0410"
    Case #MONSTERABILITY_LEADER
      nr = "MONSTERABILITY_Leader"
    Case #MONSTERABILITY_BONE_LURKER ;35
      nr = "MONSTERABILITY_Bone_lurker"
    Case #MONSTERABILITY_CHARGE
      nr = "MONSTERABILITY_Charge"
    Case #MONSTERABILITY_BOSSMONSTER
      nr = "MONSTERABILITY_Boss"
    Case #MONSTERABILITY_PARALYSIS
      nr = "MONSTERABILITY_Paralyze"
    Case #MONSTERABILITY_WEB
      nr = "MONSTERABILITY_Web"
    Case #MONSTERABILITY_BLIND_IMMUNE
      nr = "MONSTERABILITY_Blindimmune"
    Case #MONSTERABILITY_CAN_SEE_INVISIBILE
      nr = "SPELL_View_Invisible_name"
  EndSelect
  ProcedureReturn GetString(nr)
 
EndProcedure

Procedure monster_statusinfo(x,y,status)
  ;Explain Monsterstatus
  Select status
    Case #MONSTERSTATUS_NORMAL:
      ;nothing to do
    Case #MONSTERSTATUS_ALERT:
      DrawText(x,y,GetString("MESSAGE_0763"))
    Case #MONSTERSTATUS_SCHLAEFT:
      DrawText(x,y,GetString("MESSAGE_0764"))
    Case #MONSTERSTATUS_FREUND:
      DrawText(x,y,GetString("MESSAGE_0765"))
    Case #MONSTERSTATUS_BLIND:
      DrawText(x,y,GetString("MESSAGE_0767"))
    Case #MONSTERSTATUS_SCHWARM:
      DrawText(x,y,GetString("MESSAGE_0768"))
  EndSelect
EndProcedure

;---------------------------------------------------------------------------------------------------------
Procedure ExamineTile( MonsterLore.b = #False )
  
  Shared frame, spell_x, spell_y, xPos, yPos
  
  Protected raus.w = 0, i.w
  Protected yplus.w = 20
  Protected MonsterID.w
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  Protected bigSprite.i = CopySprite(#SPRITE_BG_LORE, #PB_Any)
  
  ;Does the active player have monster lore?
  If *CurrentPlayer\SkillsKnown[#SKILL_MONSTERKUNDE] Or *CurrentPlayer\SkillsKnown[#SKILL_MONSTER_SPUEREN] Or #DEBUG_SWITCH_POWERMAGE
    MonsterLore = #True
  EndIf
  
  If select_field(#LOS_DIAGONAL)
    Protected *Monster.monster_type = GetTileMonster(*CurrentPlayer\character_x + spell_x, *CurrentPlayer\character_y + spell_y, *Level)
    
    Protected Background.a = GetTileBackground(*CurrentPlayer\character_x + spell_x, *CurrentPlayer\character_y + spell_y, *Level)
    Protected Foreground.a = GetTileForeground(*CurrentPlayer\character_x + spell_x, *CurrentPlayer\character_y + spell_y, *Level)
    Protected stat1.w = GetTileStat1(*CurrentPlayer\character_x + spell_x, *CurrentPlayer\character_y + spell_y, *Level)
    Protected stat2.w = GetTileStat2(*CurrentPlayer\character_x + spell_x, *CurrentPlayer\character_y + spell_y, *Level)
    
    ;Did we find one?
    If *Monster
      MonsterID = *Monster\number
      ; Bigmonster?
      If *Monster\mainmonster
        *Monster = *Monster\mainmonster
      EndIf
    EndIf
    
    ;we can detect mimics with monster lore
    If MonsterLore
      Select Foreground
        Case #FIELD_MIMIC
          MonsterID = GetMonsterIDByName("monsters/mimic/")
          MonsterLore = 2
        Case #FIELD_MIMIC_BLUE
          MonsterID = GetMonsterIDByName("monsters/mimic_blue/")
          MonsterLore = 2
        Case #FIELD_MIMIC_GREEN
          MonsterID = GetMonsterIDByName("monsters/mimic_green/")
          MonsterLore = 2
      EndSelect
      
      If MonsterLore = 2 ;detected a mimimc -> actually replace the tile with the real monster
        ClearTile(xPos, yPos, *Level, #True)
        Foreground = 0
        *Monster = SpawnMonster(xPos, yPos, *Level, MonsterID, #PB_Default, #MONSTERSTATUS_NORMAL, 0, 0, #True)
      EndIf

    EndIf
    
    If matrix(#HALF_MATRIX_SIZE+spell_x, #HALF_MATRIX_SIZE+spell_y) > 1 Or *CurrentPlayer\SkillsKnown[#SKILL_MONSTER_SPUEREN]
      
      ;Calculate ranged attack chance
      If MonsterLore
        ;Check ranged weapon
        ranged_basic(*CurrentPlayer, @ranged_combat.ranged_combat_struct, 1)
        Protected weaponready.w = ranged_weapon(*CurrentPlayer, @ranged_combat.ranged_combat_struct, 1)
        
        ;Check ammunition
        If weaponready > 0
           Protected ammoready.w = ranged_ammunition(*CurrentPlayer, @ranged_combat.ranged_combat_struct, weaponready)
        EndIf
        
        ; final adjustments
        ranged_final(*CurrentPlayer, @ranged_combat.ranged_combat_struct)
      EndIf

      Protected x.w = 75-17
      Protected yn.w = 5

      StartDrawing( SpriteOutput(BigSprite) )
      DrawingMode(#PB_2DDrawing_Transparent)
      DrawingFont(FontID(SmallFont))
      
      If MonsterID And ( Not MonsterHasTrait(MonsterID, #MONSTERABILITY_UNSICHTBAR) Or spell_active(#SPELL_VIEW_INVISIBLE) Or spell_active(#SPELL_GHOSTDANCE) Or *CurrentPlayer\SkillsKnown[#SKILL_MONSTER_SPUEREN])
            
        ;Describe monster resistance?
        x = 300-17
        If MonsterLore
          ;Magic resistance
          FrontColor(RGB(200,0,200))
          DrawText(x,yn,GetString("MESSAGE_0703"))
          DrawText(x+190,yn,Str(monster(MonsterID)\magicResistance) + "%")
          yn = yn + yplus
              
          ;Poison resistance
          FrontColor(RGB(0,255,0))
          DrawText(x,yn,GetString("MESSAGE_0787"))
          DrawText(x+190,yn,Str(monster(MonsterID)\poisonResistance) + "%")
          yn = yn + yplus
              
          ;Fire resistance
          FrontColor(RGB(255,0,0))
          DrawText(x,yn,GetString("MESSAGE_0788"))
          DrawText(x+190,yn,Str(monster(MonsterID)\fireResistance) + "%")
          yn = yn + yplus
              
          ;Ice resistance
          FrontColor(RGB(200,200,255))
          DrawText(x,yn,GetString("MESSAGE_0789"))
          DrawText(x+190,yn,Str(monster(MonsterID)\coldResistance) + "%")
          yn = yn + yplus
              
          ;Lightning resistance
          FrontColor(RGB(255,255,0))
          DrawText(x,yn,GetString("MESSAGE_0790"))
          DrawText(x+190,yn,Str(monster(MonsterID)\lightningResistance) + "%")
          yn = yn + yplus

          ;banish resistance
          FrontColor(RGB(255,255,255))
          DrawText(x,yn,GetString("MESSAGE_banish_resistance"))
          DrawText(x+190,yn,Str(monster(MonsterID)\banishResistance) + "%")
          yn = yn + yplus

          ;Describe chance to hit monster
          ;yn = yn + yplus / 2
          Protected HitChanceMelee.w, HitChanceRanged.w, DodgeChance.w
              
          ;White
          FrontColor(RGB(250,250,250))
              
          ;Calculate hit chances
          HitChanceMelee = PlayerGetMeleeAttack(*CurrentPlayer) - monster(MonsterID)\abwehr*10
          HitChanceRanged = ranged_combat\attack - monster(MonsterID)\abwehr*10
          DodgeChance = PlayerGetDodge(*CurrentPlayer) - monster(MonsterID)\angriff*10
          
          Protected tmptxt$ = GetString("MESSAGE_0615") + Str(HitChanceMelee) + "%"
          ;Melee
          DrawText(600 - TextWidth(tmptxt$), yn, tmptxt$)
          yn + yplus
              
          ;Ranged
          tmptxt$ = GetString("MESSAGE_1020") + Str(HitChanceRanged) + "%"
          DrawText(600 - TextWidth(tmptxt$), yn, tmptxt$)
          yn + yplus
              
          ;Prevent attack
          tmptxt$ = GetString("MESSAGE_0629") + Str(DodgeChance) + "%"
          DrawText(600 - TextWidth(tmptxt$), yn, tmptxt$)
          yn + yplus
              
        EndIf
      Else
        MonsterID = 0
      EndIf

      ; monster?
      If MonsterID            
        ;the monster itself
        x = 75-17
        yn = 50-17
            
        ;Draw monster description
        DrawText(x, yn, nachricht5("MESSAGE_0115", MonsterID), RGB(0,0,0))
        FrontColor(RGB(0,0,0))
            
        ;Monster Lore?
        If MonsterLore
          yn = yn + yplus

          DrawText(x, yn, nachricht6("MESSAGE_0116", GetMonsterTypeString(monster(MonsterID)\type)))
              
          ;Describe subtype if needed
          If monster(MonsterID)\subtype And (monster(MonsterID)\subtype <> monster(MonsterID)\type)
            yn = yn + yplus
            DrawText(x, yn, nachricht6("MESSAGE_0035", GetMonsterTypeString(monster(MonsterID)\subtype)))
          EndIf
              
          ;Show monster statistics
          yn = yn + yplus
          DrawText(x,yn, GetString("MESSAGE_0525") + ": " + Str(monster(MonsterID)\minlevel))
          yn = yn + yplus              
          DrawText(x,yn,nachricht6("PLAYER_STAT_4"," " + Str(*Monster\hp) + "/" + Str(monster(MonsterID)\life)))
          yn = yn + yplus
          DrawText(x,yn,  nachricht6("MESSAGE_0117"," "+Str(monster(MonsterID)\angriff) + "/" + Str(monster(MonsterID)\abwehr)))
          yn = yn + yplus
          DrawText(x,yn, nachricht6("MESSAGE_0088"," 1 - " + Str(monster(MonsterID)\staerke)))
          yn = yn + yplus
          DrawText(x,yn,  nachricht6("MESSAGE_0087"," " +Str(monster(MonsterID)\ruestung)))
              
          ;Describe each trait
          FrontColor(RGB(255,150,12))
          ForEach monster(MonsterID)\Traits()
            yn = yn + yplus
            DrawText(x,yn,explain(monster(MonsterID)\Traits() ) )
            ;PrintN("traitID:"+str(monster(MonsterID)\Traits()))
          Next

          yn = yn + yplus
          FrontColor(RGB(255,255,255))
          monster_statusinfo(x,yn,*Monster\status)
        Else
          yn = yn + yplus
          FrontColor(RGB(255,255,255))
          monster_statusinfo(x,yn,*Monster\status)
        EndIf ;monster lore
        ;poison + fear is visible without lore
        If *Monster\Poison
          yn = yn + yplus
          DrawText(x, yn, GetString("MESSAGE_0766"), RGB(0,255,0))
        EndIf
        If *Monster\Fear
          yn = yn + yplus
          DrawText(x, yn, GetString( spells(#SPELL_FEAR)\hash + "_name" ), RGB(255,0,0))
        EndIf
      EndIf

      yn = yn + yplus
      Protected itemY.w = yn ;+ 17
      Protected *Item.item_type = #Null

      If matrix(#HALF_MATRIX_SIZE+spell_x, #HALF_MATRIX_SIZE+spell_y) > 1

        ;Describe Item
        *Item = GetTileItem(*CurrentPlayer\character_x + spell_x, *CurrentPlayer\character_y + spell_y, *Level)
        If *Item
          If item(*Item\ItemID)\type = #ITEMTYPE_MUSHROOM And *CurrentPlayer\SkillsKnown[#SKILL_UNAUFMERKSAM] ;hide mushrooms if flaw selected
            *Item = #Null
          Else
            ;individual item knowledge
            Select item(*Item\ItemID)\type
              Case #ITEMTYPE_POTION,#ITEMTYPE_MUSHROOM,#ITEMTYPE_READING_BOOK
                If *CurrentPlayer\know_item[*Item\ItemID] = #True And
                   ((item(*Item\ItemID)\type <> #ITEMTYPE_READING_BOOK) Or
                    (Not *CurrentPlayer\SkillsKnown[#SKILL_ILLITERATE]))
                  *Item\Identified = #True ;known item type, so mark this instance as indentified
                EndIf
              Case #ITEMTYPE_SCROLL
                If *CurrentPlayer\SpellsKnown[*Item\Status] & #L_SCROLLNAME And
                   (Not *CurrentPlayer\SkillsKnown[#SKILL_ILLITERATE])
                  *Item\Identified = #True ;known scroll type, so mark this instance as indentified
                EndIf
            EndSelect

            DrawText(x, yn, GetItemName(*Item), RGB(0,0,0))
            yn = yn + 52
          EndIf
        EndIf
        
        If Foreground = #FIELD_HIDDEN_TREASURE Or ( fields(Foreground)\IsTrap And stat2 > -1)
          Foreground = 0
        EndIf
        If Background = #FIELD_HIDDEN_TREASURE Or ( fields(Background)\IsTrap And stat2 > -1)
          Background = 0
        EndIf
        ;Describe the tile itself
        If Foreground = 0
          DrawText(x,yn, GetString(fields(Background)\hash + "_name" ), RGB(0,0,0))
        Else
          DrawText(x,yn, GetString(fields(Foreground)\hash + "_name" ) + " (" + GetString(fields(Background)\hash + "_name" ) + ")", RGB(0,0,0))
        EndIf
        CompilerIf #DEBUG_SWITCH_DEVELOPER_MODE
          DrawText(x+300,yn, ",stat1: "+Str(stat1)+"  ,stat2: "+Str(stat2), RGB(255,128,128),RGB(0,0,0))
          DrawText(x+300,yn+25, ",triggers: "+Str(ListSize(*Level\Trigger())), RGB(255,128,128),RGB(0,0,0))
          ForEach *Level\Trigger()
            If (*Level\Trigger()\x = *CurrentPlayer\character_x + spell_x) And
               (*Level\Trigger()\y = *CurrentPlayer\character_y + spell_y)
              DrawText(x+290,yn+25,"@", RGB(255,128,128),RGB(0,0,0))
            EndIf
            If (*Level\Trigger()\target_x = *CurrentPlayer\character_x + spell_x) And
               (*Level\Trigger()\target_y = *CurrentPlayer\character_y + spell_y)
              DrawText(x+290,yn+25,"#", RGB(255,128,128),RGB(0,0,0))
            EndIf
          Next
        CompilerEndIf
        If (Foreground = #FIELD_NEXUS Or Foreground = #FIELD_SANKTUM)
          Protected Temp$ = Str(stat1 & 15)
          DrawText(x,yn+15, GetString("MESSAGE_0548") + Temp$, RGB(0,0,0))
        EndIf 
          
      EndIf

      StopDrawing()

      Repeat
        If Not ReadInput() : Continue : EndIf
        
        ;keyboard close screen
        If LabyKeyPressed(#PB_Key_Return) Or LabyKeyPressed(#PB_Key_Space) Or LabyKeyPressed(#PB_Key_L) Or LabyKeyPressed(#PB_Key_Escape)
          raus = 1
        EndIf
        
        If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
          MouseInput\RightButton_wait_release = 1
          raus = 1
        EndIf
        
        If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
          MouseInput\LeftButton_wait_release = 1
          raus = 1
        EndIf
        
        If something_changed
          ClearScreen(0)
          draw_plain_frame()
          
          ;Background
          ClipSprite(bigSprite, 1, 1, 606, 446)
          DisplayTransparentSprite(bigSprite, 17, 17)
          
          ;Describe monster resistance?
          x = 300
          yn = 40
          If MonsterLore
            ;Magic resistance
            If MouseInput\x > x And MouseInput\x < x+200 And MouseInput\y > yn And MouseInput\y < yn+15
              MyBox(17,427,640-2*17,480-427-17,RGB(0,0,0))
              MyDrawText(30,430,GetString("MESSAGE_0914"),RGB(200,0,200),580)
            EndIf
            yn = yn + yplus
              
            ;Poison resistance
            If MouseInput\x > x And MouseInput\x < x+200 And MouseInput\y > yn And MouseInput\y < yn+15
              MyBox(17,427,640-2*17,480-427-17,RGB(0,0,0))
              MyDrawText(30,430,GetString("MESSAGE_0791"),RGB(0,255,0),580)
            EndIf
            yn = yn + yplus
              
            ;Fire resistance
            If MouseInput\x > x And MouseInput\x < x+200 And MouseInput\y > yn And MouseInput\y < yn+15
              MyBox(17,427,640-2*17,480-427-17,RGB(0,0,0))
              MyDrawText(30,430,GetString("MESSAGE_0792"),RGB(255,0,0),580)
            EndIf
            yn = yn + yplus
              
            ;Ice resistance
            If MouseInput\x > x And MouseInput\x < x+200 And MouseInput\y > yn And MouseInput\y < yn+15
              MyBox(17,427,640-2*17,480-427-17,RGB(0,0,0))
              MyDrawText(30,430,GetString("MESSAGE_0793"),RGB(200,200,255),580)
            EndIf
            yn = yn + yplus
              
            ;Lightning resistance
            If MouseInput\x > x And MouseInput\x < x+200 And MouseInput\y > yn And MouseInput\y < yn+15
              MyBox(17,427,640-2*17,480-427-17,RGB(0,0,0))
              MyDrawText(30,430,GetString("MESSAGE_0794"),RGB(255,255,0),580)
            EndIf
            yn = yn + yplus
            ;Describe chance to hit monster
            yn = yn + yplus / 2
              
            ;White
            MyFrontColor(RGB(255,255,255))
              
            ;Melee
            If MouseInput\x > x And MouseInput\x < x+200 And MouseInput\y > yn And MouseInput\y < yn+15
              MyBox(17,427,640-2*17,480-427-17,RGB(0,0,0))
              MyDrawText(30, 430, GetString("MESSAGE_0894"),RGB(255,255,255),580)
            EndIf
            yn + yplus
              
            ;Ranged
            If MouseInput\x > x And MouseInput\x < x+200 And MouseInput\y > yn And MouseInput\y < yn+15
              MyBox(17,427,640-2*17,480-427-17,RGB(0,0,0))
              MyDrawText(30, 430, GetString("MESSAGE_1021"),RGB(255,255,255),580)
            EndIf
            yn + yplus
              
            ;Prevent attack
            If MouseInput\x > x And MouseInput\x < x+200 And MouseInput\y > yn And MouseInput\y < yn+15
              MyBox(17,427,640-2*17,480-427-17,RGB(0,0,0))
              MyDrawText(30, 430, GetString("MESSAGE_0912"),RGB(255,255,255),580)
            EndIf
            yn + yplus
              
          EndIf
          
          x = 75
          yn = 50
          ; monster?
          If MonsterID            
            ;the monster itself
            DrawMonster(2,2,x-40,yn-12, *Monster) 
          EndIf
          
          If matrix(#HALF_MATRIX_SIZE+spell_x, #HALF_MATRIX_SIZE+spell_y) > 1
            yn = itemY
            ;Describe Item
            If *Item
              yn = yn + yplus
              draw_item(*Item\ItemID, 2, 2, x-40,yn-12)
              yn = yn + 32
            EndIf
          
            yn + 20
          
            DrawTile(Background, Foreground, 2, 2, x-40,yn-12)

          EndIf
          
        EndIf

        end_screen()
        
      Until raus = 1
    Else
      AddMessage(*CurrentPlayer, GetString("MESSAGE_0233"), #COLOR_GREY)
    EndIf
    
  EndIf

  FreeSprite(bigSprite)  

EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 355
; FirstLine = 352
; Folding = -
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
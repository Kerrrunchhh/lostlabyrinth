Macro textBox()
  MyBox(17,430,606,33,RGB(20,20,20))
EndMacro

; ---------------------------------------------------------------------------------------

Procedure count_skills(*Player.character_data)

   Protected i.w, actcount.w = 0
   For i = 1 To #NR_OF_SKILLS
     If *Player\SkillsKnown[i] And skills(i)\nummer 
       actcount + 1
     EndIf
   Next
   ProcedureReturn actcount
   
EndProcedure

; ---------------------------------------------------------------------------------------

Procedure draw_skill_list(*Player.character_data, x,y,maxlines,firstline = 1)

   Static my_old.w,ml_old.w,oldfirstline.w
   Protected actline.w = 0, i.w
   Protected num_skills.w = count_skills(*Player)
   Protected r.a,g.a,b.a
   ;If maxlines = 0
   ;   firstline = 1
   ;EndIf

   ; allow dragging with mouse
   If num_skills > maxlines
     If MouseInput\LeftButton And MouseInput\x > x And MouseInput\x < x +100
       If ml_old = 0
         ml_old = 1
         my_old = MouseInput\y
       Else
         firstline = oldfirstline + (my_old - MouseInput\y) / 15
         If firstline < 1 
           firstline = 1
         EndIf
         If firstline > num_skills - maxlines + 1
           firstline = num_skills - maxlines + 1
         EndIf
       EndIf
     Else
       ml_old = 0
       oldfirstline = firstline
     EndIf
   EndIf
   
   For i = 1 To #NR_OF_SKILLS
     If *Player\SkillsKnown[i] And skills(i)\nummer
       actline+1
       If actline > maxlines + firstline - 1
         Break
       EndIf
       If firstline > actline
         Continue
       Else
         Select ( skills(i)\gruppe )
           Case 1 : 
             r = 255
             g = 1
             b = 1
           Case 2 : 
             r = 255
             g = 128
             b = 1
           Case 3 : 
             r = 255
             g = 1
             b = 255
           Case 4 : 
             r = 1
             g = 1
             b = 255
           Case 5 : 
             r = 1
             g = 255
             b = 1
           Case 6 : 
             r = 1
             g = 255
             b = 255
           Case 7 : 
             r = 130
             g = 115
             b = 32
           Case 8 : 
             r = 150
             g = 150
             b = 150
           Case 9 : 
             r = 97
             g = 56
             b = 36
         EndSelect
         MyDrawText(x,y,GetString(skills(i)\hash + "_name" ),RGB(r,g,b))
         ; mouseover tooltip
         If MouseInput\x > x And MouseInput\x < x +100 And MouseInput\y > y And MouseInput\y < y + 14
           textBox()
           MyDrawText(20,430, GetString(skills(i)\hash + "_text")+ " (" + Str(skills(i)\kosten) + " CP)", RGB(r, g, b), 600)
         EndIf
         y = y + 15
       EndIf
     EndIf
   Next
   ProcedureReturn firstline
   
 EndProcedure
 
; ----------------------------------------------------------------
Macro cInfoRow(name,value,descr1,descr2)
  ;draw and handle an info row
  Vsize = MyTextHeight(name,cWidth)
  MyDrawText(x,y,name,#PB_Default,cWidth)
  MyDrawText(x+cWidth,y+Vsize-15,value)
  If MouseInput\x > x And MouseInput\x < x+200 And MouseInput\y > y And MouseInput\y < y+Vsize
    textBox()
    MyDrawText(30,430,GetString(descr1),#PB_Default,590)
    If descr2 <> ""
      MyDrawText(30,445,GetString(descr2),#PB_Default,590)
    EndIf
  EndIf
  y = y + Vsize
EndMacro

Macro cInfoRowD(name,value,descr1)
  ;draw and handle an info row
  Vsize = MyTextHeight(name,cWidth)
  MyDrawText(x,y,name,#PB_Default,cWidth)
  MyDrawText(x+cWidth,y+Vsize-15,value)
  If MouseInput\x > x And MouseInput\x < x+200 And MouseInput\y > y And MouseInput\y < y+Vsize
    textBox()
    MyDrawText(30,430,descr1,#PB_Default,590)
  EndIf
  y = y + Vsize
EndMacro
; ---------------------------------------------------------------------------------------

Procedure character_info(called.w = 0)

   Shared released, cinfo_menu
   Protected x.w, y.w
   Protected raus.w = 0
   Protected first_line.w = 1
   Protected title.s = GetString("MESSAGE_0092") + *CurrentPlayer\name ;+ " Cr." + Str(*CurrentPlayer\creature_typ)
   Protected *OldCurrentPlayer.character_data
   Protected *SaveCurrentPlayer.character_data = *CurrentPlayer
   Protected Vsize.w, cWidth.w = 190
   Protected temp$, temp2$
   
   ;nachricht7("Game\NextStaffPiece: "+Str(Game\NextStaffPiece),#COLOR_WHITE)
   
   Repeat
    If Not ReadInput() : Continue : EndIf

      ClearScreen(0)
      draw_plain_frame()

      ; pressed again ot exit
      If LabyKeyPressed(#PB_Key_D)
         raus = 1
       EndIf
              
      If DoButton(#BUTTON_SMALL_ABORT,#POS_EXIT_X,#POS_EXIT_Y,#PB_Key_Escape)
        raus = 1
      EndIf
      
      If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
         MouseInput\RightButton_wait_release = 1
         raus = 1
      EndIf 
      
      If DoButton(#BUTTON_RIGHT,584,350,#PB_Key_Right) Or MouseInput\z > 0
        cinfo_menu + 1
        If cinfo_menu > 3
          cinfo_menu = 3
        EndIf
      EndIf 
      
      If DoButton(#BUTTON_LEFT,550,350,#PB_Key_Left) Or MouseInput\z < 0
        cinfo_menu - 1
        If cinfo_menu < 1
          cinfo_menu = 1
        EndIf
      EndIf 
      
      ;If Game\NrOfPlayers > 1
      ;   ; #PB_Key_PageDown
      ;   If LabyKeyPressed(#PB_Key_PageDown)
      ;     ;TODO: not implemented: set *CurrentPlayer to next non-creature player
      ;      title = GetString("MESSAGE_0092") + *CurrentPlayer\name
      ;   EndIf
         
      ;   ; #PB_Key_PageUp
      ;   If LabyKeyPressed(#PB_Key_PageUp)
      ;     ;TODO: not implemented: set *CurrentPlayer to next non-creature player
      ;      title = GetString("MESSAGE_0092") + *CurrentPlayer\name
      ;   EndIf
      ;EndIf
       
      If DoButton(#BUTTON_INVENTORY,584,390,#PB_Key_I)
         ;*CurrentPlayer = save_player
         If called = 1
            ProcedureReturn 0
         Else
            DoInventoryScreen(#True)
         EndIf
      EndIf
      
         
      If something_changed = 1

         x = 55
         y = 65
         MyFrontColor(RGB(255,255,255))  ; Weiss
         MyDrawText(320, 25, title, #PB_Default, 0, #ALIGN_CENTER)
         
         If *CurrentPlayer <> *OldCurrentPlayer ;re-calculate ranged combat data
            ;Check ranged weapon
            ranged_basic(*CurrentPlayer, @ranged_combat.ranged_combat_struct, 1)
            Protected weaponready.w = ranged_weapon(*CurrentPlayer, @ranged_combat.ranged_combat_struct, 1)
            
            ;Check ammunition
            If weaponready > 0
               Protected ammoready.w = ranged_ammunition(*CurrentPlayer, @ranged_combat.ranged_combat_struct, weaponready)
            EndIf
            
            ; final adjustments
            ranged_final(*CurrentPlayer, @ranged_combat.ranged_combat_struct)
      
            *OldCurrentPlayer = *CurrentPlayer
         EndIf

         If cinfo_menu = 1
           cWidth = 190
           
            ;Life
            MyFrontColor(RGB(247,36,61))
            temp$ = Str(*CurrentPlayer\Lifepoints) + " (" + Str(PlayerGetMaxLife(*CurrentPlayer)) + ")"
            temp2$ = GetString("MESSAGE_0919") + Str(*CurrentPlayer\LifeLimit)
            cInfoRowD(GetString("PLAYER_STAT_4"),temp$,temp2$)
            
            ;Mana
            MyFrontColor(RGB(130,125,250))
            temp$ = Str(*CurrentPlayer\Mana) + " (" + Str(PlayerGetMaxMana(*CurrentPlayer)) + ")"
            temp2$ = GetString("MESSAGE_0920") + Str(*CurrentPlayer\ManaLimit)
            cInfoRowD(GetString("PLAYER_STAT_8"),temp$,temp2$)

            ;Attack
            MyFrontColor(RGB(255,255,255))
            cInfoRow(GetString("PLAYER_STAT_1"),Str(*CurrentPlayer\Attack) + " (" + Str(PlayerGetAttack(*CurrentPlayer)) + ")","MESSAGE_0921","")
            
            ;Dexterity
            MyFrontColor(RGB(239,131,44)) ;orange
            temp$ = Str(*CurrentPlayer\Dexterity) + " (" + Str(PlayerGetDexterity(*CurrentPlayer)) + ")"
            temp2$ = GetString("MESSAGE_0922") + " " + GetString("MESSAGE_0923") + Str(*CurrentPlayer\DexterityLimit)
            cInfoRowD(GetString("PLAYER_STAT_2"),temp$,temp2$)
            
            ;Strength
            MyFrontColor(RGB(255,1,1)) ;red
            temp$ = Str(*CurrentPlayer\Strength) + " (" + Str(PlayerGetStrength(*CurrentPlayer)) + ")"
            temp2$ = GetString("MESSAGE_0924") + " " + GetString("MESSAGE_0925") + Str(*CurrentPlayer\StrengthLimit)
            cInfoRowD(GetString("PLAYER_STAT_3"),temp$,temp2$)

            ;Max Speed
            MyFrontColor(RGB(239,131,44)) ;orange
            temp$ = Str(*CurrentPlayer\MaxSpeed) + " (" + Str(PlayerGetMaxSpeed(*CurrentPlayer)) + ")"
            cInfoRowD(GetString("PLAYER_STAT_5"),temp$,GetString("MESSAGE_0926") + Str(*CurrentPlayer\SpeedLimit))

            ;Perception
            MyFrontColor(RGB(50,50,255)) ; blue
            temp$ = Str(*CurrentPlayer\Perception) + " (" + Str(PlayerGetPerception(*CurrentPlayer)) + ")"
            cInfoRowD(GetString("PLAYER_STAT_6"),temp$,GetString("MESSAGE_0927") + Str(*CurrentPlayer\PerceptionLimit))

            ;Luck
            MyFrontColor(RGB(1,255,1)) ;green
            temp$ = Str(*CurrentPlayer\Luck_score) + " (" + Str(PlayerGetLuck(*CurrentPlayer)) + ")"
            cInfoRowD(GetString("PLAYER_STAT_7"),temp$,GetString("MESSAGE_0928") + Str(*CurrentPlayer\LuckLimit))

            ;Spell Power
            MyFrontColor(RGB(200,0,200)) ;purple
            temp$ = Str(*CurrentPlayer\Power_score) + " (" + Str(PlayerGetSpellPower(*CurrentPlayer, 0)) + ")"
            cInfoRowD(GetString("MESSAGE_0091"),temp$,GetString("MESSAGE_0929") + Str(*CurrentPlayer\PowerLimit))

            ;Spell Circle
            cInfoRow(GetString("PLAYER_STAT_10"),Str(*CurrentPlayer\Circle),"MESSAGE_0930","")

            ; Hunger
            MyFrontColor(RGB(150,150,100)) ;taupe
            cInfoRow(GetString("MESSAGE_0090"),Str(*CurrentPlayer\Hunger),"MESSAGE_0931","")

            ; Thirst
            MyFrontColor(RGB(50,50,255))  ; Blue
            cInfoRow(GetString("MESSAGE_0089"),Str(*CurrentPlayer\Durst),"MESSAGE_0932","")
            
            ; Damage
            MyFrontColor(RGB(255,1,1))
            Protected unarmed$ = ""
            If Not PlayerHasItemType(*CurrentPlayer, #ITEMTYPE_WEAPON)
               unarmed$ = GetString("MESSAGE_0636")
            EndIf
            temp$ = Str(PlayerGetMinDamage(*CurrentPlayer)) + "-" + Str(PlayerGetMaxDamage(*CurrentPlayer)) + unarmed$
            cInfoRow(GetString("MESSAGE_0088"),temp$,"MESSAGE_0933","")
            
            ; No ranged weapon
            Protected rangedles$ = ""
            If weaponready = 0
               rangedles$ = GetString("MESSAGE_0636")
            EndIf
            ; Ranged Damage
            MyFrontColor(RGB(239,131,44)) ;orange
            temp$ = Str(ranged_combat\min_damage) + "-" + Str(ranged_combat\max_damage) + rangedles$
            cInfoRow(GetString("MESSAGE_1023"),temp$,"MESSAGE_1024","MESSAGE_1025")

            ;Update armor stats
            PlayerGetArmor(*CurrentPlayer)
            temp$ = Str(*CurrentPlayer\armor_min) + "-" + Str(*CurrentPlayer\armor_max)
            MyFrontColor(RGB(1,255,1)) ;green
            cInfoRow(GetString("MESSAGE_0087"),temp$,"MESSAGE_0934","")

            MyFrontColor(RGB(255,255,255)) ;white
            cInfoRow(GetString("MESSAGE_0086"),"-" + Str(*CurrentPlayer\armor_encumberance*5) + "%","MESSAGE_0935","")

            MyFrontColor(RGB(255,255,1)) ;yellow
            cInfoRow(GetString("MESSAGE_0085"),Str(GetPlayerGold(*CurrentPlayer)),"MESSAGE_0937","")

            MyFrontColor(RGB(255,255,255))
            Protected Staff.i = count_bits(Game\StaffPiecesFound)
            temp$ = Str(Staff) + " ( + " + Str(100 * Staff) + " " + GetString("MESSAGE_0093") + " )"
            cInfoRow(GetString("MESSAGE_0239"),temp$,"MESSAGE_0938","")
            
            ; point score
            If file_integrity
              temp$ = GetString("MESSAGE_0093")
            Else
              temp$ = "("+GetString("MESSAGE_0093")+")"
              MyFrontColor(RGB(128,128,128))
            EndIf
            cInfoRow(temp$,Str(PlayerGetHighScore(*CurrentPlayer)),"MESSAGE_0940","MESSAGE_0941")
            
            first_line = draw_skill_list(*CurrentPlayer,350,65,20,first_line)
            
          ElseIf cinfo_menu = 2
            cWidth = 220

            MyFrontColor(RGB(255,255,255))
            ; Attack
            MyFrontColor(RGB(255,1,1)) ;red
            cInfoRow(GetString("MESSAGE_0615"),Str(PlayerGetMeleeAttack(*CurrentPlayer)) + "%","MESSAGE_0894","MESSAGE_0895")
            ; Ranged Attack
            MyFrontColor(RGB(239,131,44)) ;orange
            cInfoRow(GetString("MESSAGE_1020"),Str(ranged_combat\attack) + "%","MESSAGE_1021","MESSAGE_1022")
            ; Critical
            MyFrontColor(RGB(255,1,1)) ;red
            cInfoRow(GetString("MESSAGE_0612"),Str(PlayerGetCriticalChance(*CurrentPlayer)) + "%","MESSAGE_0896","MESSAGE_0897")
            ; Critical (Ranged)
            MyFrontColor(RGB(239,131,44)) ;orange
            cInfoRow(GetString("MESSAGE_1026"),Str(ranged_combat\critical) + "%","MESSAGE_1027","MESSAGE_1028")
            ; sneak
            MyFrontColor(RGB(255,255,255))
            cInfoRow(GetString("MESSAGE_0574")+":",Str(PlayerGetSneakSkill(*CurrentPlayer)) + "%","MESSAGE_0898","MESSAGE_0899")
            ; find secret doors
            MyFrontColor(RGB(50,50,255))  ; Blue
            cInfoRow(GetString("MESSAGE_0915"),Str(PlayerGetFindDoorSkill(*CurrentPlayer,#False))+" ("+Str(PlayerGetFindDoorSkill(*CurrentPlayer)) + "%)","MESSAGE_0916","MESSAGE_0909")
            ; find hidden treasure
            MyFrontColor(RGB(255,255,1)) ;yellow
            cInfoRow(GetString("MESSAGE_0917"),Str(PlayerGetFindTreasureSkill(*CurrentPlayer,#False))+" ("+Str(PlayerGetFindTreasureSkill(*CurrentPlayer)) + "%)","MESSAGE_0918","MESSAGE_0909")
            ; find traps
            MyFrontColor(RGB(255,255,255))
            cInfoRow(GetString("MESSAGE_0614"),Str(PlayerGetFindTrapSkill(*CurrentPlayer,#False))+" ("+Str(PlayerGetFindTrapSkill(*CurrentPlayer)) + "%)","MESSAGE_0908","MESSAGE_0909")
            ;Dodge traps
            cInfoRow(GetString("MESSAGE_0613"),Str(PlayerGetTrapDodgeChance(*CurrentPlayer)) + "%","MESSAGE_0910","MESSAGE_0911")
            ;Dodge chance
            cInfoRow(GetString("MESSAGE_0629"),Str(PlayerGetDodge(*CurrentPlayer)) + "%","MESSAGE_0912","MESSAGE_0913")
            ;Dodge chance (melee)
            MyFrontColor(RGB(255,1,1)) ;red
            cInfoRow(GetString("MESSAGE_0629") + " (" + GetString("MESSAGE_MELEE_COMBAT") + ")",Str(PlayerGetDodge(*CurrentPlayer, #True)) + "%","MESSAGE_0912","MESSAGE_0913")
            
            ; Magieresistenz
            MyFrontColor(RGB(200,0,200)) ;purple
            cInfoRow(GetString("MESSAGE_0703"),Str(PlayerGetMagicResistance(*CurrentPlayer)) + "%","MESSAGE_0914","")
            
            ; Giftresistenz
            MyFrontColor(RGB(0,255,0)) ;green
            cInfoRow(GetString("MESSAGE_0787"),Str(poison_resistance(*CurrentPlayer)) + "%","MESSAGE_0791","")
            
            ; Feuerresistenz
            MyFrontColor(RGB(255,0,0)) ;red
            cInfoRow(GetString("MESSAGE_0788"),Str(fire_resistance(*CurrentPlayer)) + "%","MESSAGE_0792","")
            
            ; Eisresistenz
            MyFrontColor(RGB(100,100,255)) ;pale blue
            cInfoRow(GetString("MESSAGE_0789"),Str(cold_resistance(*CurrentPlayer)) + "%","MESSAGE_0793","")
            
            ; Blitzresistenz
            MyFrontColor(RGB(255,255,0)) ;yellow
            cInfoRow(GetString("MESSAGE_0790"),Str(lightning_resistance(*CurrentPlayer)) + "%","MESSAGE_0794","")
            
            x = 400
            y = 80
            
            ;Goblin Lore
            DisplayTransparentSprite(monster(GetMonsterIDByName("monsters/goblin/"))\sprite, x-36, y-10)     
            MyFrontColor(RGB(255,255,255))
            MyDrawText(x,y,GetString("MESSAGE_0618") + ":")
            MyDrawText(x+170,y,Str(*CurrentPlayer\goblinlehre))
            If MouseInput\x > x-36 And MouseInput\x < x+170 And MouseInput\y > y And MouseInput\y < y+15
               MyDrawText(30,430,GetString("MESSAGE_0888"))
               MyDrawText(30,445,GetString("MESSAGE_0889"))
            EndIf
            y = y + 32
            
            ;Spider Lore
            DisplayTransparentSprite(monster(GetMonsterIDByName("monsters/giantbirdspider/"))\sprite, x-36, y-10)      
            MyFrontColor(RGB(255,255,255))
            MyDrawText(x,y,GetString("MESSAGE_0619") + ":")
            MyDrawText(x+170,y,Str(*CurrentPlayer\spinnenlehre))
            If MouseInput\x > x-36 And MouseInput\x < x+170 And MouseInput\y > y And MouseInput\y < y+15
               MyDrawText(30,430,GetString("MESSAGE_0888"))
               MyDrawText(30,445,GetString("MESSAGE_0889"))
            EndIf
            y = y + 32
            
            ;Undead Lore
            DisplayTransparentSprite(monster(GetMonsterIDByName("monsters/ghoul/"))\sprite, x-36, y-10)      
            MyFrontColor(RGB(255,255,255))
            MyDrawText(x,y,GetString("MESSAGE_0620") + ":")
            MyDrawText(x+170,y,Str(*CurrentPlayer\untotenlehre))
            If MouseInput\x > x-36 And MouseInput\x < x+170 And MouseInput\y > y And MouseInput\y < y+15
               MyDrawText(30,430,GetString("MESSAGE_0888"))
               MyDrawText(30,445,GetString("MESSAGE_0889"))
            EndIf
            y = y + 32
            
            ;Animal Lore
            DisplayTransparentSprite(monster(GetMonsterIDByName("monsters/fox/"))\sprite, x-36, y-10)    
            MyFrontColor(RGB(255,255,255))
            MyDrawText(x,y,GetString("MESSAGE_0621") + ":")
            MyDrawText(x+170,y,Str(*CurrentPlayer\tierkunde))
            If MouseInput\x > x-36 And MouseInput\x < x+170 And MouseInput\y > y And MouseInput\y < y+15
               MyDrawText(30,430,GetString("MESSAGE_0888"))
               MyDrawText(30,445,GetString("MESSAGE_0889"))
            EndIf
            y = y + 32
            
            ;Plant Lore
            DisplayTransparentSprite(monster(GetMonsterIDByName("monsters/grapplevines/"))\sprite, x-36, y-10)      
            MyFrontColor(RGB(255,255,255))
            MyDrawText(x,y,GetString("MESSAGE_0628") + ":")
            MyDrawText(x+170,y,Str(*CurrentPlayer\pflanzenlehre))
            If MouseInput\x > x-36 And MouseInput\x < x+170 And MouseInput\y > y And MouseInput\y < y+15
               MyDrawText(30,430,GetString("MESSAGE_0888"))
               MyDrawText(30,445,GetString("MESSAGE_0889"))
            EndIf
            y = y + 32
            
            ;Demon Lore
            DisplayTransparentSprite(monster(GetMonsterIDByName("monsters/wingeddemon/"))\sprite, x-36, y-10)      
            MyFrontColor(RGB(255,255,255))
            MyDrawText(x,y,GetString("MESSAGE_1057") + ":")
            MyDrawText(x+170,y,Str(*CurrentPlayer\demonlore))
            If MouseInput\x > x-36 And MouseInput\x < x+170 And MouseInput\y > y And MouseInput\y < y+15
               MyDrawText(30,430,GetString("MESSAGE_0888"))
               MyDrawText(30,445,GetString("MESSAGE_0889"))
            EndIf
            y = y + 32
            
            ;Trap Lore
            ClipSprite(#SPRITE_TILESET_LABYRINTH, 1*32, 3*32, 32, 32)
            DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, x-36, y-10)        
            MyFrontColor(RGB(255,255,255))
            MyDrawText(x,y,GetString("MESSAGE_0622") + ":")
            MyDrawText(x+170,y,Str(*CurrentPlayer\fallenlehre))
            If MouseInput\x > x-36 And MouseInput\x < x+170 And MouseInput\y > y And MouseInput\y < y+15
               MyDrawText(30,430,GetString("MESSAGE_0890"))
               MyDrawText(30,445,GetString("MESSAGE_0891"))
            EndIf
            y = y + 32
            
            ;Poison Lore
            ClipSprite(#SPRITE_TILESET_ITEMS, 14*32, 5*32, 32, 32)
            DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, x-36, y-10)     
            MyFrontColor(RGB(255,255,255))
            MyDrawText(x,y,GetString("MESSAGE_0623") + ":")
            MyDrawText(x+170,y,Str(*CurrentPlayer\giftlehre))
            If MouseInput\x > x-36 And MouseInput\x < x+170 And MouseInput\y > y And MouseInput\y < y+15
               MyDrawText(30,430,GetString("MESSAGE_0892"))
               MyDrawText(30,445,GetString("MESSAGE_0893"))
            EndIf
            
          Else
            
            cWidth = 250
            ;Number of rounds
            MyFrontColor(RGB(255,255,255))
            cInfoRow(GetString("MESSAGE_0436"),Str(*CurrentPlayer\Statistics\Turns),"MESSAGE_0939","")
            
            ;Monsters killed
            MyFrontColor(RGB(255,0,0))
            cInfoRow(GetString("MESSAGE_0084"),Str(*CurrentPlayer\Statistics\MonstersKilled),"MESSAGE_0936","")
            
            ;Traps disarmed
            MyFrontColor(RGB(255,255,255))
            cInfoRow(GetString("MESSAGE_1003"),Str(*CurrentPlayer\Statistics\TrapsDisarmed),"MESSAGE_1004","")
            
            ;Secret doors found
            MyFrontColor(RGB(50,50,255))
            cInfoRow(GetString("MESSAGE_1005"),Str(*CurrentPlayer\Statistics\SecretDoorsFound),"MESSAGE_1006","")
            
            ;Rooms explored
            MyFrontColor(RGB(255,255,255))
            cInfoRow(GetString("MESSAGE_1007"),Str(*CurrentPlayer\Statistics\RoomsExplored),"MESSAGE_1008","")
            
            ;Wishes used
            MyFrontColor(RGB(128,255,128))
            cInfoRow(GetString("MESSAGE_1009"),Str(*CurrentPlayer\Statistics\WishesUsed),"MESSAGE_1010","")
            
            ;Steps taken
            MyFrontColor(RGB(239,131,44))
            cInfoRow(GetString("MESSAGE_1011"),Str(*CurrentPlayer\Statistics\TotalSteps),"MESSAGE_1012","")
            
            ;Items drunk
            MyFrontColor(RGB(50,50,255))
            cInfoRow(GetString("MESSAGE_1013"),Str(*CurrentPlayer\Statistics\ItemsDrunk),"MESSAGE_1014","")
                     
            ;Items eaten
            MyFrontColor(RGB(150,150,100))
            cInfoRow(GetString("MESSAGE_1015"),Str(*CurrentPlayer\Statistics\ItemsEaten),"MESSAGE_1016","")
            
            ;Deepest level reached
            MyFrontColor(RGB(255,255,255))
            cInfoRow(GetString("MESSAGE_0525"),Str(*CurrentPlayer\Statistics\LevelsExplored),"MESSAGE_1017","")
            
            ;Sanctums used
            MyFrontColor(RGB(255,255,128))
            cInfoRow(GetString("MESSAGE_1018"),Str(*CurrentPlayer\Statistics\SanctumsUsed),"MESSAGE_1019","")
            
            ;Spells Cast
            MyFrontColor(RGB(255,0,255))
            cInfoRow(GetString("MESSAGE_1042"),Str(*CurrentPlayer\Statistics\SpellsCast),"MESSAGE_1043","")
            
            ;Doors opened
            MyFrontColor(RGB(50,50,255))
            cInfoRow(GetString("MESSAGE_1106"),Str(*CurrentPlayer\Statistics\DoorsOpened),"MESSAGE_1107","")
          EndIf
               
         ; Maennchen anzeigen damit man weiss wer dran ist
         DrawPlayer(*CurrentPlayer, 16, 16)
         ;DrawPlayer(*CurrentPlayer, 310, 395)


         end_screen()
      EndIf ; something_changed

   Until raus = 1
   
   *CurrentPlayer = *SaveCurrentPlayer

EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 102
; FirstLine = 71
; Folding = --
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
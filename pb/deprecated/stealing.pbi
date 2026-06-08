Procedure stealing()

   Shared spell_x, spell_y,aktion
   
   If spieler(akt_spieler)\InLevel\PickPocket[akt_spieler] > 0
     If select_field()
        If CheckLineOfSight(spieler(akt_spieler)\character_x, spieler(akt_spieler)\character_y, spell_x, spell_y)
         Protected *Monster.monster_type = GetTileMonster(spieler(akt_spieler)\character_x+spell_x,spieler(akt_spieler)\character_y+spell_y,spieler(akt_spieler)\InLevel )
         Protected mon_no.w = *Monster\number
         
         ;Only steal from humanoid creatures
          If Not MonsterHasTrait(mon_no,#ME_NO_PICKPOCKET) And MonsterHasType(mon_no, #TP_HUMAN)
            If backpackspace() > #MAX_RUCKSACK
               message("MESSAGE_0428",#COLOR_BLAU)
            Else
               If *Monster\status = #MONSTERSTATUS_ALERT
                  message("MESSAGE_0522", #COLOR_BLAU)
               Else
                  aktion = #True
                  spieler(akt_spieler)\InLevel\PickPocket[akt_spieler] - 1
                  
                  ;Calculate chance to steal
                  Protected stehl.w = (PlayerGetDexterity() * 8) + (PlayerGetLuck() * 6)
                  
                  ;Sleeping monsters gives +30%
                  If *Monster\status = #MONSTERSTATUS_SCHLAEFT
                    stehl = stehl + 30
                  EndIf
                  
                  ;Equipment bonus to steal
                  stehl + spieler(akt_spieler)\diebstahlgegenstand
                  
                  ;Max 90% total
                  If stehl > 90
                    stehl = 90
                  EndIf
                  
                  ;Did we succeed?
                  If get_chance(#CHANCE_PERCENT) < stehl
                    If MonsterHasTrait(mon_no, #ME_HAT_MAG_SCHATZ) And get_chance(#CHANCE_TREASURE) < 80
                      obje = GenerateMagicTreasure()
                    Else
                      obje = GenerateMundaneTreasure()
                    EndIf
                    AddBackpackItem(SpawnItem(obje))
                             
                    okay.w = 0
                    If item(obje)\type = #ITEMTYPE_POTION ;And Not item(obje)\Identified
                       message("MESSAGE_0199",#COLOR_BLAU)
                       okay = 1
                    EndIf
                             
                    If obje = #OBJGRAFIK_SCHRIFTROLLE  ; Scroll
                       message("MESSAGE_0443",#COLOR_BLAU)
                       okay = 1
                    EndIf
           
                    If okay = 0
                       nachricht2("MESSAGE_0044",obje)
                    EndIf
                  Else
                    message("MESSAGE_0261",#COLOR_BLAU)
                    *Monster\status = #MONSTERSTATUS_ALERT
                  EndIf
               EndIf ; alert?
            EndIf ;backpack full
            Else
               message("MESSAGE_0197",#COLOR_BLAU) ;monster can not be robbed
            EndIf
         Else
            message("MESSAGE_0196",#COLOR_BLAU) ;blocked
         EndIf
    EndIf  
  Else
     message("MESSAGE_0045",#COLOR_BLAU) ;player lacks feat
  EndIf
       
EndProcedure
; ExecutableFormat=
; EOF
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
; IDE Options = PureBasic 4.60 (Windows - x64)
; CursorPosition = 38
; FirstLine = 14
; Folding = -
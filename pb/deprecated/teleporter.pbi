
Procedure teleporter_icon(nr.w)
  Protected *OtherLevel.World
  
  ;Portal to the Next Level
  If nr = #FIELD_EXIT
    
     ;Get pointer to next level
     *OtherLevel = *LabyrinthLevels(  PlayerGetInLevel(akt_spieler)\DungeonLevel + 1 )
     
    Select *OtherLevel\SpecialLevel       ;this is the next level
      Case #SPECIALLEVEL_WUESTE
        nr = #FIELD_TELEPORTER_DESERT
      Case #SPECIALLEVEL_ZENTAUERWALD
        nr = #FIELD_TELEPORTER_FOREST
      Case #SPECIALLEVEL_ARCHIPEL
        nr = #FIELD_TELEPORTER_ARCHIPELAGOAGO
      Case #SPECIALLEVEL_SUMPF
        nr = #FIELD_TELEPORTER_SWAMP
    EndSelect
    
    
    Select PlayerGetInLevel(akt_spieler)\SpecialLevel
      Case #SPECIALLEVEL_WUESTE
         nr = #FIELD_TELEPORTER_LABYRINTH
      Case #SPECIALLEVEL_ZENTAUERWALD
         nr = #FIELD_TELEPORTER_LABYRINTH
      Case #SPECIALLEVEL_ARCHIPEL
         nr = #FIELD_TELEPORTER_LABYRINTH
      Case #SPECIALLEVEL_SUMPF
         nr = #FIELD_TELEPORTER_LABYRINTH        
    EndSelect
    
  ;It is a entrance teleporter
  ElseIf nr = #FIELD_ENTRY
    
    ;First level?
    If PlayerGetInLevel(akt_spieler)\DungeonLevel = 1
      ProcedureReturn nr
    EndIf

    ;Get pointer to previous level
    *OtherLevel = *LabyrinthLevels( PlayerGetInLevel(akt_spieler)\DungeonLevel - 1 )
    
    Select *OtherLevel\SpecialLevel     ;Previous level
      Case #SPECIALLEVEL_WUESTE
         nr = #FIELD_TELEPORTER_DESERT
      Case #SPECIALLEVEL_ZENTAUERWALD
         nr = #FIELD_TELEPORTER_FOREST
      Case #SPECIALLEVEL_ARCHIPEL
         nr = #FIELD_TELEPORTER_ARCHIPELAGOAGO
      Case #SPECIALLEVEL_SUMPF
         nr = #FIELD_TELEPORTER_SWAMP
    EndSelect
  
    Select PlayerGetInLevel(akt_spieler)\SpecialLevel
      Case #SPECIALLEVEL_WUESTE
         nr = #FIELD_TELEPORTER_LABYRINTH
      Case #SPECIALLEVEL_ZENTAUERWALD
         nr = #FIELD_TELEPORTER_LABYRINTH
      Case #SPECIALLEVEL_ARCHIPEL
         nr = #FIELD_TELEPORTER_LABYRINTH
      Case #SPECIALLEVEL_SUMPF
         nr = #FIELD_TELEPORTER_LABYRINTH
    EndSelect
 EndIf
  
  ProcedureReturn nr
  
EndProcedure

; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger

; IDE Options = PureBasic 4.60 Beta 1 (Windows - x64)
; CursorPosition = 2
; Folding = -
; EnableXP
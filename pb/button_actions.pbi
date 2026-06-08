Procedure zwischenbild()
  
  Shared zw_bild
  If PlayerHasEnchantment(*CurrentPlayer, #SPELL_ETHERALNESS)
    Select zw_bild
      Case 2,3,4,9,11,14
        zw_bild = 0
    EndSelect
  EndIf  
  
  If zw_bild <> 0
    Select zw_bild
      Case 1
        ; Help
        hilfe(#True)
        
      Case 2
        ; Inventory
        DoInventoryScreen()
        
      Case 3
        ; Spellmenu
        CastSpell()
        
      Case 4
        ;Skill screen
        DoSkillSelectionScreen()
        
      Case 5
        ; Options
        DoOptionsScreen(#False)
        
      Case 6
        character_info()
        
      Case 7
        ExamineTile()
        
      Case 8
        ActivateSkill( #SKILL_SCHLEICHEN )  
      
      Case 9
        FireRangedWeapon( *CurrentPlayer, #True )
        
      Case 10
        ShowSpellCompendium()
        
      Case 11
        If *CurrentPlayer\SkillsKnown[#SKILL_MYSTISCHE_ATTACKE]
          MysticAttack(*CurrentPlayer)
        EndIf
        
      Case 12
        ; Automap
        If PlayerGetVision(*CurrentPlayer) < 45
          message("MESSAGE_0946",#COLOR_WHITE)
        Else
          DisplayAutomap(*CurrentPlayer\MapMode)
        EndIf
        
      Case 13
        ; Old messages
        show_old_messages()
        
      Case 14
        FireRangedWeapon( *CurrentPlayer, #False )
    EndSelect
    
    zw_bild = 0
    If GameState = #GAMESTATE_PLAYING
      laby_screen()
    EndIf
  EndIf 
  
EndProcedure
; IDE Options = PureBasic 5.10 (Windows - x64)
; CursorPosition = 12
; FirstLine = 5
; Folding = -
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
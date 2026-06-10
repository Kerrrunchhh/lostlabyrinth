
; --------------------------------------------------------------------------------------------
;Initialize curses
Curse(#CURSE_BLINDHEIT)\hash = "CURSE_Curse_of_Blindness"
Curse(#CURSE_BLINDHEIT)\Icon = 9; sight range = 1

Curse(#CURSE_NAMENLOS)\hash = "CURSE_Nameless_Curse"
Curse(#CURSE_NAMENLOS)\Icon = 10; no experience gain

Curse(#CURSE_DER_TIAMAT)\hash = "CURSE_Curse_of_Tiamat"
Curse(#CURSE_DER_TIAMAT)\Icon = 11; one damage every turn

Curse(#CURSE_DER_HEKATE)\hash = "CURSE_Curse_of_Hekate"
Curse(#CURSE_DER_HEKATE)\Icon = 12; power = 1

Curse(#CURSE_DES_ARES)\hash = "CURSE_Curse_of_Ares"
Curse(#CURSE_DES_ARES)\Icon = 13; attack = 1

Curse(#CURSE_PARALYSE)\hash = "CURSE_Paralysis"
Curse(#CURSE_PARALYSE)\Icon = 14; speed = 1

Curse(#CURSE_DER_ARTEMIS)\hash = "CURSE_Curse_of_Artemis"
Curse(#CURSE_DER_ARTEMIS)\Icon = 15; dexterity = 1

Curse(#CURSE_DES_ACHILLES)\hash = "CURSE_Curse_of_Achilles"
Curse(#CURSE_DES_ACHILLES)\Icon = 16; double damage from monsters

Curse(#CURSE_DES_HEPHAISTOS)\hash = "CURSE_Curse_of_Hephaistos"
Curse(#CURSE_DES_HEPHAISTOS)\Icon = 17; armor does not work

Curse(#CURSE_DES_HADES)\hash = "CURSE_Curse_of_Hades"
Curse(#CURSE_DES_HADES)\Icon = 18; all skeletons will rise

Curse(#CURSE_DES_SETH)\hash = "CURSE_Curse_of_Seth"
Curse(#CURSE_DES_SETH)\Icon = 19; mana nexus disabled

Curse(#CURSE_DES_APOPHIS)\hash = "CURSE_Curse_of_Apophis"
Curse(#CURSE_DES_APOPHIS)\Icon = 20; poison lasts forever

Curse(#CURSE_DES_DAGDA)\hash = "CURSE_Curse_of_Dagda"
Curse(#CURSE_DES_DAGDA)\Icon = 21; hunger is doubled

Curse(#CURSE_DER_NAIADEN)\hash = "CURSE_Curse_of_Naiaden"
Curse(#CURSE_DER_NAIADEN)\Icon = 22; dehydration is doubled

Curse(#CURSE_DES_OSIRIS)\hash = "CURSE_Curse_of_Osiris"
Curse(#CURSE_DES_OSIRIS)\Icon = 23; Sanctum does not work

Curse(#CURSE_DES_LEPRECHAUN)\hash = "CURSE_Curse_of_the_Leprechaun"
Curse(#CURSE_DES_LEPRECHAUN)\Icon = 24; cannot find gold

Curse(#CURSE_DES_MARDUK)\hash = "CURSE_Curse_of_Marduk"
Curse(#CURSE_DES_MARDUK)\Icon = 25; twice as many ambushes

Curse(#CURSE_DER_ASTARTE)\hash = "CURSE_Curse_of_Astarte"
Curse(#CURSE_DER_ASTARTE)\Icon = 26; all chests are empty

Curse(#CURSE_DES_POSEIDON)\hash = "CURSE_Curse_of_Poseidon"
Curse(#CURSE_DES_POSEIDON)\Icon = 27; double damage from drowning 

Curse(#CURSE_DER_TANIS)\hash = "CURSE_Curse_of_Tanis"
Curse(#CURSE_DER_TANIS)\Icon = 28; half spell duration

Curse(#CURSE_DER_ATHENE)\hash = "CURSE_Curse_of_Athene"
Curse(#CURSE_DER_ATHENE)\Icon = 29; monsters get better melee hit chance 

Curse(#CURSE_DER_MORRIGU)\hash = "CURSE_Curse_of_Morrigu"
Curse(#CURSE_DER_MORRIGU)\Icon = 30; monsters get better ranged hit chance

Curse(#CURSE_CHICKEN)\hash = "CURSE_Curse_of_the_Chicken"
Curse(#CURSE_CHICKEN)\Icon = 31; turned into chickes = all stats = 1

Curse(#CURSE_MAGNETO)\hash = "CURSE_Curse_of_Magneto"
Curse(#CURSE_MAGNETO)\Icon = 32; double weight encumbrance

Curse(#CURSE_GAIA)\hash = "CURSE_Curse_of_Gaia"
Curse(#CURSE_GAIA)\Icon = 33; equipment breaks twice as often

Curse(#CURSE_NOSFERATU)\hash = "CURSE_Curse_of_Nosferatu"
Curse(#CURSE_NOSFERATU)\Icon = 34; npc will run from you

Curse(#CURSE_FORTUNA)\hash = "CURSE_Curse_of_Fortuna"
Curse(#CURSE_FORTUNA)\Icon = 35; -10 to Luck

Curse(#CURSE_VEXX)\hash = "CURSE_Curse_of_Vexx"
Curse(#CURSE_VEXX)\Icon = 36; Cannot regain mana

Curse(#CURSE_WEAKNESS)\hash = "CURSE_Weakness"
Curse(#CURSE_WEAKNESS)\Icon = 37; Max strength is 1

Curse(#CURSE_MANABURN)\hash = "CURSE_Mana_Burn"
Curse(#CURSE_MANABURN)\Icon = 41; mana burns away and damages

Curse(#CURSE_HEX)\hash = "CURSE_Curse_of_Hex"
Curse(#CURSE_HEX)\Icon = 54; Cannot regain health
; --------------------------------------------------------------------------------------------
; Procedure for curses
Procedure namenlos()

   Protected raus.b, x.w,y.w

   Repeat
     If Not ReadInput() : Continue : EndIf

      ; #PB_Key_Return
      If LabyKeyPressed(#PB_Key_Return)
         raus = 1
      EndIf
      
      If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
         MouseInput\LeftButton_wait_release = 1
         raus = 1
      EndIf
         
      If MouseInput\RightButton And MouseInput\RightButton_wait_release = 0
         MouseInput\RightButton_wait_release = 1
         raus = 1
      EndIf
      
      If something_changed
         ClearScreen(0)
         laby_rahmen()
         DrawPlayerStatus()
         show_buttons()

         ClipSprite(#SPRITE_TILESET_FSI1, 1, 1, 335, 335)
         DisplayTransparentSprite(#SPRITE_TILESET_FSI1, 16, 16)
         ClipSprite(#SPRITE_CLEANER, 0, 0, 335, 335)
         DisplayTransparentSprite(#SPRITE_CLEANER, 16, 16)

         x = 110
         y = 130
         MyDrawText(x,y,GetString("MESSAGE_0122"),RGB(255,0,0)) 
         y = y + 20
         MyDrawText(x,y,GetString("CURSE_Nameless_Curse_text"),RGB(255,0,0)) 
               
         end_screen()
      EndIf ; something_changed
   Until raus > 0

EndProcedure


; --------------------------------------------------------------------------------------------
;Checks if the specified player has CurseID. The duration is returned if it is found
Procedure PlayerHasCurse(*Player.character_data, CurseID.w)

  ;PrintN("PlayerHasCurse Player pointer:"+str(*Player))

  ForEach *Player\CurseList()
    If *Player\CurseList()\CurseID = CurseID
      ProcedureReturn *Player\CurseList()\Duration
    EndIf
  Next
  
  ProcedureReturn #False
  
EndProcedure



; --------------------------------------------------------------------------------------------
;Removes the specified curse and returns #True if it succeeded. Removes all curses if #PB_Any is specified
Procedure PlayerRemoveCurse(*Player.character_data, CurseID.w = #PB_Any )
  
  ;Remove all curses?
  If CurseID = #PB_Any
    ClearList(*Player\CurseList() )
    ProcedureReturn #True
  EndIf
  
  ;Find and remove the specified curse
  ForEach *Player\CurseList()
    If *Player\CurseList()\CurseID = CurseID
      DeleteElement(*Player\CurseList())
      ProcedureReturn #True
    EndIf
  Next
  
  ProcedureReturn #False
  
EndProcedure

; --------------------------------------------------------------------------------------------
;Reduces the duration of the 1st curse  Removes the curse if duration < 1
Procedure PlayerReduceCurse(*Player.character_data, Reduction.w )
  
  If SelectElement(*Player\CurseList() , 0)
     *Player\CurseList()\Duration - Reduction
     If *Player\CurseList()\Duration < 1
        DeleteElement(*Player\CurseList())
     EndIf
     ProcedureReturn #True
  Else
     ProcedureReturn #False
  EndIf
  
EndProcedure


; --------------------------------------------------------------------------------------------
;Adds a curse to the player with the specified duration. If player already has the curse, the duration is added instead
Procedure PlayerAddCurse(*Player.character_data, CurseID.w, Duration.w)
  
  ;Random curse?
  If CurseID = #PB_Any
    CurseID = myRand(#RNG_MONSTER_DAMAGE,#NR_OF_DEBUFFS-2) + 1
  EndIf
  
  ;Sound effect
  If CurseID = #CURSE_CHICKEN
    LabyPlaySound(#SOUND_CHICKEN)
  Else
    LabyPlaySound(#SOUND_DARKNESS)
  EndIf
  
  ;Duration is doubled for players that are Cursed
  If *Player\SkillsKnown[#SKILL_VERFLUCHT]
    Duration * 2
  EndIf
  
  ;Halve duration for favoured of the gods (minimum 1)
  If *Player\SkillsKnown[#SKILL_FAVOURED_OF_THE_GODS]
    Duration / 2
    If Duration < 1
      Duration = 1
    EndIf
  EndIf
  
  ;Check if player already has curse
  ForEach *Player\CurseList()
    If *Player\CurseList()\CurseID = CurseID
      *Player\CurseList()\Duration + Duration
      ProcedureReturn
    EndIf
  Next
  
  ;Add new curse
  AddElement(*Player\CurseList())
  *Player\CurseList()\CurseID = CurseID
  *Player\CurseList()\Duration = Duration
  
EndProcedure
  
; IDE Options = PureBasic 5.22 LTS (Linux - x64)
; CursorPosition = 94
; FirstLine = 52
; Folding = -
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
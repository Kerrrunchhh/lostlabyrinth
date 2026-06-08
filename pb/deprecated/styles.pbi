   Protected xxx.w = 375
   Protected yyy.w = 390
   MyDrawText(xxx,yyy-20,skills(#CE_KAMPFTECHNIKEN,akt_spieler)\name[language],RGB(255,255,22)) 
   MyDrawText(xxx+40,yyy+8,message_text(709+spieler(akt_spieler)\style,language),RGB(255,255,22)) 
   
   Protected style_diff.w = 0
   Protected wait_release4.b
   ;wait release
   If (KeyboardPushed(#PB_Key_F) Or MouseInput\LeftButton) = 0
     wait_release4 = 1
   EndIf
   ;key control
   If KeyboardPushed(#PB_Key_F)  And wait_release4 = 1
     wait_release4 = 0
     style_diff = 1
   EndIf
   
   ;Left Button
   If DoButton(#BUTTON_LEFT, xxx, yyy)
      style_diff = -1
   EndIf
   
   ;Right Button
   If DoButton(#BUTTON_RIGHT, xxx + 200, yyy)
      style_diff = 1
   EndIf
      
   spieler(akt_spieler)\style = spieler(akt_spieler)\style + style_diff
   
   If style_diff < 0
     If spieler(akt_spieler)\style < 0
       spieler(akt_spieler)\style = #MAX_FIGHTSTYLES-1
     EndIf
     If spieler(akt_spieler)\style = #FIGHTSTYLE_RECKLESS_ATTACK And Not ich_trage(#KLASSE_AXE)
       spieler(akt_spieler)\style = spieler(akt_spieler)\style - 1 
     EndIf 
     If spieler(akt_spieler)\style = #FIGHTSTYLE_SWEEPING_ATTACK And Not ich_trage(#KLASSE_POLEAXE)
       spieler(akt_spieler)\style = spieler(akt_spieler)\style - 1
     EndIf
     If spieler(akt_spieler)\style = #FIGHTSTYLE_HIDDEN_BLADE And Not ich_trage(#KLASSE_DAGGER)
       spieler(akt_spieler)\style = spieler(akt_spieler)\style - 1
     EndIf
     If spieler(akt_spieler)\style = #FIGHTSTYLE_SWIFTBLADE And Not ich_trage(#KLASSE_SHORTBLADE)
       spieler(akt_spieler)\style = spieler(akt_spieler)\style - 1
     EndIf
     If spieler(akt_spieler)\style = #FIGHTSTYLE_STAFF_DEFENSE And Not ich_trage(#KLASSE_STAFF)
       spieler(akt_spieler)\style = spieler(akt_spieler)\style - 1
     EndIf
     If spieler(akt_spieler)\style = #FIGHTSTYLE_WHIRLING_BLADE And Not ich_trage(#KLASSE_SWORD)
       spieler(akt_spieler)\style = spieler(akt_spieler)\style - 1
     EndIf
     If spieler(akt_spieler)\style = #FIGHTSTYLE_IMPALE_SPEAR And Not ich_trage(#KLASSE_SPEAR)
       spieler(akt_spieler)\style = spieler(akt_spieler)\style - 1
     EndIf
     If spieler(akt_spieler)\style = #FIGHTSTYLE_SUNDER_HAMMER And Not ich_trage(#KLASSE_HAMMER)
       spieler(akt_spieler)\style = spieler(akt_spieler)\style - 1
     EndIf
   ElseIf style_diff > 0
     If spieler(akt_spieler)\style = #FIGHTSTYLE_SUNDER_HAMMER And Not ich_trage(#KLASSE_HAMMER)
       spieler(akt_spieler)\style = spieler(akt_spieler)\style + 1 
     EndIf 
     If spieler(akt_spieler)\style = #FIGHTSTYLE_IMPALE_SPEAR And Not ich_trage(#KLASSE_SPEAR)
       spieler(akt_spieler)\style = spieler(akt_spieler)\style + 1 
     EndIf 
     If spieler(akt_spieler)\style = #FIGHTSTYLE_WHIRLING_BLADE And Not ich_trage(#KLASSE_SWORD)
       spieler(akt_spieler)\style = spieler(akt_spieler)\style + 1 
     EndIf 
     If spieler(akt_spieler)\style = #FIGHTSTYLE_STAFF_DEFENSE And Not ich_trage(#KLASSE_STAFF)
       spieler(akt_spieler)\style = spieler(akt_spieler)\style + 1 
     EndIf 
     If spieler(akt_spieler)\style = #FIGHTSTYLE_SWIFTBLADE And Not ich_trage(#KLASSE_SHORTBLADE)
       spieler(akt_spieler)\style = spieler(akt_spieler)\style + 1 
     EndIf 
     If spieler(akt_spieler)\style = #FIGHTSTYLE_HIDDEN_BLADE And Not ich_trage(#KLASSE_DAGGER) 
       spieler(akt_spieler)\style = spieler(akt_spieler)\style + 1 
     EndIf 
     If spieler(akt_spieler)\style = #FIGHTSTYLE_SWEEPING_ATTACK And Not ich_trage(#KLASSE_POLEAXE)
       spieler(akt_spieler)\style = spieler(akt_spieler)\style + 1 
     EndIf 
     If spieler(akt_spieler)\style = #FIGHTSTYLE_RECKLESS_ATTACK And Not ich_trage(#KLASSE_AXE)
       spieler(akt_spieler)\style = spieler(akt_spieler)\style + 1 
     EndIf 
     If spieler(akt_spieler)\style >= #MAX_FIGHTSTYLES
       spieler(akt_spieler)\style = 0 
     EndIf
   EndIf
   
; IDE Options = PureBasic 4.60 Beta 1 (Windows - x64)
; CursorPosition = 40
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
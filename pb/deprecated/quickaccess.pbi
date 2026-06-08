Procedure ftasten()

  Shared aktion, do_it, do_it2, feld
  Protected ftaste.w = 0
  Protected i.w

   If spieler(akt_spieler)\charge > 0
      ProcedureReturn
   EndIf

   
   For i = 1 To 10
      If used_keys(i+33)\pressed And used_keys(i+33)\wait_release = 0
         used_keys(i+33)\wait_release = 1
         ftaste = i
      EndIf
   Next

   If ftaste > 0 And spieler(akt_spieler)\Inventory[ftaste+40]
      aktion = 1
      feld = ftaste+40
      If Not spieler(akt_spieler)\Inventory[feld]\Equipped
         do_it = 1
         itemtest()
         do_it = 0
      Else
         do_it2 = 1
         itemtest()
         do_it2 = 0
      EndIf
      laby_screen()
      LabyDelay(delay_animation/2)
      aktion = #True
   EndIf

EndProcedure


Procedure show_schnellinventory()

   Shared feld, do_it, do_it2, aktion
 

   Protected menuposx.w = 23
   Protected menuposy.w = 431
   Protected i.b
   Protected mouse_over.b

   For i = 1 To 10
      mouse_over = draw_item_inventory(menuposx,menuposy,i+40,0,1)
      If mouse_over
         ClipSprite(#SPRITE_CLEANER, 0, 0, 224, 45)
         DisplaySprite(#SPRITE_CLEANER, 400, 300)
         DescribeItem(spieler(akt_spieler)\Inventory[i+40],400,300)
         If MouseInput\LeftButton = 1 And Not aktion  And spieler(akt_spieler)\charge < 1
            aktion = 1
            feld = i+40
            If spieler(akt_spieler)\Inventory[feld]
               If Not spieler(akt_spieler)\Inventory[feld]\Equipped
                  do_it = 1
                  itemtest()
                  do_it = 0
               Else
                  do_it2 = 1
                  itemtest()
                  do_it2 = 0
               EndIf
               
               laby_screen()
               LabyDelay(delay_animation/2)
               aktion = #True
               Break
            EndIf
         EndIf
      EndIf
   Next
   
 EndProcedure
 
; IDE Options = PureBasic 4.60 Beta 1 (Windows - x64)
; CursorPosition = 78
; Folding = -
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
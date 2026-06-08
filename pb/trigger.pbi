;
; ------------------------------------------------------------
;
;   trigger.pbi
;   This file contains code for handling all triggers of the
;   game
;
; ------------------------------------------------------------
;

; add a new trigger at the end of triggerlist of given level
Procedure AddTrigger(*Level.World, x.w, y.w, target_x.w, target_y.w, signal.w, action.w, one_time.b)
  Protected *Trigger.trigger_struct

  *Trigger = AddElement(*Level\Trigger())
  *Trigger\x = x
  *Trigger\y = y
  *Trigger\target_x = target_x
  *Trigger\target_y = target_y
  *Trigger\signal = signal
  *Trigger\action = action
  *Trigger\one_time = one_time

EndProcedure

; ------------------------------------------------------------------------------------------
Procedure move_trigger(SourceX.w, SourceY.w, *Level.World, TargetX.w, TargetY.w)
  With *Level\Trigger()
    ForEach *Level\Trigger()
      If \x = SourceX And \y = SourceY
        \x = TargetX
        \y = TargetY
      EndIf
    Next
  EndWith
EndProcedure

; take action depending on which signal is given
Procedure ResolveTrigger(*Level.World, signal.w, x.w, y.w)
  LOG_VERBOSE("Resolve trigger? x:" + Str(x) + "/y:" + Str(y) + "/signal:" + Str(signal))

  ;Loop through every trigger on this level
  ForEach(*Level\Trigger())
    If *Level\Trigger()\x = x And *Level\Trigger()\y = y And *Level\Trigger()\signal = signal
      Select(*Level\Trigger()\action)
          
        Case #TRIGGER_ACTION_PLACE_EXIT:
          LabyPlaySound(#SOUND_HARP)
          SetTile( *Level\Trigger()\target_x, *Level\Trigger()\target_y, *Level, *Level\FloorType, #FIELD_OPEN_DOOR )
          LOG_VERBOSE("yes! place exit: target_x:" + Str(*Level\Trigger()\target_x) + "/target_y:" + Str(*Level\Trigger()\target_y))
          los_matrix(-1,-1) ;clear los matrix
          
        Case #TRIGGER_ACTION_TELEPORT_HERE:
          ;TODO: not implemented?
          
        Case #TRIGGER_ACTION_PLACE_STAFF_PIECE To #TRIGGER_ACTION_PLACE_STAFF_PIECE_9
          LabyPlaySound(#SOUND_HARP)
          SetTile( *Level\Trigger()\target_x, *Level\Trigger()\target_y, *Level, 0, #FIELD_STAFFPIECE, *Level\Trigger()\action - #TRIGGER_ACTION_PLACE_STAFF_PIECE )

      EndSelect
      
      ;remove trigger?
      If *Level\Trigger()\one_time
        DeleteElement(*Level\Trigger())
      EndIf
      
    EndIf
  Next
  
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 57
; FirstLine = 15
; Folding = -
; EnableXP
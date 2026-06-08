OpenConsole()

For i = 1 to 5
  If i = 4
    PrintN("break")
    Break
  EndIf
  PrintN(Str(i))  ; 1 .. 2 .. 3
Next
PrintN(Str(i))  ; 4

For i = 1 to 5
  If i = 4
    PrintN("continue")
    Continue
  EndIf
  PrintN(Str(i))  ; 1 .. 2 .. 3
Next

; Multilevel break
For i = 1 to 5
  For j = 1 to 5
    If j = 4
      PrintN("break 2")
      Break 2
    EndIf
    PrintN(Str(i) + "," + Str(j)) ; 1,1 .. 1,2 .. 1,3
  Next
Next
PrintN(Str(i) + "," + Str(j)) ; 1,4

; Select should not count as a loop level
For i = 1 to 5
  Select i
  Case 3
    PrintN("break")
    Break
  EndSelect
  PrintN(Str(i))  ; 1 .. 2
Next
PrintN(Str(i))  ; 3


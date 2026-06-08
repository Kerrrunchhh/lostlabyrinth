Structure Monster
  x.l
  y.l
  name.s
  level.l
EndStructure

OpenConsole()

Global NewList monsters.Monster()

SortStructuredList(monsters(), 0, OffsetOf(Monster\level), #PB_Sort_Long)

PrintN(Str(GetListSize(monsters()))) ; 0
PrintN(Str(ListIndex(monsters()))) ; -1

For i.l = 1 To 1000
    AddElement(monsters())
    monsters()\name = "goblin"
    monsters()\level = i
Next i

SortStructuredList(monsters(), 0, OffsetOf(Monster\level), #PB_Sort_Long)

PrintN(Str(GetListSize(monsters()))) ; 1000
PrintN(Str(ListIndex(monsters()))) ; 999
PrintN(Str(monsters()\level)) ; 1000

ok = 1
FirstElement(monsters())
For i = 1 To 1000
  If monsters()\level <> i
    ok = 0
    Break
  EndIf
  NextElement(monsters())
Next i

If ok = 1
  PrintN("list ok")
Else
  PrintN("list bad")
  ForEach monsters()
    PrintN(Str(monsters()\level))
  Next
EndIf

LastElement(monsters())
For i = 1000 to 1 Step -1
  If monsters()\level <> i
    ok = 0
    Break
  EndIf
  PreviousElement(monsters())
Next i

If ok = 1
  PrintN("list rev ok")
Else
  PrintN("list rev bad")
  LastElement(monsters())
  For i = 1000 to 1 Step -1
    PrintN(Str(monsters()\level))
    PreviousElement(monsters())
  Next i
EndIf

LastElement(monsters())

SortStructuredList(monsters(), 1, OffsetOf(Monster\level), #PB_Sort_Long)

PrintN(Str(GetListSize(monsters()))) ; 1000
PrintN(Str(ListIndex(monsters()))) ; 0
PrintN(Str(monsters()\level)) ; 1000

ok = 1
FirstElement(monsters())
For i = 1000 to 1 Step -1
  If monsters()\level <> i
    ok = 0
    Break
  EndIf
  NextElement(monsters())
Next i

If ok = 1
  PrintN("list ok")
Else
  PrintN("list bad")
  ForEach monsters()
    PrintN(Str(monsters()\level))
  Next
EndIf

LastElement(monsters())
For i = 1 To 1000
  If monsters()\level <> i
    ok = 0
    Break
  EndIf
  PreviousElement(monsters())
Next i

If ok = 1
  PrintN("list rev ok")
Else
  PrintN("list rev bad")
  LastElement(monsters())
  For i = 1000 to 1 Step -1
    PrintN(Str(monsters()\level))
    PreviousElement(monsters())
  Next i
EndIf


; Check that sort is stable
SortStructuredList(monsters(), 0, OffsetOf(Monster\name), #PB_Sort_String)

PrintN(Str(GetListSize(monsters()))) ; 1000
PrintN(Str(ListIndex(monsters()))) ; 0
PrintN(Str(monsters()\level)) ; 1000

ok = 1
FirstElement(monsters())
For i = 1000 to 1 Step -1
  If monsters()\level <> i
    ok = 0
    Break
  EndIf
  NextElement(monsters())
Next i

If ok = 1
  PrintN("list ok")
Else
  PrintN("list bad")
  ForEach monsters()
    PrintN(Str(monsters()\level))
  Next
EndIf

LastElement(monsters())
For i = 1 To 1000
  If monsters()\level <> i
    ok = 0
    Break
  EndIf
  PreviousElement(monsters())
Next i

If ok = 1
  PrintN("list rev ok")
Else
  PrintN("list rev bad")
  LastElement(monsters())
  For i = 1000 to 1 Step -1
    PrintN(Str(monsters()\level))
    PreviousElement(monsters())
  Next i
EndIf

SelectElement(monsters(), 5)
monsters()\name = "Goblin"

; The uppercase-Goblin element should move to first place
SortStructuredList(monsters(), 0, OffsetOf(Monster\name), #PB_Sort_String)

PrintN(Str(GetListSize(monsters()))) ; 1000
PrintN(Str(ListIndex(monsters()))) ; 0
PrintN(Str(monsters()\level)) ; 995
PrintN(monsters()\name)  ; Goblin

ok = 1
FirstElement(monsters())
NextElement(monsters())
For i = 1000 to 996 Step -1
  If monsters()\level <> i
    ok = 0
    Break
  EndIf
  NextElement(monsters())
Next i
For i = 994 to 1 Step -1
  If monsters()\level <> i
    ok = 0
    Break
  EndIf
  NextElement(monsters())
Next i

If ok = 1
  PrintN("list ok")
Else
  PrintN("list bad")
  ForEach monsters()
    PrintN(Str(monsters()\level))
  Next
EndIf

LastElement(monsters())
For i = 1 To 994
  If monsters()\level <> i
    ok = 0
    Break
  EndIf
  PreviousElement(monsters())
Next i
For i = 996 To 1000
  If monsters()\level <> i
    ok = 0
    Break
  EndIf
  PreviousElement(monsters())
Next i
PreviousElement(monsters())
If monsters()\level <> 995
  ok = 0
EndIf

If ok = 1
  PrintN("list rev ok")
Else
  PrintN("list rev bad")
  LastElement(monsters())
  For i = 1000 to 1 Step -1
    PrintN(Str(monsters()\level))
    PreviousElement(monsters())
  Next i
EndIf

FirstElement(monsters())

; The uppercase-Goblin element should now not move at all
SortStructuredList(monsters(), 3, OffsetOf(Monster\name), #PB_Sort_String)

PrintN(Str(GetListSize(monsters()))) ; 1000
PrintN(Str(ListIndex(monsters()))) ; 0
PrintN(Str(monsters()\level)) ; 995
PrintN(monsters()\name)  ; Goblin

ok = 1
FirstElement(monsters())
NextElement(monsters())
For i = 1000 to 996 Step -1
  If monsters()\level <> i
    ok = 0
    Break
  EndIf
  NextElement(monsters())
Next i
For i = 994 to 1 Step -1
  If monsters()\level <> i
    ok = 0
    Break
  EndIf
  NextElement(monsters())
Next i

If ok = 1
  PrintN("list ok")
Else
  PrintN("list bad")
  ForEach monsters()
    PrintN(Str(monsters()\level))
  Next
EndIf

LastElement(monsters())
For i = 1 To 994
  If monsters()\level <> i
    ok = 0
    Break
  EndIf
  PreviousElement(monsters())
Next i
For i = 996 To 1000
  If monsters()\level <> i
    ok = 0
    Break
  EndIf
  PreviousElement(monsters())
Next i
PreviousElement(monsters())
If monsters()\level <> 995
  ok = 0
EndIf

If ok = 1
  PrintN("list rev ok")
Else
  PrintN("list rev bad")
  LastElement(monsters())
  For i = 1000 to 1 Step -1
    PrintN(Str(monsters()\level))
    PreviousElement(monsters())
  Next i
EndIf


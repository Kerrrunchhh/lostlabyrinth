Global NewList glob1.s()
Global NewList glob2()

OpenConsole()

Declare ListAddInt(listparm(), x)

Procedure ListAddStr(s$, listparm.s())
  AddElement(listparm())
  listparm() = s$
  PrintN(listparm())
EndProcedure

Procedure ListAddInt(listparm(), x)
  AddElement(listparm())
  listparm() = x
  PrintN(Str(listparm()))
EndProcedure

Procedure PrintStrList(listparm.s())
  ResetList(listparm())
  While NextElement(listparm())
    PrintN(listparm())
  Wend
EndProcedure

ListAddStr("foo", glob1())
ListAddStr("bar", glob1())
ListAddInt(glob2(), 4)
ListAddStr("gnu", glob1())
ListAddInt(glob2(), 11)
ListAddInt(glob2(), 17)

PrintStrList(glob1())

ResetList(glob2())
While NextElement(glob2())
  PrintN(Str(glob2()))
Wend

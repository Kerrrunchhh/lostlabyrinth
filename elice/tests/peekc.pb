OpenConsole()

Procedure ScanString(t.s)
  a=0
  Repeat
    b.c = PeekC(@t+a)
    PrintN(Chr(b.c))
    a+1
  Until b = 0
EndProcedure

ScanString("test data")

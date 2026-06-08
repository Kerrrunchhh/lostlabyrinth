OpenConsole()

Structure united
  a.l
  b.l
  StructureUnion
    x.l
    y.l
  EndStructureUnion
EndStructure

u.united
u\a = 0
u\b = 1
u\x = 2
u\y = 3  ; should overwrite u\x

PrintN(Str(u\a))  ; expect 0
PrintN(Str(u\b))  ; expect 1
PrintN(Str(u\x))  ; expect 3
PrintN(Str(u\y))  ; expect 3

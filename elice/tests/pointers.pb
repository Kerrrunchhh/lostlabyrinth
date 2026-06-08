Structure Wrap
  a.l
EndStructure

p1.Wrap
p2.Wrap

OpenConsole()

*p.Wrap = @p1
*p\a = 1
*p.Wrap = @p2
*p\a = 2

PrintN(Str(p1\a))  ; 1
PrintN(Str(p2\a))  ; 2

Structure Multi1
  a.l
  b.l
  c.l
EndStructure

Structure Multi2
  a.l
  b.l
  c.l
EndStructure

; Can't check the value of sizeof because that is compiler-dependent
If Sizeof(Multi1) = Sizeof(Multi2)
  PrintN("size ok")
EndIf

; Can't check the value of offsetof because that is compiler-dependent
If OffsetOf(Multi1\b) = OffsetOf(Multi2\b)
  PrintN("offset ok")
EndIf

v.Multi1
v\a = 0
v\b = 10
v\c = 0

*x.l = @v + OffsetOf(Multi1\b)
PokeL(*x, 20)

PrintN(Str(v\a)) ; 0
PrintN(Str(v\b)) ; 20
PrintN(Str(v\c)) ; 0

test.s = "xyz"

*strp.s = @test

asc = PeekC(*strp)
PrintN(Chr(asc))
asc = PeekC(*strp + 1)
PrintN(Chr(asc))

; Pointers inside structures have different name rules.

Structure WordStruct
  foo.w
EndStructure

Structure PointerInside
  ; Define with *
  *bar.WordStruct
EndStructure

xxx.w
yyy.PointerInside
; Use without *
yyy\bar = @xxx

xxx = 88
PrintN(Str(xxx))  ; 88

yyy\bar\foo = 777
PrintN(Str(xxx))  ; 777

; Arrays of pointer type
Dim *p_arr.WordStruct(33)
*p_arr(14) = @xxx
*p_arr(14)\foo = 123
PrintN(Str(xxx))

; Linked lists of pointer type
Global NewList *p_list.WordStruct()
AddElement(*p_list())
*p_list() = @xxx
*p_list()\foo = 456
PrintN(Str(xxx))

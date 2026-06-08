Global NewList test()

OpenConsole()

id = @test()
PrintN(Str(id))   ; address of empty list is 0
FirstElement(test())
AddElement(test())
; list: ^0
PrintN(Str(test()))
test() = 3
; list: ^3
AddElement(test())
test() = 9
; list: 3 ^9
LastElement(test())
; list: 3 ^9
PrintN(Str(test()))
InsertElement(test())
test() = 7
; list: 3 ^7 9
PrintN(Str(test()))
FirstElement(test())
; list: ^3 7 9
PrintN(Str(test()))
InsertElement(test())
test() = 11
; list: ^11 3 7 9
PrintN(Str(test() + 6))
NextElement(test())
; list: 11 ^3 7 9
PrintN(Str(test()))
NextElement(test())
; list: 11 3 ^7 9
PrintN(Str(test()))
AddElement(test())
test() = 1
; list: 11 3 7 ^1 9
PrintN(Str(test()))
PrintN(Str(ListIndex(test())))

ResetList(test())
While NextElement(test())
  PrintN(Str(test()))
Wend
; list: 11 3 7 1 ^9
PrintN(Str(test()))
PrintN(Str(ListIndex(test())))

Repeat
  PrintN(Str(test()))
Until PreviousElement(test()) = 0
; list: ^11 3 7 1 9
PrintN(Str(test()))
PrintN(Str(ListIndex(test())))

Foreach test()
  PrintN(Str(test()))
Next
; list: 11 3 7 1 ^9
PrintN(Str(ListIndex(test())))

SelectElement(test(), 2)
; list: 11 3 ^7 1 9
PrintN(Str(test()))
; Cannot test ChangeCurrentElement properly 
; until pointer variables are supported
ChangeCurrentElement(test(), @test())
PrintN(Str(test()))   ; should be same element again
PrintN(Str(ListIndex(test())))
PrintN(Str(GetListSize(test())))
DeleteElement(test())
; list: 11 ^3 1 9
PrintN(Str(test()))
PrintN(Str(ListIndex(test())))
PrintN(Str(GetListSize(test())))
FirstElement(test())
; list: ^11 3 1 9
DeleteElement(test())
; list: 3 1 9
id = @test()
PrintN(Str(id))
PrintN(Str(ListIndex(test())))
PrintN(Str(GetListSize(test())))
FirstElement(test())
; list: ^3 1 9
DeleteElement(test(), 1)
; list: ^1 9
PrintN(Str(test()))
PrintN(Str(ListIndex(test())))
PrintN(Str(GetListSize(test())))

; Test initialization of structure elements

; With strings in structure
Structure elem
  a.s
  b.l
  c.s
EndStructure

Global NewList test2.elem()

AddElement(test2())
PrintN(test2()\a)  ; should be empty string
PrintN(Str(test2()\b))  ; should be 0
PrintN(test2()\c)  ; should be empty string

DeleteElement(test2())
PrintN(Str(GetListSize(test2())))

; Without strings in structure
Structure elem2
  a.l
  b.l
  c.l
EndStructure

Global NewList test3.elem2()

AddElement(test3())
PrintN(Str(test3()\a))  ; 0
PrintN(Str(test3()\b))  ; 0
PrintN(Str(test3()\c))  ; 0

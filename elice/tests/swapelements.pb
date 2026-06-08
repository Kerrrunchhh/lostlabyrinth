
Procedure VerifyList(listparm.s())
    NewList reverse.s()
    ; Check the forward pointers by outputing the elements in order
    ; Test harness will check that they match expected order
    ForEach listparm()
        PrintN(listparm())
        InsertElement(reverse())
        reverse() = listparm()
    Next
    ; Check the back pointers by going through the list in reverse
    ; order, and making sure we get the reverse of the previous order.
    ok = #True
    LastElement(listparm())
    ForEach reverse()
        If listparm() <> reverse()
            ok = #False
        EndIf
        PreviousElement(listparm())
    Next
    If ok = #True
        PrintN("")
    Else
        PrintN("Reversed list not OK")
    EndIf
EndProcedure

OpenConsole()

Global NewList test.s()

AddElement(test())
test() = "one"
*first.s = @test()
AddElement(test())
test() = "two"
*second.s = @test()

SwapElements(test(), *first, *second)
VerifyList(test())  ; two one
SwapElements(test(), *first, *second)
VerifyList(test())  ; one two

LastElement(test())
AddElement(test())
test() = "three"
*third.s = @test()

; one two three

SwapElements(test(), *first, *second)
VerifyList(test())  ; two one three
SwapElements(test(), *first, *second)
VerifyList(test())  ; one two three
SwapElements(test(), *second, *third)
VerifyList(test())  ; one three two
SwapElements(test(), *second, *third)
VerifyList(test())  ; one two three
SwapElements(test(), *first, *third)
VerifyList(test())  ; three two one
SwapElements(test(), *first, *third)
VerifyList(test())  ; one two three

LastElement(test())
AddElement(test())
test() = "four"
*fourth.s = @test()
AddElement(test())
test() = "five"

; one two three four five

SwapElements(test(), *second, *fourth)
VerifyList(test())  ; one four three two five
SwapElements(test(), *third, *fourth)
VerifyList(test())  ; one three four two five
SwapElements(test(), *fourth, *second)
VerifyList(test())  ; one three two four five

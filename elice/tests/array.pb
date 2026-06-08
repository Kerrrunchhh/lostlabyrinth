Procedure show(x.l)
  PrintN(Str(x))
EndProcedure

OpenConsole()

; Check if GLOBAL DIM works inside a procedure.

Procedure proc()
  Global Dim arr.l(10)
  PrintN(Str(arr(0)))
  arr(0) = arr(0) + 5
  PrintN(Str(arr(0)))
EndProcedure

; Check that the array declared inside proc really is global,
; and that accessing it before proc() is run does not crash the program.
PrintN(Str(arr(0)))  ; should print 0, and emit runtime warning
; Check that the array is redimensioned every time proc() runs.
proc()  ; should print 0 and 5
proc()  ; should print 0 and 5
; Check that the effects are visible outside of proc()
PrintN(Str(arr(0)))  ; should print 10

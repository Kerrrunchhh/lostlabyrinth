OpenConsole()

z.s = "foo bar gnu"
PrintN(Mid(z, 5, 3))  ; expect "bar"

PrintN(Left(z, 3)) ; expect "foo"
PrintN(Left(z, 15)) ; expect "foo bar gnu"
PrintN(Left(z, -1)) ; expect ""
PrintN(Right(z, 3)) ; expect "gnu"
PrintN(Right(z, 15)) ; expect "foo bar gnu"
PrintN(Right(z, -1)) ; expect ""

; Return a string that is different on every call
Procedure.s StringReturn()
  Static x
  x + 1
  ProcedureReturn "invocation" + Str(x)
EndProcedure

; Check that StringReturn counts correctly
PrintN(StringReturn())  ; expect "invocation1"
PrintN(StringReturn())  ; expect "invocation2"

; Check that Select on string values works, and that it evaluates
; the selector only once.
; At this point, StringReturn() should return "invocation3"
Select StringReturn()
  Case "zot": PrintN("wrong case")
  Case "gnu": PrintN("wrong animal")
  Case "invocation5": PrintN("incorrect select")
  Case "invocation3": PrintN("correct select")  ; expect this one
  Default: PrintN("default case")
EndSelect

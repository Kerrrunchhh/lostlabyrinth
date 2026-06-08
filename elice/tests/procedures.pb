OpenConsole()

; Test default parameters
Procedure add(x, y=3)
  result = x + y
  PrintN(Str(result))
  ProcedureReturn result
EndProcedure

add(1, 3)    ; print 4
add(2, 6)    ; print 8
add(5)       ; print 8
x = add(-4)  ; print -1
PrintN(Str(x))  ; print -1

; Test coercion of return values

Procedure.f floatreturn()
  ProcedureReturn 2/4
EndProcedure

y.f = floatreturn()
PrintN(Str(y.f*10))  ; print 5

; Test returning strings

Procedure.s stringreturn()
  ProcedureReturn "string"
EndProcedure

s.s = stringreturn()
PrintN(s.s)   ; print "string"


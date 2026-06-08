OpenConsole()

Global x = 5
Global y

PrintN(Str(x))  ; expect 5
PrintN(Str(y))  ; expect 0
y = 8

Procedure testprotected()
  Protected a, b, c = 4, x = 7
  PrintN(Str(a))  ; expect 0
  PrintN(Str(b))  ; expect 0
  PrintN(Str(c))  ; expect 4
  PrintN(Str(x))  ; expect 7
  Protected y
  PrintN(Str(y))  ; expect 0
  ; test type qualifiers by testing overflow of 16-bit .w type
  Protected.w u, v = 65534, w
  w = 65535
  PrintN(Str(w))  ; expect -1
  PrintN(Str(v))  ; expect -2
EndProcedure

testprotected()
; the global x should not have changed
PrintN(Str(x))  ; expect 5


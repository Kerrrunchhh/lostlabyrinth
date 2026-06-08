; Test basic functionality

OpenConsole()

Global somevar

Procedure doit(something)
  somevar = somevar + 1
  PrintN(Str(somevar))
EndProcedure

somevar = 3
doit(1)

; bases
x = $FF0000
PrintN(Str(x))
y = %1101101
PrintN(Str(y))
z = 33 * $A / %1010
PrintN(Str(z))

; floating point literals
f.f = 1.5
PrintN(Str(f*10))  ; expect 15
f.f = 100e-2
PrintN(Str(f))     ; expect 1
f.f = .5e+2
PrintN(Str(f))     ; expect 50
f.f = 100. + 2/3
PrintN(Str(f*10))     ; expect 1006

; conditional operators
x = 0
If x = 0
  PrintN("OK")
Else
  PrintN("Not OK")
EndIf
 
If x = 0 And x = 1
  PrintN("Not OK")
Else
  PrintN("OK")
EndIf

If x = 0 And x
  PrintN("Not OK")
Else
  PrintN("OK")
EndIf

If x = 0 Or x = 1
  PrintN("OK")
Else
  PrintN("Not OK")
EndIf

If Not x = 0
  PrintN("Not OK")
Else
  PrintN("OK")
EndIf

; Not should bind tighter than Or
If Not x = 1 And x = 1
  PrintN("Not OK")
Else
  PrintN("OK")
EndIf

; Make sure "Or Not" is accepted by parser
If x = 1 Or Not x = 1
  PrintN("OK")
Else
  PrintN("Not OK")
EndIf

; Special syntax for string variables
a$ = "foo"
PrintN(a$)

; Continue and Break. Loop should print 0 1 3 4
For i = 0 to 5
  If i = 2
    Continue
  EndIf
  PrintN(Str(i))
  If i = 4
    Break
  EndIf
Next

; Test character literals
c.c = 'a'
PrintN(Chr(c))  ; expect a

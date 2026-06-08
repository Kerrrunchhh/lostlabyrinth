OpenConsole()

x = 4
PrintN(Str(x))  ; expect 4

EnableExplicit

y = 5   ; expect a warning
PrintN(Str(y))  ; expect 5

DisableExplicit

z = 6  ; expect no warning
PrintN(Str(z))  ; expect 6

EnableExplicit

Procedure something()
  Shared x
  Shared a  ; expect a warning  
EndProcedure

DisableExplicit

IncludePath "Include"
IncludeFile "test.pb"  ; expect "includefile found"
; test XIncludeFile logic
XIncludeFile "Include/test.pb"  ; expect nothing
; test backslashes
IncludeFile "Include\..\Include\test.pb"  ; expect "includefile found"

If Defined(x, #PB_Variable)
  PrintN("x defined")  ; expect "x defined"
EndIf

If Defined(gnarley, #PB_Variable)
  PrintN("gnarley defined")  ; expect nothing
EndIf

If Defined(PB_Variable, #PB_Constant)
  PrintN("#PB_Variable defined")  ; expect "#PB_Variable defined"
EndIf

Macro AsLongAs
  While
EndMacro

Macro WellOkay
  Wend
EndMacro

i = 0
AsLongAs i < 2
  PrintN(Str(i))  ; expect 0 1
  i + 1
WellOkay

Macro _Next(l)
  NextElement(l)
EndMacro

Macro _Conditional(Statement = , Test = #True)
  If Test
    Statement
  EndIf
EndMacro

_Conditional(PrintN("conditional, yes!"), 5 = 5)  ; expect "conditional!"
_Conditional(PrintN("nonconditional!"), 5 = 6)  ; expect nothing
_Conditional(PrintN("conditional default"))  ; expect "conditional default"

Macro _Q
"
EndMacro

Macro ShowValue(Expression)
  Print(_Q#Expression#_Q)
  Print(" = ")
  PrintN(Str(Expression))
EndMacro

ShowValue(2 + 2)    ; expect "2 + 2 = 4"

CompilerIf Defined(gargle, #PB_Constant)
  PrintN("if")
  ; Test nesting inside skipped condition, should skip whole selection
  CompilerSelect SizeOf(WORD)
  CompilerCase 1
    PrintN("wrong!")
  CompilerCase 2
    PrintN("right!")
  CompilerDefault
    PrintN("right again!")
  CompilerEndSelect
CompilerElse
  PrintN("else")   ; expect "else"
  ; Test nesting inside nonskipped condition
  CompilerSelect SizeOf(WORD)
  CompilerCase 1
    PrintN("wrong!")
  CompilerCase 2
    PrintN("right!")  ; expect "right!"
  CompilerDefault
    PrintN("too far!")
  CompilerEndSelect
  ; Test nesting if in if
  CompilerIf Defined(PB_Constant, #PB_Constant)
    PrintN("nested if")  ; expect "nested if"
  CompilerElse
    PrintN("nested else")
  CompilerEndIf
  PrintN("nested endif")    ; expect "nested endif"
CompilerEndIf
PrintN("endif")    ; expect "endif"

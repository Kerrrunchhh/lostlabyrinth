; Test arithmetic, especially floating point conversion rules

Procedure show(x.l)
  PrintN(Str(x))
EndProcedure

Procedure.f tof(f.f)
  ProcedureReturn f
EndProcedure

OpenConsole()

x.l = 2
y.l = 3
z.f = x/y  ; should be 0.666...
show(z*10)  ; print 6
zi.l = x/y  ; should be 0
show(zi)

a.l = 2/3 + 1.0   ; should be 1
show(a)
b.f = 2/3 + 1.0   ; should be 1.666....
show(b*10)  ; print 16

c.l = tof(5/3) * 10   ; should be 16
show(c)

; check that 0 + x simplification is not overzealous
d.l = 0.0 + (x/y) * 10   ; should be 6
show(d)

; square root
f.f = 4.0
PrintN(Str(Sqr(f)))  ; should be 2

; round
f.f = 0.5
PrintN(Str(Round(f, #PB_Round_Nearest)))   ; should be 1

; modulo
show(16 % 2)  ; should be 0
show(17 % 2)  ; should be 1

; modulo without constant folding
y.l = 2
show(16 % y)  ; should be 0
show(17 % y)  ; should be 1

; promotion of narrow types to .l for calculations
ca.c = 10
cb.c = 250
; make sure argument promotion does not sign-extend for unsigned type
show(cb) ; expect 250
x.l = ca + cb
show(x)  ; expect 260
cc.c = ca + cb
show(cc) ; expect 4
; even when calculating with .c and assigning to .c,
; intermediate results should be .l
cc.c = (ca + cb) / 2
show(cc) ; expect 130

; check sizes of unsigned types: 8-bit .a, 16-bit .u
aa.a = 255
show(aa) ; expect 255
aa + 1
show(aa) ; expect 0
ua.u = 256
show(ua) ; expect 256
ua = ua * ua
show(ua) ; expect 0

; check .q support
qq.q = 9223372036854775807   ; 2^63-1
PrintN(Str(qq))        ; Str should take q now. expect 9223372036854775807
show(qq / 4294967298)  ; expect 2147483647

; Check that inlining of Int and IntQ is not too eager.
; Int(x.l) should first promote the value of x to float, and
; then take the integer part. Due to loss of precision this
; can be different from the original value of x.
x.l = 1073741825  ; 2^30+1, which cannot be represented exactly in .f
show(Int(x))   ; expect 1073741824
qq.q = 1152921504606846977  ; 2^60+1 which cannot be represented exactly in .d
PrintN(Str(IntQ(qq)))  ; expect 1152921504606846976

; Test the automatic promotion of math functions like Cos() from .f to .d
; Pick Round() a proxy for all the math functions.
; Use a number that cannot be represented exactly in .f
dd.d = 1073741825.0
ff.f = 1073741825.0   ; will become 1073741824.0
rf.f = Round(ff + 1.0, #PB_Round_Nearest)
PrintN(Str(IntQ(rf)))   ; expect 1073741824
rd.d = Round(dd + 1.0, #PB_Round_Nearest)
PrintN(Str(IntQ(rd)))   ; expect 1073741826
; Test autopromotion from context: IntQ() provides a .d context
rq.q = IntQ(Round(1073741825, #PB_Round_Nearest))
PrintN(Str(rq))         ; expect 1073741825

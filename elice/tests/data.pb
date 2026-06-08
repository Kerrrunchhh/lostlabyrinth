DataSection
; Test terminated data section mixed in with code
Data.l 1
EndDataSection

OpenConsole()
Read ldata.l
PrintN(Str(ldata)) ; expect 1

Read sdata$
PrintN(sdata$) ; expect "string1"
Read sdata$
PrintN(sdata$) ; expect "string2"
; also test distinction between a$ and a.s
PrintN(sdata.s)  ; expect ""
Read sdata.s
PrintN(sdata)  ; expect "string3"

For i = 1 To 8
  Read idata
  PrintN(Str(idata))  ; expect 1 2 3 4 6 7 8 9
Next i

For i = 1 to 3
  Read adata.a
  PrintN(Str(adata))  ; expect 3 3 255
Next i

Read ldata.l
PrintN(Str(ldata))  ; expect 0
Read fdata.f
PrintN(Str(Int(fdata+0.00001)))  ; expect 2
Read ddata.d
PrintN(Str(Int(ddata+0.00001)))  ; expect 2

DataSection
Data.s "string1"
Data.s "string2", "string3"
; Test data without type spec, should be equivalent to .i
Data 1, 2, 3, 4
Data.i 6, 7, 8, 9
; Test negative data for unsigned type
Data.a 3, 3, -1
; Test evaluation in long or float context
Data.l 2/3 + 2/3 + 2/3
Data.f 2/3 + 2/3 + 2/3
Data.d 2/3 + 2/3 + 2/3
; Test unterminated data section

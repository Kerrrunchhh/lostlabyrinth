OpenConsole()

CreateFile(1, "files.test")

WriteStringN(1, "string 1")
WriteStringN(1, "string 2")
WriteStringN(1, "")
WriteStringN(1, "string 3")

CloseFile(1)

ReadFile(2, "files.test")
x.s = ReadString(2)
PrintN(x)
x.s = ReadString(2)
PrintN(x)
x.s = ReadString(2)
PrintN(x)
x.s = ReadString(2)
PrintN(x)
; Read one beyond end of file to make sure it works right.
x.s = ReadString(2)
PrintN(x)
CloseFile(2)

CreateFile(1, "files.test")
WriteLong(1, -500)
WriteLong(1, 2147483647)
WriteLong(1, -2147483648)
CloseFile(1)

ReadFile(2, "files.test")
y.l = ReadLong(2)
PrintN(Str(y))
y.l = ReadLong(2)
PrintN(Str(y))
y.l = ReadLong(2)
PrintN(Str(y))
; Read one beyond end of file to make sure it works right.
y.l = ReadLong(2)
PrintN(Str(y))
CloseFile(2)

; Check that OpenFile does not truncate

CreateFile(1, "files.test")
WriteStringN(1, "teststring")
CloseFile(1)

OpenFile(1, "files.test")
x.s = ReadString(1)
PrintN(x) ; expect "teststring"
CloseFile(1)

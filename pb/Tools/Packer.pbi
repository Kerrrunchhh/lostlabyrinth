; Make a .pak file
; The program that includes this file should define these variables:
;
; packfile.s = pathname of .pak file
; srcdir.s = pathname of files to pack
;
; In addition, there should be a single DataSection where the names of the
; files to pack are defined as Data.s strings, in order.

Define haveconsole.b = #False
Define verbose.b = #False

haveconsole = OpenConsole()

If haveconsole And #PB_Compiler_OS = #PB_OS_Windows
  verbose = #True
EndIf

If verbose
  PrintN("Packer is starting for " + PackFile$ + " ...")
EndIf

;Initialize the ZIP compression algorithm
;UseZipPacker()
UseBriefLZPacker()
;UseLZMAPacker()

;Create the packer file
;If Not CreatePack(0, PackFile$, #PB_PackerPlugin_Zip)
If Not CreatePack(0, PackFile$, #PB_PackerPlugin_BriefLZ)
;If Not CreatePack(0, PackFile$, #PB_PackerPlugin_Lzma)
  If haveconsole
    PrintN("ERROR: could not create pack file named: " + PackFile$)
    PrintN("Working directory: " + GetCurrentDirectory())
  EndIf
  
  Delay(3000)
  End
EndIf

If Right(srcdir.s, 1) <> "/"
  srcdir + "/"
EndIf

filename.s = ""
failed.b = #False

Repeat
  Read.s filename
  If filename <> ""
    path.s = srcdir + filename
    If AddPackFile(0, path, path)
      If verbose
        PrintN(path + " ...successful")
      EndIf
    Else
      PrintN(path + " ...failed")
      failed = #True
      Delay(3000)
    EndIf
  EndIf
Until filename = ""
ClosePack(0)

If failed
  If haveconsole
    PrintN("ERROR: could not build complete .pak file")
    PrintN("Working directory: " + GetCurrentDirectory())
    PrintN("Source directory: " + srcdir)
    PrintN("Pack file: " + packfile)
  EndIf

  DeleteFile(PackFile$)
  Delay(3000)
  End
EndIf

If verbose
  PrintN(PackFile$ + " was created")
EndIf

If #PB_Compiler_OS = #PB_OS_Windows
  Delay(1500)
EndIf

End
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 24
; EnableXP
; EnableOnError
; Executable = C:\Users\Johan Jansen\Desktop\test.exe
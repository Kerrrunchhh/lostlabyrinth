; ---------------------------------------------------------------------------------
;
; checksum.pbi
; File to create and control file checksums To ensure that
; all data files are genuine
;
; ---------------------------------------------------------------------------------
Procedure.s SaltedFileChecksum( file$ , salt$ )

  Protected fileID.i = 5
  Protected bufsize = 1<<16

  If ReadFile(fileID, file$)
    Protected length.q = Lof(fileID)  ;get the length of opened file
    Protected *Buffer = AllocateMemory(length)         ; allocate the needed memory
    If *Buffer
      If StartFingerprint(1,#PB_Cipher_SHA1)                 ; start the calculation
        PokeS(*Buffer, salt$ )
        AddFingerprintBuffer(1, *Buffer, StringByteLength( salt$ ))
        While Not Eof(fileID)
          Protected bytes.q = ReadData(fileID, *Buffer, bufsize)   ; read data
          AddFingerprintBuffer(1, *Buffer, bytes)
        Wend
      Else
        CloseFile(fileID)
        LOG_ERROR("SHA error")
        ProcedureReturn "SHA Error"
      EndIf
      FreeMemory(*Buffer)
    Else
      LOG_ERROR("Memory allocate error")
      CloseFile(fileID)
      ProcedureReturn "Memory Error"
    EndIf
    CloseFile(fileID)
  Else
    LOG_ERROR("could not open file :"+file$)
    ProcedureReturn "File Error"
  EndIf

  ProcedureReturn FinishFingerprint(1)

EndProcedure

; ---------------------------------------------------------------------------------
Procedure.s AsciiSHA1( string$ )
  ProcedureReturn StringFingerprint(string$, #PB_Cipher_SHA1, #PB_Default, #PB_Ascii)

  ;Protected bufsize = Len(string$)
  ;Protected *Buffer = AllocateMemory(bufsize+1)    ; allocate the needed memory
  ;If *Buffer
  ;  If StartFingerprint(1,#PB_Cipher_SHA1)                ; start the calculation
  ;    PokeS(*Buffer, string$, -1, #PB_Ascii)
  ;    AddFingerprintBuffer(1, *Buffer, bufsize)
  ;    FreeMemory(*Buffer)
  ;  Else
  ;    LOG_ERROR("SHA error")
  ;    ProcedureReturn "SHA Error"
  ;  EndIf
  ;Else
  ;  LOG_ERROR("Memory allocate error")
  ;  ProcedureReturn "Memory Error"
  ;EndIf

  ;PrintN(string$+" - length: "+Str(bufsize))

 ;ProcedureReturn FinishFingerprint(1)

EndProcedure

; ---------------------------------------------------------------------------------
Procedure.s StringSHA1( string$ )

  ProcedureReturn StringFingerprint(string$, #PB_Cipher_SHA1, #PB_Default, #PB_Unicode)
 ;If ExamineSHA1Fingerprint(1)                 ; start the calculation
 ;  NextFingerprint(1, @string$, StringByteLength( string$ ))
 ;Else
 ;  LOG_ERROR("SHA error")
 ;  ProcedureReturn "SHA Error"
 ;EndIf

 ;PrintN(string$+" - length: "+Str(StringByteLength( string$ )))

 ;ProcedureReturn FinishFingerprint(1)

EndProcedure
; ---------------------------------------------------------------------------------

Procedure.s MasterChecksum( Map MonsterChecksum.s() , Map MapChecksum.s() )
  Protected NewList HashList.s()

  ;salt
  AddElement(HashList())
  HashList() = Chr(22) + #LASTCHANGE + Str(#RNG_A1)

  ForEach MonsterChecksum()
    AddElement(HashList())
    HashList() =  MonsterChecksum() + Chr(26) + MapKey( MonsterChecksum() )
  Next
  ForEach MapChecksum()
    AddElement(HashList())
    HashList() =  MapChecksum() + Chr(21) + MapKey( MapChecksum() )
  Next

  SortList( HashList(), #PB_Sort_NoCase )

  ;pepper
  LastElement(HashList())
  AddElement(HashList())
  HashList() = "!Hurz!" + Chr(14) + #PROGRAMVERSION + Str(#RNG_A2)

  Protected *Buffer = AllocateMemory(2000)                  ; Prepare a buffer for data
  If *Buffer
    If StartFingerprint(1,#PB_Cipher_SHA1)             ; start the calculation
      ForEach HashList()
        PokeS(*Buffer, HashList() )
        AddFingerprintBuffer(1, *Buffer, StringByteLength( HashList() ))
      Next
    Else
      ProcedureReturn "SHA Error"
    EndIf
    FreeMemory(*Buffer)
  Else
    LOG_WARNING("Memory allocate error")
    ProcedureReturn "Error"
  EndIf

  
  FreeList( HashList() )
  ProcedureReturn FinishFingerprint(1)

EndProcedure
; ---------------------------------------------------------------------------------

Procedure CalculateMapFolderChecksum( Path$, Map MapChecksum.s() )
  Protected DirID.i = ExamineDirectory(#PB_Any, Path$, "")
  Protected dirName$
    
  ;Make sure the folder exists first
  If Not DirID
    LOG_WARNING("Could Not open the map folder! (" + Path$ + ")")
    file_integrity = #False
    ProcedureReturn #False
  EndIf
  
  ;Go through every map in this folder
  While NextDirectoryEntry(DirID)
    If DirectoryEntryType(DirID) <> #PB_DirectoryEntry_Directory
      Continue
    EndIf
    
    dirName$ = DirectoryEntryName(DirID)
    
    ;Skip these
    If dirName$ = "."  Or dirName$ = ".."
      Continue
    EndIf
    
    ;Calculate checksum for this map
    MapChecksum(Path$ + "/" + dirName$) = FileFingerprint(Path$ + "/" + dirName$ + "/map.txt",#PB_Cipher_SHA1) + FileFingerprint(Path$ + "/" + dirName$ + "/map.dat",#PB_Cipher_SHA1)
  Wend
  
EndProcedure

; ---------------------------------------------------------------------------------
Procedure CalculateMonsterFolderChecksum( Path$, Map MonsterChecksum.s() )
  Protected DirID.i = ExamineDirectory(#PB_Any, Path$, "")
  Protected dirName$
  
  ;Make sure the folder exists first
  If Not DirID
    LOG_WARNING("Could Not open the monster folder! (" + Path$ + ")")
    file_integrity = #False
    ProcedureReturn #False
  EndIf
  
  ;Go through every monster in this folder
  While NextDirectoryEntry(DirID)
    If DirectoryEntryType(DirID) <> #PB_DirectoryEntry_Directory
      Continue
    EndIf
    
    dirName$ = DirectoryEntryName(DirID)
    
    ;Skip these
    If dirName$ = "."  Or dirName$ = ".."
      Continue
    EndIf
    
    ;Make sure file exists
    dirName$ = Path$ + "/" + dirName$ + "/monsterdata.txt"
    If FileSize(dirName$) = -1
      LOG_WARNING("Missing file: " + dirName$)
      Continue
    EndIf
    
    ;Calculate checksum for this monster
    MonsterChecksum(dirName$) = FileFingerprint(dirName$,#PB_Cipher_SHA1)
  Wend
  
EndProcedure

; ---------------------------------------------------------------------------------
Procedure directory_has_content(path.s)
  Protected DirID.i = ExamineDirectory(#PB_Any, path, "")
  Protected dirName$
    
  ;Does it even exist?
  If Not DirID
    ProcedureReturn #False
  EndIf
  
  ;Find an entry
  While NextDirectoryEntry(DirID)
    If DirectoryEntryType(DirID) <> #PB_DirectoryEntry_Directory
      Continue
    EndIf
    
    dirName$ = DirectoryEntryName(DirID)
    
    ;Skip these
    If dirName$ = "."  Or dirName$ = ".."
      Continue
    EndIf
    
    ; we found content!
    ProcedureReturn #True
  Wend
  
EndProcedure

; ---------------------------------------------------------------------------------
Procedure.b LoadChecksumFile()
  Protected FileID.i = ReadFile(#PB_Any, #CHECKSUM_FILENAME)
  Protected i.w, ID$, Checksum$, fMasterSHA$
  Protected NewMap MonsterChecksum.s(), NewMap MapChecksum.s() 
  
  ;Loading screen
  LoadingScreen("Controlling Checksums")
  
  ;Failed to open checksum file?
  If Not IsFile(FileID)
    LOG_WARNING("Could not open checksum file: " + #CHECKSUM_FILENAME)
    file_integrity = #False
    CloseFile(FileID)
    ProcedureReturn #False
  EndIf
  
  ;Do number of monsters match?
  Protected MonsterCount.i = ReadWord(FileID)
  If  MonsterCount <> ArraySize( monster() )
    LOG_INFO("Checksum mismatch - number of monsters has changed. "+Str(MonsterCount)+" -> "+Str(ArraySize(monster())))
    CloseFile(FileID)
    file_integrity = #False
    ProcedureReturn #False
  EndIf

  ;Do number of rooms match?
  i = ReadWord(FileID) 
  If  i <> MapSize( MapsLoaded() )
    LOG_INFO("Checksum mismatch - number of map files has changed. "+Str(i)+" <> "+Str(MapSize( MapsLoaded() )) )
    CloseFile(FileID)
    file_integrity = #False
    ForEach MapsLoaded()
      LOG_DEBUG(MapKey(MapsLoaded()))
    Next
    ProcedureReturn #False
  EndIf

  fMasterSHA$ = ReadString(FileID)
  
  ;Create checksum map for all monsters
  CalculateMonsterFolderChecksum("monsters",          MonsterChecksum())
  CalculateMonsterFolderChecksum("monsters-bosses",   MonsterChecksum())
  CompilerIf #EXTENDED_VERSION
    CalculateMonsterFolderChecksum("monsters-extended", MonsterChecksum())
  CompilerEndIf

  
  ;Check if each monster checksum is correct
  For i = 1 To ArraySize(monster())
    ID$ = ReadString(FileID)
    Checksum$ = ReadString(FileID)
    If MonsterChecksum(ID$) <> Checksum$ 
      LOG_INFO("Checksum mismatch - file has changed: " + ID$)
      file_integrity = #False
      CloseFile(FileID)
      ProcedureReturn #False
    EndIf
  Next i
  
  
  ;Create checksum map for all rooms
  CalculateMapFolderChecksum("maps/rooms",        MapChecksum())
  CalculateMapFolderChecksum("maps/townblocks",   MapChecksum())
  CalculateMapFolderChecksum("maps/levels",       MapChecksum())
  
  ; check if users maps are empty
  If Options\load_modded_maps
    If directory_has_content(LABY_ENVIRONMENT_PATH$ + "/maps/rooms")
      file_integrity = #False
      CloseFile(FileID)
      ProcedureReturn #False
    EndIf
    If directory_has_content(LABY_ENVIRONMENT_PATH$ + "/maps/townblocks")
      file_integrity = #False
      CloseFile(FileID)
      ProcedureReturn #False
    EndIf
    If directory_has_content(LABY_ENVIRONMENT_PATH$ + "/maps/levels")
      file_integrity = #False
      CloseFile(FileID)
      ProcedureReturn #False
    EndIf
  EndIf
  
  ;Check if each map checksum is correct
  For i = 1 To MapSize( MapsLoaded() )
    ID$ = ReadString(FileID)
    Checksum$ = ReadString(FileID)
    If MapChecksum(ID$) <> Checksum$
      LOG_INFO("Checksum mismatch - file has changed: " + ID$)
      file_integrity = #False
      CloseFile(FileID)
      ProcedureReturn #False
    EndIf
  Next i

  Protected cMasterSHA$ = MasterChecksum( MonsterChecksum(), MapChecksum() )
  If cMasterSHA$ <> fMasterSHA$
    LOG_INFO("Master Checksum mismatch!")
    LOG_INFO(cMasterSHA$ + " <> " + fMasterSHA$)
    file_integrity = #False
    CloseFile(FileID)
    ProcedureReturn #False
  EndIf

  
  If Options\MulticoreEnabled
    LOG_DEBUG("Finished with checksums!")
  EndIf
  
  ;Finished
  FreeMap( MapChecksum() )
  FreeMap( MonsterChecksum() )
  CloseFile(FileID)
  file_integrity = #True
  ProcedureReturn #True
  
EndProcedure

; ---------------------------------------------------------------------------------
Procedure.b SaveChecksumFile()
  Protected NewMap MonsterChecksum.s(), NewMap MapChecksum.s()
  Protected FileID.i
  
  ;Create the checksum file
  FileID = CreateFile(#PB_Any, #CHECKSUM_FILENAME)
  If Not IsFile(FileID)
    LOG_WARNING("Could not create checksum file.")
    ProcedureReturn #False
  EndIf
  
  ;Create checksum map for all monsters
  CalculateMonsterFolderChecksum("monsters",          MonsterChecksum())
  CalculateMonsterFolderChecksum("monsters-bosses",   MonsterChecksum())
  CompilerIf #EXTENDED_VERSION
    CalculateMonsterFolderChecksum("monsters-extended", MonsterChecksum())
  CompilerEndIf
    
  ;Create checksum map for all rooms
  CalculateMapFolderChecksum("maps/rooms",        MapChecksum())
  CalculateMapFolderChecksum("maps/townblocks",   MapChecksum())
  CalculateMapFolderChecksum("maps/levels",       MapChecksum())
  
  ;Write checksum data
  ;WriteWord( FileID, ArraySize(monster()) )
  ;WriteWord( FileID, MapSize(MapsLoaded()) )
  WriteWord( FileID, MapSize(MonsterChecksum()) )
  WriteWord( FileID, MapSize(MapChecksum()) )
  WriteStringN( FileID, MasterChecksum( MonsterChecksum(), MapChecksum() ) )
  ForEach MonsterChecksum()
    WriteStringN( FileID, MapKey(MonsterChecksum()) )
    WriteStringN( FileID, MonsterChecksum() )
  Next
  ForEach MapChecksum()
    WriteStringN( FileID, MapKey(MapChecksum()) )
    WriteStringN( FileID, MapChecksum() )
  Next
  
  ;All done!
  CloseFile(FileID)
  ProcedureReturn #True
EndProcedure

; ----------------------------------------------------------------
;Tell players that uploading has been disabled
Procedure DisplayChecksumWarningScreen()
  something_changed = #True

  Repeat
    If Not ReadInput() : Continue : EndIf
          
    If something_changed
      ClearScreen(0)
      ClipSprite(#SPRITE_DEATHGAZE, 0, 0, 320, 128)
      DisplayTransparentSprite(#SPRITE_DEATHGAZE, 320 - SpriteWidth(#SPRITE_DEATHGAZE)/2, 240 - SpriteHeight(#SPRITE_DEATHGAZE)/2)
      
      ;OK Button (hotkey enter)
      If DoButton(#BUTTON_OK, 540, 440, #PB_Key_Return)
        Break
      EndIf
      
      ;Never show again (hotkey escape)
      MyDrawText(20, 450, GetString("MESSAGE_0848"), RGB(200, 200, 200), 160)
      If DoButton(#BUTTON_DELETE, 180, 440, #PB_Key_Escape)
        Options\HideChecksumWarning = #True
        save_settings()
        Break
      EndIf

      ;Describe what this screen means
      MyDrawText(20, 20, GetString("MESSAGE_0846"), RGB(255, 75, 75), 620)
      
      ;Tell them what this is about
      MyDrawText(20, 50, GetString("MESSAGE_0847"), RGB(200, 200, 200), 620)
      
      
      end_screen()
    EndIf

 ForEver
  
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)

; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 232
; FirstLine = 232
; Folding = ---
; EnableUnicode
; EnableXP
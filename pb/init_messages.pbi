;
; ------------------------------------------------------------
;
;   init_messages.pbi
;   This file contains most of the message strings in all
;   available languages
;
; ------------------------------------------------------------
; 


;- Tooltips

#nachrichten_tooltips=900

;- languages

#nachrichten_languages=1200

; -------------------------------------------------------------------------------

Procedure ParseLanguageFile( language_slot.w, path$ )
  Protected FileID.i = 9
  Protected hashkey$, text$

  
  ;Make sure file was loaded
  ReadFile(FileID, path$)
  If Not IsFile(FileID)
    LOG_WARNING("Could not open translation file (" + path$ + ")")
    ProcedureReturn
  EndIf
  
  Protected LineNumber.l = 0
  ;begin parsing  
  While( Not Eof(FileID))
    
    Protected Line$ = ReadString(FileID, #PB_UTF8)
    Line$ = Trim(Line$)
    LineNumber = LineNumber + 1
    Protected splitPos.w = FindString( Line$, "=" )

    If Left(Line$,1) = "#" And LineNumber > 1 ;comment line -> skip
      Continue
    EndIf
    
    If splitPos
      
      hashkey$ = Trim( Left(Line$, splitPos-1) )
      If hashkey$ = ""
        LOG_WARNING("Garbage line "+Str(LineNumber)+" in translation file (" + path$ + ")")
        Continue
      EndIf
      
      text$ = Trim( Mid(Line$, splitPos+1) )
      text$ = Trim( text$, Chr(34) ) ;trim away the double quotes = "
      
      ;special entry for language selection screen 
      If LineNumber = 1
        Translations(language_slot)\selfname$ = text$
      Else
        If FindMapElement( TransLations(language_slot)\hashmap() , hashkey$ )
          LOG_WARNING(path$+" duplicate entry: "+hashkey$)
        EndIf
        TransLations(language_slot)\hashmap( hashkey$ ) = ( text$ )
      EndIf 
      
    ElseIf Line$ <> "" ;no "=" found and not an empty line
      LOG_WARNING("Garbage line "+Str(LineNumber)+" in translation file (" + path$ + ")")
    EndIf
    
  Wend
  
  ;adjust skill description for the real value
  text$ = TransLations(language_slot)\hashmap("SKILL_Danger_Sense_text")
  Protected h$ = ReplaceString(text$,"70",Str(#DangerSenseBonus),#PB_String_NoCase,1,1)
  TransLations(language_slot)\hashmap("SKILL_Danger_Sense_text") = h$
  
  ;copy mimic name to blue and green mimic
  text$ = TransLations(language_slot)\hashmap("monsters/mimic/")
  TransLations(language_slot)\hashmap("monsters/mimic_blue/") = text$
  TransLations(language_slot)\hashmap("monsters/mimic_green/") = text$
  
  ;Finished!
  CloseFile(FileID)
  
EndProcedure

; -------------------------------------------------------------------------------

Procedure LoadLanguages()
  LoadingScreen("Loading languages...")
  
  Protected NewList FolderList.s()
  Protected FolderName$
  Protected LanguageID.w = 0
  
  ;Find the monster folder and load all monsters
  Protected DirID.i = ExamineDirectory(#PB_Any, "languages" , "")
  
  ;Make sure the folder exists first
  If Not DirID
    LOG_WARNING("Could Not open the languages folder! (./languages/)")
    ProcedureReturn
  EndIf
  
  ;Make sure english folder exists
  If FileSize("languages/english") <> -2 ; -2 means directory
    LOG_ERROR("Unable to find primary language folder: english")
    ProcedureReturn
  EndIf
  
  ;Always load english by default first
  AddElement(FolderList())
  FolderList() = "english"
  
  ;Find out how many folders we are to load
  Protected numberOfLanguages = 1
  While NextDirectoryEntry(DirID)
    If DirectoryEntryType(DirID) = #PB_DirectoryEntry_Directory
      FolderName$ = DirectoryEntryName(DirID)
      
      ;Skip these
      If FolderName$ = "."  Or FolderName$ = ".." Or FolderName$ = "english"
        Continue
      EndIf
      
      ;Add to list of languages to load
      AddElement(FolderList())
      FolderList() = FolderName$
    EndIf
  Wend
  
  FinishDirectory(DirID)
  Dim Translations (ListSize(FolderList()) - 1) ;resize the global language array
  
  ;Now load each language
  ForEach FolderList()
    Protected ImageID.i, SpriteID.i
    
    FolderName$ = FolderList()
    LOG_INFO("Loading language: " + FolderName$)
    
    Translations(LanguageID)\ID$ = FolderName$
    If LCase(FolderName$) = "english"
      English = LanguageID
    EndIf
    
    ;Load flag graphic
    imageID = LoadImage( #PB_Any, "languages/" + FolderName$ + "/flag.png" )
    
    ;Did we manage to load it?
    If IsImage( imageID )
      spriteID = CreateSprite(#PB_Any, 28, 19, #PB_Sprite_AlphaBlending)
      
      ;Resize the image to what we want it to become
      ResizeImage(imageID, 28, 19, #PB_Image_Smooth)
      
      ;Now copy from image to sprite
      StartDrawing(SpriteOutput(spriteID))
      DrawImage(ImageID(imageID), 0, 0)
      StopDrawing()
      
      ;Finished
      Translations(LanguageID)\flag = spriteID
      
      ;Free resources
      FreeImage( imageID )            
    Else
      LOG_ERROR("Could not load flag graphic file: " + "languages/" + FolderName$ + "/flag.png")
      If Not IsImage( imageID )
        LOG_WARNING( "failed ImageID: "+Str(imageID)  )
      EndIf
      If Not IsSprite( spriteID )
        LOG_WARNING( "failed SpriteID: "+Str(SpriteID)  )
      EndIf
    EndIf
    
    ParseLanguageFile(LanguageID, "languages/" + FolderName$ + "/language.txt")  
    
    ;Check if there are any translations missing (use english as master language)
    ;If MapSize(Translations(LanguageID)\hashmap()) <> MapSize(Translations(English)\hashmap())
      Protected HashKey$
      
      ;Look for missing translations
      ForEach Translations(English)\hashmap()
        HashKey$ = MapKey(Translations(English)\hashmap())      
        If Not FindMapElement(Translations(LanguageID)\hashmap(), HashKey$)
          LOG_WARNING("Missing translation (" + Translations(LanguageID)\ID$ + "):" + HashKey$)
          ;insert english text as placeholder (better than no text at least)
          Translations(LanguageID)\hashmap(HashKey$) = Translations(English)\hashmap()
        EndIf
      Next
      
      ;Now look for invalid translations
      ForEach Translations(LanguageID)\hashmap()
        HashKey$ = MapKey(Translations(LanguageID)\hashmap())  
        If Not FindMapElement(Translations(English)\hashmap(), HashKey$)
          LOG_WARNING("Invalid textID (" + Translations(LanguageID)\ID$ + "):" + HashKey$)
        EndIf
      Next
      
    ;EndIf
    
    LanguageID + 1
  Next
  
  ;now that we have the actual languages, we can set the proper number
  ;derived from the string in the options file
  language = English
  For LanguageID = 0 To ArraySize( Translations() )
    If Translations(LanguageID)\ID$ = Options\language$
      language = LanguageID
      Break
    EndIf
  Next LanguageID
  
EndProcedure

; --------------------------------------------------------------------------------
; IDE Options = PureBasic 4.61 (Linux - x86)
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 188
; FirstLine = 166
; Folding = -
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
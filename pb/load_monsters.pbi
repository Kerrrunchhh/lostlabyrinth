;
; ------------------------------------------------------------
;
;   init_monsters.pbi
;   This file initializes and loads all the monsters
;   Also contains some monster related procedures
;
; ------------------------------------------------------------
;

;Private procedures (only used in this file)
Declare LoadOneMonster( Path$ )

Declare TranslateMonsterType( Type$ )
Declare ParseLine( Line$, monsterID.w, Path$ )

Declare MonsterAddTraitString( monsterID.w, Trait$ )
Declare MonsterAddTrait(monsterID.w, Trait.w)
Declare MonsterAddSpell( monsterID.w, addSpell.w )
Declare MonsterAddSpellString( monsterID.w, spellName$ )

;Public procedures (used outside this file)
Declare MonsterHasTrait(monsterID.w, Trait.w)

; -------------------------------------------------------------------------------

Procedure LoadMonsterFolder( Path$ )
  
  ;Find the monster folder and load all monsters
  Protected DirID.i = ExamineDirectory(#PB_Any, Path$, "")
  
  ;Make sure the folder exists first
  If Not DirID
    LOG_WARNING("Could Not open the monster folder! (" + Path$ + ")")
    ProcedureReturn
  EndIf
  
  ;Find out how many folders we are to load
  Protected numberOfMonstersToLoad = 0
  While NextDirectoryEntry(DirID)
    numberOfMonstersToLoad + 1
  Wend
    
  ;Parse each folder and load the monster data
  DirID = ExamineDirectory(#PB_Any, Path$, "")
  Protected count.w = 0
  While NextDirectoryEntry(DirID)
  
    ;Is it actually a folder?
    If DirectoryEntryType(DirID) = #PB_DirectoryEntry_Directory
      Protected dirName$ = DirectoryEntryName(DirID)
      
      ;Skip these
      If dirName$ = "."  Or dirName$ = ".."
        Continue
      EndIf
      
      ;Load it up!
      ;should look something like this now: LoadOneMonster("...\LostLaby\monsters\goblin")
      LoadOneMonster( Path$ + "/" + dirName$ + "/" )         
    EndIf
    
    ;Draw how many we have loaded
    If Not Options\MulticoreEnabled
      count + 1
      CompilerIf Not Defined(ONLY_CHECKSUM, #PB_Constant)
      If Not count & 7
        LoadingScreen("Loading monsters " + Str(count) + "/" + Str(numberOfMonstersToLoad) + "...")
      EndIf
      CompilerEndIf
    EndIf
  Wend

  
  ;All done!
  FinishDirectory(DirID)

EndProcedure
; -------------------------------------------------------------------------------
Procedure CheckGetMonsterMapFile( Path$ )
  Protected actline$,match$,line.i = 0
  Protected pos.i,pos1.i,pos2.i
  
  ;parse the file
  Protected FileID.i = 101
  ReadFile( FileID, Path$)
  If IsFile(FileID)
    
    ;LOG_WARNING("checking source file: " + Path$ )
    ;Now read each line
    While Not Eof(FileID)
      actline$ = ReadString(FileID)
      line + 1
      pos = FindString(actline$,"GetMonsterIDByName")
      If pos
        pos1 = FindString(actline$,Chr(34),pos)
        pos2 = FindString(actline$,Chr(34),pos1+1)
        If pos1 And pos2
          match$ = Mid(actline$,pos1+1,pos2-pos1-1)
          If Not FindMapElement(GetMonsterIDByName(),match$)
            LOG_WARNING("GetMonsterIDByName : "+Path$+" line "+Str(line)+" : "+match$)
          EndIf
        EndIf
      EndIf  
    Wend      
    
    ;All done!
    CloseFile(FileID)
  Else
    ;Abort! Failed loading the data file
    LOG_WARNING("Can not open source file: " + Path$ )
    ProcedureReturn
  EndIf
      
EndProcedure

; -------------------------------------------------------------------------------

Procedure CheckGetMonsterMapCalls(Path$)
  
  Protected DirID.i = ExamineDirectory(#PB_Any, Path$, "*.pbi")
  
  ;Make sure the folder exists first
  If Not DirID
    LOG_ERROR("Could Not open the folder! :"+Path$)
  EndIf
  
  While NextDirectoryEntry(DirID)
  
    ;Is it actually a folder?
    If DirectoryEntryType(DirID) = #PB_DirectoryEntry_File
      Protected FileName$ = DirectoryEntryName(DirID)
      
      CheckGetMonsterMapFile( Path$ + "/" + FileName$ )         
    EndIf
    
  Wend

  
  ;All done!
  FinishDirectory(DirID)
  
EndProcedure

; -------------------------------------------------------------------------------
;NOTE: global sounds need to be loaded first
Procedure load_monsters( *Thread )
  ;Don't call this procedure before window has been opened and sprite system has been initialized
  ;We also require the Sound system to be initialized for monsterst to load properly (custom sounds)
  
  If Options\MulticoreEnabled
    LOG_DEBUG("Loading monster in own thread...")
  EndIf
  
  ;Assume that everything is in order. If it's not, we will find that out after loading the monsters
  file_integrity = #True
  
  ;Now load them up!
  LoadMonsterFolder("monsters")
  LoadMonsterFolder("monsters-bosses")
  
  ;Extra monsters?
  CompilerIf #EXTENDED_VERSION
    LoadMonsterFolder("monsters-extended")
  CompilerEndIf
  
  
  CompilerIf #DEBUG_SWITCH_DEVELOPER_MODE
    CheckGetMonsterMapCalls(".")
    CheckGetMonsterMapCalls("./levelgeneration/")
  CompilerEndIf
  
  ;After every monster has been loaded, fill up the random monster tables
  InitializeRandomMonsterTables()

  If Options\MulticoreEnabled
    LOG_DEBUG("Monster load thread complete!")
  EndIf
EndProcedure

; -------------------------------------------------------------------------------

Procedure LoadOneMonster( Path$ )
  Protected MonsterID.w
  
  ;Increase the monster list size by 1
  monsterID = ArraySize(monster())
  ReDim monster( MonsterID + 1 )
  
  ;Reset everything to the default data
  With monster( monsterID )
    \hash = LCase( ReplaceString(Path$," ","_") )

    \type = #TYPE_OTHER    ;Monster Type
    \subtype = #TYPE_NONE  ;Monster Subype
    \sprite = #Null        ;Which graphic file to use
    \sound = #False      ;Which sound effect to play
    \minlevel = 1        ;Minimum dungeon level before it spawns
    \MonsterSize\x = 1   ;32 pixels width
    \MonsterSize\y = 1   ;32 pixels height
    
    \life = 1            ;Life
    \angriff = 1         ;Attack
    \abwehr = 1          ;Defense?
    \staerke = 1         ;Max damage
    \ruestung = 0        ;Armor
    \reichweite = 0      ;Range    
    \spellpower = 0      ;Magic power
  EndWith
  
  ;Now parse the file
  Protected FileID.i = 100
  ReadFile( FileID, Path$ + "monsterdata.txt")
  If IsFile(FileID)
    
    ;Now read each line
    While Not Eof(FileID)
      ParseLine( Trim( ReadString(FileID) ), monsterID, Path$ )
    Wend      
    
    ;All done!
    CloseFile(FileID)
  Else
    ;Abort! Failed loading the data file
    LOG_WARNING("Cannot load monster: Missing data file (monsterdata.txt) - " + Path$ )
    ProcedureReturn
  EndIf

  ;We require a graphics file to be loaded properly
  If Not IsSprite( monster(monsterID)\sprite )
    LOG_WARNING("Monster is missing a graphics file - " + Path$ )
    ProcedureReturn
  EndIf
  
  ;Make sure monster has a valid name
  If Not FindMapElement(Translations(#ENGLISH)\hashmap(), monster(monsterID)\hash)
    LOG_WARNING("Monster is missing english translation - " + Path$)
  EndIf

  ;Map the monster name
  GetMonsterIDByName(monster(monsterID)\hash) = monsterID  
  ;LOG_INFO("loading: "+monster(monsterID)\hash)

  ;Finished loading this monster
  nr_of_monsters_loaded = monsterID
      
EndProcedure

; -------------------------------------------------------------------------------

Procedure TranslateMonsterType( Type$ )

  ;This procedure translate a string into the appropiate monster type
  ;It will return #TYPE_OTHER if it fails
  Select UCase(Type$)
  
    Case "ANIMAL"
      ProcedureReturn #TYPE_ANIMAL
      
    Case "ANGEL"
      ProcedureReturn #TYPE_ANGEL

    Case "CONSTRUCT"
      ProcedureReturn #TYPE_CONSTRUCT

    Case "DEMON"
      ProcedureReturn #TYPE_DEMON

    Case "DRAGON"
      ProcedureReturn #TYPE_DRAGON

    Case "GHOST"
      ProcedureReturn #TYPE_GHOST

    Case "HUMANOID", "HUMAN"
      ProcedureReturn #TYPE_HUMAN

    Case "PLANT"
      ProcedureReturn #TYPE_PLANT

    Case "UNDEAD"
      ProcedureReturn #TYPE_UNDEAD
      
    Case "OTHER"
      ProcedureReturn #TYPE_OTHER
      
    ;Subtypes
    Case "GOBLINOID", "GOBLIN"
      ProcedureReturn #TYPE_GOBLINOID
      
    Case "RAT"
      ProcedureReturn #TYPE_RAT
      
    Case "BAT"
      ProcedureReturn #TYPE_BAT
       
    Case "FELINE"
      ProcedureReturn #TYPE_FELINE
       
    Case "SPIDER"
      ProcedureReturn #TYPE_SPIDER
       
    Case "WATER"
      ProcedureReturn #TYPE_WATER

    Case "WOLF"
      ProcedureReturn #TYPE_WOLF
      
    ;Assume it's something else
    Default
      LOG_WARNING("Warning: Unknown monster race parsed: " + Type$)
      ProcedureReturn #TYPE_OTHER
      
  EndSelect

EndProcedure

; -------------------------------------------------------------------------------

Procedure MonsterAddTraitString( monsterID.w, Trait$ )
  Protected TraitID.w = 0
  
  ;Figure out what type of property this is
  Select UCase(Trait$)
    
    ;The monster cannot be damaged by earthquakes but is affected by air spells
    Case "FLYING"
      TraitID = #MONSTERABILITY_FLIEGT

    ;You can only be ambushed by monsters with this skill.
    Case "AMBUSH"
      TraitID = #MONSTERABILITY_HINTERHALT

    ;This monster will poison you when it deals damage in close combat
    Case "POISON"
      TraitID = #MONSTERABILITY_GIFT

    ;You cannot steal from this monster
    Case "NOPICKPOCKET"
      TraitID = #MONSTERABILITY_NO_PICKPOCKET

    ;This monster fires arrows. Distance depends on the ranged score of the monster.
    Case "ARCHERY"
      TraitID = #MONSTERABILITY_FERNKAMPF
    
    ;This monster calls for backup when you attack it but not destroy it.
    Case "BACKUP"
      TraitID = #MONSTERABILITY_VERSTAERKUNG
      
    ;Immune vs dehydration
    Case "DRY"
      TraitID = #MONSTERABILITY_TROCKEN
      
    ;Immune to fear effects?
    Case "FEARIMMUNE"
      TraitID = #MONSTERABILITY_FEARIMMUNE
   
    ;Cannot be charmed
    Case "CHARMIMMUNE"
      TraitID = #MONSTERABILITY_CHARMIMMUNE
      
    ;Can steal items
    Case "THIEVERY"
      TraitID = #MONSTERABILITY_DIEBSTAHL
      
    ;Immune vs petrify
    Case "PETRIFYRESIST"
      TraitID = #MONSTERABILITY_STEINFEST
      
    ;Can throw lightning bolts
    Case "LIGHTNING"
      TraitID = #MONSTERABILITY_BLITZE
      
    ;Heal 1-6 life each turn
    Case "REGENERATION"
      TraitID = #MONSTERABILITY_REGENERATION
      
    ;Only damaged by magic weapons
    Case "INVULNERABLE"
      TraitID = #MONSTERABILITY_UNVERWUNDBAR
      
    ;Monster is invisible
    Case "INVISIBLE"
      TraitID = #MONSTERABILITY_UNSICHTBAR
      
    ;A fiery breath attack
    Case "FIREBREATH"
      TraitID = #MONSTERABILITY_FEUERATEM
      
    ;Poisonous breath attack
    Case  "POISONBREATH","POISIONBREATH"
      TraitID = #MONSTERABILITY_GIFTATEM
      
    ;A stoned gaze
    Case "PETRIFY", "STONEGAZE"
      TraitID = #MONSTERABILITY_VERSTEINERN
      
    ;Freezy breath
    Case "FROSTBREATH", "COLDBREATH"
      TraitID = #MONSTERABILITY_FROSTATEM
      
    ;Looks can kill you know
    Case "DEATHGAZE", "DATHGAZE"
      TraitID = #MONSTERABILITY_TODESBLICK
      
    ;Drops random treasure
    Case "TREASURE"
      TraitID = #MONSTERABILITY_HAT_SCHATZ
      
    ;Drops magical items
    Case "MAGICTREASURE"
      TraitID = #MONSTERABILITY_HAT_MAG_SCHATZ
    
    ;Immune vs criticals
    Case "RESISTCRITICAL"
      TraitID = #MONSTERABILITY_RES_CRITICAL
      
    ;Monster cannot sleep
    Case "SLEEPIMMUNE"
      TraitID = #MONSTERABILITY_SLEEPIMMUNE
      
    ;Can only exist one of in each level
    Case "UNIQUE"
      TraitID = #MONSTERABILITY_UNIQUE
      
    ;x5 chance for breaking weapon
    Case "SUNDERWEAPON"
      TraitID = #MONSTERABILITY_WAFFEN_ZERSTOEREN
     
    ;x5 chance for breaking armor
    Case "SUNDERARMOR"
      TraitID = #MONSTERABILITY_RUESTUNG_ZERSTOEREN
      
    ;Can it throw stones?
    Case "STONETHROW"
      TraitID = #MONSTERABILITY_STEINE_WERFEN
      
    ;Monster explodes on death
    Case "EXPLODES"
      TraitID = #MONSTERABILITY_EXPLODIERT
      
    ;Immune vs Air magic
    Case "AIRRESIST"
      TraitID = #MONSTERABILITY_WINDFEST

    ;Monster can clone itself
    Case "DUPLICATE"
      TraitID = #MONSTERABILITY_VERMEHREND

    ;Causes disease
    Case "CONTAGIOUS"
      TraitID = #MONSTERABILITY_ANSTECKEND
      
    ;Is bad luck to kill
    Case "UNLUCKYKILL"
      TraitID = #MONSTERABILITY_BAD_LUCK_KILL
          
    ;Can rise up from bones and skeletons
    Case "BONELURKER"
      TraitID = #MONSTERABILITY_BONE_LURKER
      
    ;Gives a leader bonus to all monsters who shares it's type
    Case "LEADER"
      TraitID = #MONSTERABILITY_LEADER
      
    ;Monster can charge towards the player
    Case "CHARGE", "CHARGING"
      TraitID = #MONSTERABILITY_CHARGE

    ;Flagged as a boss monster
    Case "BOSSMONSTER"
      TraitID = #MONSTERABILITY_BOSSMONSTER

    ;Does not spawn normally
    Case "NO_SPAWN"
      TraitID = #MONSTERABILITY_NOSPAWN

    ;Monster can cause paralysis
    Case "PARALYSIS"
      TraitID = #MONSTERABILITY_PARALYSIS

    ;Monster can spin webs
    Case "WEB"
      TraitID = #MONSTERABILITY_WEB
      
    ;Monster is immune to magic songs
    Case "DEAF"
      TraitID = #MONSTERABILITY_DEAF
      
    ;Monster is immune to blindness
    Case "BLINDIMMUNE"
      TraitID = #MONSTERABILITY_BLIND_IMMUNE

    ;Monster can see ivisible players
    Case "SEE_INVISIBLE"
      TraitID = #MONSTERABILITY_CAN_SEE_INVISIBILE

    ;We failed...
    Default
      LOG_WARNING("Unknown trait parsed - " + Trait$)
      ProcedureReturn
  EndSelect
  
  ;Now add it
  MonsterAddTrait(monsterID, TraitID)
  
EndProcedure

; -------------------------------------------------------------------------------

Procedure MonsterHasTrait(monsterID.w, Trait.w)
  Protected i.w
  If (monsterID > ArraySize(monster())) Or (monsterID < 1)
    LOG_ERROR("illegal monster number: "+Str(MonsterID))
    ProcedureReturn #False
  EndIf
    
   ;Loop through every trait
   ForEach monster(MonsterID)\Traits()
     
     ;Is it a match?
     If monster(MonsterID)\Traits() = Trait
       ProcedureReturn #True
     EndIf
     
   Next
     
   ;Could not find trait
   ProcedureReturn #False

EndProcedure

; -------------------------------------------------------------------------------

Procedure ParseLine( Line$, monsterID.w, Path$ )
    ;This procedure parses a single line and loads the data into the specified monsterID
    
    ;Ignore empty lines and comments
    If Line$ = "" Or Left(Line$,1) = "#"
      ProcedureReturn
    EndIf
    
    ;Split the string
    Protected FieldName$ = StringField(Line$, 1, " ")
    Protected Value$ = Right( Line$, Len(Line$) - Len(FieldName$) - 1 )
    Protected val.l = Val(Value$)
    Protected scale.w = Options\MonsterResistenceScale
    
    If Value$ = ""
      LOG_DEBUG("Fix this!! -> " + Path$)
      ProcedureReturn
    EndIf

    If val < 0
      If scale = 0
        scale = 1 ;prevent division by 0
      EndIf
      scale = (100*100) / scale
    EndIf
      
    ;Now figure out what to do
    Select UCase(FieldName$)
    
      ;It's the monster's life points
      Case "[LIFE]:"
        val = (val * Options\MonsterHpScale) / 100
        monster(monsterID)\life = Max( 1, val)
       
      ;It's the monster's damage
      Case "[DAMAGE]:"
        val = (val * Options\MonsterDamageScale) / 100
        monster(monsterID)\staerke = Max( 1, val )
        
      ;It's the monster's attack value
      Case "[ATTACK]:"
        val = (val * Options\MonsterAttackScale) / 100
        monster(monsterID)\angriff = val
        
      ;It's the monster's armor level
      Case "[ARMOR]:"
        val = (val * scale) / 100
        monster(monsterID)\ruestung = Max( 0, val )

      ;It's the defence level
      Case "[DEFENSE]:"
        scale = Options\MonsterDodgeScale
        If val < 0
          If scale = 0
            scale = 1 ;prevent division by 0
          EndIf
          val = (val * ((100*100) / scale)) / 100
        Else  
          val = (val * scale) / 100
        EndIf
        monster(monsterID)\abwehr = val
        
      ;Which spells can it cast?
      Case "[SPELL_ADD]:"
        MonsterAddSpellString( monsterID, Value$ )
    
      ;Spell Power
      Case "[SPELL_POWER]:"
        val = (val * Options\MonsterDamageScale) / 100
        monster(monsterID)\spellpower = Max( 0, val )
          
      ;Range
      Case "[RANGE]:"
        monster(monsterID)\reichweite = Max( 0, val )
      
      ;Dungeon level
      Case "[DUNGEON_LEVEL]:"
          monster(monsterID)\minlevel = Max( 1, val )
      
      ;Graphic
      Case "[IMAGE]:"
          Protected imageID.i, spriteID.i
      
          ;Load graphic
          imageID = LoadImage( #PB_Any, Path$ + Value$ )
          spriteID = CreateSprite(#PB_Any, 32*monster(monsterID)\MonsterSize\x, 32*monster(monsterID)\MonsterSize\y, #PB_Sprite_AlphaBlending)
          
          ;Did we manage to load it?
          If IsImage( imageID ) And IsSprite( spriteID )
      
            ;Resize the image to what we want it to become
            ResizeImage(imageID, 32*monster(monsterID)\MonsterSize\x, 32*monster(monsterID)\MonsterSize\y, #PB_Image_Smooth)
                        
            ;Now copy from image to sprite
            StartDrawing(SpriteOutput(spriteID))
              DrawImage(ImageID(imageID), 0, 0)
            StopDrawing()
            
            ;Finished with this one
            monster(monsterID)\sprite = spriteID
            
            ;Free resources
            FreeImage( imageID )            
          Else
             LOG_ERROR( "Could Not load graphic file: " + Path$ + Value$ )
             If Not IsImage( imageID )
                LOG_WARNING( "failed ImageID: "+Str(imageID)  )
             EndIf
             If Not IsSprite( spriteID )
                LOG_WARNING( "failed SpriteID: "+Str(SpriteID)  )
             EndIf
          EndIf
      
      ;Sound effect
      Case "[SOUND]:"
          Protected soundID.i
          
          ;Load it from the local folder
          If FileSize( Path$ + Value$ ) > 0
            monster(monsterID)\sound = LabyLoadSound( #PB_Any, Path$ + Value$ )
            
          ;Load it from the global folder
          Else
            monster(monsterID)\sound = LabyLoadSound( #PB_Any, "sounds/" + Value$ )
          EndIf
          
          If Not monster(monsterID)\sound
            LOG_WARNING("Failed to load monster sound: (" + Path$ + ")")
          EndIf
 
      ;Monster Type
      Case "[MONSTER_TYPE]:"
          monster(monsterID)\type = TranslateMonsterType( Value$ )

      ;Monster Subtype
      Case "[MONSTER_SUBTYPE]:"
          monster(monsterID)\subtype = TranslateMonsterType( Value$ )
        
      ;Traits and flags
      Case "[TRAIT_ADD]:"
        MonsterAddTraitString( monsterID, Value$ )
        
      ;Fire Resistance
      Case "[FIRE_RESIST]:"
        val = (val * scale) / 100
        monster(monsterID)\fireResistance = val
     
      ;Magic Resistance
      Case "[MAGIC_RESIST]:"
        val = (val * scale) / 100
        monster(monsterID)\magicResistance = val
      
      ;Cold Resistance
      Case "[COLD_RESIST]:"
        val = (val * scale) / 100
        monster(monsterID)\coldResistance = val
        
      ;Lightning Resistance
      Case "[LIGHTNING_RESIST]:"
        val = (val * scale) / 100
        monster(monsterID)\lightningResistance = val
     
      ;Poison Resistance
      Case "[POISON_RESIST]:"
        val = (val * scale) / 100
        monster(monsterID)\poisonResistance = val
      
      ;Fire Resistance
      Case "[BANISH_RESIST]:"
        val = (val * scale) / 100
        monster(monsterID)\banishResistance = val

      ;Load this one as bigmonster?
      Case "[MONSTER_SIZE]:"
        Protected DelimiterPos.b = FindString(Value$, "x", 0)
        
        ;Make sure it is in correct format
        If Not DelimiterPos
          LOG_WARNING("[MONSTER_SIZE] has incorrect format! (" + Path$ + ") - " + Line$)
          ProcedureReturn
        EndIf
        
        ;Split the string and load X and Y size seperately
        monster(monsterID)\MonsterSize\x = Val(Left(Value$, DelimiterPos-1))
        monster(monsterID)\MonsterSize\y = Val(Mid(Value$, DelimiterPos+1))
        
        ;Minimum size is 1x1!
        monster(monsterID)\MonsterSize\x = Max(1, monster(monsterID)\MonsterSize\x)
        monster(monsterID)\MonsterSize\y = Max(1, monster(monsterID)\MonsterSize\y)
        
      ;Error unknown field
      Default
        LOG_WARNING( "Unknown line parsed (" + Path$ + ") - " + Line$ )
    EndSelect
    
EndProcedure


; -------------------------------------------------------------------------------

Procedure MonsterAddTrait(monsterID.w, Trait.w)
  
  ;Do we already have the trait?
;   ForEach monster(monsterID)\Traits()
;     If Trait = monster(monsterID)\Traits()
;       ProcedureReturn
;     EndIf
;   Next
  
  AddElement(monster(monsterID)\Traits())
  monster(monsterID)\Traits() = Trait
   
EndProcedure


; -------------------------------------------------------------------------------

Procedure MonsterAddSpell(monsterID.w, addSpell.w)
  ;This procedure adds a new spell to a monster's spell list
  
  ;First check if we have room for one more
  If monster(monsterID)\number_of_spells >= #MAX_MONSTER_SPELLS
     ;Failed to add spell!
     LOG_WARNING("Could not add spell (name=" + monster(monsterID)\hash + ", addSpell=" + Str(addSpell) );  
  EndIf
  
  ;Add it to the monsters list of spells!
  Protected spellNumber = monster(monsterID)\number_of_spells
  monster(monsterID)\spells[spellNumber] = addSpell
  monster(monsterID)\number_of_spells = spellNumber + 1
   
EndProcedure


; -------------------------------------------------------------------------------

Procedure MonsterAddSpellString( monsterID.w, spellName$ )
  ;This procedure adds a new spell to a monster's spell list through a string
  Protected spellID.w
  Select UCase(spellName$)
  
    Case "FIREBALL"
      spellID = #MONSTERSPELL_FIREBALL
      
    Case "CURSE"
      spellID = #MONSTERSPELL_CURSE
      
    Case "STEAL"
      spellID = #MONSTERSPELL_STEAL
      
    Case "DRAINMANA"
      spellID = #MONSTERSPELL_DRAIN_MANA
      
    Case "DRAINLIFE"
      spellID = #MONSTERSPELL_DRAIN_LIFE
      
    Case "FROSTBALL"
      spellID = #MONSTERSPELL_FROSTBALL
      
    Case "TELEPORT"
      spellID = #MONSTERSPELL_TELEPORT
      
    Case "DISPEL"
      spellID = #MONSTERSPELL_DISPEL
      
    Case "FIRELANCE"
      spellID = #MONSTERSPELL_FIRELANCE
    
    Case "HEALING"
      spellID = #MONSTERSPELL_HEALING
    
    Case "THUNDERBOLT"
      spellID = #MONSTERSPELL_THUNDERBOLT
    
    Case "SUMMONMONSTER"
      spellID = #MONSTERSPELL_SUMMON_MONSTER
      
    ;Unknown spell?
    Default
      LOG_WARNING( "Unknown spell parsed - monsterID: " + Str(monsterID) + ", spell: " + spellName$ )
      ProcedureReturn
  
  EndSelect  
  
  ;Now add it!
  MonsterAddSpell( monsterID, spellID )
EndProcedure


; -------------------------------------------------------------------------------

;Returns true if the specified monster has the monster type or subtype (false otherwise)
;Monster type #TYPE_NONE always returns false.
Procedure.b MonsterHasType( monsterID.w, monsterType.w )

  ;#TYPE_NONE always returns false
  If monsterType = #TYPE_NONE
    ProcedureReturn #False
  EndIf

  ;Check if main or subtype matches
  If monster(monsterID)\type = monsterType Or monster(monsterID)\subtype = monsterType
    ProcedureReturn #True
  EndIf
  
  ;Nope, no matches!
  ProcedureReturn #False
EndProcedure

; -------------------------------------------------------------------------------
;Returns #True if and only if the specified monsterID is a valid loaded monsters
Procedure.b IsMonster( monsterID.w )
  
  ;See if ID number is valid
  If monsterID <= 0 Or monsterID > nr_of_monsters_loaded
    ProcedureReturn #False
  EndIf
  
  ;See if sprite for this monster is correctly loaded
  If Not IsSprite( monster(monsterID)\sprite )
    ProcedureReturn #False
  EndIf
  
  ;All OK!
  ProcedureReturn #True
EndProcedure


; -------------------------------------------------------------------------------
;Returns the type or subtype of the monster as a String
Procedure.s GetMonsterTypeString( Type.w )
  
  Protected Type$
  
  Select Type
    Case #TYPE_ANIMAL
      Type$ = GetString("MESSAGE_0118")
      
    Case #TYPE_HUMAN
      Type$ = GetString("MESSAGE_0119")
      
    Case #TYPE_UNDEAD
      Type$ = GetString("MESSAGE_0120")
      
    Case #TYPE_PLANT
      Type$ = GetString("MESSAGE_0121")
      
    Case #TYPE_ANGEL
      Type$ = GetString("MESSAGE_0400")
            
    Case #TYPE_DEMON
      Type$ = GetString("MESSAGE_0401")
      
    Case #TYPE_DRAGON 
      Type$ = GetString("MESSAGE_0402")
      
    Case #TYPE_CONSTRUCT 
      Type$ = GetString("MESSAGE_0403")
      
    Case #TYPE_GHOST 
      Type$ = GetString("MESSAGE_0404")
      
    Case #TYPE_GOBLINOID
      Type$ = GetString("MESSAGE_0177")
      
    Case #TYPE_WOLF
      Type$ = GetString("MESSAGE_0251")
      
    Case #TYPE_SPIDER
      Type$ = GetString("MESSAGE_0252")
      
    Case #TYPE_RAT
      Type$ = GetString("MESSAGE_0253")
      
    Case #TYPE_FELINE
      Type$ = GetString("MESSAGE_1078")
      
    Case #TYPE_BAT
      Type$ = GetString("MESSAGE_1079")
      
    Case #TYPE_WATER
      Type$ = GetString("MESSAGE_1080")
      
    ;None of the above, assume #TYPE_OTHER
    Default
      Type$ = GetString("MESSAGE_1081")
  EndSelect 
  
  ProcedureReturn Type$
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 69
; FirstLine = 26
; Folding = ----
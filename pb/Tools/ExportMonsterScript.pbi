; -------------------------------------------------------------------------------

Procedure.s GetSoundString( soundID.w )
  
  Select soundID
    Case #SOUND_BLOW1 
      ProcedureReturn "blow1.wav"
    Case #SOUND_BLOW2 
      ProcedureReturn "blow2.wav" 
    Case #SOUND_BLOW3 
      ProcedureReturn "blow3.wav" 
    Case #SOUND_BLOW4 
      ProcedureReturn "blow4.wav" 
    Case #SOUND_BLOW5 
      ProcedureReturn "blow5.wav" 
    Case #SOUND_BLOW6 
      ProcedureReturn "blow6.wav" 
    Case #SOUND_BLOW7 
      ProcedureReturn "blow7.wav" 
    Case #SOUND_BLOW8 
      ProcedureReturn "blow8.wav" 
    Case #SOUND_BLOW9 
      ProcedureReturn "blow9.wav" 
    Case #SOUND_BLOW10 
      ProcedureReturn "blow10.wav" 
    Case #SOUND_BLOW11 
      ProcedureReturn "blow11.wav" 
    Case #SOUND_BLOW12 
      ProcedureReturn "blow12.wav" 
    Case #SOUND_BLOW13 
      ProcedureReturn "blow13.wav" 
    Case #SOUND_BOW 
      ProcedureReturn "bow.wav" 
    Case #SOUND_CHAOS 
      ProcedureReturn "chaos.wav"
    Case #SOUND_DARKNESS 
      ProcedureReturn "darkness.wav" 
    Case #SOUND_DEATH 
      ProcedureReturn "deathcry.wav" 
    Case #SOUND_DING 
      ProcedureReturn "ding.wav" 
    Case #SOUND_EVASION 
      ProcedureReturn "evasion.wav" 
    Case #SOUND_MISSED 
      ProcedureReturn "missed.wav"   
    Case #SOUND_FALL 
      ProcedureReturn "fall.wav" 
    Case #SOUND_FLAME 
      ProcedureReturn "flame.wav"     
    Case #SOUND_FLAME2 
      ProcedureReturn "flame2.wav" 
    Case #SOUND_GULP 
      ProcedureReturn "gulp.wav" 
    Case #SOUND_HARP 
      ProcedureReturn "harp.wav" 
    Case #SOUND_HOLY 
      ProcedureReturn "holy.wav" 
    Case #SOUND_KEY 
      ProcedureReturn "open.wav" 
    Case #SOUND_LAAA 
      ProcedureReturn "laaa.wav"      
    Case #SOUND_MOAN 
      ProcedureReturn "moan.wav" 
    Case #SOUND_OW 
      ProcedureReturn "ow.wav" 
    Case #SOUND_SELECT 
      ProcedureReturn "select.wav" 
    Case #SOUND_SPLASH 
      ProcedureReturn "splash.wav" 
    Case #SOUND_SPLISH 
      ProcedureReturn "splish.wav" 
    Case #SOUND_FILLUP 
      ProcedureReturn "fillup.wav" 
    Case #SOUND_SUCCESS 
      ProcedureReturn "success.wav" 
    Case #SOUND_WIND 
      ProcedureReturn "wind.wav" 
    Case #SOUND_GLASS 
      ProcedureReturn "glass.wav" 
    Case #SOUND_CHICKEN 
      ProcedureReturn "chicken.wav" 
    Case #SOUND_EARTH 
      ProcedureReturn "earth.wav" 
    Case #SOUND_HOHOHO 
      ProcedureReturn "hohoho.wav" 
    Case #SOUND_FROGS 
      ProcedureReturn "frog.wav" 
    Case #SOUND_CANNON 
      ProcedureReturn "cannon.wav" 
    Case #SOUND_CANNON2 
      ProcedureReturn "cannon2.wav" 
    Case #SOUND_BLACKCAT 
      ProcedureReturn "blackcat.wav" 
    Case #SOUND_WOLF 
      ProcedureReturn "wolf.wav" 
    Case #SOUND_JAWA 
      ProcedureReturn "jawa.wav" 
    Case #SOUND_METAL 
      ProcedureReturn "metal.wav" 
    Case #SOUND_HORSE 
      ProcedureReturn "horse.wav" 
    Case #SOUND_HOWL 
      ProcedureReturn "howl.wav" 
    Case #SOUND_HUH 
      ProcedureReturn "huh.wav" 
    Case #SOUND_SCREAMING_WOMAN 
      ProcedureReturn "screaming_woman.wav" 
    Case #SOUND_ROAR 
      ProcedureReturn "roar.wav" 
    Case #SOUND_BOAR 
      ProcedureReturn "boar.wav" 
    Case #SOUND_BLITZ 
      ProcedureReturn "lightning.wav" 
    Case #SOUND_INSEKT 
      ProcedureReturn "insect.wav" 
    Case #SOUND_CRACK 
      ProcedureReturn "cracking.wav" 
    Case #SOUND_SPECIAL_SUCCESS 
      ProcedureReturn "crystal_glass.wav" 
    Case #SOUND_BOTCH 
      ProcedureReturn "power06.wav" 
    Case #SOUND_BUY 
      ProcedureReturn "buy.wav" 
    Case #SOUND_GOLD 
      ProcedureReturn "gold.wav" 
    Case #SOUND_GOLD1 
      ProcedureReturn "gold1.wav" 
    Case #SOUND_FIREBALL 
      ProcedureReturn "fireball.wav" 
    Case #SOUND_BITE 
      ProcedureReturn "bite.wav" 
    Case #SOUND_OPEN_DOOR 
      ProcedureReturn "open_door.wav" 
    Case #SOUND_OPEN_CHEST 
      ProcedureReturn "open_chest.wav" 
  EndSelect    
EndProcedure
    
; -------------------------------------------------------------------------------

Procedure.s MonsterGetTraitString( traitID.w )
  
  Select traitID
    
    Case #ME_FLIEGT
      ProcedureReturn "FLYING"

    Case #ME_HINTERHALT
      ProcedureReturn "AMBUSH"

    Case #ME_GIFT
      ProcedureReturn "POISON"

    Case #ME_NO_PICKPOCKET
      ProcedureReturn "NOPICKPOCKET"

    Case #ME_FERNKAMPF
      ProcedureReturn "ARCHERY"
    
    Case #ME_VERSTAERKUNG
      ProcedureReturn "BACKUP"
      
    Case #ME_TROCKEN
      ProcedureReturn "DRY"
      
    Case #ME_FEARIMMUNE
      ProcedureReturn "FEARIMMUNE"
   
    Case #ME_CHARMIMMUNE
      ProcedureReturn "CHARMIMMUNE"
      
    Case #ME_DIEBSTAHL
      ProcedureReturn "THIEVERY"
      
    Case #ME_BRENNT
      ProcedureReturn "FIREWEAKNESS"
      
    Case #ME_FEUERFEST
      ProcedureReturn "FIRERESIST"
      
    Case #ME_STEINFEST
      ProcedureReturn "PETRIFYRESIST"
      
    Case #ME_BLITZE
      ProcedureReturn "LIGHTNING"
      
    Case #ME_MAGICRESIST
      ProcedureReturn "DISPEL"
      
    Case #ME_REGENERATION
      ProcedureReturn "REGENERATION"
      
    Case #ME_UNVERWUNDBAR
      ProcedureReturn "INVULNERABLE"
      
    Case #ME_EISFEST
      ProcedureReturn "ICERESIST"
      
    Case #ME_UNSICHTBAR
      ProcedureReturn "INVISIBLE"
      
    Case #ME_FEUERATEM
      ProcedureReturn "FIREBREATH"
      
    Case #ME_GIFTATEM
      ProcedureReturn "POISIONBREATH"
      
    Case #ME_VERSTEINERN
      ProcedureReturn "PETRIFY"
      
    Case #ME_FROSTATEM
      ProcedureReturn "FROSTBREATH"
      
    Case #ME_TODESBLICK
      ProcedureReturn "DATHGAZE"
      
    Case #ME_BLITZEFEST
      ProcedureReturn "LIGHTNINGRESIST"
      
    Case #ME_HAT_SCHATZ
      ProcedureReturn "TREASURE"
      
    Case #ME_HAT_MAG_SCHATZ
      ProcedureReturn "MAGICTREASURE"
    
    Case #ME_RES_CRITICAL
      ProcedureReturn "RESISTCRITICAL"
      
    Case #ME_SLEEPIMMUNE
      ProcedureReturn "SLEEPIMMUNE"
      
    Case #ME_WASSER
      ProcedureReturn "WATER"
      
    Case #ME_EINMALIG
      ProcedureReturn "UNIQUE"
      
    Case #ME_WAFFEN_ZERSTOEREN
      ProcedureReturn "SUNDERWEAPON"
     
    Case #ME_RUESTUNG_ZERSTOEREN
      ProcedureReturn "SUNDERARMOR"
      
    Case #ME_STEINE_WERFEN
      ProcedureReturn "STONETHROW"
      
    Case #ME_EXPLODIERT
      ProcedureReturn "EXPLODES"
      
    Case #ME_WINDFEST
      ProcedureReturn "AIRRESIST"

    Case #ME_VERMEHREND
      ProcedureReturn "DUPLICATE"

    Case #ME_ANSTECKEND
      ProcedureReturn "CONTAGIOUS"
      
    Case #ME_BAD_LUCK_KILL
      ProcedureReturn "UNLUCKYKILL"
    
   EndSelect
    
EndProcedure

; -------------------------------------------------------------------------------

Procedure.s MonsterGetSpellString( spellID.w )
  ;This procedure adds a new spell to a monster's spell list through a string
  
  Select spellID
  
    Case #MZ_FIREBALL
      ProcedureReturn "FIREBALL"
      
    Case #MZ_CURSE
      ProcedureReturn "CURSE"
      
    Case #MZ_STEAL
      ProcedureReturn "STEAL"
      
    Case #MZ_DRAIN_MANA
      ProcedureReturn "DRAINMANA"
      
    Case #MZ_DRAIN_LIFE
      ProcedureReturn "DRAINLIFE"
      
    Case #MZ_FROSTBALL
      ProcedureReturn "FROSTBALL"
      
    Case #MZ_TELEPORT
      ProcedureReturn "TELEPORT"
      
    Case #MZ_DISPEL
      ProcedureReturn "DISPEL"
      
    Case #MZ_FIRELANCE
      ProcedureReturn "FIRELANCE"
    
    Case #MZ_HEALING
      ProcedureReturn "HEALING"
    
    Case #MZ_THUNDERBOLT
      ProcedureReturn "THUNDERBOLT"
    
    Case #MZ_SUMMON_MONSTER
      ProcedureReturn "SUMMONMONSTER"
      
  EndSelect 
EndProcedure

; -------------------------------------------------------------------------------

Procedure.s GetMonsterTypeString(type)
    Select type
  
    Case #TP_ANIMAL
      ProcedureReturn "ANIMAL"
      
    Case #TP_ANGEL
      ProcedureReturn "ANGEL"

    Case #TP_CONSTRUCT
      ProcedureReturn "CONSTRUCT"

    Case #TP_DEMON
      ProcedureReturn "DEMON"

    Case #TP_DRAGON
      ProcedureReturn "DRAGON"

    Case #TP_GHOST
      ProcedureReturn "GHOST"

    Case #TP_HUMAN
      ProcedureReturn "HUMAN"

    Case #TP_PLANT
      ProcedureReturn "PLANT"

    Case #TP_UNDEAD
      ProcedureReturn "UNDEAD"
      
    Case #TP_GOBLINOID
      ProcedureReturn "GOBLINOID"
      
    Case #TP_RAT
      ProcedureReturn "RAT"
      
    Case #TP_BAT
      ProcedureReturn "BAT"
       
    Case #TP_FELINE
      ProcedureReturn "FELINE"

    ;Assume it's something else
    Default
      ProcedureReturn "OTHER"
      
  EndSelect
EndProcedure

;
Procedure.b TraitIsDepacrated(traitID)
  Select traitID
    Case #ME_UNTOTER
      ProcedureReturn #True
    Case #ME_FLEDERMAUS
      ProcedureReturn #True
    Case #ME_KATZE
      ProcedureReturn #True
    Case #ME_WOLF
      ProcedureReturn #True
    Case #ME_SPINNE
      ProcedureReturn #True
    Case #ME_GOBLIN
      ProcedureReturn #True
    Case #ME_EISFEST
      ProcedureReturn #True
    Case #ME_FEUERFEST
      ProcedureReturn #True
    Case #ME_BRENNT
      ProcedureReturn #True
    Case #ME_BLITZEFEST
      ProcedureReturn #True
    Case #ME_MAGICRESIST
      ProcedureReturn #True
  EndSelect
EndProcedure


; -------------------------------------------------------------------------------

Procedure GetMonsterSubtype( i.w )
  If MonsterHasTrait( i, #ME_WASSER )
    ProcedureReturn #TP_WATER
  EndIf
  If MonsterHasTrait( i, #ME_UNTOTER )
    ProcedureReturn #TP_UNDEAD
  EndIf
  If MonsterHasTrait( i, #ME_KATZE )
    ProcedureReturn #TP_FELINE
  EndIf
  If MonsterHasTrait( i, #ME_FLEDERMAUS )
    ProcedureReturn #TP_BAT
  EndIf
  If MonsterHasTrait( i, #ME_SPINNE )
    ProcedureReturn #TP_SPIDER
  EndIf
  If MonsterHasTrait( i, #ME_RATTE )
    ProcedureReturn #TP_RAT
  EndIf
  If MonsterHasTrait( i, #ME_GOBLIN )
    ProcedureReturn #TP_GOBLINOID
  EndIf
  If MonsterHasTrait( i, #ME_WOLF )
    ProcedureReturn #TP_WOLF
  EndIf
EndProcedure

; -------------------------------------------------------------------------------

Procedure ExportDefaultMonsters()
  ;Script to convert default monsters to custom monsters
  UsePNGImageEncoder()
  CreateDirectory("DefaultMonsters")
  
  For i = 1 To #NUMBER_OF_DEFAULT_MONSTERS
    Name$ = ReplaceString( LCase(monster(i)\name[1]), " ", "" )
    Dir$ = "DefaultMonsters/"+Name$
    CreateDirectory(Dir$)
    
    ;Export the data file
    fileID.q = CreateFile(#PB_Any, Dir$ + "/monsterdata.txt")
    monster(i)\subtype = GetMonsterSubtype(i)
        
    ;Default data
    WriteStringN( fileID, "#Monster Type (ANIMAL, HUMANOID, UNDEAD, PLANT, ANGEL, OTHER, DEMON, DRAGON, CONSTRUCT, GHOST)")
    WriteStringN( fileID, "[MONSTER_TYPE]: " + GetMonsterTypeString(monster(i)\type) )
    If monster(i)\subtype : WriteStringN( fileID, "[MONSTER_SUBTYPE]: " + GetMonsterTypeString(monster(i)\subtype) ) : EndIf
    WriteStringN( fileID, "[DUNGEON_LEVEL]: " + Str(monster(i)\minlevel) )
    
    ;Name
    WriteStringN( fileID, "" )
    WriteStringN( fileID, "#Naming" )
    WriteStringN( fileID, "[NAME_ENGLISH]: " + monster(i)\name[1] )
    WriteStringN( fileID, "[NAME_GERMAN]: " + monster(i)\name[2] )
    WriteStringN( fileID, "[NAME_SPANISH]: " + monster(i)\name[3] )
    WriteStringN( fileID, "[NAME_NORWEGIAN]: " + monster(i)\name[4] )
    
    ;Resources
    WriteStringN( fileID, "" )
    WriteStringN( fileID, "#Resources" )
    WriteStringN( fileID, "[IMAGE]: " + Name$ + ".png" )
    If monster(i)\sound : WriteStringN( fileID, "[SOUND]: " + GetSoundString(monster(i)\sound) ) : EndIf
    
    ;Stats
    WriteStringN( fileID, "" )
    WriteStringN( fileID, "#Statistics" )
    WriteStringN( fileID, "[LIFE]: " + Str(monster(i)\life) )
    WriteStringN( fileID, "[ATTACK]: " + Str(monster(i)\angriff) )
    WriteStringN( fileID, "[DAMAGE]: " + Str(monster(i)\staerke) )
    WriteStringN( fileID, "[ARMOR]: " + Str(monster(i)\ruestung) )
    WriteStringN( fileID, "[DEFENSE]: " + Str(monster(i)\abwehr) )
    If monster(i)\reichweite : WriteStringN( fileID, "[RANGE]: " + Str(monster(i)\reichweite) ) : EndIf
        
    ;Figure out resistances
    fireResist = 0
    coldResist = 0
    lightningResist = 0
    poisonResist = 0
    magicResist = 0
    If MonsterHasTrait( i, #ME_BRENNT ) : fireResist - 100 : EndIf
    If MonsterHasTrait( i, #ME_FEUERFEST ) : fireResist + 100 : EndIf
    If MonsterHasTrait( i, #ME_GIFT ) : poisonResist + 100 : EndIf
    If MonsterHasTrait( i, #ME_BLITZEFEST ) : lightningResist + 100 : EndIf
    If MonsterHasTrait( i, #ME_EISFEST ) : coldResist + 100 : EndIf
    If MonsterHasTrait( i, #ME_MAGICRESIST ) : magicResist + 50 : EndIf
    
    ;Resistances
    WriteStringN( fileID, "" )
    WriteStringN( fileID, "#Resistances" )
    WriteStringN( fileID, "[FIRE_RESIST]: " + Str(fireResist) )
    WriteStringN( fileID, "[COLD_RESIST]: " + Str(coldResist) )
    WriteStringN( fileID, "[LIGHTNING_RESIST]: " + Str(lightningResist) )
    WriteStringN( fileID, "[POISON_RESIST]: " + Str(poisonResist) )
    WriteStringN( fileID, "[MAGIC_RESIST]: " + Str(magicResist) )

    ;Spells
    If monster(i)\spellpower
      WriteStringN( fileID, "" )
      WriteStringN( fileID, "#Magic" )
      WriteStringN( fileID, "[SPELL_POWER]: " + Str(monster(i)\spellpower) )
      For sid = 0 To monster(i)\number_of_spells-1
        WriteStringN( fileID, "[SPELL_ADD]: " + MonsterGetSpellString(monster(i)\spells[sid]) )      
      Next
    EndIf
    
    ;Traits
    WriteStringN( fileID, "" )
    WriteStringN( fileID, "#Abilities" )
    For tid = 0 To #MAX_MONSTER_TRAITS
      If Not monster(i)\trait[tid] : Break : EndIf                    ;Last Trait
      If TraitIsDepacrated(monster(i)\trait[tid]): Continue : EndIf   ;Dont do outdated traits
      WriteStringN( fileID, "[TRAIT_ADD]: " + MonsterGetTraitString(monster(i)\trait[tid]) )
    Next
    
    ;All finished with the data file! phew!
    CloseFile( fileID )
    
    ;Export the image
    sprite_x.w = monster(i)\nr -1
    sprite_y.w = sprite_x / 10
    sprite_x = sprite_x % 10
    ClearScreen(0)
    ClipSprite(#SPRITE_TILESET_MONSTER, sprite_x*32, sprite_y*32, 32, 32)
    DisplaySprite(#SPRITE_TILESET_MONSTER, 0, 0 )  
    spriteID.q = GrabSprite(#PB_Any, 0, 0, 32, 32)
    SaveSprite(spriteID, Dir$ + "/" + Name$ + ".png", #PB_ImagePlugin_PNG )
    FreeSprite(spriteID)  
  Next
  
EndProcedure

; -------------------------------------------------------------------------------

; IDE Options = PureBasic 4.60 Beta 1 (Windows - x64)
; CursorPosition = 428
; FirstLine = 420
; Folding = --
; EnableXP
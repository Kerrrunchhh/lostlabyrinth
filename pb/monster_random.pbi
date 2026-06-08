;
; ------------------------------------------------------------
;
;   monster_random.pbi
;   This file handles random monster generation
;
; ------------------------------------------------------------
;
;Private functions
Declare PrintMonsterList()

;Private structures
Structure RandomMonsterStruct
  MonsterID.w
  MinLevel.w
EndStructure

;The random monster tables
Global Dim RandomLandMonsters.RandomMonsterStruct(0)
Global Dim RandomWaterMonsters.RandomMonsterStruct(0)
Global Dim RandomLandAmbushMonsters.RandomMonsterStruct(0)
Global Dim RandomWaterAmbushMonsters.RandomMonsterStruct(0)
Global Dim RandomBoneLurkerMonsters.RandomMonsterStruct(0)
Global Dim RandomUndeadMonsters.RandomMonsterStruct(0)
Global Dim RandomGoblinoidMonsters.RandomMonsterStruct(0)

; ---------------------------------------------------------------------------------------
;This appends a monster to the end of an array and increases the array size if needed.
Procedure AddMonsterToList( Array MonsterList.RandomMonsterStruct(1), MonsterID.w )
  
  ;Increase array size by 1
  If MonsterList(ArraySize(MonsterList()))\MonsterID <> #Null
    ReDim MonsterList(ArraySize(MonsterList()) + 1)
  EndIf
    
  ;Put element in array
  MonsterList( ArraySize(MonsterList()) )\MonsterID = MonsterID
  MonsterList( ArraySize(MonsterList()) )\MinLevel = monster(MonsterID)\minlevel
  
EndProcedure

; ---------------------------------------------------------------------------------------

Procedure InitializeRandomMonsterTables()
  Protected MonsterID.w
  
  ;Build the land and water list
  For monsterID = 1 To ArraySize(monster())-1
        
    ; Does it spawn at all?
    If Not MonsterHasTrait(monsterID, #MONSTERABILITY_NOSPAWN)
      ;Is it a water monster?
      If MonsterHasType( monsterID, #TYPE_WATER )
        AddMonsterToList(RandomWaterMonsters(), MonsterID)
        
        ;Ambush monster?
        If MonsterHasTrait(monsterID, #MONSTERABILITY_HINTERHALT)
          AddMonsterToList(RandomWaterAmbushMonsters(), MonsterID)
        EndIf
        
        ;Nope! It is a land monster
      Else
        AddMonsterToList(RandomLandMonsters(), MonsterID)
        
        ;Ambush monster?
        If MonsterHasTrait(monsterID, #MONSTERABILITY_HINTERHALT)
          AddMonsterToList(RandomLandAmbushMonsters(), MonsterID)
          If MonsterHasTrait(monsterID, #MONSTERABILITY_FLIEGT) ;flying monsters can ambush players over water too
            AddMonsterToList(RandomWaterAmbushMonsters(), MonsterID)
          EndIf
        EndIf
        
        ;Undead monster?
        If MonsterHasType(monsterID, #TYPE_UNDEAD) And Not MonsterHasTrait(monsterID, #MONSTERABILITY_LEADER)
          AddMonsterToList(RandomUndeadMonsters(), MonsterID)
        EndIf
        
        ;Goblinoid?
        If MonsterHasType(monsterID, #TYPE_GOBLINOID) And Not MonsterHasTrait(monsterID, #MONSTERABILITY_LEADER)
          AddMonsterToList(RandomGoblinoidMonsters(), MonsterID)
        EndIf
        
        ;Bone Lurker?
        If MonsterHasTrait(monsterID, #MONSTERABILITY_BONE_LURKER)
          AddMonsterToList(RandomBoneLurkerMonsters(), MonsterID)
        EndIf
      EndIf
      
    EndIf
    
  Next
  
  ;Now sort each list according to dungeon level
  SortStructuredArray(RandomLandMonsters(), #PB_Sort_Ascending, OffsetOf(RandomMonsterStruct\minlevel), #PB_Word)
  SortStructuredArray(RandomWaterMonsters(), #PB_Sort_Ascending, OffsetOf(RandomMonsterStruct\minlevel), #PB_Word)
  SortStructuredArray(RandomLandAmbushMonsters(), #PB_Sort_Ascending, OffsetOf(RandomMonsterStruct\minlevel), #PB_Word)
  SortStructuredArray(RandomWaterAmbushMonsters(), #PB_Sort_Ascending, OffsetOf(RandomMonsterStruct\minlevel), #PB_Word)
  SortStructuredArray(RandomBoneLurkerMonsters(), #PB_Sort_Ascending, OffsetOf(RandomMonsterStruct\minlevel), #PB_Word)
  SortStructuredArray(RandomUndeadMonsters(), #PB_Sort_Ascending, OffsetOf(RandomMonsterStruct\minlevel), #PB_Word)
  SortStructuredArray(RandomGoblinoidMonsters(), #PB_Sort_Ascending, OffsetOf(RandomMonsterStruct\minlevel), #PB_Word)
  
  PrintMonsterList()
  
EndProcedure

; ---------------------------------------------------------------------------------------

Procedure PrintMonsterList()
  CompilerIf #DEBUG_SWITCH_WRITE_LISTS
    
    Protected i.w, level.w
    
    ;Handy macro used to print all data for one specific monster
    Macro PrintMonster( FileID, MonsterID )
      WriteStringN( FileID, "Name: " + Translations(English)\hashmap(monster(MonsterID)\hash) )
      WriteStringN( FileID, "Profile number: " + Str(MonsterID) )
      WriteStringN( FileID, "Dungeon Level: " + Str(monster(MonsterID)\minlevel) )
      WriteStringN( FileID, "Life: " + Str(monster(MonsterID)\life) )
      WriteStringN( FileID, "Damage: " + Str(monster(MonsterID)\staerke) )
      WriteStringN( FileID, "Armor: " + Str(monster(MonsterID)\ruestung) )
      WriteStringN( FileID, "Defence: " + Str(monster(MonsterID)\abwehr) )
      WriteStringN( FileID, "Attack: " + Str(monster(MonsterID)\angriff) )
      WriteStringN( FileID, "Spell Power: " + Str(monster(MonsterID)\spellpower) )
    EndMacro
    
    ;Print detailed debug data about all monsters loaded?
    
    Protected FileID.q = 1
    CreateFile( FileID, "monsterlist.txt" )  
    If IsFile(FileID)
      WriteStringN( FileID, "Land monsters loaded: " + Str(ArraySize(RandomLandMonsters())) )
      WriteStringN( FileID, "Water monsters loaded: " + Str(ArraySize(RandomWaterMonsters())) )
      WriteStringN( FileID, "Ambush monsters loaded (land): " + Str(ArraySize(RandomLandAmbushMonsters())) )
      WriteStringN( FileID, "Ambush monsters loaded (water): " + Str(ArraySize(RandomWaterAmbushMonsters())) )
      WriteStringN( FileID, "Bone lurker monsters loaded: " + Str(ArraySize(RandomBoneLurkerMonsters())) )
      WriteStringN( FileID, "Undead monsters loaded: " + Str(ArraySize(RandomUndeadMonsters())) )
      WriteStringN( FileID, "Goblinoid monsters loaded: " + Str(ArraySize(RandomGoblinoidMonsters())) )
      WriteStringN( FileID, "Total monsters loaded: " + Str(nr_of_monsters_loaded) )
      WriteStringN( FileID, "" )
      
      WriteStringN( FileID, "NEW MONSTERS AT DUNGEON LEVELS" )
      Dim dungeon_level.w(100)
      For i = 1 To nr_of_monsters_loaded
        level = Min( 100, monster(i)\minlevel )
        dungeon_level(level) + 1
      Next
      For i = 1 To 99
        If dungeon_level(i) <> 0
          WriteStringN( FileID, "New monsters at dungeon level " + Str(i) + ": " + Str(dungeon_level(i)) )
        EndIf
      Next
      WriteStringN( FileID, "New monsters above dungeon level 100: " + Str(dungeon_level(100)) )
      
      For i = 0 To ArraySize( RandomLandMonsters() )
        WriteStringN( FileID, "" )
        WriteStringN( FileID, "==Land Monster " + Str(i) + "==" )
        PrintMonster( FileID, RandomLandMonsters(i)\MonsterID )
      Next
      
      For i = 0 To ArraySize( RandomWaterMonsters() )
        WriteStringN( FileID, "" )
        WriteStringN( FileID, "==Water Monster " + Str(i) + "==" )
        PrintMonster( FileID, RandomWaterMonsters(i)\MonsterID )
      Next
      
      CloseFile( FileID )
    EndIf
    
  CompilerEndIf
  
EndProcedure


; ---------------------------------------------------------------------------------------
Procedure RandomMonster( Array MonsterList.RandomMonsterStruct(1), DungeonLevel.w, Ambush.b = #False )
  Protected randomMonsterID.w
  
  Protected index.w, count.w = 0, lowlimit.w = -1
  Dim RandomMonsters.RandomMonsterStruct(ArraySize(MonsterList()))

  For index = 0  To ArraySize(MonsterList()) Step 1
    If MonsterList(index)\MinLevel > DungeonLevel
      Break
    ElseIf Not FindMapElement(Game\ExtinctMonsters(), monster(MonsterList(index)\MonsterID)\hash)
      RandomMonsters(count)\Minlevel = MonsterList(index)\MinLevel
      RandomMonsters(count)\MonsterID = MonsterList(index)\MonsterID
      If lowlimit = -1 And RandomMonsters(count)\Minlevel > DungeonLevel / 3
        lowlimit = count  ;monsters below that are considered too weak 
      EndIf
      count+1
    EndIf
  Next
  
  If count ; we DID find at least 1 valid monster
    count-1 ; selecting from 0 to count 
    If Ambush ;use mychance here to prevent changing ambush via load / save
      If lowlimit >= 0 And MyRand(#CHANCE_MONSTERSPAWN,99) < 75 ;make 3/4 of monsters select above lowlimit IF there are any
        randomMonsterID = RandomMonsters( lowlimit + MyRand(#CHANCE_MONSTERSPAWN,count-lowlimit) )\MonsterID
      Else
        randomMonsterID = RandomMonsters( MyRand(#CHANCE_MONSTERSPAWN,count) )\MonsterID
      EndIf
      ;Return the monster ID
      ProcedureReturn randomMonsterID  
    EndIf
    If lowlimit >= 0 And Random(99) < 75 ;make 3/4 of monsters select above lowlimit IF there are any
      randomMonsterID = RandomMonsters( lowlimit + Random(count-lowlimit) )\MonsterID
    Else
      randomMonsterID = RandomMonsters( Random(count) )\MonsterID
    EndIf

    ;Return the monster ID
    ProcedureReturn randomMonsterID  
  Else
    LOG_DEBUG("No valid monster for RandomMonster generation")
    ;no valid monster found
    ProcedureReturn -1
  EndIf
EndProcedure

; ---------------------------------------------------------------------------------------

Procedure GenerateRandomMonster( Dungeonlevel.w, randomType.b )
  
  Select randomType
    Case #RANDOM_LAND_MONSTER
      ProcedureReturn RandomMonster(RandomLandMonsters(), Dungeonlevel)
      
    Case #RANDOM_AMBUSH_LAND_MONSTER
      ProcedureReturn RandomMonster(RandomLandAmbushMonsters(), Dungeonlevel, #True)
      
    Case #RANDOM_WATER_MONSTER
      ProcedureReturn RandomMonster(RandomWaterMonsters(), Dungeonlevel)
      
    Case #RANDOM_AMBUSH_WATER_MONSTER
      ProcedureReturn RandomMonster(RandomWaterAmbushMonsters(), Dungeonlevel, #True)
      
    Case #RANDOM_BONE_LURKER_MONSTER
      ProcedureReturn RandomMonster(RandomBoneLurkerMonsters(), Dungeonlevel)
      
    Case #RANDOM_UNDEAD_MONSTER
      ProcedureReturn RandomMonster(RandomUndeadMonsters(), Dungeonlevel)
      
    Case #RANDOM_GOBLINOID_MONSTER
      ProcedureReturn RandomMonster(RandomGoblinoidMonsters(), Dungeonlevel)      
  EndSelect
  
  LOG_WARNING("Trying to GenerateRandomMonster with invalid randomType!")
  ProcedureReturn 0
EndProcedure

; ---------------------------------------------------------------------------------------
; Generates monsters from a predefined random table
Procedure GenerateSpecialMonster(level.w,sonderlevel.w)
  Protected monsterID.w = #INVALID_MONSTER_ID  
  
  Select (sonderlevel)
      
      ;Ice cavern
    Case #LEVELTYPE_ICE_CAVERN
      Select(Random(5)+1)
        Case 1: monsterID = GetMonsterIDByName("monsters/stonegolem/")
        Case 2: monsterID = GetMonsterIDByName("monsters/frostdemon/")
        Case 3: monsterID = GetMonsterIDByName("monsters/bluedragon/")
        Case 4: monsterID = GetMonsterIDByName("monsters/icegrapplevines/")
        Case 5: monsterID = GetMonsterIDByName("monsters/icegiant/")
        Case 6: monsterID = GetMonsterIDByName("monsters/mammoth/")
      EndSelect
      
      ;Lava cavern
    Case #LEVELTYPE_LAVA_CAVERN
      Select(Random(8)+1)
        Case 1: monsterID = GetMonsterIDByName("monsters/magmalizard/")
        Case 2: monsterID = GetMonsterIDByName("monsters/purpleworm/")
        Case 3: monsterID = GetMonsterIDByName("monsters/stonegolem/")
        Case 4: monsterID = GetMonsterIDByName("monsters/phoenix/")
        Case 5: monsterID = GetMonsterIDByName("monsters/firedemon/")
        Case 6: monsterID = GetMonsterIDByName("monsters/reddragon/")
        Case 7: monsterID = GetMonsterIDByName("monsters/firegrapplevines/")
        Case 8: monsterID = GetMonsterIDByName("monsters/djinn/")
        Case 9: monsterID = GetMonsterIDByName("monsters/youngreddragon/")
      EndSelect
      
      ; Hall of the Undead
    Case #LEVELTYPE_HALL_OF_THE_DEAD
      monsterID = GenerateRandomMonster( level, #RANDOM_UNDEAD_MONSTER )
      
      ; Goblin caves
    Case #LEVELTYPE_GOBLIN_LAIR
      monsterID = GenerateRandomMonster( level, #RANDOM_GOBLINOID_MONSTER )
      
      ; Diebesnest
    Case #LEVELTYPE_THIEVES_NEST
      Select(Random(6)+1)
        Case 1: monsterID = GetMonsterIDByName("monsters/thief/")
        Case 2: monsterID = GetMonsterIDByName("monsters/ninja/")
        Case 3: monsterID = GetMonsterIDByName("monsters/evilhero/")
        Case 4: monsterID = GetMonsterIDByName("monsters/brigand/")
        Case 5: monsterID = GetMonsterIDByName("monsters/masterthief/")
        Case 6: monsterID = GetMonsterIDByName("monsters/orcthief/")
        Case 7: monsterID = GetMonsterIDByName("monsters/goblinassassin/")
      EndSelect
      
      ; Zentauerwald
    Case #LEVELTYPE_FOREST
      Select (Random(8)+1)
        Case 1: monsterID = GetMonsterIDByName("monsters/darkwolf/")
        Case 2: monsterID = GetMonsterIDByName("monsters/grapplevines/")
        Case 3: monsterID = GetMonsterIDByName("monsters/giantsnake/")
        Case 4: monsterID = GetMonsterIDByName("monsters/giantmosquito/")
        Case 5: monsterID = GetMonsterIDByName("monsters/sabertoothtiger/")
        Case 6: monsterID = GetMonsterIDByName("monsters/unicorn/")
        Case 7: monsterID = GetMonsterIDByName("monsters/centaur/")
        Case 8: monsterID = GetMonsterIDByName("monsters/mammoth/")
        Case 9: monsterID = GetMonsterIDByName("monsters/fox/")
      EndSelect
      
      ; Halle der Illusionen
    Case #LEVELTYPE_HALL_OF_ILLUSIONS
      Select (Random(8)+1)
        Case 1: monsterID = GetMonsterIDByName("monsters/apprenticewizard/")
        Case 2: monsterID = GetMonsterIDByName("monsters/will-o-the-whisp/")
        Case 3: monsterID = GetMonsterIDByName("monsters/invisiblestalker/")
        Case 4: monsterID = GetMonsterIDByName("monsters/witch/")
        Case 5: monsterID = GetMonsterIDByName("monsters/shadow/")
        Case 6: monsterID = GetMonsterIDByName("monsters/phantom/")
        Case 7: monsterID = GetMonsterIDByName("monsters/masterillusionist/")
        Case 8: monsterID = GetMonsterIDByName("monsters/kobold/")
        Case 9: monsterID = GetMonsterIDByName("monsters/djinn/")
      EndSelect
      
      ; Spinnenbau
    Case #LEVELTYPE_SPIDERLAIR
      Select (Random(4)+1)
        Case 1: monsterID = GetMonsterIDByName("monsters/giantspider/")
        Case 2: monsterID = GetMonsterIDByName("monsters/jumpingspider/")
        Case 3: monsterID = GetMonsterIDByName("monsters/tarantula/")
        Case 4: monsterID = GetMonsterIDByName("monsters/giantbirdspider/")
        Case 5: monsterID = GetMonsterIDByName("monsters/giantcrossspider/")
      EndSelect
      
      ; Wueste
    Case #LEVELTYPE_DESERT
      Select (Random(6)+1)
        Case 1: monsterID = GetMonsterIDByName("monsters/vulture/")
        Case 2: monsterID = GetMonsterIDByName("monsters/giantsnake/")
        Case 3: monsterID = GetMonsterIDByName("monsters/giantant/")
        Case 4: monsterID = GetMonsterIDByName("monsters/giantscorpion/")
        Case 5: monsterID = GetMonsterIDByName("monsters/hornedlizard/")
        Case 6: monsterID = GetMonsterIDByName("monsters/sandman/")
        Case 7: monsterID = GetMonsterIDByName("monsters/djinn/")
      EndSelect
      
      ; Archipelago
    Case #LEVELTYPE_ARCHIPEL
      monsterID = GenerateRandomMonster( level, #RANDOM_WATER_MONSTER )
      
      ; Swamp
    Case #LEVELTYPE_SWAMP
      Select (Random(12)+1)
        Case  1: monsterID = GetMonsterIDByName("monsters/grapplevines/")
        Case  2: monsterID = GetMonsterIDByName("monsters/giantsnake/")
        Case  3: monsterID = GetMonsterIDByName("monsters/giantmaggot/")
        Case  4: monsterID = GetMonsterIDByName("monsters/monstrousturtle/")
        Case  5: monsterID = GetMonsterIDByName("monsters/giantlizard/")
        Case  6: monsterID = GetMonsterIDByName("monsters/zombie/")
        Case  7: monsterID = GetMonsterIDByName("monsters/will-o-the-whisp/")
        Case  8: monsterID = GetMonsterIDByName("monsters/giantmosquito/")
        Case  9: monsterID = GetMonsterIDByName("monsters/mummy/")
        Case 10: monsterID = GetMonsterIDByName("monsters/hornedtoad/")
        Case 11: monsterID = GetMonsterIDByName("monsters/poisonousgrapplevines/")
        Case 12: monsterID = GetMonsterIDByName("monsters/poisonoussuffocator/")
        Case 13: monsterID = GetMonsterIDByName("monsters/poisonousbeetle/")
      EndSelect
      
      ; None of the above
    Default
      monsterID = GenerateRandomMonster( level, #RANDOM_LAND_MONSTER )
      
  EndSelect
  
  ProcedureReturn (monsterID)
  
EndProcedure


; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 50
; FirstLine = 46
; Folding = --
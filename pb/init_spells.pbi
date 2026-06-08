; Zauber init

Procedure init_spells()
  LoadingScreen("Initializing spells...")
  
  Protected SpellID.w

   spells(0)\hash = "SPELL_No_Spell"
   spells(0)\cost = 0
   spells(0)\level = 0
   spells(0)\duration = 0
   spells(0)\school = -1
   spells(0)\Icon = 0
  
;--Basic--------------------------------------------------------------------Basic

   SpellID = #SPELL_MOONLIGHT
   spells(SpellID)\hash = "SPELL_Moonlight"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 1
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_BASIC
   spells(SpellID)\Icon = 33
   spells(SpellID)\Light = #True
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_VIEW_INVISIBLE
   spells(SpellID)\hash = "SPELL_View_Invisible"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 2
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_BASIC
   spells(SpellID)\Icon = 131
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_HEAL
   spells(SpellID)\hash = "SPELL_Heal"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 3
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BASIC
   spells(SpellID)\Icon = 35
   spells(SpellID)\weavable = #True
   spells(SpellID)\MaxCastPerLevel = 3
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SHIELD
   spells(SpellID)\hash = "SPELL_Shield"
   spells(SpellID)\cost = 4
   spells(SpellID)\level = 4
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_BASIC
   spells(SpellID)\Icon = 36
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_ARCANE_BOLT
   spells(SpellID)\hash = "SPELL_Arcane_Bolt"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 5
   spells(SpellID)\duration = 0
   spells(SpellID)\Icon = 37
   spells(SpellID)\school = #SCHOOL_BASIC
   spells(SpellID)\weavable = #True
   spells(SpellID)\attack = #True
   spells(SpellID)\min_damage = 3
   spells(SpellID)\max_damage = 4
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SHOW_TRAPS
   spells(SpellID)\hash = "SPELL_Show_Traps"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 6
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BASIC
   spells(SpellID)\Icon = 38
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_DESTROY_TRAP
   spells(SpellID)\hash = "SPELL_Destroy_Trap"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 7
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BASIC
   spells(SpellID)\Icon = 39
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SWORD_TO_PLOUGHSHARE
   spells(SpellID)\hash = "SPELL_Sword_to_Ploughshare"
   spells(SpellID)\cost = 10
   spells(SpellID)\level = 8
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BASIC
   spells(SpellID)\Icon = 40
   spells(SpellID)\weavable = #True
   spells(SpellID)\NeedReagent = #ITEMTYPE_WEAPON
   spells(SpellID)\minValue = 0
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_IDENTIFY
   spells(SpellID)\hash = "SPELL_Identify"
   spells(SpellID)\cost = 5
   spells(SpellID)\level = 9
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BASIC
   spells(SpellID)\Icon = 41
   spells(SpellID)\scroll_chance = 10
   
   SpellID = #SPELL_VORTEX
   spells(SpellID)\hash = "SPELL_Vortex"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 10
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BASIC
   spells(SpellID)\Icon = 42
   spells(SpellID)\weavable = #True
   spells(SpellID)\attack = 1
   spells(SpellID)\min_damage = 4
   spells(SpellID)\max_damage = 5
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_DESTROY_RUNE
   spells(SpellID)\hash = "SPELL_Destroy_Rune"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 11
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BASIC
   spells(SpellID)\Icon = 43
   spells(SpellID)\scroll_chance = 100

   
   SpellID = #SPELL_PRISMATIC_SPRAY
   spells(SpellID)\hash = "SPELL_Prismatic_Spray"
   spells(SpellID)\cost = 10
   spells(SpellID)\level = 15
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BASIC
   spells(SpellID)\Icon = 45
   spells(SpellID)\weavable = #True
   spells(SpellID)\area = 1
   spells(SpellID)\min_damage = 2
   spells(SpellID)\max_damage = 2
   spells(SpellID)\scroll_chance = 100
   
;--Earth-----------------------------------------------------------------------Earth

   SpellID = #SPELL_SENSE_EARTH
   spells(SpellID)\hash = "SPELL_Sense_Earth"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 1
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_EARTH
   spells(SpellID)\Icon = 81
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_EARTHEN_STRENGTH
   spells(SpellID)\hash = "SPELL_Earthen_Strength"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 2
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_EARTH
   spells(SpellID)\Icon = 82
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_DESTROY_GOLEM
   spells(SpellID)\hash = "SPELL_Destroy_Golem"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 3
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_EARTH
   spells(SpellID)\Icon = 84
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_TRAP_ALERT
   spells(SpellID)\hash = "SPELL_Trap_Alert"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 4
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_EARTH
   spells(SpellID)\Icon = 87
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_PORTAL
   spells(SpellID)\hash = "SPELL_Portal"
   spells(SpellID)\cost = 6
   spells(SpellID)\level = 5
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_EARTH
   spells(SpellID)\Icon = 85
   spells(SpellID)\MaxCastPerLevel = 2 * #GLOBAL_SPELL_LIMIT
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_PROTECTION_PETRIFY
   spells(SpellID)\hash = "SPELL_Protection:_Petrification"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 6
   spells(SpellID)\duration = 8
   spells(SpellID)\school = #SCHOOL_EARTH
   spells(SpellID)\Icon = 86
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_BREAK_BOWLDER
   spells(SpellID)\hash = "SPELL_Break_Boulder"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 7
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_EARTH
   spells(SpellID)\Icon = 91
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_PETRIFY
   spells(SpellID)\hash = "SPELL_Petrify"
   spells(SpellID)\cost = 6
   spells(SpellID)\level = 8
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_EARTH
   spells(SpellID)\Icon = 88
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SUMMON_GOLEM
   spells(SpellID)\hash = "SPELL_Summon_Golem"
   spells(SpellID)\cost = 15
   spells(SpellID)\level = 9
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_EARTH
   spells(SpellID)\Icon = 89
   spells(SpellID)\summoning = #CREATURE_GOLEM
   spells(SpellID)\scroll_chance = 10
   
   SpellID = #SPELL_EARTHQUAKE
   spells(SpellID)\hash = "SPELL_Earthquake"
   spells(SpellID)\cost = 4
   spells(SpellID)\level = 10
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_EARTH
   spells(SpellID)\Icon = 90
   spells(SpellID)\weavable = #True
   spells(SpellID)\attack = 1
   spells(SpellID)\min_damage = 1
   spells(SpellID)\max_damage = 2
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_DIG_TREASURE
   spells(SpellID)\hash = "SPELL_Unearth_Treasure"
   spells(SpellID)\cost = 4
   spells(SpellID)\level = 11
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_EARTH
   spells(SpellID)\Icon = 93
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_REMOVE_TRAPS
   spells(SpellID)\hash = "SPELL_Remove_Traps"
   spells(SpellID)\cost = 12
   spells(SpellID)\level = 12
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_EARTH
   spells(SpellID)\Icon = 92
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_STONE_TO_FLESH
   spells(SpellID)\hash = "SPELL_Stone_To_Flesh"
   spells(SpellID)\cost = 10
   spells(SpellID)\level = 13
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_EARTH
   spells(SpellID)\Icon = 95
   spells(SpellID)\weavable = #False
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_STONESKIN
   spells(SpellID)\hash = "SPELL_Stoneskin"
   spells(SpellID)\cost = 6
   spells(SpellID)\level = 14
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_EARTH
   spells(SpellID)\Icon = 94
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
;--Fire----------------------------------------------------------------------Fire
   SpellID = #SPELL_SPARK
   spells(SpellID)\hash = "SPELL_Spark"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 1
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_FIRE
   spells(SpellID)\Icon = 97
   spells(SpellID)\weavable = #True
   spells(SpellID)\attack = 1
   spells(SpellID)\min_damage = 1
   spells(SpellID)\max_damage = 2
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_FIRESHIELD
   spells(SpellID)\hash = "SPELL_Fire_Shield"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 2
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_FIRE
   spells(SpellID)\Icon = 98
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_MAGIC_FLAME
   spells(SpellID)\hash = "SPELL_Magic_Flame"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 3
   spells(SpellID)\duration = 4
   spells(SpellID)\school = #SCHOOL_FIRE
   spells(SpellID)\Icon = 99
   spells(SpellID)\Light = #True
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_FIREBOLT
   spells(SpellID)\hash = "SPELL_Fire_Bolt"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 4
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_FIRE
   spells(SpellID)\Icon = 100
   spells(SpellID)\weavable = 1
   spells(SpellID)\attack = 1
   spells(SpellID)\min_damage = 4
   spells(SpellID)\max_damage = 5
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_BANISH_WATERMONSTER
   spells(SpellID)\hash = "SPELL_Destroy_Watermonster"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 5
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_FIRE
   spells(SpellID)\Icon = 101
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_FLAMEBURST
   spells(SpellID)\hash = "SPELL_Flameburst"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 6
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_FIRE
   spells(SpellID)\Icon = 102
   spells(SpellID)\weavable = #True
   spells(SpellID)\attack = #True
   spells(SpellID)\min_damage = 2
   spells(SpellID)\max_damage = 5
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_LAVA_TO_ROCK
   spells(SpellID)\hash = "SPELL_Lava_to_Rock"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 7
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_FIRE
   spells(SpellID)\Icon = 103
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_DRAGONFIRE
   spells(SpellID)\hash = "SPELL_Dragon_Fire"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 8
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_FIRE
   spells(SpellID)\Icon = 106
   spells(SpellID)\weavable = 1
   spells(SpellID)\attack = 1
   spells(SpellID)\min_damage = 5
   spells(SpellID)\max_damage = 6
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_FIREAURA
   spells(SpellID)\hash = "SPELL_Aura_of_Fire"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 9
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_FIRE
   spells(SpellID)\Icon = 105
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_FIREBALL
   spells(SpellID)\hash = "SPELL_Fireball"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 10
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_FIRE
   spells(SpellID)\Icon = 104
   spells(SpellID)\weavable = 1
   spells(SpellID)\attack = 1
   spells(SpellID)\min_damage = 4
   spells(SpellID)\max_damage = 5
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_FIREELEMENTAL
   spells(SpellID)\hash = "SPELL_Summon_Fire_Elemental"
   spells(SpellID)\cost = 15
   spells(SpellID)\level = 11
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_FIRE
   spells(SpellID)\Icon = 107
   spells(SpellID)\summoning = #CREATURE_FIREELEMENTAL
   spells(SpellID)\scroll_chance = 10
   
   SpellID = #SPELL_SEA_OF_FLAMES
   spells(SpellID)\hash = "SPELL_Sea_of_Flames"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 12
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_FIRE
   spells(SpellID)\Icon = 108
   spells(SpellID)\weavable = #True
   spells(SpellID)\area = 1
   spells(SpellID)\min_damage = 1
   spells(SpellID)\max_damage = 1
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_SOUL_OF_FIRE
   spells(SpellID)\hash = "SPELL_Soul_of_Fire"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 13
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_FIRE
   spells(SpellID)\Icon = 109
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_INFERNO
   spells(SpellID)\hash = "SPELL_Inferno"
   spells(SpellID)\cost = 4
   spells(SpellID)\level = 14
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_FIRE
   spells(SpellID)\Icon = 110
   spells(SpellID)\weavable = #True
   spells(SpellID)\attack = #True
   spells(SpellID)\min_damage = 4
   spells(SpellID)\max_damage = 6
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_ARMAGEDDON
   spells(SpellID)\hash = "SPELL_Armageddon"
   spells(SpellID)\cost = 10
   spells(SpellID)\level = 15
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_FIRE
   spells(SpellID)\Icon = 111
   spells(SpellID)\weavable = #True
   spells(SpellID)\area = #True
   spells(SpellID)\min_damage = 2
   spells(SpellID)\max_damage = 2
   spells(SpellID)\NeedReagent = #PB_Any
   spells(SpellID)\minValue = 100
   spells(SpellID)\MaxCastPerLevel = #GLOBAL_SPELL_LIMIT
   spells(SpellID)\scroll_chance = 100
   
;--Black----------------------------------------------------------------------------------Black

   SpellID = #SPELL_SUMMON_SKELETT
   spells(SpellID)\hash = "SPELL_Summon_Skeleton"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 1
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BLACK
   spells(SpellID)\Icon = 49
   spells(SpellID)\summoning = #CREATURE_SKELETON
   spells(SpellID)\scroll_chance = 10
   
   SpellID = #SPELL_FEAR
   spells(SpellID)\hash = "SPELL_Fear"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 2
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BLACK
   spells(SpellID)\Icon = 50
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_DEAD_MANS_GOLD
   spells(SpellID)\hash = "SPELL_Dead_Man's_Gold"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 3
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BLACK
   spells(SpellID)\Icon = 51
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_BATSHAPE
   spells(SpellID)\hash = "SPELL_Bat_Shape"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 4
   spells(SpellID)\duration = 4
   spells(SpellID)\school = #SCHOOL_BLACK
   spells(SpellID)\Icon = 52
   spells(SpellID)\weavable = 1
   spells(SpellID)\shapechanging = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_BATSHAPE_VAMPIRE
   spells(SpellID)\hash = "SPELL_Bat_Shape"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 0
   spells(SpellID)\duration = 10
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 271
   spells(SpellID)\shapechanging = 1
   spells(SpellID)\scroll_chance = 0
   spells(SpellID)\MaxCastPerLevel = 4
  
   SpellID = #SPELL_SUMMON_TODESRITTER
   spells(SpellID)\hash = "SPELL_Summon_Deathknight"
   spells(SpellID)\cost = 7
   spells(SpellID)\level = 5
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BLACK
   spells(SpellID)\Icon = 54
   spells(SpellID)\summoning = #CREATURE_DEATH_KNIGHT
   spells(SpellID)\scroll_chance = 10
   
   SpellID = #SPELL_DRAIN_LIFE
   spells(SpellID)\hash = "SPELL_Drain_Life"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 6
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BLACK
   spells(SpellID)\Icon = 53
   spells(SpellID)\weavable = 1
   spells(SpellID)\attack = 1
   spells(SpellID)\min_damage = 1
   spells(SpellID)\max_damage = 2
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SUMMON_MUMMY
   spells(SpellID)\hash = "SPELL_Summon_Mummy"
   spells(SpellID)\cost = 12
   spells(SpellID)\level = 7
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BLACK
   spells(SpellID)\Icon = 56
   spells(SpellID)\summoning = #CREATURE_MUMMY
   spells(SpellID)\scroll_chance = 10
   
   SpellID = #SPELL_DARK_MANA
   spells(SpellID)\hash = "SPELL_Dark_Mana"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 8
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BLACK
   spells(SpellID)\Icon = 55
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_WITHER
   spells(SpellID)\hash = "SPELL_Wither"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 9
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BLACK
   spells(SpellID)\Icon = 57
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SUMMON_DEMON
   spells(SpellID)\hash = "SPELL_Summon_Demon"
   spells(SpellID)\cost = 30
   spells(SpellID)\level = 10
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BLACK
   spells(SpellID)\Icon = 58
   spells(SpellID)\summoning = #CREATURE_DEMON
   spells(SpellID)\MaxCastPerLevel = 1
   spells(SpellID)\scroll_chance = 5
   
   SpellID = #SPELL_VAMPIRIC_AURA
   spells(SpellID)\hash = "SPELL_Vampiric_Aura"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 11
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_BLACK
   spells(SpellID)\Icon = 59
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_WORD_OF_DEATH
   spells(SpellID)\hash = "SPELL_Word_of_Death"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 12
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BLACK
   spells(SpellID)\Icon = 60
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_CLOUD_OF_DEATH
   spells(SpellID)\hash = "SPELL_Cloud_of_Death"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 13
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BLACK
   spells(SpellID)\Icon = 61
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_CHEAT_DEATH
   spells(SpellID)\hash = "SPELL_Cheat_Death"
   spells(SpellID)\cost = 10
   spells(SpellID)\level = 14
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_BLACK
   spells(SpellID)\Icon = 62
   spells(SpellID)\NeedReagent = #ITEMTYPE_EMERALD
   spells(SpellID)\minValue = 0
   spells(SpellID)\scroll_chance = 0

   SpellID = #SPELL_GENOCIDE
   spells(SpellID)\hash = "SPELL_Genocide"
   spells(SpellID)\cost = 30
   spells(SpellID)\level = 15
   spells(SpellID)\school = #SCHOOL_BLACK
   spells(SpellID)\Icon = 26
   spells(SpellID)\NeedReagent = #PB_Any
   spells(SpellID)\minValue = 200
   spells(SpellID)\MaxCastPerLevel = #GLOBAL_SPELL_LIMIT
   spells(SpellID)\scroll_chance = 100
   
;--Druid-----------------------------------------------------------------------------------Druid

   SpellID = #SPELL_MAGIC_APPLE
   spells(SpellID)\hash = "SPELL_Magic_Apple"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 1
   spells(SpellID)\duration = 4
   spells(SpellID)\school = #SCHOOL_DRUID
   spells(SpellID)\Icon = 65
   spells(SpellID)\MaxCastPerLevel = 2
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_BANISH_ANIMALS
   spells(SpellID)\hash = "SPELL_Banish_Animals"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 2
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_DRUID
   spells(SpellID)\Icon = 66
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_BIRDSHAPE
   spells(SpellID)\hash = "SPELL_Bird_Shape"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 3
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_DRUID
   spells(SpellID)\Icon = 67
   spells(SpellID)\weavable = #True
   spells(SpellID)\shapechanging = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SWARM
   spells(SpellID)\hash = "SPELL_Insect_Swarm"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 4
   spells(SpellID)\duration = 1
   spells(SpellID)\school = #SCHOOL_DRUID
   spells(SpellID)\Icon = 76
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_DESTROY_PLANT
   spells(SpellID)\hash = "SPELL_Destroy_Plant"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 5
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_DRUID
   spells(SpellID)\Icon = 72
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_WOLFSHAPE
   spells(SpellID)\hash = "SPELL_Wolf_Shape"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 6
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_DRUID
   spells(SpellID)\Icon = 70
   spells(SpellID)\weavable = #True
   spells(SpellID)\shapechanging = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SUMMON_SATYR
   spells(SpellID)\hash = "SPELL_Summon_Satyr"
   spells(SpellID)\cost = 15
   spells(SpellID)\level = 7
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_DRUID
   spells(SpellID)\Icon = 71
   spells(SpellID)\summoning = #CREATURE_SATYR
   spells(SpellID)\scroll_chance = 10
   
   SpellID = #SPELL_NEUTRALIZE_POISON
   spells(SpellID)\hash = "SPELL_Neutralize_Poison"
   spells(SpellID)\cost = 5
   spells(SpellID)\level = 8
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_DRUID
   spells(SpellID)\Icon = 73
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_CALM
   spells(SpellID)\hash = "SPELL_Calm"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 9
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_DRUID
   spells(SpellID)\Icon = 69
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_TALK_TO_ANIMALS
   spells(SpellID)\hash = "SPELL_Talk_with_Animals"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 11
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_DRUID
   spells(SpellID)\Icon = 77
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_REGENERATION
   spells(SpellID)\hash = "SPELL_Regeneration"
   spells(SpellID)\cost = 12
   spells(SpellID)\level = 12
   spells(SpellID)\duration = 2
   spells(SpellID)\school = #SCHOOL_DRUID
   spells(SpellID)\Icon = 75
   spells(SpellID)\weavable = 1
   spells(SpellID)\MaxCastPerLevel = 3
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SUMMON_ELDER_FAY
   spells(SpellID)\hash = "SPELL_Summon_Elder_Fay"
   spells(SpellID)\cost = 30
   spells(SpellID)\level = 13
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_DRUID
   spells(SpellID)\Icon = 78
   spells(SpellID)\summoning = #CREATURE_ELDER_FAY
   spells(SpellID)\scroll_chance = 10
   
   SpellID = #SPELL_PESTILENCE
   spells(SpellID)\hash = "SPELL_Pestilence"
   spells(SpellID)\cost = 10
   spells(SpellID)\level = 14
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_DRUID
   spells(SpellID)\Icon = 63
   spells(SpellID)\weavable = #True
   spells(SpellID)\area = #True
   spells(SpellID)\NeedReagent = #PB_Any
   spells(SpellID)\minValue = 50
   spells(SpellID)\min_damage = 1
   spells(SpellID)\max_damage = 2
   spells(SpellID)\MaxCastPerLevel = #GLOBAL_SPELL_LIMIT
   spells(SpellID)\scroll_chance = 10
   
   SpellID = #SPELL_REINCARNATION
   spells(SpellID)\hash = "SPELL_Reincarnation"
   spells(SpellID)\cost = 20
   spells(SpellID)\level = 15
   spells(SpellID)\duration = 4
   spells(SpellID)\school = #SCHOOL_DRUID
   spells(SpellID)\Icon = 79
   spells(SpellID)\weavable = #True
   spells(SpellID)\MaxCastPerLevel = 1
   spells(SpellID)\NeedReagent = #PB_Any 
   spells(SpellID)\minValue = 50
   spells(SpellID)\scroll_chance = 100
   
;--White----------------------------------------------------------------------------------White
   SpellID = #SPELL_EASE_PAIN
   spells(SpellID)\hash = "SPELL_Ease_Pain"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 1
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WHITE
   spells(SpellID)\Icon = 225
   spells(SpellID)\weavable = #True
   spells(SpellID)\MaxCastPerLevel = 3
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_BANISH_UNDEAD
   spells(SpellID)\hash = "SPELL_Banish_Undead"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 2
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WHITE
   spells(SpellID)\Icon = 226
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_WHITE_PROTECTION
   spells(SpellID)\hash = "SPELL_White_Protection"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 3
   spells(SpellID)\duration = 10
   spells(SpellID)\school = #SCHOOL_WHITE
   spells(SpellID)\Icon = 227
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_CURE_POISON
   spells(SpellID)\hash = "SPELL_Heal_Poison"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 4
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WHITE
   spells(SpellID)\Icon = 228
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_HEAL_DISEASE
   spells(SpellID)\hash = "SPELL_Heal_Disease"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 5
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WHITE
   spells(SpellID)\Icon = 229
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_POISON_PROTECTION
   spells(SpellID)\hash = "SPELL_Poison_Protection"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 6
   spells(SpellID)\duration = 4
   spells(SpellID)\school = #SCHOOL_WHITE
   spells(SpellID)\Icon = 230
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_FIND_SANCTUM
   spells(SpellID)\hash = "SPELL_Find_Sanctum"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 7
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WHITE
   spells(SpellID)\Icon = 232
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_BREAK_CURSE
   spells(SpellID)\hash = "SPELL_Remove_Curses"
   spells(SpellID)\cost = 12
   spells(SpellID)\level = 8
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WHITE
   spells(SpellID)\Icon = 233
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_HEAL_OTHERS
   spells(SpellID)\hash = "SPELL_Heal_Others"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 9
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WHITE
   spells(SpellID)\Icon = 231
   spells(SpellID)\weavable = #True
   spells(SpellID)\MaxCastPerLevel = 3
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_TRUE_HEALING
   spells(SpellID)\hash = "SPELL_True_Healing"
   spells(SpellID)\cost = 7
   spells(SpellID)\level = 10
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WHITE
   spells(SpellID)\Icon = 234
   spells(SpellID)\MaxCastPerLevel = 3
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SUMMON_ANGEL
   spells(SpellID)\hash = "SPELL_Summon_Angel"
   spells(SpellID)\cost = 30
   spells(SpellID)\level = 11
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WHITE
   spells(SpellID)\Icon = 235
   spells(SpellID)\summoning = #CREATURE_ANGEL
   spells(SpellID)\scroll_chance = 10
   
   SpellID = #SPELL_REMOVE_OTHERS_POISON
   spells(SpellID)\hash = "SPELL_Cure_Poison_of_Others"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 12
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WHITE
   spells(SpellID)\Icon = 236
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_BREAK_OTHERS_CURSES
   spells(SpellID)\hash = "SPELL_Break_Curse_of_Others"
   spells(SpellID)\cost = 15
   spells(SpellID)\level = 13
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WHITE
   spells(SpellID)\Icon = 237
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_EXORCISM
   spells(SpellID)\hash = "SPELL_Exorcism"
   spells(SpellID)\cost = 4
   spells(SpellID)\level = 14
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WHITE
   spells(SpellID)\Icon = 238
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_RESURRECTION
   spells(SpellID)\hash = "SPELL_Resurrection"
   spells(SpellID)\cost = 5
   spells(SpellID)\level = 15
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WHITE
   spells(SpellID)\Icon = 239
   spells(SpellID)\MaxCastPerLevel = 1
   spells(SpellID)\scroll_chance = 100
   
;--Bard Songs------------------------------------------------------------------------Bard Songs
   SpellID = #SPELL_SONG_OF_TRAVELS
   spells(SpellID)\hash = "SPELL_Song_of_Travels"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 1
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = #SCHOOL_BARD
   spells(SpellID)\Icon = 17
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_SONG_OF_BATTLES
   spells(SpellID)\hash = "SPELL_Song_of_Battle"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 2
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = #SCHOOL_BARD
   spells(SpellID)\Icon = 18
   spells(SpellID)\scroll_chance = 0

   SpellID = #SPELL_SONG_OF_HOPE
   spells(SpellID)\hash = "SPELL_Song_of_Hope"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 3
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = #SCHOOL_BARD
   spells(SpellID)\Icon = 19
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_GHOSTDANCE
   spells(SpellID)\hash = "SPELL_Dance_of_Ghosts"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 4
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = #SCHOOL_BARD
   spells(SpellID)\Icon = 24
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_SONG_OF_DEATH
   spells(SpellID)\hash = "SPELL_Song_of_Death"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 5
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = #SCHOOL_BARD
   spells(SpellID)\Icon = 21
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_SONG_OF_MAGIC
   spells(SpellID)\hash = "SPELL_Song_of_Magic"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 7
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = #SCHOOL_BARD
   spells(SpellID)\Icon = 22
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_SONG_OF_PROTECTION
   spells(SpellID)\hash = "SPELL_Song_of_Protection"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 9
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = #SCHOOL_BARD
   spells(SpellID)\Icon = 25
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_SONG_OF_LONELINESS
   spells(SpellID)\hash = "SPELL_Song_of_Loneliness"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 10
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = #SCHOOL_BARD
   spells(SpellID)\Icon = 20
   spells(SpellID)\scroll_chance = 0

   SpellID = #SPELL_SONG_OF_WEALTH
   spells(SpellID)\hash = "SPELL_Song_of_Wealth"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 11
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = #SCHOOL_BARD
   spells(SpellID)\Icon = 27
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_LULLABY_OF_SLEEP
   spells(SpellID)\hash = "SPELL_Lullaby_of_Sleep"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 13
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = #SCHOOL_BARD
   spells(SpellID)\Icon = 29
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_SONG_OF_LIFE
   spells(SpellID)\hash = "SPELL_Song_of_Life"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 14
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = #SCHOOL_BARD
   spells(SpellID)\Icon = 23
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_HYMN_OF_DEATH
   spells(SpellID)\hash = "SPELL_Hymn_of_Death"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 15
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = #SCHOOL_BARD
   spells(SpellID)\Icon = 31
   spells(SpellID)\scroll_chance = 0
   
   ;--Air--------------------------------------------------------------------------------------Air
   SpellID = #SPELL_HELPFUL_WINDS
   spells(SpellID)\hash = "SPELL_Helpful_Winds"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 1
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_AIR
   spells(SpellID)\Icon = 3
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_FEATHERFALL
   spells(SpellID)\hash = "SPELL_Featherfall"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 2
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_AIR
   spells(SpellID)\Icon = 2
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_WHIRLWIND
   spells(SpellID)\hash = "SPELL_Whirlwind"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 3
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_AIR
   spells(SpellID)\Icon = 5
   spells(SpellID)\weavable = #True
   spells(SpellID)\attack = #True
   spells(SpellID)\min_damage = 2
   spells(SpellID)\max_damage = 2
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_WARD_AGAINST_MISSILES
   spells(SpellID)\hash = "SPELL_Ward_Against_Missiles"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 4
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_AIR
   spells(SpellID)\Icon = 4
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
  SpellID = #SPELL_PROTECTION_LIGHTNING
   spells(SpellID)\hash = "SPELL_Protection:_Lightning"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 5
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_AIR
   spells(SpellID)\Icon = 216
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SUMMON_BIRD
   spells(SpellID)\hash = "SPELL_Summon_Bird"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 6
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_AIR
   spells(SpellID)\Icon = 6
   spells(SpellID)\summoning = #CREATURE_BIRD
   spells(SpellID)\scroll_chance = 10
   
   SpellID = #SPELL_LIGHTNING_BOLT
   spells(SpellID)\hash = "SPELL_Lightning_Bolt"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 7
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_AIR
   spells(SpellID)\Icon = 9
   spells(SpellID)\weavable = #True
   spells(SpellID)\attack = #True
   spells(SpellID)\min_damage = 1
   spells(SpellID)\max_damage = 5
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_FLY
   spells(SpellID)\hash = "SPELL_Fly"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 8
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_AIR
   spells(SpellID)\Icon = 8
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_CALL_WINDS
   spells(SpellID)\hash = "SPELL_Call_Winds"
   spells(SpellID)\cost = 4
   spells(SpellID)\level = 9
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_AIR
   spells(SpellID)\Icon = 1
   spells(SpellID)\weavable = #True
   spells(SpellID)\attack = #True
   spells(SpellID)\min_damage = 2
   spells(SpellID)\max_damage = 2
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_BLOW_AWAY
   spells(SpellID)\hash = "SPELL_Blow_Away"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 10
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_AIR
   spells(SpellID)\Icon = 10
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_VACUUM
   spells(SpellID)\hash = "SPELL_Vacuum"
   spells(SpellID)\cost = 5
   spells(SpellID)\level = 11
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_AIR
   spells(SpellID)\Icon = 11
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_DISINTEGRATION
   spells(SpellID)\hash = "SPELL_Disintegration"
   spells(SpellID)\cost = 5
   spells(SpellID)\level = 12
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_AIR
   spells(SpellID)\Icon = 12
   spells(SpellID)\attack = #True
   spells(SpellID)\min_damage = 6
   spells(SpellID)\max_damage = 7
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_HURRICANE
   spells(SpellID)\hash = "SPELL_Hurricane"
   spells(SpellID)\cost = 5
   spells(SpellID)\level = 13
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_AIR
   spells(SpellID)\Icon = 13
   spells(SpellID)\weavable = #True
   spells(SpellID)\attack = #True
   spells(SpellID)\area = #True
   spells(SpellID)\min_damage = 1
   spells(SpellID)\max_damage = 1
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_WINDMASTER
   spells(SpellID)\hash = "SPELL_Wind_Master"
   spells(SpellID)\cost = 4
   spells(SpellID)\level = 14
   spells(SpellID)\duration = 4
   spells(SpellID)\school = #SCHOOL_AIR
   spells(SpellID)\Icon = 14
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_DISINTEGRATION_FIELD
   spells(SpellID)\hash = "SPELL_Disintegration_Field"
   spells(SpellID)\cost = 9
   spells(SpellID)\level = 15
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_AIR
   spells(SpellID)\Icon = 15
   spells(SpellID)\attack = #True
   spells(SpellID)\min_damage = 6
   spells(SpellID)\max_damage = 7
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
;--Illusion----------------------------------------------------------------------------Illusion
   
   SpellID = #SPELL_BLIND
   spells(SpellID)\hash = "SPELL_Blind"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 1
   spells(SpellID)\duration = 4
   spells(SpellID)\school = #SCHOOL_ILLUSION
   spells(SpellID)\Icon = 139
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_WILL_OF_THE_WHIP
   spells(SpellID)\hash = "SPELL_Will-of-the-Whisp"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 2
   spells(SpellID)\duration = 4
   spells(SpellID)\school = #SCHOOL_ILLUSION
   spells(SpellID)\Icon = 130
   spells(SpellID)\Light = #True
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_ILLUSION
   spells(SpellID)\hash = "SPELL_Illusion"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 3
   spells(SpellID)\duration = 4
   spells(SpellID)\school = #SCHOOL_ILLUSION
   spells(SpellID)\Icon = 135
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SLEEP
   spells(SpellID)\hash = "SPELL_Sleep"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 4
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_ILLUSION
   spells(SpellID)\Icon = 129
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_TELEKINESIS
   spells(SpellID)\hash = "SPELL_Telekinesis"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 6
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_ILLUSION
   spells(SpellID)\Icon = 134
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_CHARM
   spells(SpellID)\hash = "SPELL_Charm"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 7
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_ILLUSION
   spells(SpellID)\Icon = 211
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_INVISIBILITY
   spells(SpellID)\hash = "SPELL_Invisibility"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 8
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_ILLUSION
   spells(SpellID)\Icon = 138
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_MIDAS_TOUCH
   spells(SpellID)\hash = "SPELL_Midas_Touch"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 10
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_ILLUSION
   spells(SpellID)\Icon = 133
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SENSE_TRAPS
   spells(SpellID)\hash = "SPELL_Sense_Traps"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 11
   spells(SpellID)\duration = 10
   spells(SpellID)\school = #SCHOOL_ILLUSION
   spells(SpellID)\Icon = 132
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_COUNTERSPELL
   spells(SpellID)\hash = "SPELL_Counterspell"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 12
   spells(SpellID)\duration = 3
   spells(SpellID)\school = #SCHOOL_ILLUSION
   spells(SpellID)\Icon = 140
   spells(SpellID)\weavable = #True
   spells(SpellID)\attack = #True
   spells(SpellID)\min_damage = 1
   spells(SpellID)\max_damage = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_NIGHTMARE
   spells(SpellID)\hash = "SPELL_Nightmare"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 13
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_ILLUSION
   spells(SpellID)\Icon = 141
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_DOPPELGANGER
   spells(SpellID)\hash = "SPELL_Doppelganger"
   spells(SpellID)\cost = 15
   spells(SpellID)\level = 14
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_ILLUSION
   spells(SpellID)\Icon = 142
   spells(SpellID)\summoning = #CREATURE_DOPPELGANGER
   spells(SpellID)\scroll_chance = 10
   
   SpellID = #SPELL_SUMMON_DJINNI
   spells(SpellID)\hash = "SPELL_Conjure_Djinni"
   spells(SpellID)\cost = 15
   spells(SpellID)\level = 15
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_ILLUSION
   spells(SpellID)\Icon = 143
   spells(SpellID)\summoning = #CREATURE_DJINNI
   spells(SpellID)\NeedReagent = #PB_Any
   spells(SpellID)\minValue = 50
   spells(SpellID)\scroll_chance = 10

;--High------------------------------------------------------------------------------------High
   SpellID = #SPELL_CHAOS
   spells(SpellID)\hash = "SPELL_Chaos"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 1
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_HIGH
   spells(SpellID)\Icon = 113
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_TERMINUS
   spells(SpellID)\hash = "SPELL_Dispell_Magic"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 2
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_HIGH
   spells(SpellID)\Icon = 114
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SUMMON_HOMUNKULUS
   spells(SpellID)\hash = "SPELL_Summon_Homunkulus"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 3
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_HIGH
   spells(SpellID)\Icon = 115
   spells(SpellID)\summoning = #CREATURE_HOMUNKULUS
   spells(SpellID)\scroll_chance = 10
   
   SpellID = #SPELL_EXTEND_2
   spells(SpellID)\hash = "SPELL_Stabilize"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 4
   spells(SpellID)\duration = #META_MAGIC
   spells(SpellID)\school = #SCHOOL_HIGH
   spells(SpellID)\Icon = 116
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_WARD_AGAINST_MAGIC
   spells(SpellID)\hash = "SPELL_Ward_Against_Magic"
   spells(SpellID)\cost = 5
   spells(SpellID)\level = 5
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_HIGH
   spells(SpellID)\Icon = 117
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_FORK
   spells(SpellID)\hash = "SPELL_Fork"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 6
   spells(SpellID)\duration = #META_MAGIC
   spells(SpellID)\school = #SCHOOL_HIGH
   spells(SpellID)\Icon = 118
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_TUNNEL
   spells(SpellID)\hash = "SPELL_Tunnel"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 7
   spells(SpellID)\duration = #META_MAGIC
   spells(SpellID)\school = #SCHOOL_HIGH
   spells(SpellID)\Icon = 119
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_FIND_NEXUS
   spells(SpellID)\hash = "SPELL_Find_Nexus"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 8
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_HIGH
   spells(SpellID)\Icon = 120
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_PENETRATION
   spells(SpellID)\hash = "SPELL_Penetration"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 10
   spells(SpellID)\duration = #META_MAGIC
   spells(SpellID)\school = #SCHOOL_HIGH
   spells(SpellID)\Icon = 122
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_QUICKSPELL
   spells(SpellID)\hash = "SPELL_Quickening"
   spells(SpellID)\cost = 5
   spells(SpellID)\level = 11
   spells(SpellID)\duration = #META_MAGIC
   spells(SpellID)\school = #SCHOOL_HIGH
   spells(SpellID)\Icon = 124
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_EXTEND
   spells(SpellID)\hash = "SPELL_Extend"
   spells(SpellID)\cost = 6
   spells(SpellID)\level = 12
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_HIGH
   spells(SpellID)\Icon = 123
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_MIGHT
   spells(SpellID)\hash = "SPELL_Might"
   spells(SpellID)\cost = 8
   spells(SpellID)\level = 13
   spells(SpellID)\duration = 1
   spells(SpellID)\school = #SCHOOL_HIGH
   spells(SpellID)\Icon = 125
   spells(SpellID)\weavable = #True
   spells(SpellID)\MaxCastPerLevel = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SYPHON
   spells(SpellID)\hash = "SPELL_Syphon"
   spells(SpellID)\cost = 10
   spells(SpellID)\level = 14
   spells(SpellID)\duration = 4
   spells(SpellID)\school = #SCHOOL_HIGH
   spells(SpellID)\Icon = 126
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_NEXUS
   spells(SpellID)\hash = "SPELL_Nexus"
   spells(SpellID)\cost = 15
   spells(SpellID)\level = 15
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_HIGH
   spells(SpellID)\Icon = 127
   spells(SpellID)\MaxCastPerLevel = #GLOBAL_SPELL_LIMIT
   spells(SpellID)\NeedReagent = #PB_Any
   spells(SpellID)\minValue = 40
   spells(SpellID)\scroll_chance = 40

   
;--Star------------------------------------------------------------------------------------Star
   SpellID = #SPELL_STARLIGHT
   spells(SpellID)\hash = "SPELL_Starlight"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 1
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_STAR
   spells(SpellID)\Icon = 145
   spells(SpellID)\Light = #True
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_LUCK_SPELL
   spells(SpellID)\hash = "SPELL_Luck_Spell"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 2
   spells(SpellID)\duration = 4
   spells(SpellID)\school = #SCHOOL_STAR
   spells(SpellID)\Icon = 148
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_POLARLIGHT
   spells(SpellID)\hash = "SPELL_Polar_Light"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 3
   spells(SpellID)\duration = 10
   spells(SpellID)\school = #SCHOOL_STAR
   spells(SpellID)\Icon = 147
   spells(SpellID)\Light = #True
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_COSMIC_BLAST
   spells(SpellID)\hash = "SPELL_Cosmic_Blast"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 4
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_STAR
   spells(SpellID)\Icon = 150
   spells(SpellID)\weavable = #True
   spells(SpellID)\attack = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SUNLIGHT
   spells(SpellID)\hash = "SPELL_Sunlight"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 5
   spells(SpellID)\duration = 15
   spells(SpellID)\school = #SCHOOL_STAR
   spells(SpellID)\Icon = 149
   spells(SpellID)\Light = #True
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
      
   SpellID = #SPELL_AURORA
   spells(SpellID)\hash = "SPELL_Aurora"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 6
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_STAR
   spells(SpellID)\Icon = 146
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SUMMON_STARFAERIE
   spells(SpellID)\hash = "SPELL_Summon_Star_Fairy"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 7
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_STAR
   spells(SpellID)\Icon = 151
   spells(SpellID)\summoning = #CREATURE_STARFEARIE
   spells(SpellID)\scroll_chance = 10
   
   SpellID = #SPELL_TRUE_LIGHT
   spells(SpellID)\hash = "SPELL_True_Light"
   spells(SpellID)\cost = 4
   spells(SpellID)\level = 8
   spells(SpellID)\duration = 4
   spells(SpellID)\school = #SCHOOL_STAR
   spells(SpellID)\Icon = 152
   spells(SpellID)\Light = #False
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 40
   
   SpellID = #SPELL_STARSIGHT
   spells(SpellID)\hash = "SPELL_Starsight"
   spells(SpellID)\cost = 10
   spells(SpellID)\level = 9
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_STAR
   spells(SpellID)\Icon = 153
   ;spells(SpellID)\MaxCastPerLevel = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_METEOR
   spells(SpellID)\hash = "SPELL_Meteor"
   spells(SpellID)\cost = 5
   spells(SpellID)\level = 10
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_STAR
   spells(SpellID)\Icon = 154
   spells(SpellID)\weavable = #True
   spells(SpellID)\attack = #True
   spells(SpellID)\min_damage = 4
   spells(SpellID)\max_damage = 5
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_BLESSINGS_OF_THE_STARS
   spells(SpellID)\hash = "SPELL_Blessing_of_the_Stars"
   spells(SpellID)\cost = 4
   spells(SpellID)\level = 11
   spells(SpellID)\duration = 4
   spells(SpellID)\school = #SCHOOL_STAR
   spells(SpellID)\Icon = 155
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_STARFIRE
   spells(SpellID)\hash = "SPELL_Starfire"
   spells(SpellID)\cost = 7
   spells(SpellID)\level = 12
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_STAR
   spells(SpellID)\Icon = 156
   spells(SpellID)\weavable = 1
   spells(SpellID)\area = 1
   spells(SpellID)\min_damage = 3
   spells(SpellID)\max_damage = 3
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_VANISH
   spells(SpellID)\hash = "SPELL_Vanish"
   spells(SpellID)\cost = 8
   spells(SpellID)\level = 13
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_STAR
   spells(SpellID)\Icon = 136
   spells(SpellID)\MaxCastPerLevel = 5
   spells(SpellID)\scroll_chance = 100
  
   SpellID = #SPELL_STAR_MONEY
   spells(SpellID)\hash = "SPELL_Star_Money"
   spells(SpellID)\cost = 10
   spells(SpellID)\level = 14
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_STAR
   spells(SpellID)\MaxCastPerLevel = #GLOBAL_SPELL_LIMIT
   spells(SpellID)\Icon = 158
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_TRANSMIGRATION
   spells(SpellID)\hash = "SPELL_Transmigration"
   spells(SpellID)\cost = 30
   spells(SpellID)\level = 15
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_STAR
   spells(SpellID)\Icon = 47
   spells(SpellID)\NeedReagent = #PB_Any
   spells(SpellID)\minValue = 30
   spells(SpellID)\MaxCastPerLevel = 1
   spells(SpellID)\scroll_chance = 1
   
;--Water----------------------------------------------------------------------------------Water
   SpellID = #SPELL_REFRESH
   spells(SpellID)\hash = "SPELL_Refresh"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 1
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WATER
   spells(SpellID)\Icon = 241
   spells(SpellID)\MaxCastPerLevel = 2
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_ICESHIELD
   spells(SpellID)\hash = "SPELL_Ice_Shield"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 2
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_WATER
   spells(SpellID)\Icon = 242
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_BANISH_FIRE
   spells(SpellID)\hash = "SPELL_Banish_Fire"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 3
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WATER
   spells(SpellID)\Icon = 243
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_FROSTBOLT
   spells(SpellID)\hash = "SPELL_Frost_Bolt"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 4
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WATER
   spells(SpellID)\Icon = 244
   spells(SpellID)\weavable = 1
   spells(SpellID)\attack = 1
   spells(SpellID)\min_damage = 4
   spells(SpellID)\max_damage = 5
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_WALK_ON_WATER
   spells(SpellID)\hash = "SPELL_Walk_on_Water"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 5
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_WATER
   spells(SpellID)\Icon = 245
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_FREEZE_WATER
   spells(SpellID)\hash = "SPELL_Freeze_Water"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 6
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WATER
   spells(SpellID)\Icon = 246
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_BREATH_OF_WINTER
   spells(SpellID)\hash = "SPELL_Breath_of_Winter"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 7
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_WATER
   spells(SpellID)\Icon = 247
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_ETERNAL_WINTER
   spells(SpellID)\hash = "SPELL_Eternal_Winter"
   spells(SpellID)\cost = 6
   spells(SpellID)\level = 8
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WATER
   spells(SpellID)\Icon = 248
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_DEHYDRATION
   spells(SpellID)\hash = "SPELL_Dehydration"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 10
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WATER
   spells(SpellID)\Icon = 250
   spells(SpellID)\weavable = 1
   spells(SpellID)\attack = 1
   spells(SpellID)\min_damage = 4
   spells(SpellID)\max_damage = 5
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_WATERELEMENTAL
   spells(SpellID)\hash = "SPELL_Summon_Water_Elemental"
   spells(SpellID)\cost = 15
   spells(SpellID)\level = 11
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WATER
   spells(SpellID)\Icon = 251
   spells(SpellID)\summoning = #CREATURE_WATERELEMENTAL
   spells(SpellID)\scroll_chance = 10
   
   SpellID = #SPELL_RAIN
   spells(SpellID)\hash = "SPELL_Rain"
   spells(SpellID)\cost = 5
   spells(SpellID)\level = 12
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WATER
   spells(SpellID)\Icon = 252
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_TIDAL_WAVE
   spells(SpellID)\hash = "SPELL_Tidal_Wave"
   spells(SpellID)\cost = 9
   spells(SpellID)\level = 13
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WATER
   spells(SpellID)\Icon = 249
   spells(SpellID)\weavable = 1
   spells(SpellID)\area = 1
   spells(SpellID)\min_damage = 2
   spells(SpellID)\max_damage = 2
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_CALL_OF_THE_SIREN
   spells(SpellID)\hash = "SPELL_Call_of_the_Siren"
   spells(SpellID)\cost = 6
   spells(SpellID)\level = 15
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WATER
   spells(SpellID)\Icon = 254
   spells(SpellID)\scroll_chance = 100
   
;--Witchcraft---------------------------------------------------------------------Witchcraft
   SpellID = #SPELL_MONSTEREYE
   spells(SpellID)\hash = "SPELL_Monster_Eye"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 1
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_WITCH
   spells(SpellID)\Icon = 209
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_CATSHAPE
   spells(SpellID)\hash = "SPELL_Cat_Shape"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 2
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_WITCH
   spells(SpellID)\Icon = 210
   spells(SpellID)\weavable = 1
   spells(SpellID)\shapechanging = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_STEAL_WATER
   spells(SpellID)\hash = "SPELL_Steal_Water"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 3
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WITCH
   spells(SpellID)\Icon = 213
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_WITCH_SIGHT
   spells(SpellID)\hash = "SPELL_Witch_Sight"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 4
   spells(SpellID)\duration = 4
   spells(SpellID)\school = #SCHOOL_WITCH
   spells(SpellID)\Icon = 212
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_POISON_BOLT
   spells(SpellID)\hash = "SPELL_Poison"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 5
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_WITCH
   spells(SpellID)\Icon = 217
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_BANISH_GHOSTS
   spells(SpellID)\hash = "SPELL_Banish_Ghosts"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 6
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WITCH
   spells(SpellID)\Icon = 218
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SUMMON_TIGER
   spells(SpellID)\hash = "SPELL_Summon_Tiger"
   spells(SpellID)\cost = 5
   spells(SpellID)\level = 7
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WITCH
   spells(SpellID)\Icon = 215
   spells(SpellID)\summoning = #CREATURE_TIGRE
   spells(SpellID)\scroll_chance = 10
   
   SpellID = #SPELL_OPEN
   spells(SpellID)\hash = "SPELL_Open"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 8
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WITCH
   spells(SpellID)\Icon = 137
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_TOAD
   spells(SpellID)\hash = "SPELL_Toad"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 9
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WITCH
   spells(SpellID)\Icon = 214
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SHOCK
   spells(SpellID)\hash = "SPELL_Shocking_Grasp"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 10
   spells(SpellID)\duration = 2
   spells(SpellID)\school = #SCHOOL_WITCH
   spells(SpellID)\Icon = 7
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_CREATE_BROOMSTICK
   spells(SpellID)\hash = "SPELL_Create_Broomstick"
   spells(SpellID)\cost = 10
   spells(SpellID)\level = 11
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WITCH
   spells(SpellID)\Icon = 219
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_LIFEBOND
   spells(SpellID)\hash = "SPELL_Lifebond"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 12
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_WITCH
   spells(SpellID)\Icon = 222
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SELF_HYPNOSIS
   spells(SpellID)\hash = "SPELL_Self-Hypnosis"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 13
   spells(SpellID)\duration = 7
   spells(SpellID)\school = #SCHOOL_WITCH
   spells(SpellID)\Icon = 221
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_ENERGY_OF_STONES
   spells(SpellID)\hash = "SPELL_Energy_of_the_Stones"
   spells(SpellID)\cost = 5
   spells(SpellID)\level = 14
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WITCH
   spells(SpellID)\Icon = 220
   spells(SpellID)\NeedReagent = #ITEMTYPE_EMERALD
   spells(SpellID)\minValue = 0
   spells(SpellID)\scroll_chance = 10

   SpellID = #SPELL_DRAGONSHAPE
   spells(SpellID)\hash = "SPELL_Dragon_Shape"
   spells(SpellID)\cost = 30
   spells(SpellID)\level = 15
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_WITCH
   spells(SpellID)\Icon = 223
   spells(SpellID)\weavable = #True
   spells(SpellID)\shapechanging = #True
   ;spells(SpellID)\MaxCastPerLevel = 3
   spells(SpellID)\scroll_chance = 100
   
;--Warlock----------------------------------------------------------------------------Warlock
   SpellID = #SPELL_BREAKER
   spells(SpellID)\hash = "SPELL_Piercing_Strike"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 1
   spells(SpellID)\duration = 3
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 161
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_ELDRITCH_DAGGER
   spells(SpellID)\hash = "SPELL_Eldritch_Dagger"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 1
   spells(SpellID)\duration = 20
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 263
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_ELDRITCH_STAFF
   spells(SpellID)\hash = "SPELL_Eldritch_Staff"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 2
   spells(SpellID)\duration = 20
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 264
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_ELDRITCH_RAPIER
   spells(SpellID)\hash = "SPELL_Eldritch_Rapier"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 3
   spells(SpellID)\duration = 20
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 266
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_MAGIC_ARROWS
   spells(SpellID)\hash = "SPELL_Magic_Arrows"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 3
   spells(SpellID)\duration = 20
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 163
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_ELDRITCH_SWORD
   spells(SpellID)\hash = "SPELL_Eldritch_Sword"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 5
   spells(SpellID)\duration = 20
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 259
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_POWER_STRIKE
   spells(SpellID)\hash = "SPELL_Power_Strike"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 4
   spells(SpellID)\duration = 4
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 164
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_1000_BLADES
   spells(SpellID)\hash = "SPELL_1000_Blades"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 5
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 165
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_MAGIC_BOW
   spells(SpellID)\hash = "SPELL_Magical_Bow"
   spells(SpellID)\cost = 4
   spells(SpellID)\level = 6
   spells(SpellID)\duration = 20
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 166
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_ELDRITCH_SHIELD
   spells(SpellID)\hash = "SPELL_Eldritch_Shield"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 7
   spells(SpellID)\duration = 20
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 167
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_MENTAL_BOLT
   spells(SpellID)\hash = "SPELL_Mental_Bolt"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 8
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 168
   spells(SpellID)\weavable = 1
   spells(SpellID)\attack = 1
   spells(SpellID)\min_damage = 1
   spells(SpellID)\max_damage = 3
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_ELDRITCH_SPEAR
   spells(SpellID)\hash = "SPELL_Eldritch_Spear"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 9
   spells(SpellID)\duration = 20
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 261
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_CONCENTRATION
   spells(SpellID)\hash = "SPELL_Concentration"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 9
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 169
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_MAGICAL_ARMOR
   spells(SpellID)\hash = "SPELL_Magical_Armor"
   spells(SpellID)\cost = 5
   spells(SpellID)\level = 10
   spells(SpellID)\duration = 20
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 170
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_ELDRITCH_AXE
   spells(SpellID)\hash = "SPELL_Eldritch_Axe"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 10
   spells(SpellID)\duration = 20
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 262
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_PRECISION
   spells(SpellID)\hash = "SPELL_Precision"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 11
   spells(SpellID)\duration = 5
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 171
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_ELDRITCH_HAMMER
   spells(SpellID)\hash = "SPELL_Eldritch_Hammer"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 12
   spells(SpellID)\duration = 20
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 260
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_TRUE_STRIKE
   spells(SpellID)\hash = "SPELL_True_Strike"
   spells(SpellID)\cost = 4
   spells(SpellID)\level = 13
   spells(SpellID)\duration = 1
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 174
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_ELDRITCH_HALBERD
   spells(SpellID)\hash = "SPELL_Eldritch_Halberd"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 14
   spells(SpellID)\duration = 20
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 265
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_INVULNERABILITY
   spells(SpellID)\hash = "SPELL_Invulnerability"
   spells(SpellID)\cost = 5
   spells(SpellID)\level = 15
   spells(SpellID)\duration = 1
   spells(SpellID)\school = #SCHOOL_WARLOCK
   spells(SpellID)\Icon = 175
   spells(SpellID)\weavable = #True
   spells(SpellID)\scroll_chance = 100
   
;- Summoner-------------------------------------------------------------------------Summoner
   SpellID = #SPELL_HEAL_CREATURE
   spells(SpellID)\hash = "SPELL_Heal_Creature"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 3
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_SUMMON
   spells(SpellID)\Icon = 195
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_ENHANCE_CREATURE_1
   spells(SpellID)\hash = "SPELL_Enchant_Creature_1"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 5
   spells(SpellID)\duration = 10
   spells(SpellID)\school = #SCHOOL_SUMMON
   spells(SpellID)\Icon = 197
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_CURE_CREATURE_POISON
   spells(SpellID)\hash = "SPELL_Cure_Creature_Poison"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 6
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_SUMMON
   spells(SpellID)\Icon = 198
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_ENHANCE_CREATURE_2
   spells(SpellID)\hash = "SPELL_Enchant_Creature_2"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 8
   spells(SpellID)\duration = 10
   spells(SpellID)\school = #SCHOOL_SUMMON
   spells(SpellID)\Icon = 200
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_REMOVE_RUNES
   spells(SpellID)\hash = "SPELL_Remove_Runes"
   spells(SpellID)\cost = 5
   spells(SpellID)\level = 9
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_SUMMON
   spells(SpellID)\Icon = 201
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_ENHANCE_CREATURE_3
   spells(SpellID)\hash = "SPELL_Enchant_Creature_3"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 11
   spells(SpellID)\duration = 10
   spells(SpellID)\school = #SCHOOL_SUMMON
   spells(SpellID)\Icon = 203
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_ENHANCE_CREATURE_4
   spells(SpellID)\hash = "SPELL_Enchant_Creature_4"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 14
   spells(SpellID)\duration = 10
   spells(SpellID)\school = #SCHOOL_SUMMON
   spells(SpellID)\Icon = 206
   spells(SpellID)\weavable = 1
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_SUMMON_DRAGON
   spells(SpellID)\hash = "SPELL_Summon_Dragon"
   spells(SpellID)\cost = 30
   spells(SpellID)\level = 15
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_SUMMON
   spells(SpellID)\Icon = 207
   spells(SpellID)\summoning = #CREATURE_DRAGON
   spells(SpellID)\scroll_chance = 1
   
   ;- Time Magic-------------------------------------------------------------------------Time Magic
     
   SpellID = #SPELL_FUTURESIGHT
   spells(SpellID)\hash = "SPELL_Futuresight"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 1
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_TIME
   spells(SpellID)\Icon = 177
   spells(SpellID)\ExendedOnly = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_CHRONOSHIELD
   spells(SpellID)\hash = "SPELL_Chrono_Shield"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 2
   spells(SpellID)\duration = 4
   spells(SpellID)\school = #SCHOOL_TIME
   spells(SpellID)\Icon = 178
   spells(SpellID)\weavable = #True
   spells(SpellID)\ExendedOnly = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_HASTE
   spells(SpellID)\hash = "SPELL_Haste"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 3
   spells(SpellID)\duration = 3
   spells(SpellID)\school = #SCHOOL_TIME
   spells(SpellID)\Icon = 179
   spells(SpellID)\weavable = #True
   spells(SpellID)\ExendedOnly = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_TELEPORT_SHIELD
   spells(SpellID)\hash = "SPELL_Teleport_Shield"
   spells(SpellID)\cost = 1
   spells(SpellID)\level = 4
   spells(SpellID)\duration = 4
   spells(SpellID)\school = #SCHOOL_TIME
   spells(SpellID)\Icon = 180
   spells(SpellID)\weavable = #True
   spells(SpellID)\ExendedOnly = #True
   spells(SpellID)\scroll_chance = 100
      
   SpellID = #SPELL_DIMENSIONAL_SWAP
   spells(SpellID)\hash = "SPELL_Dimensional_Swap"
   spells(SpellID)\cost = 7
   spells(SpellID)\level = 5
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_TIME
   spells(SpellID)\Icon = 184
   spells(SpellID)\ExendedOnly = #True
   spells(SpellID)\MaxCastPerLevel = 3
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_BALANCE
   spells(SpellID)\hash = "SPELL_Balance"
   spells(SpellID)\cost = 3
   spells(SpellID)\level = 6
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_TIME
   spells(SpellID)\Icon = 182
   spells(SpellID)\weavable = #False
   spells(SpellID)\ExendedOnly = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_TEMPORAL_RIFT
   spells(SpellID)\hash = "SPELL_Temporal_Rift"
   spells(SpellID)\cost = 2
   spells(SpellID)\level = 7
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_TIME
   spells(SpellID)\Icon = 183
   spells(SpellID)\weavable = #False
   spells(SpellID)\ExendedOnly = #True
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_ETHERALNESS
   spells(SpellID)\hash = "SPELL_Etheralness"
   spells(SpellID)\cost = 10
   spells(SpellID)\level = 8
   spells(SpellID)\duration = #META_MAGIC
   spells(SpellID)\school = #SCHOOL_TIME
   spells(SpellID)\Icon = 181
   spells(SpellID)\weavable = #False
   spells(SpellID)\ExendedOnly = #True
   spells(SpellID)\MaxCastPerLevel = 2
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_REVERSE_TIME
   spells(SpellID)\hash = "SPELL_Reverse_Time"
   spells(SpellID)\cost = 6
   spells(SpellID)\level = 9
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_TIME
   spells(SpellID)\Icon = 190
   spells(SpellID)\weavable = #False
   spells(SpellID)\ExendedOnly = #True
   spells(SpellID)\MaxCastPerLevel = 3
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_TIME_SNATCH
   spells(SpellID)\hash = "SPELL_Time_Snatch"
   spells(SpellID)\cost = 8
   spells(SpellID)\level = 10
   spells(SpellID)\duration = 20
   spells(SpellID)\school = #SCHOOL_TIME
   spells(SpellID)\Icon = 189
   spells(SpellID)\MaxCastPerLevel = 7
   spells(SpellID)\NeedReagent = #PB_Any
   spells(SpellID)\minValue = 40
   spells(SpellID)\ExendedOnly = #True
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_TELEPORT
   spells(SpellID)\hash = "SPELL_Teleport"
   spells(SpellID)\cost = 8
   spells(SpellID)\level = 11
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_TIME
   spells(SpellID)\Icon = 186
   spells(SpellID)\ExendedOnly = #True
   spells(SpellID)\MaxCastPerLevel = 3
   spells(SpellID)\scroll_chance = 100

   SpellID = #SPELL_CREATE_ANCHOR
   spells(SpellID)\hash = "SPELL_Create_Anchor_Teleport"
   spells(SpellID)\cost = 15
   spells(SpellID)\level = 13
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_TIME
   spells(SpellID)\Icon = 187
   spells(SpellID)\ExendedOnly = #True
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_TIMESTOP
   spells(SpellID)\hash = "SPELL_Time_Stop"
   spells(SpellID)\cost = 12
   spells(SpellID)\level = 14
   spells(SpellID)\duration = #META_MAGIC
   spells(SpellID)\school = #SCHOOL_TIME
   spells(SpellID)\Icon = 185
   spells(SpellID)\weavable = #True
   spells(SpellID)\ExendedOnly = #True
   spells(SpellID)\MaxCastPerLevel = #GLOBAL_SPELL_LIMIT
   spells(SpellID)\scroll_chance = 100
   
   SpellID = #SPELL_ALTERNATE_TIMELINE
   spells(SpellID)\hash = "SPELL_Alternate_Timeline"
   spells(SpellID)\cost = 30
   spells(SpellID)\level = 15
   spells(SpellID)\duration = 0
   spells(SpellID)\school = #SCHOOL_TIME
   spells(SpellID)\Icon = 191
   spells(SpellID)\weavable = #False
   spells(SpellID)\NeedReagent = #PB_Any
   spells(SpellID)\minValue = 50
   spells(SpellID)\ExendedOnly = #True
   spells(SpellID)\MaxCastPerLevel = #GLOBAL_SPELL_LIMIT
   spells(SpellID)\scroll_chance = 100
 
;- special-------------------------------------------------------------------------special
   SpellID = #SPELL_WALL_WALK
   spells(SpellID)\hash = "SPELL_Wall_Walk"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 0
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 151
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_DOOR_SMASH
   spells(SpellID)\hash = "SPELL_Smash_Doors"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 0
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 207
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_HEROISM
   spells(SpellID)\hash = "SPELL_Heroism"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 47
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 281
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_DIVINITY
   spells(SpellID)\hash = "SPELL_Divinity"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 147
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 281
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_MANA
   spells(SpellID)\hash = "SPELL_Mana"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 3
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\Icon = 120
   spells(SpellID)\school = -1
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_GREATER_MANA
   spells(SpellID)\hash = "SPELL_Greater_Mana"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 11
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 120
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_MANA_VOID
   spells(SpellID)\hash = "SPELL_Mana_Void"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 0
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 282
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_PARALYSIS
   spells(SpellID)\hash = "SPELL_Paralysis"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 0
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 284  
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_WEAKNESS
   spells(SpellID)\hash = "SPELL_Weakness"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 0
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 283
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_WEAK_POISON
   spells(SpellID)\hash = "SPELL_Weak_Poison"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 0
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 280
   spells(SpellID)\scroll_chance = 0

   SpellID = #SPELL_STRONG_POISON
   spells(SpellID)\hash = "SPELL_Strong_Poison"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 1
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 280
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_GAIN_LIFE
   spells(SpellID)\hash = "SPELL_Vitality"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 20
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 278
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_GAIN_MANA
   spells(SpellID)\hash = "SPELL_Magic_Power"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 20
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 276
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_LOSE_MANA
   spells(SpellID)\hash = "SPELL_Lethargy"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 0
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 277
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_LOSE_LIFE
   spells(SpellID)\hash = "SPELL_Enervation"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 0
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 279
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_GAIN_MAGIC_RESIST
   spells(SpellID)\hash = "SPELL_Faery"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 20
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 272
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_GAIN_POISON_RESIST
   spells(SpellID)\hash = "SPELL_Anti-Venom"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 20
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 274
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_LOSE_MAGIC_RESIST
   spells(SpellID)\hash = "SPELL_Decrepitude"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 0
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 273
   spells(SpellID)\scroll_chance = 0
   
   SpellID = #SPELL_LOSE_POISON_RESIST
   spells(SpellID)\hash = "SPELL_Toxicity"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 0
   spells(SpellID)\duration = #ENDLESS
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 275
   spells(SpellID)\scroll_chance = 0

   SpellID = #SPELL_LEYLINES
   spells(SpellID)\hash = "SKILL_Leylines_Contact"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 0
   spells(SpellID)\duration = 0
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 256
   spells(SpellID)\MaxCastPerLevel = 1
   spells(SpellID)\scroll_chance = 0

   SpellID = #SPELL_FIRST_AID
   spells(SpellID)\hash = "SKILL_First_Aid"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 0
   spells(SpellID)\duration = 0
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 258
   spells(SpellID)\MaxCastPerLevel = 1
   spells(SpellID)\scroll_chance = 0
   
   ;differs from "sleep" in that it can't be resisted with magic resistance
   SpellID = #SPELL_SLEEP_POWDER
   spells(SpellID)\hash = "SPELL_Sleep"
   spells(SpellID)\cost = 0
   spells(SpellID)\level = 0
   spells(SpellID)\duration = 0
   spells(SpellID)\school = -1
   spells(SpellID)\Icon = 129
   spells(SpellID)\scroll_chance = 0
      
   
   scroll_chance_sum = 0
   For SpellID = 0 To #NR_OF_SPELLS
     CompilerIf Not #EXTENDED_VERSION
       If spells(SpellID)\ExendedOnly
         spells(SpellID)\scroll_chance = 0
       EndIf
     CompilerEndIf
     scroll_chance_sum = scroll_chance_sum + spells(SpellID)\scroll_chance
   Next SpellID
EndProcedure
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 277
; FirstLine = 234
; Folding = -
; Enumeration
;    #POTION_USELESS
;    #POTION_WEAK_HEALING
;    #POTION_STRONG_HEALING
;    #POTION_WEAK_POISON
;    #POTION_STRONG_POISON
;    #POTION_HEROES
;    #POTION_GODS
;    #POTION_STRENGTH
;    #POTION_WEAKNESS
;    #POTION_PARALYSIS
;    #POTION_FLY
;    #POTION_PROTECTION
;    #POTION_WEAK_MANA
;    #POTION_STRONG_MANA
;    #POTION_ANTIDOTE
;    #POTION_COLD_PROTECTION
;    #POTION_HEAT_PROTECTION
;    #POTION_MANA_VOID
;    #POTION_INVISIBILITY
;    #POTION_MIGHT
;    #POTION_SENSE_TRAPS
;    #POTION_BREATH_WINTER
;    #POTION_AURA_FIRE
;    #POTION_BAT_SHAPE
;    #POTION_WOLF_SHAPE
;    #POTION_BIRD_SHAPE
;    #POTION_CAT_SHAPE
;    #POTION_DRAGON_SHAPE
;    #POTION_WATER_WALK
;    #POTION_WARD_MISSILES
;    #POTION_VIEW_INVISIBLE
;    #POTION_WARD_MAGIC
;    #POTION_WITCH_SIGHT
;    #POTION_INVULNERABILITY
;    #POTION_REGENERATION
;    #POTION_POISON_PROTECTION
;    #POTION_SELF_HYPNOSIS
;    #POTION_LIFE_BOND
; EndEnumeration

; Procedure drink(welchen.w)
; 
;   Protected i.w
;   
;   ;Gulp!
;   Sound(#SOUND_GULP)
;   
;   ;Hydrate a little
;   DoPlayerDrink( akt_spieler, 10 )
;   
;   Select(welchen)
;     Case #POTION_USELESS:
;       message("MESSAGE_0038",#COLOR_GREEN)
;       
;     Case #POTION_WEAK_HEALING:
;       spieler(akt_spieler)\Lifepoints = spieler(akt_spieler)\Lifepoints + Random(10)+3
;       If spieler(akt_spieler)\Lifepoints > spieler(akt_spieler)\Maxlifepoints
;         spieler(akt_spieler)\Lifepoints = spieler(akt_spieler)\Maxlifepoints
;       EndIf
;       message("MESSAGE_0046",#COLOR_GREEN)
;       
;     Case #POTION_STRONG_HEALING:
;       spieler(akt_spieler)\Lifepoints = PlayerGetMaxLife(akt_spieler)
;       message("MESSAGE_0047",#COLOR_GREEN)
;       
;     Case #POTION_WEAK_POISON:
;       add_poison(myRand2(10)+1)
;       message("MESSAGE_0040",#COLOR_GREEN)
;       
;     Case #POTION_STRONG_POISON:
;       add_poison(myRand2(15)+15)
;       message("MESSAGE_0040",#COLOR_GREEN)
;       
;     Case #POTION_HEROES:
;       GivePlayerLevelUp(akt_spieler)
;       ProcedureReturn 1
;       
;     Case #POTION_GODS:
;       For i = 1 To 3
;          GivePlayerLevelUp(akt_spieler)
;       Next
;       ProcedureReturn 1
;       
;     Case #POTION_STRENGTH:
;       PlayerCastSpell( #SPELL_POWER_STRIKE, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_WEAKNESS:
;       PlayerAddCurse(akt_spieler, #CURSE_WEAKNESS, 10 + myRand(15))
;       message("MESSAGE_0041",#COLOR_GREEN)
;       
;     Case #POTION_PARALYSIS:
;       PlayerAddCurse(akt_spieler, #CURSE_PARALYSE, myRand2(15)+1)
;       message("MESSAGE_0042",#COLOR_GREEN)
;       
;     Case #POTION_FLY
;       PlayerCastSpell( #SPELL_FLY, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_PROTECTION
;       PlayerCastSpell( #SPELL_SHIELD, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_WEAK_MANA
;       spieler(akt_spieler)\Mana = spieler(akt_spieler)\Mana + myRand(10)+3
;       If spieler(akt_spieler)\Mana > PlayerGetMaxMana(akt_spieler)
;         spieler(akt_spieler)\Mana = PlayerGetMaxMana(akt_spieler)
;       EndIf
;       message("MESSAGE_0043",#COLOR_GREEN)
;       
;     Case #POTION_STRONG_MANA
;       spieler(akt_spieler)\Mana = PlayerGetMaxMana(akt_spieler)
;       message("MESSAGE_0043",#COLOR_GREEN)
;       
;     Case #POTION_ANTIDOTE
;       spieler(akt_spieler)\poison = 0
;       message("MESSAGE_0222",#COLOR_GREEN)
;       
;     Case #POTION_COLD_PROTECTION
;       PlayerCastSpell( #SPELL_ICESHIELD, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_HEAT_PROTECTION
;       PlayerCastSpell( #SPELL_FIRESHIELD, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_MANA_VOID
;       spieler(akt_spieler)\Mana = 0
;       message("MESSAGE_0222",#COLOR_GREEN)
;       
;     Case #POTION_INVISIBILITY
;       PlayerCastSpell( #SPELL_INVISIBILITY, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_MIGHT
;       PlayerCastSpell( #SPELL_MIGHT, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_SENSE_TRAPS
;       PlayerCastSpell( #SPELL_SENSE_TRAPS, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_BREATH_WINTER
;       PlayerCastSpell( #SPELL_BREATH_OF_WINTER, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_AURA_FIRE
;       PlayerCastSpell( #SPELL_FIREAURA, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_BAT_SHAPE
;       PlayerCastSpell( #SPELL_BATSHAPE, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_WOLF_SHAPE
;       PlayerCastSpell( #SPELL_WOLFSHAPE, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_BIRD_SHAPE
;       PlayerCastSpell( #SPELL_BIRDSHAPE, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_CAT_SHAPE
;       PlayerCastSpell( #SPELL_CATSHAPE, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_DRAGON_SHAPE
;       PlayerCastSpell( #SPELL_DRAGONSHAPE, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_WATER_WALK
;       PlayerCastSpell( #SPELL_WALK_ON_WATER, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_WARD_MISSILES
;       PlayerCastSpell( #SPELL_WARD_AGAINST_MISSILES, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_VIEW_INVISIBLE
;       PlayerCastSpell( #SPELL_VIEW_INVISIBLE, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_WARD_MAGIC
;       PlayerCastSpell( #SPELL_WARD_AGAINST_MAGIC, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_WITCH_SIGHT
;       PlayerCastSpell( #SPELL_WITCH_SIGHT, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_INVULNERABILITY
;       PlayerCastSpell( #SPELL_INVULNERABILITY, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_POISON_PROTECTION
;       PlayerCastSpell( #SPELL_POISON_PROTECTION, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_SELF_HYPNOSIS
;       PlayerCastSpell( #SPELL_SELF_HYPNOSIS, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_REGENERATION
;       PlayerCastSpell( #SPELL_REGENERATION, 5 + myRand(3), akt_spieler )
;       
;     Case #POTION_LIFE_BOND
;       PlayerCastSpell( #SPELL_LIFEBOND, 5 + myRand(3), akt_spieler )
;       
;     Default:
;       message("MESSAGE_0038",#COLOR_GREEN)
;   EndSelect
;   ProcedureReturn #True
;   
; EndProcedure

; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger


; item(#OBJECT_TRANK1)\name[#ENGLISH] = "Useless"
; item(#OBJECT_TRANK1)\name[#GERMAN] = "Wirkungslos"
; item(#OBJECT_TRANK1)\name[#SPANISH] = "Sin Utilidad"
; item(#OBJECT_TRANK1)\name[#NORWEGIAN] = "Ubrukelig"
; item(#OBJECT_TRANK1)\name[#HUNGARIAN] = "Haszontalan"
; item(#OBJECT_TRANK1)\name[#POLISH] = "Bezuzyteczny"
; item(#OBJECT_TRANK1)\name[#FRENCH] = "Sans Effet"
; item(#OBJECT_TRANK1)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1)\attri1 = #POTION_USELESS
; item(#OBJECT_TRANK1)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1)\BaseValue = 2
; item(#OBJECT_TRANK1)\gewicht = 2
; item(#OBJECT_TRANK1)\Stackable = #True
; item(#OBJECT_TRANK1)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+1)\name[#ENGLISH] = "Weak Healing Potion"
; item(#OBJECT_TRANK1+1)\name[#GERMAN] = "Schwacher Heiltrank" 
; item(#OBJECT_TRANK1+1)\name[#SPANISH] = "Poción de Curación Pequena"
; item(#OBJECT_TRANK1+1)\name[#NORWEGIAN] = "Svak Helbredelsesdrikk"
; item(#OBJECT_TRANK1+1)\name[#HUNGARIAN] = "Gyenge gyógyital"
; item(#OBJECT_TRANK1+1)\name[#POLISH] = "Slaba Mikstura Lecznicza"
; item(#OBJECT_TRANK1+1)\name[#FRENCH] = "Petite Potion de Vie"
; item(#OBJECT_TRANK1+1)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+1)\attri1 = #POTION_WEAK_HEALING
; item(#OBJECT_TRANK1+1)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+1)\BaseValue = 20
; item(#OBJECT_TRANK1+1)\gewicht = 2
; item(#OBJECT_TRANK1+1)\Stackable = #True
; item(#OBJECT_TRANK1+1)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+2)\name[#ENGLISH] = "Strong Healing Potion"
; item(#OBJECT_TRANK1+2)\name[#GERMAN] = "Starker Heiltrank"
; item(#OBJECT_TRANK1+2)\name[#SPANISH] = "Poción de Curación Grande"
; item(#OBJECT_TRANK1+2)\name[#NORWEGIAN] = "Sterk Helbredelsesdrikk"
; item(#OBJECT_TRANK1+2)\name[#HUNGARIAN] = "Erös gyógyital"
; item(#OBJECT_TRANK1+2)\name[#POLISH] = "Silna Mikstura Lecznicza"
; item(#OBJECT_TRANK1+2)\name[#FRENCH] = "Grande Potion de Vie"
; item(#OBJECT_TRANK1+2)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+2)\attri1 = #POTION_STRONG_HEALING
; item(#OBJECT_TRANK1+2)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+2)\BaseValue = 50
; item(#OBJECT_TRANK1+2)\gewicht = 2
; item(#OBJECT_TRANK1+2)\Stackable = #True
; item(#OBJECT_TRANK1+2)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+3)\name[#ENGLISH] = "Weak Poison"
; item(#OBJECT_TRANK1+3)\name[#GERMAN] = "Schwaches Gift"
; item(#OBJECT_TRANK1+3)\name[#SPANISH] = "Veneno Débil"
; item(#OBJECT_TRANK1+3)\name[#NORWEGIAN] = "Svak Gift"
; item(#OBJECT_TRANK1+3)\name[#HUNGARIAN] = "Gyenge méreg"
; item(#OBJECT_TRANK1+3)\name[#POLISH] = "Slaba Trucizna"
; item(#OBJECT_TRANK1+3)\name[#FRENCH] = "Poison Faible"
; item(#OBJECT_TRANK1+3)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+3)\attri1 = #POTION_WEAK_POISON
; item(#OBJECT_TRANK1+3)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+3)\BaseValue = 20
; item(#OBJECT_TRANK1+3)\gewicht = 2
; item(#OBJECT_TRANK1+3)\Stackable = #True
; item(#OBJECT_TRANK1+3)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+4)\name[#ENGLISH] = "Strong Poison"
; item(#OBJECT_TRANK1+4)\name[#GERMAN] = "Starkes Gift"
; item(#OBJECT_TRANK1+4)\name[#SPANISH] = "Veneno Fuerte"
; item(#OBJECT_TRANK1+4)\name[#NORWEGIAN] = "Sterk Gift"
; item(#OBJECT_TRANK1+4)\name[#HUNGARIAN] = "Erös méreg"
; item(#OBJECT_TRANK1+4)\name[#POLISH] = "Silna Trucizna"
; item(#OBJECT_TRANK1+4)\name[#FRENCH] = "Poison Puissant"
; item(#OBJECT_TRANK1+4)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+4)\attri1 = #POTION_STRONG_POISON
; item(#OBJECT_TRANK1+4)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+4)\BaseValue = 50
; item(#OBJECT_TRANK1+4)\gewicht = 2
; item(#OBJECT_TRANK1+4)\Stackable = #True
; item(#OBJECT_TRANK1+4)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+5)\name[#ENGLISH] = "Potion of Heroes"
; item(#OBJECT_TRANK1+5)\name[#GERMAN] = "Trank der Helden"
; item(#OBJECT_TRANK1+5)\name[#SPANISH] = "Poción del Heroe"
; item(#OBJECT_TRANK1+5)\name[#NORWEGIAN] = "Heltenes Drikk"
; item(#OBJECT_TRANK1+5)\name[#HUNGARIAN] = "Hösök itala"
; item(#OBJECT_TRANK1+5)\name[#POLISH] = "Mikstura Bohaterow"
; item(#OBJECT_TRANK1+5)\name[#FRENCH] = "Potion des Héros"
; item(#OBJECT_TRANK1+5)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+5)\attri1 = #POTION_HEROES
; item(#OBJECT_TRANK1+5)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+5)\BaseValue = 400
; item(#OBJECT_TRANK1+5)\gewicht = 2
; item(#OBJECT_TRANK1+5)\Stackable = #True
; item(#OBJECT_TRANK1+5)\MinLevel = 10
; 
; item(#OBJECT_TRANK1+6)\name[#ENGLISH] = "Potion of the Gods"
; item(#OBJECT_TRANK1+6)\name[#GERMAN] = "Trank der Götter"
; item(#OBJECT_TRANK1+6)\name[#SPANISH] = "Poción de los Dioses"
; item(#OBJECT_TRANK1+6)\name[#NORWEGIAN] = "Gudenes Drikk"
; item(#OBJECT_TRANK1+6)\name[#HUNGARIAN] = "Istenek itala"
; item(#OBJECT_TRANK1+6)\name[#POLISH] = "Esencja Bogow"
; item(#OBJECT_TRANK1+6)\name[#FRENCH] = "Potion des Dieux"
; item(#OBJECT_TRANK1+6)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+6)\attri1 = #POTION_GODS
; item(#OBJECT_TRANK1+6)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+6)\BaseValue = 1200
; item(#OBJECT_TRANK1+6)\gewicht = 2
; item(#OBJECT_TRANK1+6)\Stackable = #True
; item(#OBJECT_TRANK1+6)\MinLevel = 20
; 
; item(#OBJECT_TRANK1+7)\name[#ENGLISH] = "Potion of Strength"
; item(#OBJECT_TRANK1+7)\name[#GERMAN] = "Stärketrank"
; item(#OBJECT_TRANK1+7)\name[#SPANISH] = "Poción de la Fuerza"
; item(#OBJECT_TRANK1+7)\name[#NORWEGIAN] = "Styrkedrikk"
; item(#OBJECT_TRANK1+7)\name[#HUNGARIAN] = "Erö itala"
; item(#OBJECT_TRANK1+7)\name[#POLISH] = "Eliksir Sily"
; item(#OBJECT_TRANK1+7)\name[#FRENCH] = "Potion de Force"
; item(#OBJECT_TRANK1+7)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+7)\attri1 = #POTION_STRENGTH
; item(#OBJECT_TRANK1+7)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+7)\BaseValue = 50
; item(#OBJECT_TRANK1+7)\gewicht = 2
; item(#OBJECT_TRANK1+7)\Stackable = #True
; item(#OBJECT_TRANK1+7)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+8)\name[#ENGLISH] = "Potion of Weakness"
; item(#OBJECT_TRANK1+8)\name[#GERMAN] = "Schwächetrank"
; item(#OBJECT_TRANK1+8)\name[#SPANISH] = "Poción de la Debilidad"
; item(#OBJECT_TRANK1+8)\name[#NORWEGIAN] = "Svakhetsdrikk"
; item(#OBJECT_TRANK1+8)\name[#HUNGARIAN] = "Gyengeség itala"
; item(#OBJECT_TRANK1+8)\name[#POLISH] = "Mikstura Slabosci"
; item(#OBJECT_TRANK1+8)\name[#FRENCH] = "Potion de Faiblesse"
; item(#OBJECT_TRANK1+8)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+8)\attri1 = #POTION_WEAKNESS
; item(#OBJECT_TRANK1+8)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+8)\BaseValue = 40
; item(#OBJECT_TRANK1+8)\gewicht = 2
; item(#OBJECT_TRANK1+8)\Stackable = #True
; item(#OBJECT_TRANK1+8)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+9)\name[#ENGLISH] = "Potion of Paralysis"
; item(#OBJECT_TRANK1+9)\name[#GERMAN] = "Paralysetrank"
; item(#OBJECT_TRANK1+9)\name[#SPANISH] = "Poción de la Paralisis"
; item(#OBJECT_TRANK1+9)\name[#NORWEGIAN] = "Paralysedrikk"
; item(#OBJECT_TRANK1+9)\name[#HUNGARIAN] = "Bénulás itala"
; item(#OBJECT_TRANK1+9)\name[#POLISH] = "Eliksir Paralizu"
; item(#OBJECT_TRANK1+9)\name[#FRENCH] = "Potion de Paralysie"
; item(#OBJECT_TRANK1+9)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+9)\attri1 = #POTION_PARALYSIS
; item(#OBJECT_TRANK1+9)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+9)\BaseValue = 40
; item(#OBJECT_TRANK1+9)\gewicht = 2
; item(#OBJECT_TRANK1+9)\Stackable = #True
; item(#OBJECT_TRANK1+9)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+10)\name[#ENGLISH] = "Flying Potion"
; item(#OBJECT_TRANK1+10)\name[#GERMAN] = "Trank des Fliegens"
; item(#OBJECT_TRANK1+10)\name[#SPANISH] = "Poción para Volar"
; item(#OBJECT_TRANK1+10)\name[#NORWEGIAN] = "Flyvedrikk"
; item(#OBJECT_TRANK1+10)\name[#HUNGARIAN] = "Repülés itala"
; item(#OBJECT_TRANK1+10)\name[#POLISH] = "Mikstura Latania"
; item(#OBJECT_TRANK1+10)\name[#FRENCH] = "Potion de Vol"
; item(#OBJECT_TRANK1+10)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+10)\attri1 = #POTION_FLY
; item(#OBJECT_TRANK1+10)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+10)\BaseValue = 50
; item(#OBJECT_TRANK1+10)\gewicht = 2
; item(#OBJECT_TRANK1+10)\Stackable = #True
; item(#OBJECT_TRANK1+10)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+11)\name[#ENGLISH] = "Potion of Protection"
; item(#OBJECT_TRANK1+11)\name[#GERMAN] = "Trank des Schutzes"
; item(#OBJECT_TRANK1+11)\name[#SPANISH] = "Poción de Protección"
; item(#OBJECT_TRANK1+11)\name[#NORWEGIAN] = "Beskyttelsesdrikk"
; item(#OBJECT_TRANK1+11)\name[#HUNGARIAN] = "Védelem itala"
; item(#OBJECT_TRANK1+11)\name[#POLISH] = "Mikstura Ochrony"
; item(#OBJECT_TRANK1+11)\name[#FRENCH] = "Potion de Protection"
; item(#OBJECT_TRANK1+11)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+11)\attri1 = #POTION_PROTECTION
; item(#OBJECT_TRANK1+11)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+11)\BaseValue = 50
; item(#OBJECT_TRANK1+11)\gewicht = 2
; item(#OBJECT_TRANK1+11)\Stackable = #True
; item(#OBJECT_TRANK1+11)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+12)\name[#ENGLISH] = "Weak Mana Potion"
; item(#OBJECT_TRANK1+12)\name[#GERMAN] = "Schwacher Manatrank"
; item(#OBJECT_TRANK1+12)\name[#SPANISH] = "Poción de Mana Pequena"
; item(#OBJECT_TRANK1+12)\name[#NORWEGIAN] = "Svak Manadrikk"
; item(#OBJECT_TRANK1+12)\name[#HUNGARIAN] = "Gyenge varázsital"
; item(#OBJECT_TRANK1+12)\name[#POLISH] = "Slaba Mikstura Many"
; item(#OBJECT_TRANK1+12)\name[#FRENCH] = "Petite Potion de Mana"
; item(#OBJECT_TRANK1+12)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+12)\attri1 = #POTION_WEAK_MANA
; item(#OBJECT_TRANK1+12)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+12)\BaseValue = 50
; item(#OBJECT_TRANK1+12)\gewicht = 2
; item(#OBJECT_TRANK1+12)\Stackable = #True
; item(#OBJECT_TRANK1+12)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+13)\name[#ENGLISH] = "Strong Mana Potion"
; item(#OBJECT_TRANK1+13)\name[#GERMAN] = "Starker Manatrank"
; item(#OBJECT_TRANK1+13)\name[#SPANISH] = "Poción de Mana Grande"
; item(#OBJECT_TRANK1+13)\name[#NORWEGIAN] = "Sterk Manadrikk"
; item(#OBJECT_TRANK1+13)\name[#HUNGARIAN] = "Erös varázsital"
; item(#OBJECT_TRANK1+13)\name[#POLISH] = "Silna Mikstura Many"
; item(#OBJECT_TRANK1+13)\name[#FRENCH] = "Grande Potion de Mana"
; item(#OBJECT_TRANK1+13)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+13)\attri1 = #POTION_STRONG_MANA
; item(#OBJECT_TRANK1+13)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+13)\BaseValue = 100
; item(#OBJECT_TRANK1+13)\gewicht = 2
; item(#OBJECT_TRANK1+13)\Stackable = #True
; item(#OBJECT_TRANK1+13)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+14)\name[#ENGLISH] = "Antidote"
; item(#OBJECT_TRANK1+14)\name[#GERMAN] = "Gegengift"
; item(#OBJECT_TRANK1+14)\name[#SPANISH] = "Antídoto"
; item(#OBJECT_TRANK1+14)\name[#NORWEGIAN] = "Antidote"
; item(#OBJECT_TRANK1+14)\name[#HUNGARIAN] = "Ellenméreg"
; item(#OBJECT_TRANK1+14)\name[#POLISH] = "Antidotum"
; item(#OBJECT_TRANK1+14)\name[#FRENCH] = "Antidote"
; item(#OBJECT_TRANK1+14)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+14)\attri1 = #POTION_ANTIDOTE
; item(#OBJECT_TRANK1+14)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+14)\BaseValue = 50
; item(#OBJECT_TRANK1+14)\gewicht = 2
; item(#OBJECT_TRANK1+14)\Stackable = #True
; item(#OBJECT_TRANK1+14)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+15)\name[#ENGLISH] = "Cold Protection"
; item(#OBJECT_TRANK1+15)\name[#GERMAN] = "Kälteschutz"
; item(#OBJECT_TRANK1+15)\name[#SPANISH] = "Proteción Contra Frío"
; item(#OBJECT_TRANK1+15)\name[#NORWEGIAN] = "Kuldevern"
; item(#OBJECT_TRANK1+15)\name[#HUNGARIAN] = "Hideg elleni védelem"
; item(#OBJECT_TRANK1+15)\name[#POLISH] = "Zimna Ochrona"
; item(#OBJECT_TRANK1+15)\name[#FRENCH] = "Protection contre le Froid"
; item(#OBJECT_TRANK1+15)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+15)\attri1 = #POTION_COLD_PROTECTION
; item(#OBJECT_TRANK1+15)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+15)\BaseValue = 40
; item(#OBJECT_TRANK1+15)\gewicht = 2
; item(#OBJECT_TRANK1+15)\Stackable = #True
; item(#OBJECT_TRANK1+15)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+16)\name[#ENGLISH] = "Heat Protection"
; item(#OBJECT_TRANK1+16)\name[#GERMAN] = "Hitzeschutz"
; item(#OBJECT_TRANK1+16)\name[#SPANISH] = "Proteción Contra Calor"
; item(#OBJECT_TRANK1+16)\name[#NORWEGIAN] = "Ildvern"
; item(#OBJECT_TRANK1+16)\name[#HUNGARIAN] = "Meleg elleni védelem"
; item(#OBJECT_TRANK1+16)\name[#POLISH] = "Goraca Ochrona"
; item(#OBJECT_TRANK1+16)\name[#FRENCH] = "Protection contre le Feu"
; item(#OBJECT_TRANK1+16)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+16)\attri1 = #POTION_HEAT_PROTECTION
; item(#OBJECT_TRANK1+16)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+16)\BaseValue = 40
; item(#OBJECT_TRANK1+16)\gewicht = 2
; item(#OBJECT_TRANK1+16)\Stackable = #True
; item(#OBJECT_TRANK1+16)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+17)\name[#ENGLISH] = "Mana Void"
; item(#OBJECT_TRANK1+17)\name[#GERMAN] = "Magieleere"
; item(#OBJECT_TRANK1+17)\name[#SPANISH] = "Perder Mana"
; item(#OBJECT_TRANK1+17)\name[#NORWEGIAN] = "Manatap"
; item(#OBJECT_TRANK1+17)\name[#HUNGARIAN] = "Mananyelö"
; item(#OBJECT_TRANK1+17)\name[#POLISH] = "Usuwacz Many"
; item(#OBJECT_TRANK1+17)\name[#FRENCH] = "Trou de Mana"
; item(#OBJECT_TRANK1+17)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+17)\attri1 = #POTION_MANA_VOID
; item(#OBJECT_TRANK1+17)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+17)\BaseValue = 20
; item(#OBJECT_TRANK1+17)\gewicht = 2
; item(#OBJECT_TRANK1+17)\Stackable = #True
; item(#OBJECT_TRANK1+17)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+18)\name[#ENGLISH] = "Invisibility"
; item(#OBJECT_TRANK1+18)\name[#GERMAN] = "Unsichtbarkeit"
; item(#OBJECT_TRANK1+18)\name[#SPANISH] = "Invisibilidad"
; item(#OBJECT_TRANK1+18)\name[#NORWEGIAN] = "Usynlighet"
; item(#OBJECT_TRANK1+18)\name[#HUNGARIAN] = "Láthatatlanság"
; item(#OBJECT_TRANK1+18)\name[#POLISH] = "Niewidzialnosc"
; item(#OBJECT_TRANK1+18)\name[#FRENCH] = "Invisibilité"
; item(#OBJECT_TRANK1+18)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+18)\attri1 = #POTION_INVISIBILITY
; item(#OBJECT_TRANK1+18)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+18)\BaseValue = 40
; item(#OBJECT_TRANK1+18)\gewicht = 2
; item(#OBJECT_TRANK1+18)\Stackable = #True
; item(#OBJECT_TRANK1+18)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+19)\name[#ENGLISH] = "Might"
; item(#OBJECT_TRANK1+19)\name[#GERMAN] = "Macht"
; item(#OBJECT_TRANK1+19)\name[#SPANISH] = "Poder"
; item(#OBJECT_TRANK1+19)\name[#NORWEGIAN] = "Makt"
; item(#OBJECT_TRANK1+19)\name[#HUNGARIAN] = "Erö itala"
; item(#OBJECT_TRANK1+19)\name[#POLISH] = "Potega"
; item(#OBJECT_TRANK1+19)\name[#FRENCH] = "Puissance"
; item(#OBJECT_TRANK1+19)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+19)\attri1 = #POTION_MIGHT
; item(#OBJECT_TRANK1+19)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+19)\BaseValue = 50
; item(#OBJECT_TRANK1+19)\gewicht = 2
; item(#OBJECT_TRANK1+19)\Stackable = #True
; item(#OBJECT_TRANK1+19)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+20)\name[#ENGLISH] = "Sense Traps"
; item(#OBJECT_TRANK1+20)\name[#GERMAN] = "Fallen spüren"
; item(#OBJECT_TRANK1+20)\name[#SPANISH] = "Sentir Trampas"
; item(#OBJECT_TRANK1+20)\name[#NORWEGIAN] = "Finne Feller"
; item(#OBJECT_TRANK1+20)\name[#HUNGARIAN] = "Csapdaészlelés"
; item(#OBJECT_TRANK1+20)\name[#POLISH] = "Wyczuwanie Pulapek"
; item(#OBJECT_TRANK1+20)\name[#FRENCH] = "Détection des Pièges"
; item(#OBJECT_TRANK1+20)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+20)\attri1 = #POTION_SENSE_TRAPS
; item(#OBJECT_TRANK1+20)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+20)\BaseValue = 40
; item(#OBJECT_TRANK1+20)\gewicht = 2
; item(#OBJECT_TRANK1+20)\Stackable = #True
; item(#OBJECT_TRANK1+20)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+21)\name[#ENGLISH] = "Breath of Winter"
; item(#OBJECT_TRANK1+21)\name[#GERMAN] = "Winteratem"
; item(#OBJECT_TRANK1+21)\name[#SPANISH] = "Aliento Invernal"
; item(#OBJECT_TRANK1+21)\name[#NORWEGIAN] = "Vinterpust"
; item(#OBJECT_TRANK1+21)\name[#HUNGARIAN] = "A tél lehellete"
; item(#OBJECT_TRANK1+21)\name[#POLISH] = "Oddech Zimy"
; item(#OBJECT_TRANK1+21)\name[#FRENCH] = "Souffle Glacial"
; item(#OBJECT_TRANK1+21)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+21)\attri1 = #POTION_BREATH_WINTER
; item(#OBJECT_TRANK1+21)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+21)\BaseValue = 40
; item(#OBJECT_TRANK1+21)\gewicht = 2
; item(#OBJECT_TRANK1+21)\Stackable = #True
; item(#OBJECT_TRANK1+21)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+22)\name[#ENGLISH] = "Aura of Fire"
; item(#OBJECT_TRANK1+22)\name[#GERMAN] = "Flammenaura"
; item(#OBJECT_TRANK1+22)\name[#SPANISH] = "Aura de Fuego"
; item(#OBJECT_TRANK1+22)\name[#NORWEGIAN] = "Flammeaura"
; item(#OBJECT_TRANK1+22)\name[#HUNGARIAN] = "Tüzaura"
; item(#OBJECT_TRANK1+22)\name[#POLISH] = "Aura Ognia"
; item(#OBJECT_TRANK1+22)\name[#FRENCH] = "Aura de Feu"
; item(#OBJECT_TRANK1+22)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+22)\attri1 = #POTION_AURA_FIRE
; item(#OBJECT_TRANK1+22)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+22)\BaseValue = 40
; item(#OBJECT_TRANK1+22)\gewicht = 2
; item(#OBJECT_TRANK1+22)\Stackable = #True
; item(#OBJECT_TRANK1+22)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+23)\name[#ENGLISH] = "Bat Shape"
; item(#OBJECT_TRANK1+23)\name[#GERMAN] = "Fledermausgestalt"
; item(#OBJECT_TRANK1+23)\name[#SPANISH] = "Cuerpo de Murcielago"
; item(#OBJECT_TRANK1+23)\name[#NORWEGIAN] = "Flaggermusform"
; item(#OBJECT_TRANK1+23)\name[#HUNGARIAN] = "Denevér alak"
; item(#OBJECT_TRANK1+23)\name[#POLISH] = "Forma Nietoperza"
; item(#OBJECT_TRANK1+23)\name[#FRENCH] = "Forme de Chauve Souris"
; item(#OBJECT_TRANK1+23)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+23)\attri1 = #POTION_BAT_SHAPE
; item(#OBJECT_TRANK1+23)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+23)\BaseValue = 20
; item(#OBJECT_TRANK1+23)\gewicht = 2
; item(#OBJECT_TRANK1+23)\Stackable = #True
; item(#OBJECT_TRANK1+23)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+24)\name[#ENGLISH] = "Wolf Shape"
; item(#OBJECT_TRANK1+24)\name[#GERMAN] = "Wolfsgestalt"
; item(#OBJECT_TRANK1+24)\name[#SPANISH] = "Cuerpo de Lobo"
; item(#OBJECT_TRANK1+24)\name[#NORWEGIAN] = "Ulveform"
; item(#OBJECT_TRANK1+24)\name[#HUNGARIAN] = "Farkas alak"
; item(#OBJECT_TRANK1+24)\name[#POLISH] = "Forma Wilka"
; item(#OBJECT_TRANK1+24)\name[#FRENCH] = "Forme du Loup"
; item(#OBJECT_TRANK1+24)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+24)\attri1 = #POTION_WOLF_SHAPE
; item(#OBJECT_TRANK1+24)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+24)\BaseValue = 60
; item(#OBJECT_TRANK1+24)\gewicht = 2
; item(#OBJECT_TRANK1+24)\Stackable = #True
; item(#OBJECT_TRANK1+24)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+25)\name[#ENGLISH] = "Bird Shape"
; item(#OBJECT_TRANK1+25)\name[#GERMAN] = "Vogelgestalt"
; item(#OBJECT_TRANK1+25)\name[#SPANISH] = "Cuerpo de Pajaro"
; item(#OBJECT_TRANK1+25)\name[#NORWEGIAN] = "Fugleform"
; item(#OBJECT_TRANK1+25)\name[#HUNGARIAN] = "Madár alak"
; item(#OBJECT_TRANK1+25)\name[#POLISH] = "Forma Ptaka"
; item(#OBJECT_TRANK1+25)\name[#FRENCH] = "Forme d'Oiseau"
; item(#OBJECT_TRANK1+25)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+25)\attri1 = #POTION_BIRD_SHAPE
; item(#OBJECT_TRANK1+25)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+25)\BaseValue = 20
; item(#OBJECT_TRANK1+25)\gewicht = 2
; item(#OBJECT_TRANK1+25)\Stackable = #True
; item(#OBJECT_TRANK1+25)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+26)\name[#ENGLISH] = "Cat Shape"
; item(#OBJECT_TRANK1+26)\name[#GERMAN] = "Katzengestalt"
; item(#OBJECT_TRANK1+26)\name[#SPANISH] = "Cuerpo de Gato"
; item(#OBJECT_TRANK1+26)\name[#NORWEGIAN] = "Katteform"
; item(#OBJECT_TRANK1+26)\name[#HUNGARIAN] = "Macska alak"
; item(#OBJECT_TRANK1+26)\name[#POLISH] = "Forma Kota"
; item(#OBJECT_TRANK1+26)\name[#FRENCH] = "Forme du Chat"
; item(#OBJECT_TRANK1+26)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+26)\attri1 = #POTION_CAT_SHAPE
; item(#OBJECT_TRANK1+26)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+26)\BaseValue = 40
; item(#OBJECT_TRANK1+26)\gewicht = 2
; item(#OBJECT_TRANK1+26)\Stackable = #True
; item(#OBJECT_TRANK1+26)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+27)\name[#ENGLISH] = "Dragon Shape"
; item(#OBJECT_TRANK1+27)\name[#GERMAN] = "Drachengestalt"
; item(#OBJECT_TRANK1+27)\name[#SPANISH] = "Cuerpo de Dragón"
; item(#OBJECT_TRANK1+27)\name[#NORWEGIAN] = "Drageform"
; item(#OBJECT_TRANK1+27)\name[#HUNGARIAN] = "Sárkány alak"
; item(#OBJECT_TRANK1+27)\name[#POLISH] = "Forma Smoka"
; item(#OBJECT_TRANK1+27)\name[#FRENCH] = "Forme du Dragon"
; item(#OBJECT_TRANK1+27)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+27)\attri1 = #POTION_DRAGON_SHAPE
; item(#OBJECT_TRANK1+27)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+27)\BaseValue = 80
; item(#OBJECT_TRANK1+27)\gewicht = 2
; item(#OBJECT_TRANK1+27)\Stackable = #True
; item(#OBJECT_TRANK1+27)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+28)\name[#ENGLISH] = "Walk on Water"
; item(#OBJECT_TRANK1+28)\name[#GERMAN] = "Übers Wasser Gehen"
; item(#OBJECT_TRANK1+28)\name[#SPANISH] = "Caminar Sobre el Agua"
; item(#OBJECT_TRANK1+28)\name[#NORWEGIAN] = "Gå på Vann"
; item(#OBJECT_TRANK1+28)\name[#HUNGARIAN] = "Vizen járás"
; item(#OBJECT_TRANK1+28)\name[#POLISH] = "Chodzenie po Wodzie"
; item(#OBJECT_TRANK1+28)\name[#FRENCH] = "Marcher sur l'Eau"
; item(#OBJECT_TRANK1+28)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+28)\attri1 = #POTION_WATER_WALK
; item(#OBJECT_TRANK1+28)\use_type = #USE_EQUIP
; item(#OBJECT_TRANK1+28)\BaseValue = 35
; item(#OBJECT_TRANK1+28)\gewicht = 2
; item(#OBJECT_TRANK1+28)\Stackable = #True
; item(#OBJECT_TRANK1+28)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+29)\name[#ENGLISH] = "Ward Against Missiles"
; item(#OBJECT_TRANK1+29)\name[#GERMAN] = "Schutz vor Geschossen"
; item(#OBJECT_TRANK1+29)\name[#SPANISH] = "Protección Contra Misiles"
; item(#OBJECT_TRANK1+29)\name[#NORWEGIAN] = "Skuddvern"
; item(#OBJECT_TRANK1+29)\name[#HUNGARIAN] = "Védelem a töltetek ellen"
; item(#OBJECT_TRANK1+29)\name[#POLISH] = "Ochrona przeciw Pociskom"
; item(#OBJECT_TRANK1+29)\name[#FRENCH] = "Protection contre les Projectiles"
; item(#OBJECT_TRANK1+29)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+29)\attri1 = #POTION_WARD_MISSILES
; item(#OBJECT_TRANK1+29)\use_type = #USE_EQUIP
; item(#OBJECT_TRANK1+29)\BaseValue = 35
; item(#OBJECT_TRANK1+29)\gewicht = 2
; item(#OBJECT_TRANK1+29)\Stackable = #True
; item(#OBJECT_TRANK1+29)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+30)\name[#ENGLISH] = "View Invisible"
; item(#OBJECT_TRANK1+30)\name[#GERMAN] = "Unsichtbares Sehen"
; item(#OBJECT_TRANK1+30)\name[#SPANISH] = "Ver lo Invisible"
; item(#OBJECT_TRANK1+30)\name[#NORWEGIAN] = "Se Usynlige"
; item(#OBJECT_TRANK1+30)\name[#HUNGARIAN] = "Láthatatlan érzékelése"
; item(#OBJECT_TRANK1+30)\name[#POLISH] = "Ujrzec Niewidzialne"
; item(#OBJECT_TRANK1+30)\name[#FRENCH] = "Voir l'Invisible"
; item(#OBJECT_TRANK1+30)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+30)\attri1 = #POTION_VIEW_INVISIBLE
; item(#OBJECT_TRANK1+30)\use_type = #USE_EQUIP
; item(#OBJECT_TRANK1+30)\BaseValue = 20
; item(#OBJECT_TRANK1+30)\gewicht = 2
; item(#OBJECT_TRANK1+30)\Stackable = #True
; item(#OBJECT_TRANK1+30)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+31)\name[#ENGLISH] = "Ward Against Magic"
; item(#OBJECT_TRANK1+31)\name[#GERMAN] = "Magieschutz"
; item(#OBJECT_TRANK1+31)\name[#SPANISH] = "Protección Mágica"
; item(#OBJECT_TRANK1+31)\name[#NORWEGIAN] = "Magivern"
; item(#OBJECT_TRANK1+31)\name[#HUNGARIAN] = "Védelem a mágia ellen"
; item(#OBJECT_TRANK1+31)\name[#POLISH] = "Ochrona przeciw Magii"
; item(#OBJECT_TRANK1+31)\name[#FRENCH] = "Protection contre le Magie"
; item(#OBJECT_TRANK1+31)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+31)\attri1 = #POTION_WARD_MAGIC
; item(#OBJECT_TRANK1+31)\use_type = #USE_EQUIP
; item(#OBJECT_TRANK1+31)\BaseValue = 50
; item(#OBJECT_TRANK1+31)\gewicht = 2
; item(#OBJECT_TRANK1+31)\Stackable = #True
; item(#OBJECT_TRANK1+31)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+32)\name[#ENGLISH] = "Witch Sight"
; item(#OBJECT_TRANK1+32)\name[#GERMAN] = "Hexensicht"
; item(#OBJECT_TRANK1+32)\name[#SPANISH] = "Vista de Bruja"
; item(#OBJECT_TRANK1+32)\name[#NORWEGIAN] = "Heksesyn"
; item(#OBJECT_TRANK1+32)\name[#HUNGARIAN] = "Boszorkány látómezö"
; item(#OBJECT_TRANK1+32)\name[#POLISH] = "Wzrok Wiedzmy"
; item(#OBJECT_TRANK1+32)\name[#FRENCH] = "Vision de Sorcière"
; item(#OBJECT_TRANK1+32)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+32)\attri1 = #POTION_WITCH_SIGHT
; item(#OBJECT_TRANK1+32)\use_type = #USE_EQUIP
; item(#OBJECT_TRANK1+32)\BaseValue = 40
; item(#OBJECT_TRANK1+32)\gewicht = 2
; item(#OBJECT_TRANK1+32)\Stackable = #True
; item(#OBJECT_TRANK1+32)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+33)\name[#ENGLISH] = "Invulnerability"
; item(#OBJECT_TRANK1+33)\name[#GERMAN] = "Unverwundbarkeit"
; item(#OBJECT_TRANK1+33)\name[#SPANISH] = "Invulnerabilidad"
; item(#OBJECT_TRANK1+33)\name[#NORWEGIAN] = "Udødelighet"
; item(#OBJECT_TRANK1+33)\name[#HUNGARIAN] = "Sebezhetetlenség"
; item(#OBJECT_TRANK1+33)\name[#POLISH] = "Nietykalnosc"
; item(#OBJECT_TRANK1+33)\name[#FRENCH] = "Invulnérabilité"
; item(#OBJECT_TRANK1+33)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+33)\attri1 = #POTION_INVULNERABILITY
; item(#OBJECT_TRANK1+33)\use_type = #USE_EQUIP
; item(#OBJECT_TRANK1+33)\BaseValue = 90
; item(#OBJECT_TRANK1+33)\gewicht = 2
; item(#OBJECT_TRANK1+33)\Stackable = #True
; item(#OBJECT_TRANK1+33)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+34)\name[#ENGLISH] = "Regeneration"
; item(#OBJECT_TRANK1+34)\name[#GERMAN] = "Regeneration"
; item(#OBJECT_TRANK1+34)\name[#SPANISH] = "Regeneración"
; item(#OBJECT_TRANK1+34)\name[#NORWEGIAN] = "Regenerasjon"
; item(#OBJECT_TRANK1+34)\name[#HUNGARIAN] = "Regeneráció"
; item(#OBJECT_TRANK1+34)\name[#POLISH] = "Regeneracja"
; item(#OBJECT_TRANK1+34)\name[#FRENCH] = "Régénération"
; item(#OBJECT_TRANK1+34)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+34)\attri1 = #POTION_REGENERATION
; item(#OBJECT_TRANK1+34)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+34)\BaseValue = 30
; item(#OBJECT_TRANK1+34)\gewicht = 2
; item(#OBJECT_TRANK1+34)\Stackable = #True
; item(#OBJECT_TRANK1+34)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+35)\name[#ENGLISH] = "Poison Protection"
; item(#OBJECT_TRANK1+35)\name[#GERMAN] = "Giftschutz"
; item(#OBJECT_TRANK1+35)\name[#SPANISH] = "Protección Veneno"
; item(#OBJECT_TRANK1+35)\name[#NORWEGIAN] = "Giftvern"
; item(#OBJECT_TRANK1+35)\name[#HUNGARIAN] = "Méreg elleni védelem"
; item(#OBJECT_TRANK1+35)\name[#POLISH] = "Ochrona przciw Truciznom"
; item(#OBJECT_TRANK1+35)\name[#FRENCH] = "Protection conte les Poisons"
; item(#OBJECT_TRANK1+35)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+35)\attri1 = #POTION_POISON_PROTECTION
; item(#OBJECT_TRANK1+35)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+35)\BaseValue = 30
; item(#OBJECT_TRANK1+35)\gewicht = 2
; item(#OBJECT_TRANK1+35)\Stackable = #True
; item(#OBJECT_TRANK1+35)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+36)\name[#ENGLISH] = "Self Hypnosis"
; item(#OBJECT_TRANK1+36)\name[#GERMAN] = "Selbsthypnose"
; item(#OBJECT_TRANK1+36)\name[#SPANISH] = "Hipnotizar uno Mismo"
; item(#OBJECT_TRANK1+36)\name[#NORWEGIAN] = "Selvhypnose"
; item(#OBJECT_TRANK1+36)\name[#HUNGARIAN] = "Önhipnózis"
; item(#OBJECT_TRANK1+36)\name[#POLISH] = "Samohipnoza"
; item(#OBJECT_TRANK1+36)\name[#FRENCH] = "Auto Hypnose"
; item(#OBJECT_TRANK1+36)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+36)\attri1 = #POTION_SELF_HYPNOSIS
; item(#OBJECT_TRANK1+36)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+36)\BaseValue = 20
; item(#OBJECT_TRANK1+36)\gewicht = 2
; item(#OBJECT_TRANK1+36)\Stackable = #True
; item(#OBJECT_TRANK1+36)\MinLevel = 1
; 
; item(#OBJECT_TRANK1+37)\name[#ENGLISH] = "Life Bond"
; item(#OBJECT_TRANK1+37)\name[#GERMAN] = "Lebensbund"
; item(#OBJECT_TRANK1+37)\name[#SPANISH] = "Bono de Vida"
; item(#OBJECT_TRANK1+37)\name[#NORWEGIAN] = "Livsbånd"
; item(#OBJECT_TRANK1+37)\name[#HUNGARIAN] = "Életkötelék"
; item(#OBJECT_TRANK1+37)\name[#POLISH] = "Wiezy Zycia"
; item(#OBJECT_TRANK1+37)\name[#FRENCH] = "Puit de la Vie"
; item(#OBJECT_TRANK1+37)\type = #ITEMTYPE_POTION
; item(#OBJECT_TRANK1+37)\attri1 = #POTION_LIFE_BOND
; item(#OBJECT_TRANK1+37)\use_type = #USE_DRINK
; item(#OBJECT_TRANK1+37)\BaseValue = 25
; item(#OBJECT_TRANK1+37)\gewicht = 2
; item(#OBJECT_TRANK1+37)\Stackable = #True
; item(#OBJECT_TRANK1+37)\MinLevel = 1


; IDE Options = PureBasic 4.60 (Windows - x64)
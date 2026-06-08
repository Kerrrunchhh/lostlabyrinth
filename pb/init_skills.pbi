; Initialize character skills
; -----------------------------------------------------------------------------------

Procedure InitializeSkills()
  LoadingScreen("Initializing skills...")
Protected i.w, SkillID.w
; ----------------------------------------------------------------------------------
;- Way of the Sword         
SkillID = #SKILL_COMBAT_TRAINING
skills(SkillID)\hash = "SKILL_Combat_Training"
skills(SkillID)\nummer = #SKILL_COMBAT_TRAINING
skills(SkillID)\gruppe = #SKILLTYPE_WAY_OF_THE_SWORD
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = #True
skills(SkillID)\highscoreID = 22

SkillID = #SKILL_CONSTITUTION
skills(SkillID)\hash = "SKILL_Constitution"
skills(SkillID)\nummer = #SKILL_CONSTITUTION
skills(SkillID)\gruppe = 1
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 23

SkillID = #SKILL_STRENGTH
skills(SkillID)\hash = "SKILL_Strength"
skills(SkillID)\nummer = #SKILL_STRENGTH
skills(SkillID)\gruppe = 1
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 24

SkillID = #SKILL_BERSERKER
skills(SkillID)\hash = "SKILL_Berserk"
skills(SkillID)\nummer = #SKILL_BERSERKER
skills(SkillID)\gruppe = 1
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 52

SkillID = #SKILL_DODGE
skills(SkillID)\hash = "SKILL_Dodging"
skills(SkillID)\nummer  = #SKILL_DODGE
skills(SkillID)\gruppe = 1
skills(SkillID)\kosten = 3
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 26

SkillID = #SKILL_TOUGHNESS
skills(SkillID)\hash = "SKILL_Toughness"
skills(SkillID)\nummer = #SKILL_TOUGHNESS
skills(SkillID)\gruppe = 1
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 40

SkillID = #SKILL_VETERAN
skills(SkillID)\hash = "SKILL_Veteran"
skills(SkillID)\nummer = #SKILL_VETERAN
skills(SkillID)\gruppe = 1
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 45

SkillID = #SKILL_DUELIST
skills(SkillID)\hash = "SKILL_Duelist"
skills(SkillID)\nummer = #SKILL_DUELIST
skills(SkillID)\gruppe = 1
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = #True
skills(SkillID)\highscoreID = 54

SkillID = #SKILL_BATTLELUST
skills(SkillID)\hash = "SKILL_Battlelust"
skills(SkillID)\nummer = #SKILL_BATTLELUST
skills(SkillID)\gruppe = 1
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 56

SkillID = #SKILL_TWOHANDED_FIGHTING
skills(SkillID)\hash = "SKILL_Two-Handed_Fighting"
skills(SkillID)\nummer = #SKILL_TWOHANDED_FIGHTING
skills(SkillID)\gruppe = 1
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 86

SkillID = #SKILL_HUNTER
skills(SkillID)\hash = "SKILL_Hunter"
skills(SkillID)\nummer = #SKILL_HUNTER
skills(SkillID)\gruppe = 1
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 78

SkillID = #SKILL_GEISTERJAEGER
skills(SkillID)\hash = "SKILL_Ghosthunter"
skills(SkillID)\nummer = #SKILL_GEISTERJAEGER
skills(SkillID)\gruppe = 1
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 120

SkillID = #SKILL_BLUTRAUSCH
skills(SkillID)\hash = "SKILL_Bloodlust"
skills(SkillID)\nummer = #SKILL_BLUTRAUSCH
skills(SkillID)\gruppe = 1
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 91

SkillID = #SKILL_RUNDSCHLAG
skills(SkillID)\hash = "SKILL_Whirlwind_Attack"
skills(SkillID)\nummer = #SKILL_RUNDSCHLAG
skills(SkillID)\gruppe = 1
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 101

SkillID = #SKILL_STURMANGRIFF
skills(SkillID)\hash = "SKILL_Charge_Attack"
skills(SkillID)\nummer = #SKILL_STURMANGRIFF
skills(SkillID)\gruppe = 1
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 102

SkillID = #SKILL_FLINKE_ATTACKE
skills(SkillID)\hash = "SKILL_Fast_Attack"
skills(SkillID)\nummer = #SKILL_FLINKE_ATTACKE
skills(SkillID)\gruppe = 1
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 103

SkillID = #SKILL_SCHWERTKAMPF
skills(SkillID)\hash = "SKILL_Swordfighting"
skills(SkillID)\nummer = #SKILL_SCHWERTKAMPF
skills(SkillID)\gruppe = 1
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 92

SkillID = #SKILL_AXTKAMPF
skills(SkillID)\hash = "SKILL_Axefighting"
skills(SkillID)\nummer = #SKILL_AXTKAMPF
skills(SkillID)\gruppe = 1
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 93

SkillID = #SKILL_SPEERKAMPF
skills(SkillID)\hash = "SKILL_Spearfighting"
skills(SkillID)\nummer = #SKILL_SPEERKAMPF
skills(SkillID)\gruppe = 1
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 94

SkillID = #SKILL_HAMMERKAMPF
skills(SkillID)\hash = "SKILL_Hammerfighting"
skills(SkillID)\nummer = #SKILL_HAMMERKAMPF
skills(SkillID)\gruppe = #SKILLTYPE_WAY_OF_THE_SWORD
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 95

SkillID = #SKILL_WAFFENLOSER_KAMPF
skills(SkillID)\hash = "SKILL_Unarmed_Combat"
skills(SkillID)\nummer = #SKILL_WAFFENLOSER_KAMPF
skills(SkillID)\gruppe = 1
skills(SkillID)\kosten = 1
skills(SkillID)\highscoreID = 96

SkillID = #SKILL_ANFUEHRER
skills(SkillID)\hash = "SKILL_Leader"
skills(SkillID)\nummer = #SKILL_ANFUEHRER
skills(SkillID)\gruppe = #SKILLTYPE_WAY_OF_THE_SWORD
skills(SkillID)\kosten = 2
skills(SkillID)\unique = 1
skills(SkillID)\highscoreID = 105

SkillID = #SKILL_KAMPFTECHNIKEN
skills(SkillID)\hash = "SKILL_Fighting_Styles"
skills(SkillID)\nummer = #SKILL_KAMPFTECHNIKEN
skills(SkillID)\gruppe = #SKILLTYPE_WAY_OF_THE_SWORD
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = #True
skills(SkillID)\highscoreID = 131

SkillID = #SKILL_PARRY
skills(SkillID)\hash = "SKILL_Parry"
skills(SkillID)\nummer = #SKILL_PARRY
skills(SkillID)\gruppe = #SKILLTYPE_WAY_OF_THE_SWORD
skills(SkillID)\kosten = 2
skills(SkillID)\ExtendedOnly = #True
skills(SkillID)\pet_transferable = #True
skills(SkillID)\highscoreID = 148

SkillID = #SKILL_WEAPONS_GRANDMASTERY
skills(SkillID)\hash = "SKILL_Weapons_Grandmastery"
skills(SkillID)\nummer = #SKILL_WEAPONS_GRANDMASTERY
skills(SkillID)\gruppe = #SKILLTYPE_WAY_OF_THE_SWORD
skills(SkillID)\kosten = 4
skills(SkillID)\pet_transferable = #True
skills(SkillID)\highscoreID = 149

; ---------------------------------------------------------------------------------
;- Way of the Bow

SkillID = #SKILL_BOGENSCHIESSEN
skills(SkillID)\hash = "SKILL_Archery"
skills(SkillID)\nummer = #SKILL_BOGENSCHIESSEN
skills(SkillID)\gruppe = 2
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 50

SkillID = #SKILL_GEWANDTHEIT
skills(SkillID)\hash = "SKILL_Dexterity"
skills(SkillID)\nummer = #SKILL_GEWANDTHEIT
skills(SkillID)\gruppe = 2
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 25

SkillID = #SKILL_ZEN_BOGEN
skills(SkillID)\hash = "SKILL_Zen_Bowmastery"
skills(SkillID)\nummer = #SKILL_ZEN_BOGEN
skills(SkillID)\gruppe = 2
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 104

SkillID = #SKILL_PFEILMACHER
skills(SkillID)\hash = "SKILL_Fletching"
skills(SkillID)\nummer = #SKILL_PFEILMACHER
skills(SkillID)\gruppe = 2
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 117

SkillID = #SKILL_SCHARFSCHUETZE
skills(SkillID)\hash = "SKILL_Sharpshooter"
skills(SkillID)\nummer = #SKILL_SCHARFSCHUETZE
skills(SkillID)\gruppe = 2
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = #True
skills(SkillID)\highscoreID = 118

SkillID = #SKILL_PRECISE_SHOT
skills(SkillID)\hash = "SKILL_Precise_Shot"
skills(SkillID)\nummer = #SKILL_PRECISE_SHOT
skills(SkillID)\gruppe = 2
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = #True
skills(SkillID)\highscoreID = 136

SkillID = #SKILL_ACCURACY
skills(SkillID)\hash = "SKILL_Accuracy"
skills(SkillID)\nummer = #SKILL_ACCURACY
skills(SkillID)\gruppe = 2
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = #True
skills(SkillID)\highscoreID = 137

SkillID = #SKILL_ARCANE_SHOT
skills(SkillID)\hash = "SKILL_Arcane_Shot"
skills(SkillID)\nummer = #SKILL_ARCANE_SHOT
skills(SkillID)\gruppe = 2
skills(SkillID)\kosten = 1
skills(SkillID)\pet_transferable = #True
skills(SkillID)\highscoreID = 138

; ---------------------------------------------------------------------------------

; SkillID = #SKILL_WEG_DER_MAGIE
; skills(SkillID)\hash = "SKILL_Way_of_Magic"
; skills(SkillID)\nummer = 0
; skills(SkillID)\kosten = 0

SkillID = #SKILL_ARKANE_GABE
skills(SkillID)\hash = "SKILL_Arcane_Power"
skills(SkillID)\nummer = #SKILL_ARKANE_GABE
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 4
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 1

SkillID = #SKILL_LEYKONTAKT
skills(SkillID)\hash = "SKILL_Leylines_Contact"
skills(SkillID)\nummer = #SKILL_LEYKONTAKT
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 2

SkillID = #SKILL_MAGIELEHRE
skills(SkillID)\hash = "SKILL_Magic_Training"
skills(SkillID)\nummer = #SKILL_MAGIELEHRE
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 3

SkillID = #SKILL_ZAUBERMACHT
skills(SkillID)\hash = "SKILL_Spell_Power"
skills(SkillID)\nummer = #SKILL_ZAUBERMACHT
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 4

SkillID = #SKILL_MANA
skills(SkillID)\hash = "SKILL_Mana"
skills(SkillID)\nummer = #SKILL_MANA
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 41

SkillID = #SKILL_NATURAL_MANA
skills(SkillID)\hash = "SKILL_Natural_Mana"
skills(SkillID)\nummer = #SKILL_NATURAL_MANA
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 130

SkillID = #SKILL_SORCERY
skills(SkillID)\hash = "SKILL_Sorcery"
skills(SkillID)\nummer = #SKILL_SORCERY
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 46

SkillID = #SKILL_ALTE_MAGIE
skills(SkillID)\hash = "SKILL_Elder_Magic"
skills(SkillID)\nummer = #SKILL_ALTE_MAGIE
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 4
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 49

SkillID = #SKILL_MAGIERESISTENZ
skills(SkillID)\hash = "SKILL_Magic_Resistance"
skills(SkillID)\nummer = #SKILL_MAGIERESISTENZ
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 5

SkillID = #SKILL_ALCHEMIE
skills(SkillID)\hash = "SKILL_Alchemy"
skills(SkillID)\nummer = #SKILL_ALCHEMIE
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 6

SkillID = #SKILL_THAUMATURGIE
skills(SkillID)\hash = "SKILL_Thaumaturgy"
skills(SkillID)\nummer = #SKILL_THAUMATURGIE
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 7

SkillID = #SKILL_BLUTMAGIE
skills(SkillID)\hash = "SKILL_Blood_Magic"
skills(SkillID)\nummer = #SKILL_BLUTMAGIE
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 57

SkillID = #SKILL_ARCANE_WRITINGS
skills(SkillID)\hash = "SKILL_Arcane_Writings"
skills(SkillID)\nummer = #SKILL_ARCANE_WRITINGS
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
;skills(SkillID)\unique = #True
skills(SkillID)\highscoreID = 42

SkillID = #SKILL_STERNENMAGIE
skills(SkillID)\hash = "SKILL_Star_Magic"
skills(SkillID)\nummer = #SKILL_STERNENMAGIE
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 10

SkillID = #SKILL_ILLUSIONSMAGIE
skills(SkillID)\hash = "SKILL_Illusion_Magic"
skills(SkillID)\nummer = #SKILL_ILLUSIONSMAGIE
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 11

SkillID = #SKILL_WARLOCK
skills(SkillID)\hash = "SKILL_Warlock"
skills(SkillID)\nummer = #SKILL_WARLOCK
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 12

SkillID = #SKILL_WEISSE_MAGIE
skills(SkillID)\hash = "SKILL_White_Magic"
skills(SkillID)\nummer = #SKILL_WEISSE_MAGIE
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 13

SkillID = #SKILL_SCHWARZE_MAGIE
skills(SkillID)\hash = "SKILL_Black_Magic"
skills(SkillID)\nummer = #SKILL_SCHWARZE_MAGIE
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 14

SkillID = #SKILL_FEUERMAGIE
skills(SkillID)\hash = "SKILL_Fire_Magic"
skills(SkillID)\nummer = #SKILL_FEUERMAGIE
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 15

SkillID = #SKILL_WASSERMAGIE
skills(SkillID)\hash = "SKILL_Water_Magic"
skills(SkillID)\nummer = #SKILL_WASSERMAGIE
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 16

SkillID = #SKILL_ERDMAGIE
skills(SkillID)\hash = "SKILL_Earth_Magic"
skills(SkillID)\nummer = #SKILL_ERDMAGIE
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 17

SkillID = #SKILL_LUFTMAGIE
skills(SkillID)\hash = "SKILL_Air_Magic"
skills(SkillID)\nummer = #SKILL_LUFTMAGIE
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 18

SkillID = #SKILL_DRUIDENMAGIE
skills(SkillID)\hash = "SKILL_Druid_Magic"
skills(SkillID)\nummer = #SKILL_DRUIDENMAGIE
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 19

SkillID = #SKILL_HEXEREI
skills(SkillID)\hash = "SKILL_Witchcraft"
skills(SkillID)\nummer = #SKILL_HEXEREI
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 20

SkillID = #SKILL_HOHE_MAGIE
skills(SkillID)\hash = "SKILL_High_Magic"
skills(SkillID)\nummer = #SKILL_HOHE_MAGIE
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 21

SkillID = #SKILL_ZAUBERLIEDER
skills(SkillID)\hash = "SKILL_Spellsongs"
skills(SkillID)\nummer = #SKILL_ZAUBERLIEDER
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 60

SkillID = #SKILL_BESTAENDIGKEIT
skills(SkillID)\hash = "SKILL_Stable_Magic"
skills(SkillID)\nummer = #SKILL_BESTAENDIGKEIT
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 75

SkillID = #SKILL_ELEMENTARMAGIE
skills(SkillID)\hash = "SKILL_Elementary_Magic"
skills(SkillID)\nummer = #SKILL_ELEMENTARMAGIE
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 6
skills(SkillID)\highscoreID = 97

SkillID = #SKILL_ZAUBERFUERST
skills(SkillID)\hash = "SKILL_Mage_Lord"
skills(SkillID)\nummer = #SKILL_ZAUBERFUERST
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\unique = #True
skills(SkillID)\highscoreID = 106

SkillID = #SKILL_SCROLLORE
skills(SkillID)\hash = "SKILL_Scroll_Lore"
skills(SkillID)\nummer = #SKILL_SCROLLORE
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 4
skills(SkillID)\highscoreID = 107

SkillID = #SKILL_FREIE_MAGIE
skills(SkillID)\hash = "SKILL_Free_Magic"
skills(SkillID)\nummer = #SKILL_FREIE_MAGIE
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 5
skills(SkillID)\highscoreID = 114

SkillID = #SKILL_ZAUBERWEBEN
skills(SkillID)\hash = "SKILL_Spellweaving"
skills(SkillID)\nummer = #SKILL_ZAUBERWEBEN
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 3
skills(SkillID)\highscoreID = 132

SkillID = #SKILL_BESCHWOERER
skills(SkillID)\hash = "SKILL_Summoner"
skills(SkillID)\nummer = #SKILL_BESCHWOERER
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 122

SkillID = #SKILL_TIME_MAGIC
skills(SkillID)\hash = "SKILL_Time_Magic"
skills(SkillID)\nummer = #SKILL_TIME_MAGIC
skills(SkillID)\gruppe = 3
skills(SkillID)\kosten = 2
skills(SkillID)\ExtendedOnly = #True
skills(SkillID)\highscoreID = 145

; ----------------------------------------------------------------------------------------

; SkillID = #SKILL_WEG_DER_SCHATTEN
; skills(SkillID)\hash = "SKILL_Way_of_Shadows"
; skills(SkillID)\nummer = 0
; skills(SkillID)\kosten = 0

SkillID = #SKILL_FALLENKUNDE
skills(SkillID)\hash = "SKILL_Trap_Lore"
skills(SkillID)\nummer = #SKILL_FALLENKUNDE
skills(SkillID)\gruppe = 4
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 28

SkillID = #SKILL_WAHRNEHMUNG
skills(SkillID)\hash = "SKILL_Perception"
skills(SkillID)\nummer = #SKILL_WAHRNEHMUNG
skills(SkillID)\gruppe = 4
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 29

SkillID = #SKILL_NACHTSICHT
skills(SkillID)\hash = "SKILL_Night_Vision"
skills(SkillID)\nummer = #SKILL_NACHTSICHT
skills(SkillID)\gruppe = 4
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 30

SkillID = #SKILL_SCHLEICHEN
skills(SkillID)\hash = "SKILL_Stealth"
skills(SkillID)\nummer = #SKILL_SCHLEICHEN
skills(SkillID)\gruppe = 4
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 32

SkillID = #SKILL_SCHLOESSER_OEFFNEN
skills(SkillID)\hash = "SKILL_Pick_Locks"
skills(SkillID)\nummer = #SKILL_SCHLOESSER_OEFFNEN
skills(SkillID)\gruppe = 4
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 33

SkillID = #SKILL_PICK_POCKETS
skills(SkillID)\hash = "SKILL_Thievery"
skills(SkillID)\nummer = #SKILL_PICK_POCKETS
skills(SkillID)\gruppe = 4
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 34

SkillID = #SKILL_ASSASSINE
skills(SkillID)\hash = "SKILL_Assassination"
skills(SkillID)\nummer = #SKILL_ASSASSINE
skills(SkillID)\gruppe = 4
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 48

SkillID = #SKILL_GEFAHREN_SPUEREN
skills(SkillID)\hash = "SKILL_Danger_Sense"
skills(SkillID)\nummer = #SKILL_GEFAHREN_SPUEREN
skills(SkillID)\gruppe = 4
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 89

SkillID = #SKILL_SCHATZJAEGER
skills(SkillID)\hash = "SKILL_Treasure_Hunter"
skills(SkillID)\nummer = #SKILL_SCHATZJAEGER
skills(SkillID)\gruppe = 4
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 99

SkillID = #SKILL_ERDE_SPUEREN
skills(SkillID)\hash = "SKILL_Sense_Earth"
skills(SkillID)\nummer = #SKILL_ERDE_SPUEREN
skills(SkillID)\gruppe = 4
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 100

SkillID = #SKILL_MONSTER_SPUEREN
skills(SkillID)\hash = "SKILL_Monstersense"
skills(SkillID)\nummer = #SKILL_MONSTER_SPUEREN
skills(SkillID)\gruppe = 4
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 119

SkillID = #SKILL_CANNIBAL
skills(SkillID)\hash = "SKILL_Cannibal"
skills(SkillID)\nummer = #SKILL_CANNIBAL
skills(SkillID)\gruppe = #SKILLTYPE_WAY_OF_SHADOW
skills(SkillID)\kosten = 3
skills(SkillID)\highscoreID = 134

SkillID = #SKILL_VAMPIRISM
skills(SkillID)\hash = "SKILL_Vampirism"
skills(SkillID)\nummer = #SKILL_VAMPIRISM
skills(SkillID)\gruppe = #SKILLTYPE_WAY_OF_SHADOW
skills(SkillID)\kosten = 4
skills(SkillID)\highscoreID = 135

SkillID = #SKILL_KOPFGELDJAEGER
skills(SkillID)\hash = "SKILL_Headhunter"
skills(SkillID)\nummer = #SKILL_KOPFGELDJAEGER
skills(SkillID)\gruppe = #SKILLTYPE_WAY_OF_SHADOW
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 77

SkillID = #SKILL_BOUNTY_HUNTER
skills(SkillID)\hash = "SKILL_Bounty_Hunter"
skills(SkillID)\nummer = #SKILL_BOUNTY_HUNTER
skills(SkillID)\gruppe = #SKILLTYPE_WAY_OF_SHADOW
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 129

; ----------------------------------------------------------------------------------
;- Way of the Adventurer

SkillID = #SKILL_GLUECK
skills(SkillID)\hash = "SKILL_Luck"
skills(SkillID)\nummer = #SKILL_GLUECK
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 35

SkillID = #SKILL_GIFTRESISTENZ
skills(SkillID)\hash = "SKILL_Poison_Resistance"
skills(SkillID)\nummer = #SKILL_GIFTRESISTENZ
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 36

SkillID = #SKILL_RESIST_FIRE
skills(SkillID)\hash = "SKILL_Resist_Fire"
skills(SkillID)\nummer = #SKILL_RESIST_FIRE
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 1
skills(SkillID)\pet_transferable = 1
skills(SkillID)\ExtendedOnly = #True
skills(SkillID)\highscoreID = 151

SkillID = #SKILL_RESIST_COLD
skills(SkillID)\hash = "SKILL_Resist_Cold"
skills(SkillID)\nummer = #SKILL_RESIST_COLD
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 1
skills(SkillID)\pet_transferable = 1
skills(SkillID)\ExtendedOnly = #True
skills(SkillID)\highscoreID = 152

SkillID = #SKILL_RESIST_LIGHTNING
skills(SkillID)\hash = "SKILL_Resist_Lightning"
skills(SkillID)\nummer = #SKILL_RESIST_LIGHTNING
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 1
skills(SkillID)\pet_transferable = 1
skills(SkillID)\ExtendedOnly = #True
skills(SkillID)\highscoreID = 153

SkillID = #SKILL_HEILKUNDE
skills(SkillID)\hash = "SKILL_First_Aid"
skills(SkillID)\nummer = #SKILL_HEILKUNDE
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 39

SkillID = #SKILL_KARTOGRAPHIE
skills(SkillID)\hash = "SKILL_Cartography"
skills(SkillID)\nummer = #SKILL_KARTOGRAPHIE
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 43

SkillID = #SKILL_PATHFINDING
skills(SkillID)\hash = "SKILL_Pathfinder"
skills(SkillID)\nummer = #SKILL_PATHFINDING
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 2
skills(SkillID)\unique = #True
skills(SkillID)\highscoreID = 108

SkillID = #SKILL_SPELUNKER
skills(SkillID)\hash = "SKILL_Spelunker"
skills(SkillID)\nummer = #SKILL_SPELUNKER
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 44

SkillID = #SKILL_ERBSCHAFT
skills(SkillID)\hash = "SKILL_Heirloom"
skills(SkillID)\nummer = #SKILL_ERBSCHAFT
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 47

SkillID = #SKILL_UDJAT
skills(SkillID)\hash = "SKILL_Experienced"
skills(SkillID)\nummer = #SKILL_UDJAT
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 2
;skills(SkillID)\unique = #True
skills(SkillID)\highscoreID = 59

SkillID = #SKILL_WEISHEIT
skills(SkillID)\hash = "SKILL_Wisdom"
skills(SkillID)\nummer = #SKILL_WEISHEIT
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 2
;skills(SkillID)\unique = #True
skills(SkillID)\highscoreID = 71

SkillID = #SKILL_RINGMEISTERUNG
skills(SkillID)\hash = "SKILL_Ringmastery"
skills(SkillID)\nummer = #SKILL_RINGMEISTERUNG
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 87

SkillID = #SKILL_UEBERLEBEN
skills(SkillID)\hash = "SKILL_Survival_Expert"
skills(SkillID)\nummer = #SKILL_UEBERLEBEN
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 109

SkillID = #SKILL_HAENDLER
skills(SkillID)\hash = "SKILL_Merchant"
skills(SkillID)\nummer = #SKILL_HAENDLER
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 110

SkillID = #SKILL_SOELDNER
skills(SkillID)\hash = "SKILL_Mercenary"
skills(SkillID)\nummer = #SKILL_SOELDNER
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 0
skills(SkillID)\highscoreID = 116

SkillID = #SKILL_SCHMIEDEKUNST
skills(SkillID)\hash = "SKILL_Crafting"
skills(SkillID)\nummer = #SKILL_SCHMIEDEKUNST
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 113

SkillID = #SKILL_ELFENBLUT
skills(SkillID)\hash = "SKILL_Elf_Blood"
skills(SkillID)\nummer = #SKILL_ELFENBLUT
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 55

SkillID = #SKILL_STAEMMIG
skills(SkillID)\hash = "SKILL_Sturdy"
skills(SkillID)\nummer = #SKILL_STAEMMIG
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 123

SkillID = #SKILL_SWIFT
skills(SkillID)\hash = "SKILL_Swiftness"
skills(SkillID)\nummer = #SKILL_SWIFT
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 124

SkillID = #SKILL_KAMPF_IN_RUESTUNG
skills(SkillID)\hash = "SKILL_Armor_Mastery"
skills(SkillID)\nummer = #SKILL_KAMPF_IN_RUESTUNG
skills(SkillID)\gruppe = 5
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 27

SkillID = #SKILL_PACK_MULE
skills(SkillID)\hash = "SKILL_Pack_Mule"
skills(SkillID)\nummer = #SKILL_PACK_MULE
skills(SkillID)\gruppe = #SKILLTYPE_WAY_OF_THE_ADVENTURER
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = #True
skills(SkillID)\highscoreID = 115

; -----------------------------------------------------------------------------------
;- Way of the Gods
; SkillID = #SKILL_WEG_DER_GOETTER
; skills(SkillID)\hash = "SKILL_Way_of_the_Gods"
; skills(SkillID)\nummer = 0
; skills(SkillID)\kosten = 0

SkillID = #SKILL_AKOLYTH
skills(SkillID)\hash = "SKILL_Akolyth"
skills(SkillID)\nummer = #SKILL_AKOLYTH
skills(SkillID)\gruppe = 6
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 8

SkillID = #SKILL_MYSTISCHE_ATTACKE
skills(SkillID)\hash = "SKILL_Mystic_Attack"
skills(SkillID)\nummer = #SKILL_MYSTISCHE_ATTACKE
skills(SkillID)\gruppe = 6
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 88

SkillID = #SKILL_VISIONEN
skills(SkillID)\hash = "SKILL_Visions"
skills(SkillID)\nummer = #SKILL_VISIONEN 
skills(SkillID)\gruppe = 6
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 111

SkillID = #SKILL_PALADIN
skills(SkillID)\hash = "SKILL_Paladin"
skills(SkillID)\nummer = #SKILL_PALADIN
skills(SkillID)\gruppe = #SKILLTYPE_WAY_OF_THE_GODS
skills(SkillID)\kosten = 2
skills(SkillID)\pet_transferable = #True
skills(SkillID)\highscoreID = 76

SkillID = #SKILL_GOTT_DES_KRIEGES
skills(SkillID)\hash = "SKILL_God_of_War"
skills(SkillID)\nummer = #SKILL_GOTT_DES_KRIEGES
skills(SkillID)\gruppe = 6
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 79

SkillID = #SKILL_GOTT_DES_TODES
skills(SkillID)\hash = "SKILL_God_of_Death"
skills(SkillID)\nummer = #SKILL_GOTT_DES_TODES
skills(SkillID)\gruppe = 6
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 80

SkillID = #SKILL_GOETTIN_DER_WEISHEIT
skills(SkillID)\hash = "SKILL_Goddess_of_Wisdom"
skills(SkillID)\nummer = #SKILL_GOETTIN_DER_WEISHEIT
skills(SkillID)\gruppe = 6
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 81

SkillID = #SKILL_GOETTIN_DER_HEILUNG
skills(SkillID)\hash = "SKILL_Goddess_of_Healing"
skills(SkillID)\nummer = #SKILL_GOETTIN_DER_HEILUNG
skills(SkillID)\gruppe = 6
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 82

SkillID = #SKILL_GOTT_DER_GEHEIMNISSE
skills(SkillID)\hash = "SKILL_God_of_Secrets"
skills(SkillID)\nummer = #SKILL_GOTT_DER_GEHEIMNISSE
skills(SkillID)\gruppe = 6
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 84

SkillID = #SKILL_GOTT_DES_REICHTUMS
skills(SkillID)\hash = "SKILL_God_of_Wealth"
skills(SkillID)\nummer = #SKILL_GOTT_DES_REICHTUMS
skills(SkillID)\gruppe = 6
skills(SkillID)\kosten = 2
skills(SkillID)\highscoreID = 83

SkillID = #SKILL_FAVOURED_OF_THE_GODS
skills(SkillID)\hash = "SKILL_Favoured_of_the_Gods"
skills(SkillID)\nummer = #SKILL_FAVOURED_OF_THE_GODS
skills(SkillID)\gruppe = 6
skills(SkillID)\kosten = 1
skills(SkillID)\ExtendedOnly = #True
skills(SkillID)\pet_transferable = #True
skills(SkillID)\highscoreID = 146

; -----------------------------------------------------------------------------------
;- Perks

SkillID = #SKILL_WURFWAFFEN
skills(SkillID)\hash = "SKILL_Throwing_Weapons"
skills(SkillID)\nummer = #SKILL_WURFWAFFEN
skills(SkillID)\gruppe = 7
skills(SkillID)\kosten = 1
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 98

SkillID = #SKILL_KLETTERN
skills(SkillID)\hash = "SKILL_Climbing"
skills(SkillID)\nummer = #SKILL_KLETTERN
skills(SkillID)\gruppe = 7
skills(SkillID)\kosten = 1
skills(SkillID)\highscoreID = 37

SkillID = #SKILL_SCHWIMMEN
skills(SkillID)\hash = "SKILL_Swimming"
skills(SkillID)\nummer = #SKILL_SCHWIMMEN
skills(SkillID)\gruppe = 7
skills(SkillID)\kosten = 1
skills(SkillID)\highscoreID = 38

SkillID = #SKILL_KRAEUTERKUNDE
skills(SkillID)\hash = "SKILL_Herb_Lore"
skills(SkillID)\nummer = #SKILL_KRAEUTERKUNDE
skills(SkillID)\gruppe = 7
skills(SkillID)\kosten = 1
skills(SkillID)\highscoreID = 51

SkillID = #SKILL_FEILSCHEN
skills(SkillID)\hash = "SKILL_Haggle"
skills(SkillID)\nummer = #SKILL_FEILSCHEN
skills(SkillID)\gruppe = 7
skills(SkillID)\kosten = 1
skills(SkillID)\highscoreID = 53

SkillID = #SKILL_MONSTERKUNDE
skills(SkillID)\hash = "SKILL_Monster_Lore"
skills(SkillID)\nummer = #SKILL_MONSTERKUNDE
skills(SkillID)\gruppe = 7
skills(SkillID)\kosten = 1
skills(SkillID)\pet_transferable = 1
skills(SkillID)\highscoreID = 58

SkillID = #SKILL_GIFTKENNTNIS
skills(SkillID)\hash = "SKILL_Poisonlore"
skills(SkillID)\nummer = #SKILL_GIFTKENNTNIS
skills(SkillID)\gruppe = 7
skills(SkillID)\kosten = 1
skills(SkillID)\highscoreID = 90

SkillID = #SKILL_NATIVE_MAGIE
skills(SkillID)\hash = "SKILL_Native_Sorcery"
skills(SkillID)\nummer = #SKILL_NATIVE_MAGIE
skills(SkillID)\gruppe = 7
skills(SkillID)\kosten = 1
skills(SkillID)\highscoreID = 121

SkillID = #SKILL_MONKEY_GRIP
skills(SkillID)\hash = "SKILL_Monkey_Grip"
skills(SkillID)\nummer = #SKILL_MONKEY_GRIP
skills(SkillID)\gruppe = 7
skills(SkillID)\kosten = 1
skills(SkillID)\pet_transferable = #True
skills(SkillID)\highscoreID = 128

SkillID = #SKILL_FAST_LEARNER
skills(SkillID)\hash = "SKILL_Fast_Learner"
skills(SkillID)\nummer = #SKILL_FAST_LEARNER
skills(SkillID)\gruppe = 7
skills(SkillID)\kosten = 1
skills(SkillID)\pet_transferable = #False
skills(SkillID)\ExtendedOnly = #True
skills(SkillID)\highscoreID = 144

SkillID = #SKILL_DIPLOMACY
skills(SkillID)\hash = "SKILL_Diplomacy"
skills(SkillID)\nummer = #SKILL_DIPLOMACY
skills(SkillID)\gruppe = 7
skills(SkillID)\kosten = 1
skills(SkillID)\pet_transferable = #False
skills(SkillID)\ExtendedOnly = #True
skills(SkillID)\highscoreID = 147

SkillID = #SKILL_DRUNKEN_MASTER
skills(SkillID)\hash = "SKILL_Drunken_Master"
skills(SkillID)\nummer = #SKILL_DRUNKEN_MASTER
skills(SkillID)\gruppe = 7
skills(SkillID)\kosten = 1
skills(SkillID)\pet_transferable = #False
skills(SkillID)\ExtendedOnly = #True
skills(SkillID)\highscoreID = 150

; -----------------------------------------------------------------------------------
;- Flaws
SkillID = #SKILL_SCHWACH
skills(SkillID)\hash = "SKILL_Weak"
skills(SkillID)\nummer = #SKILL_SCHWACH
skills(SkillID)\gruppe = 8
skills(SkillID)\kosten = -2
skills(SkillID)\highscoreID = 61

SkillID = #SKILL_UNAUFMERKSAM
skills(SkillID)\hash = "SKILL_Unobservant"
skills(SkillID)\nummer = #SKILL_UNAUFMERKSAM
skills(SkillID)\gruppe = 8
skills(SkillID)\kosten = -2
skills(SkillID)\pet_transferable = 2 ;forced transfer
skills(SkillID)\highscoreID = 63

SkillID = #SKILL_GERINGES_MANA
skills(SkillID)\hash = "SKILL_Low_Mana"
skills(SkillID)\nummer = #SKILL_GERINGES_MANA
skills(SkillID)\gruppe = 8
skills(SkillID)\kosten = -2
skills(SkillID)\highscoreID = 64

SkillID = #SKILL_GIFTSCHWAECHE
skills(SkillID)\hash = "SKILL_Poison_Weakness"
skills(SkillID)\nummer = #SKILL_GIFTSCHWAECHE
skills(SkillID)\gruppe = 8
skills(SkillID)\kosten = -2
skills(SkillID)\highscoreID = 65

SkillID = #SKILL_MAGIESCHWAECHE
skills(SkillID)\hash = "SKILL_Magic_Weakness"
skills(SkillID)\nummer = #SKILL_MAGIESCHWAECHE
skills(SkillID)\gruppe = 8
skills(SkillID)\kosten = -2
skills(SkillID)\highscoreID = 66

SkillID = #SKILL_VERFLUCHT
skills(SkillID)\hash = "SKILL_Cursed"
skills(SkillID)\nummer = #SKILL_VERFLUCHT
skills(SkillID)\gruppe = 8
skills(SkillID)\kosten = -2
skills(SkillID)\highscoreID = 67

SkillID = #SKILL_GOTTLOS
skills(SkillID)\hash = "SKILL_Forsaken"
skills(SkillID)\nummer = #SKILL_GOTTLOS
skills(SkillID)\gruppe = 8
skills(SkillID)\kosten = -2
skills(SkillID)\highscoreID = 68

SkillID = #SKILL_KURZSICHTIG
skills(SkillID)\hash = "SKILL_Short_Sighted"
skills(SkillID)\nummer = #SKILL_KURZSICHTIG
skills(SkillID)\gruppe = 8
skills(SkillID)\kosten = -3
skills(SkillID)\highscoreID = 69

SkillID = #SKILL_DUMM
skills(SkillID)\hash = "SKILL_Stupid"
skills(SkillID)\nummer = #SKILL_DUMM
skills(SkillID)\gruppe = 8
skills(SkillID)\kosten = -2
skills(SkillID)\highscoreID = 70

SkillID = #SKILL_AUSGESTOSSEN
skills(SkillID)\hash = "SKILL_Outcast"
skills(SkillID)\nummer = #SKILL_AUSGESTOSSEN
skills(SkillID)\gruppe = 8
skills(SkillID)\kosten = -2
skills(SkillID)\highscoreID = 74

SkillID = #SKILL_DISJUNCT
skills(SkillID)\hash = "SKILL_Disjunct"
skills(SkillID)\nummer = #SKILL_DISJUNCT
skills(SkillID)\gruppe = 8
skills(SkillID)\kosten = -2
skills(SkillID)\highscoreID = 73

SkillID = #SKILL_KEINE_BASISMAGIE
skills(SkillID)\hash = "SKILL_No_Basic_Magic"
skills(SkillID)\nummer = #SKILL_KEINE_BASISMAGIE
skills(SkillID)\gruppe = 8
skills(SkillID)\kosten = -2
skills(SkillID)\highscoreID = 72

SkillID = #SKILL_KURZE_MAGIE
skills(SkillID)\hash = "SKILL_Short_Magic"
skills(SkillID)\nummer = #SKILL_KURZE_MAGIE
skills(SkillID)\gruppe = 8
skills(SkillID)\kosten = -2
skills(SkillID)\highscoreID = 85

SkillID = #SKILL_LAHM
skills(SkillID)\hash = "SKILL_Lame"
skills(SkillID)\nummer = #SKILL_LAHM
skills(SkillID)\gruppe = 8
skills(SkillID)\kosten = -2
skills(SkillID)\highscoreID = 112

SkillID = #SKILL_KEIN_ANGRIFF
skills(SkillID)\hash = "SKILL_Pacifist"
skills(SkillID)\nummer = #SKILL_KEIN_ANGRIFF
skills(SkillID)\gruppe = 8
skills(SkillID)\kosten = -2
skills(SkillID)\highscoreID = 133

SkillID = #SKILL_NO_MAGIC
skills(SkillID)\hash = "SKILL_No_Magic"
skills(SkillID)\nummer = #SKILL_NO_MAGIC
skills(SkillID)\gruppe = 8
skills(SkillID)\kosten = -7
skills(SkillID)\highscoreID = 142

SkillID = #SKILL_CLUMSY
skills(SkillID)\hash = "SKILL_Clumsy"
skills(SkillID)\nummer = #SKILL_CLUMSY
skills(SkillID)\gruppe = #SKILLTYPE_FLAWS
skills(SkillID)\kosten = -2
skills(SkillID)\highscoreID = 126

SkillID = #SKILL_GLUTTONY
skills(SkillID)\hash = "SKILL_Gluttony"
skills(SkillID)\nummer = #SKILL_GLUTTONY
skills(SkillID)\gruppe = #SKILLTYPE_FLAWS
skills(SkillID)\kosten = -2
skills(SkillID)\ExtendedOnly = #True  ;skill is only avalible in the Extended version
skills(SkillID)\highscoreID = 143

SkillID = #SKILL_UNLUCKY
skills(SkillID)\hash = "SKILL_Unlucky"
skills(SkillID)\nummer = #SKILL_UNLUCKY
skills(SkillID)\gruppe = #SKILLTYPE_FLAWS
skills(SkillID)\kosten = -2
skills(SkillID)\highscoreID = 139

SkillID = #SKILL_ARM
skills(SkillID)\hash = "SKILL_Poverty"
skills(SkillID)\nummer = #SKILL_ARM
skills(SkillID)\gruppe = #SKILLTYPE_FLAWS
skills(SkillID)\kosten = -2
skills(SkillID)\pet_transferable = 2 ;forced transfer
skills(SkillID)\highscoreID = 62

; -----------------------------------------------------------------------------------
; 
; SkillID = #SKILL_SEKUNDAERE_NACHTEILE
; skills(SkillID)\hash = "SKILL_Quirks"
; skills(SkillID)\nummer = 0
; skills(SkillID)\kosten = 0
SkillID = #SKILL_SCHWACHE_ARME
skills(SkillID)\hash = "SKILL_Weak_Arms"
skills(SkillID)\nummer = #SKILL_SCHWACHE_ARME
skills(SkillID)\gruppe = #SKILLTYPE_QUIRKS
skills(SkillID)\kosten = -1
skills(SkillID)\highscoreID = 125

SkillID = #SKILL_VERUNSTALTET
skills(SkillID)\hash = "SKILL_Disfigured"
skills(SkillID)\nummer = #SKILL_VERUNSTALTET
skills(SkillID)\gruppe = #SKILLTYPE_QUIRKS
skills(SkillID)\kosten = -1
skills(SkillID)\highscoreID = 127

SkillID = #SKILL_ILLITERATE
skills(SkillID)\hash = "SKILL_Illiterate"
skills(SkillID)\nummer = #SKILL_ILLITERATE
skills(SkillID)\gruppe = #SKILLTYPE_QUIRKS
skills(SkillID)\kosten = -1
skills(SkillID)\highscoreID = 140

SkillID = #SKILL_VEGETARIAN
skills(SkillID)\hash = "SKILL_Vegetarian"
skills(SkillID)\nummer = #SKILL_VEGETARIAN
skills(SkillID)\gruppe = #SKILLTYPE_QUIRKS
skills(SkillID)\kosten = -2
skills(SkillID)\ExtendedOnly = #True  ;skill is only avalible in the Extended version
skills(SkillID)\highscoreID = 141

; -----------------------------------------------------------------------------------

SkillID = #SKILL_NO_AMULETS
skills(SkillID)\hash = "SKILL_No_Amulets"
skills(SkillID)\nummer = #SKILL_NO_AMULETS
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = -1

SkillID = #SKILL_NO_RINGS
skills(SkillID)\hash = "SKILL_No_Rings"
skills(SkillID)\nummer = #SKILL_NO_RINGS
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = -1

SkillID = #SKILL_NO_CONSUMPTION
skills(SkillID)\hash = "SKILL_No_Consumption"
skills(SkillID)\nummer = #SKILL_NO_CONSUMPTION
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = -1

SkillID = #SKILL_NO_MAGIC_ITEMS
skills(SkillID)\hash = "SKILL_No_Magic_Items"
skills(SkillID)\nummer = #SKILL_NO_MAGIC_ITEMS
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = -1

SkillID = #SKILL_PAWS
skills(SkillID)\hash = "SKILL_No_Hands"
skills(SkillID)\nummer = #SKILL_PAWS
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = -1

SkillID = #SKILL_NO_SNEAK
skills(SkillID)\hash = "SKILL_No_Sneaking"
skills(SkillID)\nummer = #SKILL_NO_SNEAK
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = -1

SkillID = #SKILL_DISMISS
skills(SkillID)\hash = "SKILL_Release_Creature"
skills(SkillID)\nummer = #SKILL_DISMISS
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = 0

;skill numbers used only for quick slots
SkillID = #SKILL_ZAUBERWEBEN_PLUS
skills(SkillID)\hash = "SKILL_Spellweaving"
skills(SkillID)\nummer = #SKILL_ZAUBERWEBEN_PLUS
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = 0

SkillID = #SKILL_ZAUBERWEBEN_MINUS
skills(SkillID)\hash = "SKILL_Spellweaving"
skills(SkillID)\nummer = #SKILL_ZAUBERWEBEN_MINUS
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = 0

SkillID = #SKILL_FIGHTSTYLE_NORMAL                ;Any
skills(SkillID)\hash = "SKILL_Fightstyle_Normal"
skills(SkillID)\nummer = #SKILL_FIGHTSTYLE_NORMAL
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = 0

SkillID = #SKILL_FIGHTSTYLE_OFFENSIVE             ;Any
skills(SkillID)\hash = "SKILL_Fightstyle_Offensive"
skills(SkillID)\nummer = #SKILL_FIGHTSTYLE_OFFENSIVE
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = 0

SkillID = #SKILL_FIGHTSTYLE_DEFENSIVE             ;Any
skills(SkillID)\hash = "SKILL_Fightstyle_Defensive"
skills(SkillID)\nummer = #SKILL_FIGHTSTYLE_DEFENSIVE
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = 0

SkillID = #SKILL_FIGHTSTYLE_SUNDER_HAMMER         ;Hammer
skills(SkillID)\hash = "SKILL_Fightstyle_Sunder_Hammer"
skills(SkillID)\nummer = #SKILL_FIGHTSTYLE_SUNDER_HAMMER
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = 0

SkillID = #SKILL_FIGHTSTYLE_IMPALE_SPEAR          ;Spear
skills(SkillID)\hash = "SKILL_Fightstyle_Impale_Spear"
skills(SkillID)\nummer = #SKILL_FIGHTSTYLE_IMPALE_SPEAR
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = 0

SkillID = #SKILL_FIGHTSTYLE_WHIRLING_BLADE        ;Sword
skills(SkillID)\hash = "SKILL_Fightstyle_Whirling_Blade"
skills(SkillID)\nummer = #SKILL_FIGHTSTYLE_WHIRLING_BLADE
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = 0

SkillID = #SKILL_FIGHTSTYLE_STAFF_DEFENSE         ;Staff
skills(SkillID)\hash = "SKILL_Fightstyle_Staff_Defense"
skills(SkillID)\nummer = #SKILL_FIGHTSTYLE_STAFF_DEFENSE
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = 0

SkillID = #SKILL_FIGHTSTYLE_SWIFTBLADE            ;short blade
skills(SkillID)\hash = "SKILL_Fightstyle_Swiftblade"
skills(SkillID)\nummer = #SKILL_FIGHTSTYLE_SWIFTBLADE
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = 0

SkillID = #SKILL_FIGHTSTYLE_HIDDEN_BLADE          ;Dagger
skills(SkillID)\hash = "SKILL_Fightstyle_Hidden_Blade"
skills(SkillID)\nummer = #SKILL_FIGHTSTYLE_HIDDEN_BLADE
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = 0

SkillID = #SKILL_FIGHTSTYLE_SWEEPING_ATTACK       ;Polearm
skills(SkillID)\hash = "SKILL_Fightstyle_Sweeping_Attack"
skills(SkillID)\nummer = #SKILL_FIGHTSTYLE_SWEEPING_ATTACK
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = 0

SkillID = #SKILL_FIGHTSTYLE_RECKLESS_ATTACK       ;Axe
skills(SkillID)\hash = "SKILL_Fightstyle_Reckless_Attack"
skills(SkillID)\nummer = #SKILL_FIGHTSTYLE_RECKLESS_ATTACK
skills(SkillID)\gruppe = -1
skills(SkillID)\kosten = 0

skills(#SKILL_ZAUBERWEBEN_PLUS)\hash = skills(#SKILL_ZAUBERWEBEN)\hash
skills(#SKILL_ZAUBERWEBEN_MINUS)\hash = skills(#SKILL_ZAUBERWEBEN)\hash

;check for unique skillID for highscore upload
Dim collisions.b(#NR_OF_SKILLS)
For SkillID = 1 To #NR_OF_SKILLS
  i = skills(SkillID)\highscoreID 
  If i
    If collisions(i)
      LOG_ERROR("Highscore skillID conflict: "+Str(i))
    Else
      collisions(i) = #True
    EndIf
  EndIf
Next SkillID
Dim collisions(0)

EndProcedure

; -----------------------------------------------------------------------------------
;This procedure makes 2 skills exclusive from eachother. i.e picking one skill will lock the other
Procedure AddExclusiveSkills( skillA.w, skillB.w )
  Static numExclusive.w = 1
  
  ;Increase size of array by 2 first
  ReDim ExclusiveSkills.Lock( ArraySize(ExclusiveSkills()) + 2)

  ExclusiveSkills(numExclusive)\SkillID  = skillA
  ExclusiveSkills(numExclusive)\locked   = skillB
  numExclusive + 1
  
  ExclusiveSkills(numExclusive)\SkillID  = skillB
  ExclusiveSkills(numExclusive)\locked   = skillA
  numExclusive + 1
  
EndProcedure

; -----------------------------------------------------------------------------------

; initialize structures for mutual locked skills
AddExclusiveSkills( #SKILL_VERFLUCHT, #SKILL_AKOLYTH ) 

AddExclusiveSkills( #SKILL_MAGIESCHWAECHE, #SKILL_HOHE_MAGIE ) 
AddExclusiveSkills( #SKILL_MAGIESCHWAECHE, #SKILL_MAGIERESISTENZ ) 

AddExclusiveSkills( #SKILL_GIFTRESISTENZ, #SKILL_GIFTSCHWAECHE ) 

AddExclusiveSkills( #SKILL_WEISSE_MAGIE, #SKILL_SCHWARZE_MAGIE ) 
AddExclusiveSkills( #SKILL_WEISSE_MAGIE, #SKILL_GIFTSCHWAECHE ) 
AddExclusiveSkills( #SKILL_WEISSE_MAGIE, #SKILL_VERFLUCHT ) 
AddExclusiveSkills( #SKILL_WEISSE_MAGIE, #SKILL_GOTTLOS ) 

AddExclusiveSkills( #SKILL_UNAUFMERKSAM, #SKILL_ALCHEMIE ) 
AddExclusiveSkills( #SKILL_UNAUFMERKSAM, #SKILL_SCHATZJAEGER ) 
AddExclusiveSkills( #SKILL_UNAUFMERKSAM, #SKILL_VISIONEN ) 
AddExclusiveSkills( #SKILL_UNAUFMERKSAM, #SKILL_GEFAHREN_SPUEREN ) 
AddExclusiveSkills( #SKILL_UNAUFMERKSAM, #SKILL_FALLENKUNDE ) 
AddExclusiveSkills( #SKILL_UNAUFMERKSAM, #SKILL_WAHRNEHMUNG ) 

AddExclusiveSkills( #SKILL_ARM, #SKILL_VETERAN ) 
AddExclusiveSkills( #SKILL_ARM, #SKILL_SPELUNKER ) 
AddExclusiveSkills( #SKILL_ARM, #SKILL_ERBSCHAFT ) 
AddExclusiveSkills( #SKILL_ARM, #SKILL_PACK_MULE ) 
AddExclusiveSkills( #SKILL_ARM, #SKILL_SOELDNER ) 

AddExclusiveSkills( #SKILL_SCHWACH, #SKILL_BLUTRAUSCH ) 
AddExclusiveSkills( #SKILL_SCHWACH, #SKILL_BERSERKER ) 
AddExclusiveSkills( #SKILL_SCHWACH, #SKILL_TOUGHNESS ) 
AddExclusiveSkills( #SKILL_SCHWACH, #SKILL_CONSTITUTION ) 
AddExclusiveSkills( #SKILL_SCHWACH, #SKILL_STRENGTH ) 

AddExclusiveSkills( #SKILL_KURZSICHTIG, #SKILL_VISIONEN ) 
AddExclusiveSkills( #SKILL_KURZSICHTIG, #SKILL_STERNENMAGIE ) 
AddExclusiveSkills( #SKILL_KURZSICHTIG, #SKILL_NACHTSICHT ) 
AddExclusiveSkills( #SKILL_KURZSICHTIG, #SKILL_WAHRNEHMUNG ) 

AddExclusiveSkills( #SKILL_AUSGESTOSSEN, #SKILL_ZAUBERFUERST ) 
AddExclusiveSkills( #SKILL_AUSGESTOSSEN, #SKILL_PATHFINDING ) 
AddExclusiveSkills( #SKILL_AUSGESTOSSEN, #SKILL_ANFUEHRER ) 
AddExclusiveSkills( #SKILL_AUSGESTOSSEN, #SKILL_HAENDLER ) 
AddExclusiveSkills( #SKILL_AUSGESTOSSEN, #SKILL_FEILSCHEN ) 

AddExclusiveSkills( #SKILL_GOTTLOS, #SKILL_GOTT_DER_GEHEIMNISSE ) 
AddExclusiveSkills( #SKILL_GOTTLOS, #SKILL_GOTT_DES_KRIEGES ) 
AddExclusiveSkills( #SKILL_GOTTLOS, #SKILL_GOTT_DES_REICHTUMS ) 
AddExclusiveSkills( #SKILL_GOTTLOS, #SKILL_GOTT_DES_TODES ) 
AddExclusiveSkills( #SKILL_GOTTLOS, #SKILL_GOETTIN_DER_HEILUNG ) 
AddExclusiveSkills( #SKILL_GOTTLOS, #SKILL_GOETTIN_DER_WEISHEIT ) 
AddExclusiveSkills( #SKILL_GOTTLOS, #SKILL_AKOLYTH )

AddExclusiveSkills( #SKILL_GOTT_DES_TODES, #SKILL_GOTT_DES_REICHTUMS ) 

AddExclusiveSkills( #SKILL_GOTT_DES_KRIEGES, #SKILL_GOTT_DES_TODES ) 
AddExclusiveSkills( #SKILL_GOTT_DES_KRIEGES, #SKILL_GOTT_DES_REICHTUMS ) 

AddExclusiveSkills( #SKILL_GOETTIN_DER_HEILUNG, #SKILL_GOTT_DES_TODES ) 
AddExclusiveSkills( #SKILL_GOETTIN_DER_HEILUNG, #SKILL_GOTT_DES_KRIEGES ) 
AddExclusiveSkills( #SKILL_GOETTIN_DER_HEILUNG, #SKILL_GOTT_DES_REICHTUMS ) 

AddExclusiveSkills( #SKILL_GOETTIN_DER_WEISHEIT, #SKILL_GOTT_DES_REICHTUMS ) 
AddExclusiveSkills( #SKILL_GOETTIN_DER_WEISHEIT, #SKILL_GOTT_DES_KRIEGES ) 
AddExclusiveSkills( #SKILL_GOETTIN_DER_WEISHEIT, #SKILL_GOTT_DES_TODES ) 
AddExclusiveSkills( #SKILL_GOETTIN_DER_WEISHEIT, #SKILL_GOETTIN_DER_HEILUNG ) 

AddExclusiveSkills( #SKILL_GOTT_DER_GEHEIMNISSE, #SKILL_GOTT_DES_REICHTUMS ) 
AddExclusiveSkills( #SKILL_GOTT_DER_GEHEIMNISSE, #SKILL_GOTT_DES_KRIEGES ) 
AddExclusiveSkills( #SKILL_GOTT_DER_GEHEIMNISSE, #SKILL_GOTT_DES_TODES ) 
AddExclusiveSkills( #SKILL_GOTT_DER_GEHEIMNISSE, #SKILL_GOETTIN_DER_WEISHEIT ) 
AddExclusiveSkills( #SKILL_GOTT_DER_GEHEIMNISSE, #SKILL_GOETTIN_DER_HEILUNG ) 

AddExclusiveSkills( #SKILL_ELEMENTARMAGIE, #SKILL_WASSERMAGIE ) 
AddExclusiveSkills( #SKILL_ELEMENTARMAGIE, #SKILL_ERDMAGIE ) 
AddExclusiveSkills( #SKILL_ELEMENTARMAGIE, #SKILL_FEUERMAGIE ) 
AddExclusiveSkills( #SKILL_ELEMENTARMAGIE, #SKILL_LUFTMAGIE ) 

AddExclusiveSkills( #SKILL_MAGIERESISTENZ, #SKILL_ELFENBLUT ) 
AddExclusiveSkills( #SKILL_MAGIERESISTENZ, #SKILL_VERFLUCHT ) 

AddExclusiveSkills( #SKILL_HUNTER, #SKILL_DRUIDENMAGIE ) 

;AddExclusiveSkills( #SKILL_KOPFGELDJAEGER, #SKILL_HUNTER ) 
;AddExclusiveSkills( #SKILL_KOPFGELDJAEGER, #SKILL_PALADIN ) 

;AddExclusiveSkills( #SKILL_GEISTERJAEGER, #SKILL_KOPFGELDJAEGER ) 
;AddExclusiveSkills( #SKILL_GEISTERJAEGER, #SKILL_HUNTER ) 

;AddExclusiveSkills( #SKILL_BOUNTY_HUNTER, #SKILL_PALADIN ) 

AddExclusiveSkills( #SKILL_ZAUBERFUERST, #SKILL_PATHFINDING ) 
AddExclusiveSkills( #SKILL_PATHFINDING, #SKILL_ANFUEHRER ) 
AddExclusiveSkills( #SKILL_ANFUEHRER, #SKILL_ZAUBERFUERST ) 

AddExclusiveSkills( #SKILL_LAHM, #SKILL_SWIFT ) 
AddExclusiveSkills( #SKILL_LAHM, #SKILL_PATHFINDING ) 
AddExclusiveSkills( #SKILL_LAHM, #SKILL_LUFTMAGIE ) 
AddExclusiveSkills( #SKILL_LAHM, #SKILL_STURMANGRIFF ) 

;AddExclusiveSkills( #SKILL_KEINE_BASISMAGIE, #SKILL_DISJUNCT ) 
;AddExclusiveSkills( #SKILL_KEINE_BASISMAGIE, #SKILL_KURZE_MAGIE ) 
;AddExclusiveSkills( #SKILL_KEINE_BASISMAGIE, #SKILL_GERINGES_MANA )

;AddExclusiveSkills( #SKILL_DISJUNCT, #SKILL_KURZE_MAGIE ) 
AddExclusiveSkills( #SKILL_DISJUNCT, #SKILL_GERINGES_MANA )
AddExclusiveSkills( #SKILL_DISJUNCT, #SKILL_LEYKONTAKT ) 

;AddExclusiveSkills( #SKILL_KURZE_MAGIE, #SKILL_GERINGES_MANA ) 
;AddExclusiveSkills( #SKILL_KURZE_MAGIE, #SKILL_ELFENBLUT ) 
AddExclusiveSkills( #SKILL_KURZE_MAGIE, #SKILL_BESTAENDIGKEIT ) 

AddExclusiveSkills( #SKILL_GERINGES_MANA, #SKILL_MANA ) 
AddExclusiveSkills( #SKILL_GERINGES_MANA, #SKILL_NATURAL_MANA ) 

AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_KURZE_MAGIE ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_DISJUNCT ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_KEINE_BASISMAGIE ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_FREIE_MAGIE ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_ARKANE_GABE ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_LEYKONTAKT ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_MAGIELEHRE ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_ZAUBERMACHT ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_MANA ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_NATURAL_MANA ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_SORCERY ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_ALTE_MAGIE )
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_BLUTMAGIE )
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_STERNENMAGIE ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_ILLUSIONSMAGIE ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_WARLOCK ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_WEISSE_MAGIE ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_SCHWARZE_MAGIE ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_FEUERMAGIE ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_WASSERMAGIE ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_ERDMAGIE ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_LUFTMAGIE ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_DRUIDENMAGIE ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_HEXEREI ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_HOHE_MAGIE ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_BESTAENDIGKEIT ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_ELEMENTARMAGIE ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_ZAUBERFUERST ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_SCROLLORE ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_FREIE_MAGIE ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_ZAUBERWEBEN ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_BESCHWOERER ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_ARCANE_SHOT ) 
;AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_KEIN_ANGRIFF ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_GERINGES_MANA ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_TIME_MAGIC ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_ZAUBERLIEDER ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_NATIVE_MAGIE ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_GOTT_DES_TODES ) 
AddExclusiveSkills( #SKILL_NO_MAGIC, #SKILL_GOETTIN_DER_WEISHEIT )

AddExclusiveSkills( #SKILL_KEIN_ANGRIFF, #SKILL_BERSERKER ) 
AddExclusiveSkills( #SKILL_KEIN_ANGRIFF, #SKILL_BATTLELUST ) 
AddExclusiveSkills( #SKILL_KEIN_ANGRIFF, #SKILL_BLUTRAUSCH ) 
AddExclusiveSkills( #SKILL_KEIN_ANGRIFF, #SKILL_RUNDSCHLAG ) 
AddExclusiveSkills( #SKILL_KEIN_ANGRIFF, #SKILL_STURMANGRIFF ) 
AddExclusiveSkills( #SKILL_KEIN_ANGRIFF, #SKILL_FLINKE_ATTACKE ) 
AddExclusiveSkills( #SKILL_KEIN_ANGRIFF, #SKILL_SCHWERTKAMPF ) 
AddExclusiveSkills( #SKILL_KEIN_ANGRIFF, #SKILL_AXTKAMPF ) 
AddExclusiveSkills( #SKILL_KEIN_ANGRIFF, #SKILL_SPEERKAMPF ) 
AddExclusiveSkills( #SKILL_KEIN_ANGRIFF, #SKILL_HAMMERKAMPF ) 
AddExclusiveSkills( #SKILL_KEIN_ANGRIFF, #SKILL_WAFFENLOSER_KAMPF ) 
AddExclusiveSkills( #SKILL_KEIN_ANGRIFF, #SKILL_TWOHANDED_FIGHTING ) 
AddExclusiveSkills( #SKILL_KEIN_ANGRIFF, #SKILL_MONKEY_GRIP ) 
AddExclusiveSkills( #SKILL_KEIN_ANGRIFF, #SKILL_WEAPONS_GRANDMASTERY )

AddExclusiveSkills( #SKILL_VAMPIRISM, #SKILL_CANNIBAL ) 
AddExclusiveSkills( #SKILL_VAMPIRISM, #SKILL_UEBERLEBEN ) 
AddExclusiveSkills( #SKILL_VAMPIRISM, #SKILL_HEILKUNDE ) 

AddExclusiveSkills( #SKILL_DUMM, #SKILL_UDJAT ) 
AddExclusiveSkills( #SKILL_DUMM, #SKILL_WEISHEIT ) 
AddExclusiveSkills( #SKILL_DUMM, #SKILL_FAST_LEARNER ) 

AddExclusiveSkills( #SKILL_ILLITERATE, #SKILL_SCROLLORE ) 
AddExclusiveSkills( #SKILL_ILLITERATE, #SKILL_ARCANE_WRITINGS ) 

AddExclusiveSkills( #SKILL_MAGIELEHRE, #SKILL_NATIVE_MAGIE ) 

AddExclusiveSkills( #SKILL_SCHWACHE_ARME, #SKILL_MONKEY_GRIP ) 
AddExclusiveSkills( #SKILL_SCHWACHE_ARME, #SKILL_KEIN_ANGRIFF ) 

AddExclusiveSkills( #SKILL_SCHWACHE_ARME, #SKILL_SCHWERTKAMPF ) 
AddExclusiveSkills( #SKILL_SCHWACHE_ARME, #SKILL_AXTKAMPF ) 
AddExclusiveSkills( #SKILL_SCHWACHE_ARME, #SKILL_SPEERKAMPF ) 
AddExclusiveSkills( #SKILL_SCHWACHE_ARME, #SKILL_HAMMERKAMPF ) 
AddExclusiveSkills( #SKILL_SCHWACHE_ARME, #SKILL_VETERAN ) 
AddExclusiveSkills( #SKILL_SCHWACHE_ARME, #SKILL_WEAPONS_GRANDMASTERY )
AddExclusiveSkills( #SKILL_SCHWACHE_ARME, #SKILL_TWOHANDED_FIGHTING ) 

AddExclusiveSkills( #SKILL_CLUMSY, #SKILL_GEWANDTHEIT) 
AddExclusiveSkills( #SKILL_CLUMSY, #SKILL_BOGENSCHIESSEN ) 
AddExclusiveSkills( #SKILL_CLUMSY, #SKILL_ZEN_BOGEN ) 
AddExclusiveSkills( #SKILL_CLUMSY, #SKILL_SCHARFSCHUETZE ) 
AddExclusiveSkills( #SKILL_CLUMSY, #SKILL_ARCANE_SHOT ) 
AddExclusiveSkills( #SKILL_CLUMSY, #SKILL_ACCURACY ) 
AddExclusiveSkills( #SKILL_CLUMSY, #SKILL_PRECISE_SHOT ) 
;AddExclusiveSkills( #SKILL_CLUMSY, #SKILL_TWOHANDED_FIGHTING ) 
AddExclusiveSkills( #SKILL_CLUMSY, #SKILL_WURFWAFFEN) 

AddExclusiveSkills( #SKILL_KAMPF_IN_RUESTUNG, #SKILL_VERUNSTALTET ) 
AddExclusiveSkills( #SKILL_VETERAN, #SKILL_VERUNSTALTET ) 

AddExclusiveSkills( #SKILL_UNLUCKY, #SKILL_GLUECK ) 

AddExclusiveSkills( #SKILL_VEGETARIAN, #SKILL_CANNIBAL )
AddExclusiveSkills( #SKILL_VEGETARIAN, #SKILL_VAMPIRISM )
AddExclusiveSkills( #SKILL_VEGETARIAN, #SKILL_UEBERLEBEN )

AddExclusiveSkills( #SKILL_GLUTTONY, #SKILL_UEBERLEBEN )
AddExclusiveSkills( #SKILL_GLUTTONY, #SKILL_VAMPIRISM )

AddExclusiveSkills( #SKILL_FAVOURED_OF_THE_GODS, #SKILL_UNLUCKY )
AddExclusiveSkills( #SKILL_FAVOURED_OF_THE_GODS, #SKILL_GOTTLOS )
AddExclusiveSkills( #SKILL_FAVOURED_OF_THE_GODS, #SKILL_VERFLUCHT )

;AddExclusiveSkills( #SKILL_DRUNKEN_MASTER, #SKILL_WEISHEIT )
AddExclusiveSkills( #SKILL_DRUNKEN_MASTER, #SKILL_VAMPIRISM )

AddExclusiveSkills( #SKILL_PARRY, #SKILL_KEIN_ANGRIFF )
AddExclusiveSkills( #SKILL_PARRY, #SKILL_SCHWACHE_ARME )
AddExclusiveSkills( #SKILL_PARRY, #SKILL_CLUMSY )

AddExclusiveSkills( #SKILL_WEAPONS_GRANDMASTERY, #SKILL_AXTKAMPF )
AddExclusiveSkills( #SKILL_WEAPONS_GRANDMASTERY, #SKILL_HAMMERKAMPF )
AddExclusiveSkills( #SKILL_WEAPONS_GRANDMASTERY, #SKILL_SPEERKAMPF )
AddExclusiveSkills( #SKILL_WEAPONS_GRANDMASTERY, #SKILL_SCHWERTKAMPF )

AddExclusiveSkills( #SKILL_VAMPIRISM, #SKILL_RESIST_FIRE )

; -----------------------------------------------------------------------------------
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
; IDE Options = PureBasic 4.60 Beta 1 (Windows - x64)
; CursorPosition = 2163
; FirstLine = 2116
; Folding = -
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 1566
; FirstLine = 1529
; Folding = -
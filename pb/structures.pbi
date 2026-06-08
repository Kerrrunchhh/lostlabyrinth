; ----------------------------------------------------------------------------------------------------------
; All the structures
; ----------------------------------------------------------------------------------------------------------


; ----------------------------------------------------------------------------------------------------------
Structure ranged_combat_struct
  attack.w
  min_damage.w
  max_damage.w
  critical.w
EndStructure
Global ranged_combat.ranged_combat_struct


; ----------------------------------------------------------------------------------------------------------
;- Monster entity
Structure monster_type ;for monsters in the labyrinth
  number.w                       ;MonsterID
  hp.w
  status.w                       ;Monster status (sleeping, alert, etc.)
  duration.w                     ;Duration for various spell effects
  Poison.w                       ;Amount of poison in this monster
  Fear.w                         ;Number of rounds this monster is panicked
  x.w
  y.w
  room.w
  container.w                    ;brown/blue/green chest 0 = no container
  item.w                         ; item, if any, that this monster will drop
  skilldrop.w                    ;0-999 :   promille chance to determine if and what will drop for skills like hunter/paladin etc.
  *mainmonster.monster_type      ; pointer to the main monster
  AlreadyDamaged.b               ;Incremented by 1 everytime monster was damaged this turn
  flags.c                        ;been pickpocketed? / discovered (invisibles)
EndStructure

; ----------------------------------------------------------------------------------------------------------
;- Item entity
Structure item_type
  ItemID.w           ;ID of the item (i.e #OBJECT_SWORD)
  Status.w           ;General purpose variable
  Amount.w           ;How many of these items are stacked
  Equipped.b         ;It the item equipped? (#True or #False)
  Durability.w       ;How damaged is this item?
  PowerLevel.w       ;How powerful is this item?
  Duration.w         ;Number of rounds before item disappears (0 means infinite)
  Enchantments.q     ;Any magical enchantments item has
  Identified.b       ;Is item identified? (for mushrooms and potions)
EndStructure

; ----------------------------------------------------------------------------------------------------------
;- Two dimensional position vector
Structure Position
  x.w
  y.w
EndStructure


; ----------------------------------------------------------------------------------------------------------
;- Geometric circle structure
Structure Circle
  x.w
  y.w
  radius.w
EndStructure

; ----------------------------------------------------------------------------------------------------------
;- structure to hold the language translation maps
Structure LanguageEntry
  ID$                    ;"german","norwegian"
  selfname$              ;"Deutsch","Norsk"
  Map hashmap.s(2048)    ;the actual translated texts
  flag.i                 ;id number for flag sprite
EndStructure

Global Dim Translations.LanguageEntry (0)
; ----------------------------------------------------------------------------------------------------------
;- Structure for rooms
Structure room_type
  Type${32}
  x.w
  y.w
  nr_in_level.w
  Visions.b
  stat1.w
  exit_x.w
  exit_y.w
  ;only_once.w	[#NR_OF_PLAYERS+1]
EndStructure

; ----------------------------------------------------------------------------------------------------------
;A* Node
Structure NodeStructure
  x.w
  y.w
  parent_x.w
  parent_y.w
  cost.w
EndStructure

; ----------------------------------------------------------------------------------------------------------
Global NewList MovementList.Position()

; ----------------------------------------------------------------------------------------------------------
;-the labyrinth
Structure laby_tile
  Foreground.a
  Background.a
  stat1.w
  stat2.w
  *Monster.monster_type
  *Item.item_type
EndStructure


; ----------------------------------------------------------------------------------------------------------
;- Triggers
Structure trigger_struct
  x.w
  y.w
  target_x.w
  target_y.w
  signal.w
  action.w
  one_time.b
EndStructure

; ----------------------------------------------------------------------------------------------------------
;- Data structure for a Level entity
Structure WorldSaveData
  
  ;Default dungeon data
  LevelID.w                                                     ;Unique identifier for this level
  DungeonID.w                                                   ;Unique identifier for this dungeon
  DungeonLevel.w                                                ;How deep down is this level? (dungeon difficulity, detemines traps, monsters, etc.)
  Outdoor.b
  Size.w                                                        ;X*Y dungeon tiles size
  Entrance.Position
  Exit.Position
  LevelCurse.w                                                  ;if,and which curse is cast upon player with "cursed" skill
  MonsterLeaders.b[#NR_OF_MONSTERTYPES+1]
  Music.w                                                       ;The MusicID that is to be played for this level
  PlayersExplored.u                                             ;Bitmap for which players have explored this level

  ;Standard floor and wall type for this level
  FloorType.w
  WallType.w
  
  ;Special level modifiers
  LevelType.u
  LevelModifiers.u
    
  ;Trainers and merchants
  SkillTrader.w
  SmallTrader.w
  
  ;Stuff that can be only done a few times per level
  AlternateTimeline.b
  SpellBook.b
  Cauldron.b
EndStructure


Structure World Extends WorldSaveData
  
  ;Dungeon Tileset
  Array Tiles.laby_tile(0)                                 ;Pointer to array of all tiles in level
  Array Automap.b(0)                                       ;Pointer to the minimap for this level
  
  ;Linked lists and maps
  List RoomList.room_type()
  List NoSpawnZones.Position()
  Map  MonsterExists.b()
  List Trigger.trigger_struct()                            ;Trigger
  
EndStructure

; ----------------------------------------------------------------------------------------------------------
;- Data structure for a Dungeon entry
Structure DungeonEntrySave
  DungeonName.s{32}          ;Name of the dungeon
  BaseSize.w                 ;Starting size
  BaseDifficulity.w          ;Starting difficulity
  MaxDepth.w                 ;How deep is this dungeon?
  DungeonType.b              ;Only use dungeons of this type (0 for random)
  DungeonSeed.l              ;master random seed for this dungeon
  SeedDisplacement.l         ;levelgeneraton will use DungeonSeed + DungeonLevel*SeedDisplacement
  
EndStructure

;Pointers
Structure DungeonEntry Extends DungeonEntrySave
  Map *LevelList.World()    ;List of all levels in this dungeon
EndStructure

; ----------------------------------------------------------------------------------------------------------
;- Save games
Structure SaveGame
  valid.b
  version.s
  checksum.s
  name.s
  date.s
  level.s
  numplayers.s
EndStructure

; ----------------------------------------------------------------------------------------------------------
;- Player Statistics
Structure PlayerStatistics 
  MonstersKilled.l          ;Monsters killed
  ;DungeonsExplored.w        ;Number of new dungeons explored
  LevelsExplored.w          ;Number of new levels explored
  TotalSteps.l              ;Number of steps taken
  ItemsEaten.w              ;Number of foodstuffs eaten
  ItemsDrunk.w              ;Number of times drinked
  WishesUsed.w              ;Number of wishes spent
  RoomsExplored.w           ;Number of rooms explored
  TrapsDisarmed.w           ;Number of traps disarmed
  SecretDoorsFound.w        ;Number of secret doors discovered
  SanctumsUsed.w            ;Number of sanctums used
  SpellsCast.w              ;Total number of spells cast
  DoorsOpened.w             ;Number of doors opened
  Turns.l                   ;Total number of turns spent
  ;MaxLevel.w                ;Deepest level reached
  
  CharacterLevel.w          ;Highest character level reached 
  TotalGold.l               ;Total gold gathered                  TODO not implemented
  
  ;TODO: 
  ; number of nexuses used?
  ; gold spent?
  ; number of times cursed
EndStructure

; -------------------------------------
;- Data for travelling back in time
Structure SaveTurn
  Pos.Position
  LevelID.w
  DungeonID.w
  Life.w
  MaxLife.w
  Mana.w
  MaxMana.w
  Hunger.w
  Thirst.w
  Disease.w
  DiseaseDuration.w
  Poison.w
  Drunk.w
  Facing.b
EndStructure

; ----------------------------------------------------------------------------------------------------------
;For storing player Anchor spell information
Structure AnchorData
  Valid.b         ;Is this anchor valid?
  DungeonID.w     ;In which dungeon?
  LevelID.w       ;What level inside that dungeon
  pos.Position    ;Coordinate position in that level
EndStructure

; ----------------------------------------------------------------------------------------------------------
;-for storing monsters sent away with temporal rift
Structure rift_entry
  minlevel.w ;minimum level to re-appear in
  turnindex.w ;randomized value to make monster re-appear unpredictively
  *Monster.monster_type ;pointer to actual monster instance
EndStructure

Global NewList TemporalRift.rift_entry()
; ----------------------------------------------------------------------------------------------------------
;A single quickbar slot
Structure QuickbarSlot
  Type.b
  Content.w
EndStructure

; ----------------------------------------------------------------------------------------------------------
;-Structure for active enchantment spells on a player
Structure ActiveEnchantment
  SpellID.w
  Power.w
  Duration.w
  Source.w
EndStructure

; ----------------------------------------------------------------------------------------------------------
;-Structure for active curses on a player
Structure ActiveCurse
  CurseID.w
  Duration.w
EndStructure

; ----------------------------------------------------------------------------------------------------------
;-Structure for list of all visible effects player
Structure EffectEntry
  type.b ;(curse,spell,other) 
  endable.b ;true if this effect can be stopped by the player
  sprite.w ;(#SPRITE_TILESET_SPELLS,#SPRITE_TILESET_NEGATIVE_EFFECTS,#SPRITE_TILESET_SKILLS
  icon_number.w ;which icon from the tileset
  number.w ;number to draw -> duration for spells or hunger level or whatever
  name.s
  textcolor.l
  mouseovertext$ ;hash of relevant mouseover text
EndStructure

Global NewList EffectList.EffectEntry()

; ----------------------------------------------------------------------------------------------------------
;- Character Structure (for players)
Structure character_data_savefile
  
  ;General data
  PlayerID.w                                  ;Unique identifier for this player
  Status.b                                    ;Alive? Dead? Petrified?
  EndTurn.b                                   ;Has this player's turn ended?
  skill_points.w
  Apperance.b
  Mousepointer.w
  Level.w                                     ;What LevelID are we currently in?
  Dungeon.w                                   ;What DungeonID are we currently in?
  
  ;Highscores
  LevelPoints.f                               ;10 per level reached. limit all other scores
  AdventurePoints.f                           ;exploring rooms, disarming traps, etc.
  CombatPoints.f                              ;killing monsters
  TreasurePoints.f                            ;finding gold, treasure looting chests, etc.
  QuestPoints.f                               ;solving quests
  
  ;Quickbar
  Quickbar.QuickbarSlot[(#MAX_QUICKBAR+1) * (#MAX_QUICKBAR+1)]
  QuickbarRow.b

  ;to mark the potions and mushrooms the player has identified
  know_item.b[#NR_OF_ITEMS]
  
  ;Stats
  Lifepoints.w
  MaxLifepoints.w
  LifeGain.w
  LifeLimit.w
  
  Mana.w
  MaxMana.w
  ManaGain.w
  ManaLimit.w
  
  Attack.w
  Circle.w
  
  Strength.w
  StrengthLimit.w
  
  Dexterity.w
  DexterityLimit.w
  
  Speed.w
  MaxSpeed.w
  SpeedLimit.w
  
  Perception.w
  PerceptionLimit.w 
  
  Luck_score.w
  LuckLimit.w
  
  Power_score.w
  PowerLimit.w

  ;Resistances
  magic_resistance.w
  poison_resistance.w
  fire_resistance.w
  cold_resistance.w
  lightning_resistance.w
  
  ;Armor from equipment
  armor_max.w
  armor_min.w
  armor_encumberance.w
  
  Gold.l
  MaxInventory.b
  spellweaving.w
  weaving_reset_mode.b
  Style.b
  weisheit.w
  schleichen.w
  charge.b ; used for charge attack
  charge_counter.u
  
  ;Special Status
  Hunger.w
  Durst.w
  HungerFraction.w
  DurstFraction.w
  krankheit.w
  krankheitdauer.w
  poison.w
  verhungern.w
  verdursten.w
  betrunken.w
  
  ;Equipment bonus
  light.w
  lifepointgegenstand.w
  managegenstand.w
  staerkegegenstand.w
  zugweitegegenstand.w
  dexteritygegenstand.w
  gluecksgegenstand.w
  bogentreffergegenstand.w
  bogenschadengegenstand.w
  powergegenstand.w
  perceptiongegenstand.w
  attackgegenstand.w
  stealthgegenstand.w
  damagegegenstand.w
  lichtgegenstand.w
  diebstahlgegenstand.w
  
  ;Lore
  goblinlehre.b
  spinnenlehre.b
  untotenlehre.b
  pflanzenlehre.b
  tierkunde.b
  demonlore.b
  fallenlehre.b
  giftlehre.b
  
  CastSpellPosition.w
  pos_experience.w
  dumm.w
  face.w
  hinterhalt.w
  udjat_ben.w
  sorting_style.b  ; 0 = a-z ; 1 = 1-15
  SchoolFilter.b
  
  ;Spell anchor
  AnchorEntrance.AnchorData
  AnchorExit.AnchorData
  
  cause_of_death.w
  cause_of_death_monster.w
  character_x.w
  character_y.w
  OldPosition.Position
  staff_pieces.w[10]
  creature_typ.b
  creature_schaden_min.w
  creature_schaden_max.w
  in_water.w
  ConsecutiveMisses.b
  
  MapMode.b ;last used auto-map mode
  inv_pos.b ;last cursor position in inventory
  show_buttons.b ;display/hide buttons in main
  effect_icon_mode.b ;show effect icons with/ without name text
  arrow_count.w ; number of arrows left in selected stack
  right_mouse_modus.w ;what right mouse button does on main screen
  
  Statistics.PlayerStatistics
  
  ;List of skills
  SkillsKnown.b[#NR_OF_SKILLS+1]
  
  ;List of spells known
  SpellsKnown.u[#NR_OF_SPELLS+1]
  
EndStructure

;The character struct is split into 2 parts
;This extension contains the data that is not saved directly to savegames
Structure character_data Extends character_data_savefile
  ;Dynamic sized strings
  verifikation.s
  Name.s
  StatChecksum$  
  
  ;Memory pointers
  *Inventory.item_type[#BACKPACK_LIMIT+1]     ;Inventory
  
  ;Linked Lists
  List CurseList.ActiveCurse()
  List OldTurns.SaveTurn() 
  List Enchantments.ActiveEnchantment()       ;Active spells
  Map  SpellLimit.b()                         ;Spells cast
EndStructure

; -------------------------------------

;-Struktur fuer Skills

Structure skill
  hash.s
  nummer.w
  kosten.w
  gruppe.w
  Unique.b
  pet_transferable.b
  ExtendedOnly.b
  highscoreID.w
EndStructure

; --------------------------------------
;- Structure for exclusive skills
Structure LOCK
  SkillID.w
  locked.w
EndStructure

Global Dim ExclusiveSkills.Lock(1)

; -----------------------------------------
;- Structure  and list for Character templates
Structure char_tpl
  name.s
  icon.b
  Description.s
  ExtendedOnly.b
  skills.w[#NR_OF_SKILLS+1]
EndStructure

Global NewList template_list.char_tpl()
; -----------------------------------------

;-Struktur fuer Highscores

Structure hscores_struct
  version.s
  name.s
  level.w
  gold.q
  mks.w
  punkte.w
  Apperance.b
  MaxLifepoints.w 
  MaxMana.w
  Attack.w
  Dexterity.w
  Strength.w
  MaxSpeed.w
  Perception.w
  Luck_score.w
  Power_score.w
  Circle.w
  anfangszeit.s
  endezeit.s
  stabteile.w
  moves.w
  cause_of_death.w
  cause_of_death_monster.w
  verification$
  skills.w [#NR_OF_SKILLS+1]
EndStructure

Global Dim hscores.hscores_struct(30+1,4)

; -----------------------------------------

;-Structure for items

Structure ItemStructure
  hash.s
  type.b                   ;Item type (#ITEMTYPE_POTION for example)
  
  klasse.b                 ;Weapon class; #CLASS_DAGGER for example
  magisch.b                ;Only appears in magic treasure tables? (#True or #False)
  qualitaet.w
  use_type.w
  BaseValue.w              ;Item base value in gold pieces
  weight.w                 ;Item weight (gramm)
  Unique.b                 ;Can only exist once? (#True or #False)
  Stackable.b              ;Item can be stacked? (#True or #False)
  MinLevel.w               ;Minimum level before it spawns
  MaxDurability.w
  BaseEnchantments.q       ;32-bit field   (the 32 negative bits are ignored)
  
  ;General purpose variables (use depends on itemtype)
  attri1.w
  attri2.w
  attri3.w
  attri4.w
EndStructure

Global Dim item.ItemStructure (#NR_OF_ITEMS)

; -----------------------------------------

;-Structure for Dungeon Fields

Structure field
  hash.s
  Indestructible.b                      ;Cannot be destroyed by any means
  Water.b                               ;Water tile
  block_walk.b                          ;Cannot walk through this tile
  block_los.b                           ;Cannot see through this tile
  block_item.b                          ;Items do not spawn on this tile
  block_spawn.b                         ;Monsters do not spawn on this tile
  is_person.b                           ;Is this a NPC
  has_charges.b                         ;in attribute1
  has_treasure.b                        ;in attribute1
  interaction.b                         ;Can player interact with tile? ("activate" it)
  IsForeground.b                        ;This is a foreground tile
  NoSpawnZone.b                         ;No monsters can spawn in 8x8 square around this tile
  HasBones.b                            ;Does this tile contain bones?
  DestroyedByFire.b                     ;Fire damage destroys this tile
  DestroyedByCold.b                     ;Cold damage destroys this tile
  DestroyedByAir.b                      ;Air damage destroys this tile
  LevelLink.b                           ;This is a entrance to another level if not equal to zero
  IsTrap.a                              ;Is this a dungeon trap? (also trap behaviour flags)
  minlevel.a                            ;min difficulty level to appear
  maxlevel.a                            ;max difficulty level to appear
EndStructure
Global Dim fields.field(#NR_OF_FIELDS)

Structure traptype
  TileID.a                            
  minlevel.a                          ;min difficulty level to appear
  maxlevel.a                          ;max difficulty level to appear
EndStructure


Global NewList TrapList.traptype()

; -----------------------------------------

;-Structure for Spells

Structure spell
  hash.s
  level.a                      ;Spell circle
  Icon.w                       ;Which spell icon to display
  cost.w                       ;Mana cost
  duration.w                   ;Duration in rounds
  school.w                     ;Which spell school does this belong to?
  shapechanging.b              ;#True if caster changes shape
  attack.b                     ;#True if spell deals damage
  weavable.b                   ;#True if spell weaving works
  area.b                       ;#True if area of effect spell
  MaxCastPerLevel.b            ;Max number of times it can be cast per level (-1 for global once)
  NeedReagent.b                ;Need to sacrifice a valuable item to cast?
  minValue.w                   ;minimal required  worth of sacrificed item
  summoning.b                  ;creature number to summon,also marks spell as summon spell
  Light.b                      ;Is this a light spell? (can only have one active at the time)
  min_damage.w                 ;Minimum damage
  max_damage.w                 ;Maximum damage
  ExendedOnly.b                ;Is this spell only avalible in Extended mode?
  scroll_chance.b   ;chance to appear on a scroll
EndStructure

Global Dim spells.spell(#NR_OF_SPELLS)

; -----------------------------------------

;-Structure for Monsters
Structure monsterstruct
  hash.s
  type.b
  subtype.b
  minlevel.w
  
  sprite.i                       ;Full sized Sprite (default)
  sound.i
  MonsterSize.Position           ;Special sized monster?
  
  life.w
  angriff.w                      ;Attack
  abwehr.w                       ;Defence
  staerke.w                      ;Damage
  ruestung.w                     ;Armor
  reichweite.b                   ;Range
  
  fireResistance.w
  lightningResistance.w
  coldResistance.w
  poisonResistance.w
  magicResistance.w
  banishResistance.w
  
  List Traits.w()
  
  spellpower.w
  spells.b [#MAX_MONSTER_SPELLS +1]
  number_of_spells.b
EndStructure

Global Dim monster.monsterstruct(0)

; ------------------------------------------------------

;-Structure for Spelllist
Global Dim zauberliste.w(#NR_OF_SPELLS)

; ------------------------------------------------------

;-Structure for Messages
Structure OldMessage
  sprite.w
  color.w
  time.s
  message.s
EndStructure

; ------------------------------------------------------

;-Structure for Summoned Creatures

Structure creature_type
  number.w
  hash.s
  graphic.w
  LifePoints.w
  Attack.w
  Speed.w
  Strength.w
  Dexterity.w
  Perception.w
  Luck.w
  Power.w
  Circle.w
  Mana.w
  schaden_min.w
  schaden_max.w
  light.w
  magic_resistance.w
  poison_resistance.w
  fire_resistance.w
  cold_resistance.w
  lightning_resistance.w
  duration_effects.w [3]
  skills.w [20]
  spells.w [3]
EndStructure

Global Dim creature.creature_type (#NR_OF_CREATURES+1)


;for list of traders
; -------------------------------------------------
Structure MerchantData
  face.w
  *Inventory.item_type[#BACKPACK_LIMIT+1]
EndStructure
; -------------------------------------------------
;for multi-item chests
Structure ContainerData
  type.w
  flags.q
  *Inventory.item_type[#BACKPACK_LIMIT+1]
EndStructure

; -------------------------------------------------
; struct for keyboard handling in SDL
Global Dim SDL_key_status.b(350)

; -------------------------------------------------
;- Mouse Input
Structure MouseInputStruct
  Enabled.b
  
  x.w
  x_old.w
  y.w
  y_old.w
  z.w
  z_old.w
  
  LeftButton.b
  LeftButton_old.b
  LeftButton_doubleclick.l
  LeftButton_wait_release.b
  RightButton.b
  RightButton_old.b
  RightButton_wait_release.b
EndStructure
Global MouseInput.MouseInputStruct

; -------------------------------------------------
;- Keyboard Input
Structure JoystickStruct
  Enabled.b
  JoyX.w
  JoyY.w
  Button.b[12]
EndStructure
Global JoystickInput.JoystickStruct

; -------------------------------------------------
;- Game Options
Structure OptionsStructure
  Environment.s         ;Path to the general data folder
  Language.b            ;Which language to use
  language$             ;to handle string controlled language selection
  delay_animation.w     ;One time animation (ms)
  delay_animation2.w    ;Animation from Fx (ms)
  MinFrameTime.w        ;required for linux animation problem workaround
  key_repeat.w          ;in milliseconds
  JoystickEnabled.b
  MouseEnabled.b
  VideoMode.b
  klicking.b
  SoundVolume.b         ;How loud are all sound effects (0 is disabled)
  MusicVolume.b         ;How loud is the music (0 is disabled)
  auto_toggle.b
  button5.b
  GraphicalLifeMana.b   ;Display potions for life and mana
  stepcounter.b         ;show extra stepcounter below this number
  stepred.b             ;show extra stepcounter in red below this number
  VersionCheck.b        ;Check for new version on game startup?
  HideChecksumWarning.b
  HighQuality.b         ;High (1) or low (0), default is Low
  UploadErrorReport.b
  MulticoreEnabled.b    ;Allow multithread optimizations? (experimental)
  display_book.b        ;Show the games story at gamestart?
  SaveCpuCycles.b       ;Save CPU cycles or max performance?
  show_tutorials.b
  load_modded_maps.b
  FlashScreenOnDamage.b ;0 always, 1 when critically injured or 2 never flash
  LoggerLevel.b
  quicksave_slots$      ;mark which slots are used for quicksave rotation
  HungerScale.w         ;for game difficulty hacking
  ThirstScale.w
  MonsterHpScale.w
  MonsterResistenceScale.w
  MonsterDamageScale.w
  MonsterAttackScale.w
  MonsterDodgeScale.w
  TrapDamageScale.w
  AmbushRateScale.w
  GoldGainScale.w
EndStructure

; -------------------------------------------------
;- GUI buttons
Structure ButtonStructure
  SpriteID.w
  Width.w
  Height.w
  ClipX.w
  ClipY.w
  
  ;Mouse over
  HoverX.w
  HoverY.w
EndStructure


; -------------------------------------------------
;- Curses
Structure CurseStructure
  hash.s
  Icon.w
EndStructure

; -------------------------------------------------
; struct for books
Structure BookPage
  header$       ;Titleline
  content$      ;The actual text
  Picture.i     ;Picture (optional, should use half of the page)
EndStructure

Structure Book
  Name.s
  Array Pages.BookPage(0)
EndStructure

Global NewList library.Book()


; ----------------------------------------------------------------------------------------------------------
;- Random seeds
Structure RandomSeedStructure
  ;Array rng.l(#NR_RNGs,3)
  rng.l[#NR_RNGs*3]
  MasterSeed.l                  ;Seed used to generate all other seeds and to shuffle potions and mushrooms
  ;RandomLevel.l[#MAXLEVELS+1]   ;Seed for each labyrinth level 
EndStructure

; ----------------------------------------------------------------------------------------------------------
;-General Game Data
Structure GameInstanceSave
  ActivePlayer.b                    ;Current active player
  NrOfPlayers.b                     ;Number of player characters (not including creatures)
  NrOfSaves.w                       ;How many times has the game been saved?
  AllowHighscoreUpload.b            ;Allow highscore uploads?
  Permadeath.b                      ; 0 = softcore >0 -> assigned PD save slot
  Seed.RandomSeedStructure          ;Random seeds
  
  NextStaffPiece.b                  ;Number of levels until the next staff piece is generated
  StaffPieceNumber.b                ;How many staff pieces have been created so far
  StaffPiecesFound.u                ;Staff pieces found so far
  
  ;SkillTraderRequired.b             ;Is there at least 1 player with the Merchant skill?
  ;LastSkillTrader.b                 ;How many levels since last skill trader?
  SmallTraders.b                    ;Number of levels until next small trader appears
  
  LabyrinthWallID.w                 ;Default labyrinth wall
  LabyrinthFloorID.w                ;Default labyrinth floor
  
  AccummulatedSeconds.l              ;time spent acually playing 
EndStructure

;Pointers
Structure GameInstance Extends GameInstanceSave
  StartTime.s                            ;Date and time when game started
  LoadTime.q                             ;time stamp used to calculate AccummulatedSeconds
  Array DungeonList.DungeonEntry(0)     ;Each level is part of a dungeon
  List  OldMessages.OldMessage()
  List  Merchants.MerchantData()
  List  Containers.ContainerData()
  Map   UniqueItems.w()
  Map   ExtinctMonsters.w()
EndStructure

Global Game.GameInstance


; ----------------------------------------------------------------------------------------------------------
;- Special fields for roomeditor
Structure special_struct
  x.w
  y.w
  field.w
EndStructure

; -------------------------------------------------
;- structure for map files
Structure MapTemplate
  name.s
  Size.b
  Type.b
  standard_tile.w
  path.s
  author.s
  created.s
  
  ImageName$
  SpriteID.i
  
  sound.s
  sound_standard.w
  SoundID.i
  
  message_color.w       ;0=grey, 1=white
  
  multiplier.l          ;How often does room appear? (0 = never randomly, 1 = normal, 2 = double chance, 3 = triple chance, etc.)
  minlevel.w            ;First dungeon level the room could appear
  ContainsStaffPiece.w
  
  Array room.laby_tile(0)
  List room_trigger.trigger_struct()
  List special.special_struct()
EndStructure

Structure directory_struct
  Name.s
  Date.s
  Type.b
EndStructure

; -------------------------------------------------
; neigbour coordinates in this pattern ; kinda like a constant array
; sorted by distance (higher index has same or larger distance than lower index)
;
;24 20  9 13 21
;
;19  8  1  5 14
;
;12  4  0  2 10
;
;18  7  3  6 15
;
;23 17 11 16 22

Structure distance_coordinates
  offset1.w
  offset2.w
  distance.w
EndStructure


Global Dim neighbour.Position(21000)
Global max_neighbour_offset.w = 0

Procedure InitializeNeighbourTable()
  
  Protected n.w = 0
  Protected i.w, j.w
  
  ;the distance steps used to generate linear neighbour list beyond 24..
  Protected Dim bdist.distance_coordinates(3500)
  
  For i = 3 To 80 ;we go up to offset 80
    j = 0
    While j <= i
      If i*i + j*j < 81*81
        bdist(n)\offset1 = i
        bdist(n)\offset2 = j
        bdist(n)\distance = i*i + j*j
        n+1
      EndIf
      j+1
    Wend
  Next i
  SortStructuredArray(bdist(), #PB_Sort_Ascending, OffsetOf(distance_coordinates\distance), #PB_Word , 0, n-1)

  ;Actual neighbour tables (first 24 set manually to ensure "nice" pattern
  neighbour(00)\x =  0 : neighbour(00)\y =  0
  neighbour(01)\x =  0 : neighbour(01)\y = -1
  neighbour(02)\x =  1 : neighbour(02)\y =  0
  neighbour(03)\x =  0 : neighbour(03)\y =  1
  neighbour(04)\x = -1 : neighbour(04)\y =  0
  neighbour(05)\x =  1 : neighbour(05)\y = -1
  neighbour(06)\x =  1 : neighbour(06)\y =  1
  neighbour(07)\x = -1 : neighbour(07)\y =  1
  neighbour(08)\x = -1 : neighbour(08)\y = -1
  neighbour(09)\x =  0 : neighbour(09)\y = -2
  neighbour(10)\x =  2 : neighbour(10)\y =  0
  neighbour(11)\x =  0 : neighbour(11)\y =  2
  neighbour(12)\x = -2 : neighbour(12)\y =  0
  neighbour(13)\x =  1 : neighbour(13)\y = -2
  neighbour(14)\x =  2 : neighbour(14)\y = -1
  neighbour(15)\x =  2 : neighbour(15)\y =  1
  neighbour(16)\x =  1 : neighbour(16)\y =  2
  neighbour(17)\x = -1 : neighbour(17)\y =  2
  neighbour(18)\x = -2 : neighbour(18)\y =  1
  neighbour(19)\x = -2 : neighbour(19)\y = -1
  neighbour(20)\x = -1 : neighbour(20)\y = -2
  neighbour(21)\x =  2 : neighbour(21)\y = -2
  neighbour(22)\x =  2 : neighbour(22)\y =  2
  neighbour(23)\x = -2 : neighbour(23)\y =  2
  neighbour(24)\x = -2 : neighbour(24)\y = -2
  
  n = 25
  i = 0
  While bdist(i)\offset1 > 0
    If bdist(i)\offset2 = 0 ;4 tiles in cardinal direction
      neighbour(n)\x =  bdist(i)\offset1 : neighbour(n)\y =  0          : n+1
      neighbour(n)\x = -bdist(i)\offset1 : neighbour(n)\y =  0          : n+1
      neighbour(n)\x =  0          : neighbour(n)\y =  bdist(i)\offset1 : n+1
      neighbour(n)\x =  0          : neighbour(n)\y = -bdist(i)\offset1 : n+1
    ElseIf bdist(i)\offset2 = bdist(i)\offset1 ;4 tiles in diagonal direction
      neighbour(n)\x =  bdist(i)\offset2 : neighbour(n)\y =  bdist(i)\offset2 : n+1
      neighbour(n)\x = -bdist(i)\offset2 : neighbour(n)\y =  bdist(i)\offset2 : n+1
      neighbour(n)\x =  bdist(i)\offset2 : neighbour(n)\y = -bdist(i)\offset2 : n+1
      neighbour(n)\x = -bdist(i)\offset2 : neighbour(n)\y = -bdist(i)\offset2 : n+1
    Else ;8 tiles where x/y displacement are different numbers 
      neighbour(n)\x =  bdist(i)\offset2 : neighbour(n)\y =  bdist(i)\offset1 : n+1
      neighbour(n)\x = -bdist(i)\offset2 : neighbour(n)\y =  bdist(i)\offset1 : n+1
      neighbour(n)\x =  bdist(i)\offset2 : neighbour(n)\y = -bdist(i)\offset1 : n+1
      neighbour(n)\x = -bdist(i)\offset2 : neighbour(n)\y = -bdist(i)\offset1 : n+1
      neighbour(n)\x =  bdist(i)\offset1 : neighbour(n)\y =  bdist(i)\offset2 : n+1
      neighbour(n)\x = -bdist(i)\offset1 : neighbour(n)\y =  bdist(i)\offset2 : n+1
      neighbour(n)\x =  bdist(i)\offset1 : neighbour(n)\y = -bdist(i)\offset2 : n+1
      neighbour(n)\x = -bdist(i)\offset1 : neighbour(n)\y = -bdist(i)\offset2 : n+1
    EndIf
    i+1
  Wend

  max_neighbour_offset = n-1
  LOG_VERBOSE("max allowed neighbour offset: "+Str(max_neighbour_offset))

EndProcedure

; ----------------------------------------------------------------------------------------------------------
; Global Dim radius_matrix_1.w(10,10) ; at least 1 pixel of the tile is visible if radius is larger 
; radius_matrix_1(5,5) = 0 ; center point
; For i = 1 To 5 ;horizontal and vertical axis
;   radius_matrix_1(5+i,5) = i*32 - 16
;   radius_matrix_1(5-i,5) = i*32 - 16
;   radius_matrix_1(5,5+i) = i*32 - 16
;   radius_matrix_1(5,5-i) = i*32 - 16
; Next
; For i = 1 To 5 ;all the rest
;   For j = 1 To 5
;     Define dist.w = Sqr(radius_matrix_1(5+i,5)*radius_matrix_1(5+i,5) + radius_matrix_1(5+j,5)*radius_matrix_1(5+j,5))
;     radius_matrix_1(5+i,5+j) = dist
;     radius_matrix_1(5-i,5+j) = dist
;     radius_matrix_1(5+i,5-j) = dist
;     radius_matrix_1(5-i,5-j) = dist
;   Next
; Next

; Global Dim radius_matrix_2.w(10,10) ; tile is completely visible if radius is larger
; For i = 0 To 5 
;   For j = 0 To 5
;     Define x.w = i*32 + 16
;     Define y.w = j*32 + 16
;     Define dist.w = Sqr(x*x + y*y)
;     radius_matrix_2(5+i,5+j) = dist
;     radius_matrix_2(5-i,5+j) = dist
;     radius_matrix_2(5+i,5-j) = dist
;     radius_matrix_2(5-i,5-j) = dist
;   Next
; Next

Global Dim lostable.u (#MATRIX_SIZE,#MATRIX_SIZE,#MATRIX_SIZE,#MATRIX_SIZE)
Structure check_point_type
  x.f
  y.f
  flag.u
EndStructure
Global Dim loscheckpoints.check_point_type(16)
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 833
; FirstLine = 789
; Folding = -
; EnableAsm
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
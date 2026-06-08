Procedure InitializeFields()
  Protected TileID.w
  
  ; Black
  TileID = #FIELD_BLACK
  fields(TileID)\hash = "TILE_Empty"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\block_walk = #False
  fields(TileID)\Indestructible = #True
  
  ; Wall
  TileID = #FIELD_WALL
  fields(TileID)\hash = "TILE_Wall"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  
  ; Stairs down (default dungeon entrance)
  TileID = #FIELD_STAIRS_DOWN
  fields(TileID)\hash = "TILE_Exit"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\interaction = #True
  fields(TileID)\Indestructible = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\LevelLink = #LEVELTYPE_LABYRINTH
  
  ; Entry (default dungeon exit)
  TileID = #FIELD_STAIRS_UP
  fields(TileID)\hash = "TILE_Entry"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\interaction = #True
  fields(TileID)\Indestructible = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\LevelLink = #LEVELTYPE_LABYRINTH
  
  ; Empty
  TileID = #FIELD_EMPTY
  fields(TileID)\hash = "TILE_Empty"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Skeleton
  TileID = #FIELD_SKELETON
  fields(TileID)\hash = "TILE_Skeleton"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\HasBones = #True
  
  ; Chest brown
  TileID = #FIELD_CHEST
  fields(TileID)\hash = "TILE_Chest"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\has_treasure = #True
  
  ; Sanctum
  TileID = #FIELD_SANKTUM
  fields(TileID)\hash = "TILE_Sanctum"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\has_charges = #True
  
  ; Nexus
  TileID = #FIELD_NEXUS
  fields(TileID)\hash = "TILE_Nexus"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\has_charges = #True
  
  ; Gold
  TileID = #FIELD_GOLD
  fields(TileID)\hash = "TILE_Gold"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  
  ; Cursor1
  TileID = #FIELD_CURSOR1
  fields(TileID)\hash = "TILE_Cursor"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Cursor2
  TileID = #FIELD_CURSOR2
  fields(TileID)\hash = "TILE_Cursor"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Cursor3
  TileID = #FIELD_CURSOR3
  fields(TileID)\hash = "TILE_Cursor"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Cursor4
  TileID = #FIELD_CURSOR4
  fields(TileID)\hash = "TILE_Cursor"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Cursor5
  TileID = #FIELD_CURSOR5
  fields(TileID)\hash = "TILE_Cursor"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Books1
  TileID = #FIELD_BOOKS1
  fields(TileID)\hash = "TILE_Books"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Books2
  TileID = #FIELD_BOOKS2
  fields(TileID)\hash = "TILE_Books"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Laboratory1
  TileID = #FIELD_LABORYTORY1
  fields(TileID)\hash = "TILE_Laboratory"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Laboratory2
  TileID = #FIELD_LABORATORY2
  fields(TileID)\hash = "TILE_Laboratory"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Switch1
  TileID = #FIELD_SWITCH1
  fields(TileID)\hash = "TILE_Switch"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  
  ; Secret Door
  TileID = #FIELD_SECRET_DOOR
  fields(TileID)\hash = "TILE_Wall"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\Indestructible = #True
  
  ; Door1 (detected secret door)
  TileID = #FIELD_DOOR1
  fields(TileID)\hash = "TILE_Door"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ;Blue Fountain
  TileID = #FIELD_FOUNTAIN_BLUE
  fields(TileID)\hash = "TILE_Fountain_Blue"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ;Red Fountain
  TileID = #FIELD_FOUNTAIN_RED
  fields(TileID)\hash = "TILE_Fountain_Red"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ;Empty Fountain
  TileID = #FIELD_FOUNTAIN_EMPTY
  fields(TileID)\hash = "TILE_Fountain_Empty"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
    
  ;Net Trap
  TileID = #FIELD_NET_TRAP
  fields(TileID)\hash = "TILE_Net_Trap"
  fields(TileID)\IsForeground = #True
  fields(TileID)\IsTrap = #TILE_IS_TRAP | #TILE_IS_DODGABLE
  fields(TileID)\minlevel = 3
  
  ; Speartrap
  TileID = #FIELD_SPEARTRAP2
  fields(TileID)\hash = "TILE_Speartrap"
  fields(TileID)\IsForeground = #True
  fields(TileID)\IsTrap = #TILE_IS_TRAP | #TILE_IS_DODGABLE
  fields(TileID)\minlevel = 3
  fields(TileID)\maxlevel = 54
  
  ; Speartrap permanent
  TileID = #FIELD_SPEARTRAP_PERMA
  fields(TileID)\hash = "TILE_Speartrap"
  fields(TileID)\IsForeground = #True
  fields(TileID)\IsTrap = #TILE_IS_TRAP | #TILE_IS_DODGABLE | #TILE_PERSISTS 
  fields(TileID)\minlevel = 55
  
  ; Darttrap
  TileID = #FIELD_DARTTRAP2
  fields(TileID)\hash = "TILE_Darttrap"
  fields(TileID)\IsForeground = #True
  fields(TileID)\IsTrap = #TILE_IS_TRAP | #TILE_IS_DODGABLE
  fields(TileID)\minlevel = 4
  fields(TileID)\maxlevel = 72
  
  ; Darttrap permanent
  TileID = #FIELD_DARTTRAP_PERMA
  fields(TileID)\hash = "TILE_Darttrap"
  fields(TileID)\IsForeground = #True
  fields(TileID)\IsTrap = #TILE_IS_TRAP | #TILE_IS_DODGABLE | #TILE_PERSISTS 
  fields(TileID)\minlevel = 73
  
  ; Trapdoor
  TileID = #FIELD_TRAPDOOR2
  fields(TileID)\hash = "TILE_Trapdoor"
  fields(TileID)\IsForeground = #True
  fields(TileID)\IsTrap = #TILE_IS_TRAP | #TILE_IS_DODGABLE | #TILE_PERSISTS | #TILE_FLYOVER
  fields(TileID)\minlevel = 10
  
  ; Runetrap Poison
  TileID = #FIELD_RUNETRAP_POISON2
  fields(TileID)\hash = "TILE_Runetrap_Poison"
  fields(TileID)\IsForeground = #True
  fields(TileID)\IsTrap = #TILE_IS_TRAP | #TILE_IS_RUNETRAP
  fields(TileID)\minlevel = 10
  
  ; Runetrap Fire
  TileID = #FIELD_RUNETRAP_FIRE2
  fields(TileID)\hash = "TILE_Runetrap_Fire"
  fields(TileID)\IsForeground = #True
  fields(TileID)\IsTrap = #TILE_IS_TRAP | #TILE_IS_RUNETRAP
  fields(TileID)\minlevel = 10
  
  ; Runetrap Ice
  TileID = #FIELD_RUNETRAP_ICE2
  fields(TileID)\hash = "TILE_Runetrap_Ice"
  fields(TileID)\IsForeground = #True
  fields(TileID)\IsTrap = #TILE_IS_TRAP | #TILE_IS_RUNETRAP
  fields(TileID)\minlevel = 10
  
  ; Mana Drain
  TileID = #FIELD_MANALOSS2
  fields(TileID)\hash = "TILE_Mana_Drain"
  fields(TileID)\IsForeground = #True
  fields(TileID)\IsTrap = #TILE_IS_TRAP
  fields(TileID)\minlevel = 13
  fields(TileID)\maxlevel = 101
  
  ; Mana Drain Perma
  TileID = #FIELD_MANALOSS_PERMA
  fields(TileID)\hash = "TILE_Mana_Drain"
  fields(TileID)\IsForeground = #True
  fields(TileID)\IsTrap = #TILE_IS_TRAP | #TILE_PERSISTS
  fields(TileID)\minlevel = 102
  
  ; Axetrap
  TileID = #FIELD_AXETRAP2
  fields(TileID)\hash = "TILE_Axetrap"
  fields(TileID)\IsForeground = #True
  fields(TileID)\IsTrap = #TILE_IS_TRAP | #TILE_IS_DODGABLE
  fields(TileID)\minlevel = 5
  fields(TileID)\maxlevel = 95
  
  ; Axetrap permanent
  TileID = #FIELD_AXETRAP_PERMA
  fields(TileID)\hash = "TILE_Axetrap"
  fields(TileID)\IsForeground = #True
  fields(TileID)\IsTrap = #TILE_IS_TRAP | #TILE_IS_DODGABLE | #TILE_PERSISTS
  fields(TileID)\minlevel = 96
  
  ; Runetrap Curse
  TileID = #FIELD_RUNETRAP_CURSE2
  fields(TileID)\hash = "TILE_Runetrap_Curse"
  fields(TileID)\IsForeground = #True
  fields(TileID)\IsTrap = #TILE_IS_TRAP | #TILE_IS_RUNETRAP
  fields(TileID)\minlevel = 10
  
  ;Alarm Trap
  TileID = #FIELD_ALARM_TRAP
  fields(TileID)\hash = "TILE_Alarm_Trap"
  fields(TileID)\IsForeground = #True
  fields(TileID)\IsTrap = #TILE_IS_TRAP | #TILE_IS_DODGABLE
  fields(TileID)\minlevel = 3
  fields(TileID)\maxlevel = 84
  
  ; Alarm trap permanent
  TileID = #FIELD_ALARM_TRAP_PERMA
  fields(TileID)\hash = "TILE_Alarm_Trap"
  fields(TileID)\IsForeground = #True
  fields(TileID)\IsTrap = #TILE_IS_TRAP | #TILE_IS_DODGABLE | #TILE_PERSISTS 
  fields(TileID)\minlevel = 85
  
  ; Nailpit
  TileID = #FIELD_NAILPIT
  fields(TileID)\hash = "TILE_Nailpit"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\IsTrap =  #TILE_IS_TRAP | #TILE_PERSISTS | #TILE_FLYOVER
  fields(TileID)\minlevel = 0

  ; Fire 1
  TileID = #FIELD_FIRE1
  fields(TileID)\hash = "TILE_Fire"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\DestroyedByCold = #True
  
  ; Fire 2
  TileID = #FIELD_FIRE2
  fields(TileID)\hash = "TILE_Fire"
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\DestroyedByCold = #True
  
  ; Fire 3
  TileID = #FIELD_FIRE3
  fields(TileID)\hash = "TILE_Fire"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  
  ; Stars 1
  TileID = #FIELD_STARS1
  fields(TileID)\hash = "TILE_Stars"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Stars 2
  TileID = #FIELD_STARS2
  fields(TileID)\hash = "TILE_Stars"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Moon
  TileID = #FIELD_MOON
  fields(TileID)\hash = "TILE_Moon"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  
  
  ; Questionmark
  TileID = #FIELD_QUESTIONMARK
  fields(TileID)\hash = "TILE_Room"
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\Indestructible = #True
  fields(TileID)\IsForeground = #True
  
  ; Switch 2
  TileID = #FIELD_SWITCH2
  fields(TileID)\hash = "TILE_Switch"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ; Island 1
  TileID = #FIELD_ISLAND1
  fields(TileID)\hash = "TILE_Island"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Island 2
  TileID = #FIELD_ISLAND2
  fields(TileID)\hash = "TILE_Island"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Island 3
  TileID = #FIELD_ISLAND3
  fields(TileID)\hash = "TILE_Island"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Island 4
  TileID = #FIELD_ISLAND4
  fields(TileID)\hash = "TILE_Island"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Water
  TileID = #FIELD_WATER
  fields(TileID)\hash = "TILE_Water"
  fields(TileID)\water = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #False
  
  ; Well
  TileID = #FIELD_POND
  fields(TileID)\hash = "TILE_Well"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  
  ; Tombstone (walltype for special level)
  TileID = #FIELD_TOMBSTONE
  fields(TileID)\hash = "TILE_Tombstone"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  
  ; Tree1
  TileID = #FIELD_TREE1
  fields(TileID)\hash = "TILE_Tree"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  
  ; Tree2
  TileID = #FIELD_TREE2
  fields(TileID)\hash = "TILE_Tree"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  
  ; Tree3
  TileID = #FIELD_TREE3
  fields(TileID)\hash = "TILE_Tree"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\interaction = #True
  fields(TileID)\IsForeground = #True
  
  ; Tree4
  TileID = #FIELD_TREE4
  fields(TileID)\hash = "TILE_Tree"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\interaction = #True
  fields(TileID)\IsForeground = #True
  
  ; Tree5
  TileID = #FIELD_TREE5
  fields(TileID)\hash = "TILE_Tree"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\interaction = #True
  fields(TileID)\IsForeground = #True
  
  ; Tree6
  TileID = #FIELD_TREE6
  fields(TileID)\hash = "TILE_Tree"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\interaction = #True
  fields(TileID)\IsForeground = #True
  
  ; Blue Chest 1 (locked)
  TileID = #FIELD_BLUECHEST1
  fields(TileID)\hash = "TILE_Blue_Chest"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\has_treasure = #True
  
  ; Blue Chest 2 (open)
  TileID = #FIELD_BLUECHEST2
  fields(TileID)\hash = "TILE_Blue_Chest"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\has_treasure = #True
  
  ; Trader1
  TileID = #FIELD_TRADER1
  fields(TileID)\hash = "TILE_Trader"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Campfire
  TileID = #FIELD_CAMPFIRE
  fields(TileID)\hash = "TILE_Campfire"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\NoSpawnZone = #True
  
  ; Trader1_1
  TileID = #FIELD_TRADER5
  fields(TileID)\hash = "TILE_Trader"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Green Chest 1 (locked)
  TileID = #FIELD_GREENCHEST1
  fields(TileID)\hash = "TILE_Green_Chest"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\has_treasure = #True
  
  ; Green Chest 2 (open)
  TileID = #FIELD_GREENCHEST2
  fields(TileID)\hash = "TILE_Green_Chest"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\has_treasure = #True
  
  ; Hidden Treasure 2 (detected)
  TileID = #FIELD_HIDDEN_TREASURE2
  fields(TileID)\hash = "TILE_Hidden_Treasure"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ; Door (closed)
  TileID = #FIELD_DOOR2
  fields(TileID)\hash = "TILE_Door"
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\block_walk = 2
  
  ; Door (open)
  TileID = #FIELD_OPEN_DOOR
  fields(TileID)\hash = "TILE_Door"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ; Watermonster
  TileID = #FIELD_WATERMONSTER
  fields(TileID)\hash = "TILE_Water"
  fields(TileID)\water = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  
  ; Shaft
  TileID = #FIELD_SHAFT
  fields(TileID)\hash = "TILE_Shaft"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ; Teleporter
  TileID = #FIELD_TELEPORTER
  fields(TileID)\hash = "TILE_Teleporter"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ; Hidden Treasure 1 (undetected)
  TileID = #FIELD_HIDDEN_TREASURE
  fields(TileID)\hash = "TILE_Buried_Treasure"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ; Water Partial
  TileID = #FIELD_PARTIALLY_WATER
  fields(TileID)\hash = "TILE_Water"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Throne
  TileID = #FIELD_THRONEE
  fields(TileID)\hash = "TILE_Throne"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ; Altar1
  TileID = #FIELD_ALTAR1
  fields(TileID)\hash = "TILE_Altar"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  
  ; Altar2
  TileID = #FIELD_ALTAR2
  fields(TileID)\hash = "TILE_Altar"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\has_charges = #True
  
  ; Ice
  TileID = #FIELD_ICE
  fields(TileID)\hash = "TILE_Ice"
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\DestroyedByFire = #True
  
  ; Poison
  TileID = #FIELD_POISON
  fields(TileID)\hash = "TILE_Poison"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\DestroyedByAir = #True
  
  ; Trader 2
  TileID = #FIELD_TRADER2
  fields(TileID)\hash = "TILE_Trader"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Trader 2_2
  TileID = #FIELD_TRADER2_2
  fields(TileID)\hash = "TILE_Trader"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Trader 3
  TileID = #FIELD_TRADER3
  fields(TileID)\hash = "TILE_Trader"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Trader 3_3
  TileID = #FIELD_TRADER6
  fields(TileID)\hash = "TILE_Trader"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Trader 4
  TileID = #FIELD_TRADER4
  fields(TileID)\hash = "TILE_Trader"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Trader 4_4
  TileID = #FIELD_TRADER4_4
  fields(TileID)\hash = "TILE_Trader"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Cave 2 Wall
  TileID = #FIELD_CAVE2_WALL
  fields(TileID)\hash = "TILE_Cave_Wall"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  
  ; Cave 2 Empty
  TileID = #FIELD_CAVE2_EMPTY
  fields(TileID)\hash = "TILE_Cave_Floor"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Cave 3 Wall
  TileID = #FIELD_CAVE3_WALL
  fields(TileID)\hash = "TILE_Cave_Wall"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  
  ; Cave 3 Empty
  TileID = #FIELD_CAVE3_EMPTY
  fields(TileID)\hash = "TILE_Cave_Floor"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Key
  TileID = #FIELD_KEY
  fields(TileID)\hash = "TILE_Key"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Skeleton 2
  TileID = #FIELD_SKELETON2
  fields(TileID)\hash = "TILE_Skeleton"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\HasBones = #True
  
  
  ; Unmarked Grave (contains buried treasure)
  TileID = #FIELD_UNMARKED_GRAVE
  fields(TileID)\hash = "TILE_Unmarked_Grave"
  fields(TileID)\IsForeground = #True
  
  ; Grass
  TileID = #FIELD_GRASS
  fields(TileID)\hash = "TILE_Grass"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Grassstone
  TileID = #FIELD_GRASS_STONE
  fields(TileID)\hash = "TILE_Stone"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; ; Bush
  ; TileID = #FIELD_BUSH
  ; fields(TileID)\hash = "TILE_Bush"
  ; fields(TileID)\description [#ENGLISH] = "Bush"
  ; fields(TileID)\description [#GERMAN] = "Busch"
  ; fields(TileID)\description [#SPANISH] = "Arbusto"
  ; fields(TileID)\description [#NORWEGIAN] = "Busk"
  ; fields(TileID)\description [#HUNGARIAN] = "Bokor"
  ; fields(TileID)\description [#POLISH] = "Krzak"
  ; fields(TileID)\description [#FRENCH] = "Buisson"
  ; fields(TileID)\block_los = #False
  ; fields(TileID)\block_item = #False
  ; fields(TileID)\block_spawn = #False
  
  ; Mimic
  TileID = #FIELD_MIMIC
  fields(TileID)\hash = "TILE_Chest"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ; blue Mimic
  TileID = #FIELD_MIMIC_BLUE
  fields(TileID)\hash = "TILE_Blue_Chest"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ; green Mimic
  TileID = #FIELD_MIMIC_GREEN
  fields(TileID)\hash = "TILE_Green_Chest"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ; Tombstone (for graveyard room)
  TileID = #FIELD_HEADSTONE
  fields(TileID)\hash = "TILE_Tombstone"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\has_charges = #True
  
  ; Skeleton 3
  TileID = #FIELD_SKELETON3
  fields(TileID)\hash = "TILE_Skeleton"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\HasBones = #True
  
  ; Wall 2
  TileID = #FIELD_WALL2
  fields(TileID)\hash = "TILE_Wall"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  
  ; Wall 3
  TileID = #FIELD_WALL3
  fields(TileID)\hash = "TILE_Wall"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  
  ; Wall 4
  TileID = #FIELD_WALL4
  fields(TileID)\hash = "TILE_Wall"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  
  ; Wall 5
  TileID = #FIELD_WALL5
  fields(TileID)\hash = "TILE_Wall"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  
  ; Floor 1
  TileID = #FIELD_FLOOR1
  fields(TileID)\hash = "TILE_Floor"
  fields(TileID)\block_walk = #False
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Floor 2
  TileID = #FIELD_FLOOR2
  fields(TileID)\hash = "TILE_Floor"
  fields(TileID)\block_walk = #False
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Floor 3
  TileID = #FIELD_FLOOR3
  fields(TileID)\hash = "TILE_Floor"
  fields(TileID)\block_walk = #False
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Floor 4
  TileID = #FIELD_FLOOR4
  fields(TileID)\hash = "TILE_Floor"
  fields(TileID)\block_walk = #False
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Floor 5
  TileID = #FIELD_FLOOR5
  fields(TileID)\hash = "TILE_Floor"
  fields(TileID)\block_walk = #False
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Lava
  TileID = #FIELD_LAVA
  fields(TileID)\hash = "TILE_Lava"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #False
  
  ; Lava trickle floor for lava cavern
  TileID = #FIELD_LAVA_FLOOR
  fields(TileID)\hash = "TILE_Cave_Floor"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Bricks (unused)
  TileID = #FIELD_WALLPART
  fields(TileID)\hash = "TILE_Bricks"
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Boulder
  TileID = #FIELD_ROCK
  fields(TileID)\hash = "TILE_Boulder"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  
  ; Tiled Floor 1
  TileID = #FIELD_TILEDFLOOR1
  fields(TileID)\hash = "TILE_Tiles_floor"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Tiled Floor 2
  TileID = #FIELD_TILEDFLOOR2
  fields(TileID)\hash = "TILE_Tiles_floor"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Tiled Floor 3
  TileID = #FIELD_TILEDFLOOR3
  fields(TileID)\hash = "TILE_Tiles_floor"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Tiled Floor 4
  TileID = #FIELD_TILEDFLOOR4
  fields(TileID)\hash = "TILE_Tiles_floor"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Staffpiece
  TileID = #FIELD_STAFFPIECE
  fields(TileID)\hash = "TILE_Staffpiece"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  
  ; Anvil
  TileID = #FIELD_AMBOSS
  fields(TileID)\hash = "TILE_Anvil"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  
  ; Trader 9
  TileID = #FIELD_TRADER9
  fields(TileID)\hash = "TILE_Trader"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Trader 10
  TileID = #FIELD_TRADER10
  fields(TileID)\hash = "TILE_Trader"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Teacher 1
  TileID = #FIELD_TRAINER1
  fields(TileID)\hash = "TILE_Teacher"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Teacher 2
  TileID = #FIELD_TRAINER2
  fields(TileID)\hash = "TILE_Teacher"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Teacher 3
  TileID = #FIELD_TRAINER3
  fields(TileID)\hash = "TILE_Teacher"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Teacher 4
  TileID = #FIELD_TRAINER4
  fields(TileID)\hash = "TILE_Teacher"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Teacher 5
  TileID = #FIELD_TRAINER5
  fields(TileID)\hash = "TILE_Teacher"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Teacher 6
  TileID = #FIELD_TRAINER6
  fields(TileID)\hash = "TILE_Teacher"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Teacher 7
  TileID = #FIELD_TRAINER7
  fields(TileID)\hash = "TILE_Teacher"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Teacher 8
  TileID = #FIELD_TRAINER8
  fields(TileID)\hash = "TILE_Teacher"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Teacher 9
  TileID = #FIELD_TRAINER9
  fields(TileID)\hash = "TILE_Teacher"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Teacher 10
  TileID = #FIELD_TRAINER10
  fields(TileID)\hash = "TILE_Teacher"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Claw (unused)
  TileID = #FIELD_PAW
  fields(TileID)\hash = "TILE_Trail"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Icefloor
  TileID = #FIELD_ICEFLOOR
  fields(TileID)\hash = "TILE_Icefloor"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Stars 3
  TileID = #FIELD_STARS3
  fields(TileID)\hash = "TILE_Stars"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Net
  TileID = #FIELD_NET
  fields(TileID)\hash = "TILE_Spiderweb"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\DestroyedByFire = #True
  
  ; Tree small
  TileID = #FIELD_TREE_SMALL
  fields(TileID)\hash = "TILE_Tree"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  
  ; Rune 1
  TileID = #FIELD_RUNE1
  fields(TileID)\hash = "TILE_Rune"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ; Bones 1
  TileID = #FIELD_BONES1
  fields(TileID)\hash = "TILE_Bones"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\HasBones = #True
  
  ; Bones 2
  TileID = #FIELD_BONES2
  fields(TileID)\hash = "TILE_Bones"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\HasBones = #True
  
  ; Bones 3
  TileID = #FIELD_BONES3
  fields(TileID)\hash = "TILE_Bones"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\HasBones = #True
  
  ; Bones 4
  TileID = #FIELD_BONES4
  fields(TileID)\hash = "TILE_Bones"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\HasBones = #True
  
  ; Bones 5
  TileID = #FIELD_BONES5
  fields(TileID)\hash = "TILE_Bones"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\HasBones = #True
  
  ; Bones 6
  TileID = #FIELD_BONES6
  fields(TileID)\hash = "TILE_Bones"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\HasBones = #True
  
  ; Bones 7
  TileID = #FIELD_BONES7
  fields(TileID)\hash = "TILE_Bones"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\HasBones = #True
  
  ; Bones 8
  TileID = #FIELD_BONES8
  fields(TileID)\hash = "TILE_Bones"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\HasBones = #True
  
  ; Bones 9
  TileID = #FIELD_BONES9
  fields(TileID)\hash = "TILE_Bones"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\HasBones = #True
  
  ; Rune 2
  TileID = #FIELD_RUNE2
  fields(TileID)\hash = "TILE_Rune"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ; Rune 3
  TileID = #FIELD_RUNE3
  fields(TileID)\hash = "TILE_Rune"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ; Water Gold
  TileID = #FIELD_WATER_GOLD
  fields(TileID)\hash = "TILE_Gold"
  fields(TileID)\water = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = 2
  
  ; Water Chest
  TileID = #FIELD_WATER_CHEST
  fields(TileID)\hash = "TILE_Chest"
  fields(TileID)\water = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = 2
  fields(TileID)\interaction = #True
  fields(TileID)\has_treasure = #True
  
  ; Water Green Chest
  TileID = #FIELD_WATER_GREEN_CHEST
  fields(TileID)\hash = "TILE_Green_Chest"
  fields(TileID)\water = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = 2
  fields(TileID)\interaction = #True
  fields(TileID)\has_treasure = #True
  
  ; Water Skeleton
  TileID = #FIELD_WATER_SKELETON
  fields(TileID)\hash = "TILE_Skeleton"
  fields(TileID)\water = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = 2
  fields(TileID)\HasBones = #True
  fields(TileID)\IsForeground = #True
  
  ; Lampstand
  TileID = #FIELD_CANDELABRA
  fields(TileID)\hash = "TILE_Lampstand"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  
  ; Wall White
  TileID = #FIELD_WALL_WHITE
  fields(TileID)\hash = "TILE_Wall"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  
  ; Teleporter Forest
  TileID = #FIELD_TELEPORTER_FOREST
  fields(TileID)\hash = "TILE_Teleporter"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\LevelLink = #LEVELTYPE_FOREST
  fields(TileID)\Indestructible = #True
  
  ; Teleporter Goblin Lair
  TileID = #FIELD_TELEPORTER_GOBLINCAVE
  fields(TileID)\hash = "TILE_Teleporter"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\LevelLink = #LEVELTYPE_GOBLIN_LAIR
  fields(TileID)\Indestructible = #True
  
  ; Teleporter Spider Lair
  TileID = #FIELD_TELEPORTER_SPIDERLAIR
  fields(TileID)\hash = "TILE_Teleporter"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\LevelLink = #LEVELTYPE_SPIDERLAIR
  fields(TileID)\Indestructible = #True
  
  ; Teleporter Great Graveyard
  TileID = #FIELD_TELEPORTER_HALL_UNDEAD
  fields(TileID)\hash = "TILE_Teleporter"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\LevelLink = #LEVELTYPE_HALL_OF_THE_DEAD
  fields(TileID)\Indestructible = #True
  
  ; Teleporter red carpet
  TileID = #FIELD_TELEPORTER_CARPET
  fields(TileID)\hash = "TILE_Teleporter"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\LevelLink = #LEVELTYPE_LABYRINTH
  fields(TileID)\Indestructible = #True
  
  ; Teleporter Lava Cavern
  TileID = #FIELD_TELEPORTER_LAVACAVERN
  fields(TileID)\hash = "TILE_Teleporter"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\LevelLink = #LEVELTYPE_LAVA_CAVERN
  fields(TileID)\Indestructible = #True
  
  ; Teleporter Ice Cavern
  TileID = #FIELD_TELEPORTER_ICECAVERN
  fields(TileID)\hash = "TILE_Teleporter"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\LevelLink = #LEVELTYPE_ICE_CAVERN
  fields(TileID)\Indestructible = #True
  
  ; Teleporter Archipel
  TileID = #FIELD_TELEPORTER_ARCHIPELAGO
  fields(TileID)\hash = "TILE_Teleporter"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\LevelLink = #LEVELTYPE_ARCHIPEL
  fields(TileID)\Indestructible = #True
  
  ; Teleporter Desert
  TileID = #FIELD_TELEPORTER_DESERT
  fields(TileID)\hash = "TILE_Teleporter"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\LevelLink = #LEVELTYPE_DESERT
  fields(TileID)\Indestructible = #True
  
  ; Teleporter Hall of Illusions
  TileID = #FIELD_TELEPORTER_HALL_ILLUSIONS
  fields(TileID)\hash = "TILE_Teleporter"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\LevelLink = #LEVELTYPE_HALL_OF_ILLUSIONS
  fields(TileID)\Indestructible = #True
  
  ; Teleporter Blue spark
  TileID = #FIELD_TELEPORTER_BLUE
  fields(TileID)\hash = "TILE_Teleporter"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\LevelLink = #LEVELTYPE_LABYRINTH
  fields(TileID)\Indestructible = #True
  
  ; Sand 1
  TileID = #FIELD_SAND1
  fields(TileID)\hash = "TILE_Sand"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Sand Dune
  TileID = #FIELD_SAND_HILL
  fields(TileID)\hash = "TILE_Hill"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  
  ; Sand 2
  TileID = #FIELD_SAND2
  fields(TileID)\hash = "TILE_Sand"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Sand 3
  TileID = #FIELD_SAND3
  fields(TileID)\hash = "TILE_Sand"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Sand 4
  TileID = #FIELD_SAND4
  fields(TileID)\hash = "TILE_Sand"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Palmtree 1
  TileID = #FIELD_PALMTREE1
  fields(TileID)\hash = "TILE_Palmtree"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\block_walk = #True
  fields(TileID)\IsForeground = #True
  
  ; Palmtree 2
  TileID = #FIELD_PALMTREE2
  fields(TileID)\hash = "TILE_Palmtree"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\block_walk = #True
  fields(TileID)\IsForeground = #True
  
  ; Palmtree 3
  TileID = #FIELD_PALMTREE3
  fields(TileID)\hash = "TILE_Palmtree"
  fields(TileID)\block_los = #False
  fields(TileID)\IsForeground = #True
  
  ; Palmtree 4
  TileID = #FIELD_PALMTREE4
  fields(TileID)\hash = "TILE_Palmtree"
  fields(TileID)\block_los = #False
  fields(TileID)\IsForeground = #True
  
  ; Cactus 1
  TileID = #FIELD_KAKTUS1
  fields(TileID)\hash = "TILE_Cactus"
  fields(TileID)\IsForeground = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\block_walk = #True
  fields(TileID)\DestroyedByFire = #True
  
  ; Cactus 2
  TileID = #FIELD_KAKTUS2
  fields(TileID)\hash = "TILE_Cactus"
  fields(TileID)\IsForeground = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\block_walk = #True
  fields(TileID)\DestroyedByFire = #True
  
  ; Teleporter Swamp
  TileID = #FIELD_TELEPORTER_SWAMP
  fields(TileID)\hash = "TILE_Teleporter"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\LevelLink = #LEVELTYPE_SWAMP
  fields(TileID)\Indestructible = #True
  
  ; Teleporter 5
  TileID = #FIELD_TELEPORTER_5
  fields(TileID)\hash = "TILE_Teleporter"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\LevelLink = #LEVELTYPE_LABYRINTH
  fields(TileID)\Indestructible = #True
  
  ; Teleporter 6
  TileID = #FIELD_TELEPORTER_CAVES
  fields(TileID)\hash = "TILE_Teleporter"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\LevelLink = #LEVELTYPE_CAVES
  fields(TileID)\Indestructible = #True
  
  ;Wooden floor
  TileID = #FIELD_WOOD_FLOOR
  fields(TileID)\hash = "TILE_Wooden_Floor"
  
  ; Lawn Chest
  TileID = #FIELD_MEADOW_CHEST
  fields(TileID)\hash = "TILE_Chest"
  fields(TileID)\interaction = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\has_treasure = #True
  
  ; Lawn Green Chest 1 (locked)
  TileID = #FIELD_MEADOW_GREENCHEST1
  fields(TileID)\hash = "TILE_Green_Chest"
  fields(TileID)\IsForeground = #True
  fields(TileID)\has_treasure = #True
  
  ; Lawn Green Chest 2 (open)
  TileID = #FIELD_MEADOW_GREENCHEST2
  fields(TileID)\hash = "TILE_Green_Chest"
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\has_treasure = #True
  
  ; Carpet 1
  TileID = #FIELD_CARPET1
  fields(TileID)\hash = "TILE_Carpet"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Carpet 2
  TileID = #FIELD_CARPET2
  fields(TileID)\hash = "TILE_Carpet"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Carpet 3
  TileID = #FIELD_CARPET3
  fields(TileID)\hash = "TILE_Carpet"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Swamp 1
  TileID = #FIELD_SWAMP1
  fields(TileID)\hash = "TILE_Swamp"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Swamp 2
  TileID = #FIELD_SWAMP2
  fields(TileID)\hash = "TILE_Swamp"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  
  ; Plant
  TileID = #FIELD_PLANT
  fields(TileID)\hash = "TILE_Plant"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ; Poisenous
  TileID = #FIELD_POISONEOUS
  fields(TileID)\hash = "TILE_Poison_Cloud"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\DestroyedByAir = #True
  
  ; Wounded Hero 1
  TileID = #FIELD_WOUNDED_HERO1
  fields(TileID)\hash = "TILE_Wounded_Hero"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  
  ; Wounded Hero 2
  TileID = #FIELD_WOUNDED_HERO2
  fields(TileID)\hash = "TILE_Wounded_Hero"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\NoSpawnZone = #True
  
  ; Snow
  TileID = #FIELD_SNOW
  fields(TileID)\hash = "TILE_Snow"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  
  ; Anchor Target
  TileID = #FIELD_ANCHOR_ENTRANCE
  fields(TileID)\hash = "TILE_Anchor_Teleporter"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ; Anchor Exit
  TileID = #FIELD_ANCHOR_EXIT
  fields(TileID)\hash = "TILE_Anchor_Teleporter"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ; Trickle
  TileID = #FIELD_TRICKLE
  fields(TileID)\hash = "TILE_Trickle"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ; Hut
  TileID = #FIELD_HUT
  fields(TileID)\hash = "TILE_Hut"
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  
  ; Portcullis up
  TileID = #FIELD_PORTCULIS1
  fields(TileID)\hash = "TILE_Portcullis"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  
  ; Portcullis down
  TileID = #FIELD_PORTCULIS2
  fields(TileID)\hash = "TILE_Portcullis"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  
  ; Pedestal with Magic Lamp
  TileID = #FIELD_PEDESTAL_MAGIC_LAMP
  fields(TileID)\hash = "TILE_Pedestal_with_Magic_Lamp"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  
  ; Empty Pedestal
  TileID = #FIELD_PEDESTAL_EMPTY
  fields(TileID)\hash = "TILE_Pedestal"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  
  ; Statue bottom
  TileID = #FIELD_STATUE_BOTTOM
  fields(TileID)\hash = "TILE_Statue"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  
  ; Statue top
  TileID = #FIELD_STATUE_TOP
  fields(TileID)\hash = "TILE_Statue"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\block_walk = #True
  fields(TileID)\IsForeground = #True
  
  ; Illusionary Wall
  TileID = #FIELD_ILLU_WALL_DETECTED
  fields(TileID)\hash = "TILE_Wall_Illusion"
  fields(TileID)\block_walk = #False
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  
  ; Illusionary Wall
  TileID = #FIELD_ILLU_WALL_UNDETECTED
  fields(TileID)\hash = "TILE_Wall"
  fields(TileID)\block_walk = #False
  fields(TileID)\block_los = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\Indestructible = #True
  fields(TileID)\IsForeground = #True
  
  ; Gambler
  TileID = #FIELD_GAMBLER
  fields(TileID)\hash = "TILE_Shady_Gambler"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  fields(TileID)\is_person = #True
  
  ; Holy Altar
  TileID = #FIELD_ALTAR
  fields(TileID)\hash = "TILE_Holy_Altar"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #False
  fields(TileID)\block_spawn = #False
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  
  ;Ale Keg
  TileID = #FIELD_ALE_KEG
  fields(TileID)\hash = "TILE_Ale_Keg"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\interaction = #True
  
  ;Table
  TileID = #FIELD_TABLE
  fields(TileID)\hash = "TILE_Table"
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\block_walk = #True
  
  ;Crypt entrance
  TileID = #FIELD_NIGHTMARE_CRYPT_ENTRANCE
  fields(TileID)\hash = "TILE_Nightmare_Crypt"
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\Indestructible = #True
  fields(TileID)\LevelLink = #LEVELTYPE_HALL_OF_THE_DEAD
  
  ;Ruins Entrance
  TileID = #FIELD_RUINS_ENTRANCE
  fields(TileID)\hash = "TILE_Ruins"
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\Indestructible = #True
  fields(TileID)\LevelLink = #LEVELTYPE_LABYRINTH
  
  ;Crypt entrance
  TileID = #FIELD_CRYPT_ENTRANCE
  fields(TileID)\hash = "TILE_Crypt"
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\Indestructible = #True
  fields(TileID)\LevelLink = #LEVELTYPE_HALL_OF_THE_DEAD
  
  ;Town Entrance
  TileID = #FIELD_TOWN_ENTRANCE
  fields(TileID)\hash = "TILE_Town"
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\Indestructible = #True
  fields(TileID)\LevelLink = #LEVELTYPE_TOWN
  
  ;Dark Tower Entrance
  TileID = #FIELD_DARK_TOWER_ENTRANCE
  fields(TileID)\hash = "TILE_Dark_Tower"
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\Indestructible = #True
  fields(TileID)\LevelLink = #LEVELTYPE_HALL_OF_ILLUSIONS
  
  ;Boss Door (Locked)
  TileID = #FIELD_BOSS_DOOR1
  fields(TileID)\hash = "TILE_Boss_Door_(Locked)"
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\Indestructible = #True
  fields(TileID)\block_walk = #True
  
  ;Boss Door (Open)
  TileID = #FIELD_BOSS_DOOR2
  fields(TileID)\hash = "TILE_Boss_Door_(Open)"
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\Indestructible = #True
  
  ;Pine Tree
  TileID = #FIELD_PINE_TREE
  fields(TileID)\hash = "TILE_Pine_Tree"
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\block_walk = #True
  
  ;Stone
  TileID = #FIELD_GRASS_STONE
  fields(TileID)\hash = "TILE_Stone"
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  
  ;Rocks
  TileID = #FIELD_ROCK_PILE
  fields(TileID)\hash = "TILE_Stone"
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  
  ;Frozen Water
  TileID = #FIELD_FROZEN_WATER
  fields(TileID)\hash = "TILE_Glacier"
  fields(TileID)\DestroyedByFire = #True
  
  ;Snowy Pine Tree
  TileID = #FIELD_SNOWY_PINE_TREE
  fields(TileID)\hash = "TILE_Snowy_Pine_Tree"
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\block_walk = #True
  
  ;Snowy Oak
  TileID = #FIELD_SNOWY_OAK
  fields(TileID)\hash = "TILE_Snowy_Oak"
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\block_walk = #True
  
  ;Oak Tree
  TileID = #FIELD_OAK_TREE
  fields(TileID)\hash = "TILE_Oak_Tree"
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\block_walk = #True
  
  ;Dead Tree
  TileID = #FIELD_DEAD_TREE
  fields(TileID)\hash = "TILE_Dead_Tree"
  fields(TileID)\block_spawn = #True
  fields(TileID)\IsForeground = #True
  fields(TileID)\block_walk = #True
  
  ;Grass
  TileID = #FIELD_LOW_GRASS
  fields(TileID)\hash = "TILE_Grass"
  
  ;Mountains
  TileID = #FIELD_MOUNTAINS
  fields(TileID)\hash = "TILE_Mountains"
  fields(TileID)\IsForeground = #True
  fields(TileID)\block_walk = #True
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  
  ;Beach
  TileID = #FIELD_BEACH
  fields(TileID)\hash = "TILE_Sand"
  
  ;Beach
  TileID = #FIELD_DARK_BEACH
  fields(TileID)\hash = "TILE_Sand"
  
  ; Snow
  TileID = #FIELD_SNOWY_TRANSITION1
  fields(TileID)\hash = "TILE_Snow"
  fields(TileID)\IsForeground = #True
  
  ; Snow
  TileID = #FIELD_SNOWY_TRANSITION2
  fields(TileID)\hash = "TILE_Snow"
  fields(TileID)\IsForeground = #True
  
  ; Doom waste
  TileID = #FIELD_DOOM_WASTE
  fields(TileID)\hash = "TILE_Doom_Waste"
  
  ;Stone wall
  TileID = #FIELD_STONE_WALL
  fields(TileID)\hash = "TILE_Stone_Wall"
  fields(TileID)\block_item = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_spawn = #True
  fields(TileID)\block_walk = #True
  
  ;Red roof 1
  TileID = #FIELD_RED_ROOF_TOP
  fields(TileID)\hash = "TILE_Roof"
  fields(TileID)\block_item = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_spawn = #True
  fields(TileID)\block_walk = #True
  
  ;Red roof 1
  TileID = #FIELD_RED_ROOF_BOTTOM
  fields(TileID)\hash = "TILE_Roof"
  fields(TileID)\block_item = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_spawn = #True
  fields(TileID)\block_walk = #True
  
  ;Farm Field
  TileID = #FIELD_FARM_LAND
  fields(TileID)\hash = "TILE_Crop_Field"
  
  
  ;Forest wall
  TileID = #FIELD_FOREST_WALL
  fields(TileID)\hash = "TILE_Tree"
  fields(TileID)\block_walk = #True
  fields(TileID)\block_los = #False
  fields(TileID)\block_item = #True
  fields(TileID)\block_spawn = #True
  
  ;Build list of traps for random selection
  For TileID = 0 To #NR_OF_FIELDS
    If fields(TileID)\IsTrap And fields(TileID)\minlevel > 0
      AddElement(TrapList())
      TrapList()\TileID = TileID
      TrapList()\minlevel = fields(TileID)\minlevel
      If fields(TileID)\maxlevel > 0
        TrapList()\maxlevel = fields(TileID)\maxlevel
      Else
        TrapList()\maxlevel = 255
      EndIf
    EndIf
  Next TileID
  
  SortStructuredList(TrapList(), #PB_Sort_Ascending, OffsetOf(traptype\minlevel), TypeOf(traptype\minlevel))  

EndProcedure

Procedure RandomTrap(DungeonLevel.w)

Static lastlevel.w = -1
Static count.w = 0
Static NewList allowedTrap.a()
Protected i.w

If DungeonLevel <> lastlevel
  ClearList(allowedTrap())
  ResetList(TrapList())
  lastlevel = DungeonLevel
  While NextElement(TrapList())
    If TrapList()\minlevel > DungeonLevel
      Break
    EndIf
    If TrapList()\maxlevel >= DungeonLevel
      AddElement(allowedTrap())
      allowedTrap() = TrapList()\TileID
    EndIf
  Wend
EndIf

count = ListSize(allowedTrap())

If count
  SelectElement(allowedTrap() ,MyRand(#RNG_LEVELGEN,count-1) )
  ProcedureReturn allowedTrap()
Else
  ProcedureReturn 0
EndIf

EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 850
; FirstLine = 837
; Folding = -
; EnableXP
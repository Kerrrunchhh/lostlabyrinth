; -------------------------------------------------------------------------------
; attack spells and other projectiles

Procedure animate_projectile(type.w, direction.w = 1, reduction.w = 0)
  
  Shared spell_x, spell_y
  Static anispeed.w = 1
  
  Protected akt_frame.w = 1
  Protected zw_frame.w = 1
  Protected xdir.w
  Protected ydir.w
  Protected endframe.w
  Protected general_speedup.w = 4
  Protected spx.w = spell_x
  Protected spy.w = spell_y
  Protected MinFrameTime.w = Options\MinFrameTime
  ;If IsWindow(MainWindowID)
  ;  MinFrameTime = 0 ;only required for full screen mode
  ;EndIf
  
  ;animation get's faster the further the distance
  ;this avoids boring long animations and too fast to see quick ones
  general_speedup = iAbs(spx+spy) + 2
  
  If spx > (#HALF_MATRIX_SIZE-1)
    spx = (#HALF_MATRIX_SIZE-1)
  ElseIf spx < -(#HALF_MATRIX_SIZE-1)
    spx = -(#HALF_MATRIX_SIZE-1)
  EndIf
  
  If spy > (#HALF_MATRIX_SIZE-1)
    spy = (#HALF_MATRIX_SIZE-1)
  ElseIf spy < -(#HALF_MATRIX_SIZE-1)
    spy = -(#HALF_MATRIX_SIZE-1)
  EndIf
  
  If spx > 0
    endframe = 32 * spx
    xdir = 1*direction
    ydir = 0
  EndIf
  
  If spx < 0
    endframe = -32 * spx
    xdir = -1*direction
    ydir = 0
  EndIf
  
  If spy > 0
    endframe = 32 * spy
    xdir = 0
    ydir = 1*direction
  EndIf
  
  If spy < 0
    endframe = -32 * spy
    xdir = 0
    ydir = -1*direction
  EndIf

  endframe = endframe - reduction  
  RenderScene()
  Protected ScreenShotID.i = GrabSprite( #PB_Any, 0, 0, 640, 480 ) 

  Select type
    Case 1: ; Spark
      ClipSprite(#SPRITE_TILESET_PROJEKTILE, 0*32, 6*32, 32, 32)
      
    Case 2: ; Lila Ball
      ClipSprite(#SPRITE_TILESET_PROJEKTILE, 3*32, 4*32, 32, 32)
      
    Case 3: ; Dragonfire
      ClipSprite(#SPRITE_TILESET_PROJEKTILE, 3*32, 6*32, 32, 32)
      
    Case 4: ; Blue Ball
      ClipSprite(#SPRITE_TILESET_PROJEKTILE, 1*32, 4*32, 32, 32)
      
    Case 5: ; Arrow
      If spx*direction > 0
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, 1*32, 3*32, 32, 32)
      EndIf
      If spx*direction < 0
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, 3*32, 3*32, 32, 32)
      EndIf
      If spy*direction > 0
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, 2*32, 3*32, 32, 32)
      EndIf
      If spy*direction < 0
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, 0*32, 3*32, 32, 32)
      EndIf
      
    Case 6: ; Lightning
      ClipSprite(#SPRITE_TILESET_PROJEKTILE, 1*32, 8*32, 32, 32)
      
    Case 7: ; Dagger
      ClipSprite(#SPRITE_TILESET_PROJEKTILE, akt_frame*32-32,0, 32, 32)
      
    Case 8: ; Axe
      ClipSprite(#SPRITE_TILESET_PROJEKTILE, akt_frame*32-32,32, 32, 32)
      
    Case 9: ; Spear
      If spx*direction > 0
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, 32,64, 32, 32)
      EndIf
      If spx*direction < 0
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, 96,64, 32, 32)
      EndIf
      If spy*direction > 0
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, 64,64, 32, 32)
      EndIf
      If spy*direction < 0
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, 0,64, 32, 32)
      EndIf
      
    Case 10: ; Big Green Ball
      ClipSprite(#SPRITE_TILESET_PROJEKTILE, 2*32, 4*32, 32, 32)
      
    Case 11: ; Stone
      ClipSprite(#SPRITE_TILESET_ITEMS, 62,576, 18, 18)
      
    Case 12 ; Dart
      If spx*direction < 0
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, 96,160, 32, 32)
      EndIf
      If spx*direction > 0
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, 32,160, 32, 32)
      EndIf
      If spy*direction < 0
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, 0,160, 32, 32)
      EndIf
      If spy*direction > 0
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, 64,160, 32, 32)
      EndIf
      
    Case 13: ; Firebolt
      ClipSprite(#SPRITE_TILESET_PROJEKTILE, 2*32, 6*32, 32, 32)
      
    Case 14   ;Web
      ClipSprite(#SPRITE_TILESET_PROJEKTILE, 4*32, 3*32, 32, 32)
      
    Case 15: ; arcane shot
      If spx*direction > 0
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, 1*32, 10*32, 32, 32)
      EndIf
      If spx*direction < 0
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, 3*32, 10*32, 32, 32)
      EndIf
      If spy*direction > 0
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, 2*32, 10*32, 32, 32)
      EndIf
      If spy*direction < 0
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, 0*32, 10*32, 32, 32)
      EndIf

    Case 16: ; steel ball
      ClipSprite(#SPRITE_TILESET_ITEMS, 3*32,18*32, 32, 32)
      
    Default
      ;numbers over 100 indicate position on projectile sprite directly
      ;left to right, top - down
      ClipSprite(#SPRITE_TILESET_PROJEKTILE, ((type-100)%5)*32, ((type-100)/5)*32, 32, 32)
      
  EndSelect
  
  Protected bx.w = 160
  Protected by.w = 160
  
  ;projectile is flying towards player instead from
  If direction = -1
    If spx <> 0 
      bx = 160 + spx*32
    Else
      by = 160 + spy*32
    EndIf 
  EndIf
  
  Protected i.w = 1, time.i
  
  Protected starttime.i = ElapsedMilliseconds()
  Repeat
    Protected endtime.i = ElapsedMilliseconds() + MinFrameTime
    DisplayTransparentSprite(ScreenShotID,0,0)
    
    If type = 11 Or type = 16 ; item animation
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, bx + i*xdir, by + i*ydir)
    Else
      
      ; dagger,axe (those rotate)
      If type = 7 Or type = 8
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, akt_frame*32-32,32*(type-7) , 32, 32)
        zw_frame = zw_frame + 1
        If zw_frame > 3
          akt_frame = akt_frame + 1
          If akt_frame > 4
            akt_frame = 1
          EndIf
          zw_frame = 1
        EndIf
      EndIf
      
      ;Draw the projectile sprite
      DisplayTransparentSprite(#SPRITE_TILESET_PROJEKTILE, bx + i*xdir, by + i*ydir)
    EndIf
    
    ;In linux full screen we have to artificially slow down animation :(
    CompilerIf #PB_Compiler_OS = #PB_OS_Linux 
      Protected acttime.i = ElapsedMilliseconds()
      If acttime < endtime
        Delay(endtime - acttime)
      EndIf
    CompilerEndIf
    
    i = i + anispeed
    time = ElapsedMilliseconds() - starttime
    time = (Options\delay_animation2 * i) / general_speedup - time
    If time < 0
      anispeed + 1
      EndScreenDelay(0)
    Else
      EndScreenDelay(time)
    EndIf
  Until i >= endframe
  
  FreeSprite(ScreenShotID)
  ;PrintN("anispeed:"+Str(anispeed)+"  delay2:"+Str(Options\delay_animation2))
EndProcedure

; ------------------------------------------------------------------------------------------
Procedure Dodged(*Player.character_data)
  If *Player\SkillsKnown[#SKILL_DODGE] And (get_chance(#CHANCE_DODGE) < 50)
    ProcedureReturn #True
  EndIf
  ProcedureReturn #False
EndProcedure
; ------------------------------------------------------------------------------------------

Procedure MonsterDoRangedAttack( *monster.monster_type )
  
  Shared spell_x, spell_y, blocked
  
  Protected miss.b = #False
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  
  Protected x.w = *monster\x
  Protected y.w = *monster\y
  Protected MonsterID.w = *monster\number
  Protected i.w, j.w, dx.w, dy.w
  Protected damage.w
  
  ;Sneaking?
  If PlayerDoSneak(*CurrentPlayer, *monster )
    message("MESSAGE_0701",#COLOR_BLUE)
    ProcedureReturn #False
  EndIf

    ;Is player invisible?
  If ( spell_active(#SPELL_INVISIBILITY) = 1 ) And 
     (Not MonsterHasTrait(*Monster\number, #MONSTERABILITY_CAN_SEE_INVISIBILE) ) And 
     get_chance(#CHANCE_SNEAK) <= 80
    message("MESSAGE_0444",#COLOR_BLUE)
    ProcedureReturn
  EndIf


  ;Keep track if we have attacked or not
  Protected attacked.b = #False
  
  Protected Dim ranged_traits.w(#MAX_MONSTER_TRAITS-1)
  Protected count_traits.w = 0
  
  ForEach monster(monsterID)\Traits()
    Select monster(monsterID)\Traits()
      Case #MONSTERABILITY_CHARGE,#MONSTERABILITY_FERNKAMPF,#MONSTERABILITY_STEINE_WERFEN,#MONSTERABILITY_FEUERATEM,#MONSTERABILITY_FROSTATEM,#MONSTERABILITY_GIFTATEM,#MONSTERABILITY_BLITZE,#MONSTERABILITY_VERSTEINERN,#MONSTERABILITY_TODESBLICK,#MONSTERABILITY_WEB
        ranged_traits(count_traits) = monster(monsterID)\Traits()
        count_traits + 1
    EndSelect
  Next
  If monster(MonsterID)\number_of_spells > 0
    ranged_traits(count_traits) = -1
    count_traits + 1
  EndIf
  If count_traits < 1
    LOG_ERROR("No ranged traits found! : " + monster(MonsterID)\hash)
    ProcedureReturn #False
  EndIf
  
  Select ranged_traits(MyRand(#RNG_MONSTER_DAMAGE,count_traits-1))
      ;Charge?
    Case #MONSTERABILITY_CHARGE
      
      dx = Sign(*Monster\x - *CurrentPlayer\character_x)
      dy = Sign(*Monster\y - *CurrentPlayer\character_y)

      While x <> (*CurrentPlayer\character_x + dx) Or y <> (*CurrentPlayer\character_y + dy)
        x - dx
        y - dy
        If Not TileIsFreeForMonster(x, y, *Level, MonsterHasType(MonsterID, #TYPE_WATER))
          ProcedureReturn #False
        EndIf
      Wend
      
      attacked = #True
        
      ;Tell them what is happening
      LabyPlaySound(#SOUND_MONSTER_CHARGE)
      message("MESSAGE_1052", #COLOR_RED)
        
      ;Charge animation
      Protected Distance.w = iAbs(x - *Monster\x) + iAbs(y - *Monster\y)
      For i = 0 To Distance*32 Step 8
        Protected *Tile.laby_tile = GetTile(*monster\x, *monster\y, *Level)
        RenderScene()
          
        ;Figure out our position on screen
        dx = #HALF_MATRIX_SIZE + *Monster\x - *CurrentPlayer\character_x 
        dy = #HALF_MATRIX_SIZE + *Monster\y - *CurrentPlayer\character_y
          
        ;Empty the tile where the monster stood before
        DrawLevelTile(*Tile, dx, dy, 0, 0)
          
        ;Draw any item that was there
        Protected *Item.item_type = GetTileItem(*Monster\x, *Monster\y, *Level)
        If *Item
          draw_item(*Item\ItemID, dx, dy, 0, 0, *CurrentPlayer\SkillsKnown[#SKILL_UNAUFMERKSAM])
        EndIf
          
        ;Draw where the monster is running
        DrawMonster(dx, dy, i*(*CurrentPlayer\character_x-x), i*(*CurrentPlayer\character_y-y), *Monster)
          
        ;Redo darkness
        RenderDarkness()
        EndScreenDelay()
      Next
        
      ;Move the monster!
      Swap GetTile(x, y, *Level)\monster, GetTile(*Monster\x, *Monster\y, *Level)\monster
      *Monster\x = x
      *Monster\y = y
        
      ;Deal damage
      MonsterDoAttack(*monster, #False)
      
      ; Archery ?
    Case #MONSTERABILITY_FERNKAMPF
      attacked = #True
      message("MESSAGE_0024",#COLOR_RED)
      LabyPlaySound(#SOUND_BOW)
      animate_projectile(5,-1)
      
      MonsterDoAttack(*monster, #True)
      
      ; Throw stone ?
    Case #MONSTERABILITY_STEINE_WERFEN
      attacked = #True
      
      message("MESSAGE_0679",#COLOR_RED)
      LabyPlaySound(#SOUND_BOW)
      animate_projectile(11,-1)
      
      MonsterDoAttack(*monster, #True) 
      
      ; Fire breath
    Case #MONSTERABILITY_FEUERATEM
      attacked = #True
      LabyPlaySound(#SOUND_FLAME)
      message("MESSAGE_0313",#COLOR_RED)
      animate_projectile(1,-1)
      
      If Dodged(*CurrentPlayer)
        miss = #True
        LabyPlaySound(#SOUND_MISSED)
        message("MESSAGE_0178",#COLOR_RED)
      Else
        miss = #False
        damage.w = myRand(#RNG_MONSTER_DAMAGE,monster(MonsterID)\staerke + 1) + 2
        DamagePlayer( *CurrentPlayer, damage, #DAMAGE_TYPE_FIRE, #ROD_FIREBREATHING )
      EndIf
      
      
      ; Frost breath
    Case #MONSTERABILITY_FROSTATEM
      attacked = #True
      LabyPlaySound(#SOUND_FLAME)
      message("MESSAGE_0314",#COLOR_BLUE)
      animate_projectile(4,-1)
      
      If Dodged(*CurrentPlayer)
        miss = #True
        LabyPlaySound(#SOUND_MISSED)
        message("MESSAGE_0178",#COLOR_RED)
      Else
        miss = #False
        damage.w = myRand(#RNG_MONSTER_DAMAGE,monster(MonsterID)\staerke + 1) + 2
        DamagePlayer( *CurrentPlayer, damage, #DAMAGE_TYPE_ICE, #ROD_FROSTBREATHING )
      EndIf
      
      ; Poison breath ?
    Case #MONSTERABILITY_GIFTATEM
      attacked = #True
      LabyPlaySound(#SOUND_FLAME)
      message("MESSAGE_0316",#COLOR_GREEN)
      animate_projectile(10,-1)
      
      If Dodged(*CurrentPlayer)
        miss = #True
        LabyPlaySound(#SOUND_MISSED)
        message("MESSAGE_0178",#COLOR_RED)
      Else
        miss = #False
        damage.w = myRand(#RNG_MONSTER_DAMAGE,monster(MonsterID)\staerke + 1) + 2
        PlayerAddPoison(*CurrentPlayer, damage)
      EndIf
      
      ; Lightning ?
    Case #MONSTERABILITY_BLITZE
      attacked = #True
      LabyPlaySound(#SOUND_BLITZ)
      message("MESSAGE_0317",#COLOR_BLUE)
      animate_projectile(6,-1)
      
      If Dodged(*CurrentPlayer)
        miss = #True
        LabyPlaySound(#SOUND_MISSED)
        message("MESSAGE_0178",#COLOR_RED)
      Else
        miss = #False
        damage.w = myRand(#RNG_MONSTER_DAMAGE,monster(MonsterID)\staerke + 1) + 2
        DamagePlayer( *CurrentPlayer, damage, #DAMAGE_TYPE_LIGHTNING, #ROD_LIGHTNING )
      EndIf
      
      ; Petrify?
    Case #MONSTERABILITY_VERSTEINERN
      attacked = #True     
      PetrifyPlayer(*CurrentPlayer)
      
      ; Death Gaze ?
    Case #MONSTERABILITY_TODESBLICK
      attacked = #True
      DeathGazePlayer(*CurrentPlayer)
      
      ;Can spin webs? (30% chance to do so)
    Case #MONSTERABILITY_WEB
      If get_chance(#CHANCE_PERCENT) <= 30 And TileIsEmpty(*CurrentPlayer\character_x, *CurrentPlayer\character_y, *Level)
        attacked = #True
        LabyPlaySound(#SOUND_MISSED)
        AddMessage(*CurrentPlayer, GetString(monster(MonsterID)\hash) + GetString("MESSAGE_0862"), #COLOR_WHITE)
        laby_screen()
        animate_projectile(14, -1)
        SetTile(*CurrentPlayer\character_x, *CurrentPlayer\character_y, *Level, *Level\FloorType, #FIELD_NET)
      EndIf
      
      ; Attacks with spell?
    Default
      
      ;Pick a random spell from our spell list
      Protected spellNumber.w = MyRand(#RNG_MONSTER_DAMAGE, monster(MonsterID)\number_of_spells-1 )
      Protected spell.w = monster(MonsterID)\spells[spellNumber]
      
      ;Check if a player is counterspelling!
      ;only allow to counter spells which actually target the player
      If spell <> #MONSTERSPELL_HEALING And spell <> #MONSTERSPELL_SUMMON_MONSTER
        Protected power.w = PlayerHasEnchantment(*CurrentPlayer, #SPELL_COUNTERSPELL) * 7
        If power
          ;Remove counterspell from player
          TerminateEnchantment(#SPELL_COUNTERSPELL)
          If (power - MyRand(#CHANCE_PLAYER_RESIST, power/2) ) >= (monster(MonsterID)\minlevel * (100 - PlayerGetMagicResistance(*CurrentPlayer))) / 100 
            ;Magic effect
            AddMessage(*CurrentPlayer, GetString( spells(#SPELL_COUNTERSPELL)\hash + "_name" ) + "!", #COLOR_ORANGE)
            LabyPlaySound(#SOUND_BOTCH)
            Sternchen(160, 160, 6)
            
            ;Deal some love
            DamageMonster(*CurrentPlayer, *Monster, power+myRand(#RNG_PLAYER_DAMAGE,2), #DAMAGE_TYPE_MAGIC, #ENCHANT_MAGIC )
            
            ;Monster spell automatically fails
            ProcedureReturn #False
          EndIf
        EndIf
      EndIf
      
      ;Resist magic? Do or don't resist only for those 3 - others scale their effect/damage accordingly instead
      If ((spell = #MONSTERSPELL_STEAL) Or
         (spell = #MONSTERSPELL_TELEPORT) Or
         (spell = #MONSTERSPELL_DISPEL)) And
        get_chance(#CHANCE_PLAYER_RESIST) <= PlayerGetMagicResistance(*CurrentPlayer)
        message("MESSAGE_0187",#COLOR_BLUE)
        
        ;Nope!
      Else
        
        Protected DamageFactor.f = 1.0 - PlayerGetMagicResistance(*CurrentPlayer) / 100.0
        damage = 1
        
        Select ( spell )
            
            ; Fireball ?
          Case #MONSTERSPELL_FIREBALL:
            LabyPlaySound(#SOUND_FLAME)
            message("MESSAGE_0027",#COLOR_BLUE)
            animate_projectile(1,-1)
            damage = myRand(#RNG_MONSTER_DAMAGE,monster(MonsterID)\spellpower + 1) + 2
            damage = damage * DamageFactor
            DamagePlayer( *CurrentPlayer, damage, #DAMAGE_TYPE_FIRE, #ROD_FIREBALL )
            
            ; Curse ?
          Case #MONSTERSPELL_CURSE: 
            Protected Duration.w
            sternchen(156,156,5)
            
            Duration = myRand(#RNG_MONSTER_DAMAGE,monster(MonsterID)\spellpower * 2) + 5
            Duration = Duration * DamageFactor
            If Duration
              message("MESSAGE_0029",#COLOR_BLUE)
              PlayerAddCurse(*CurrentPlayer, #PB_Any, Duration)
            Else
              message("MESSAGE_0187",#COLOR_BLUE)
            EndIf
            
            ; Theft ?
          Case #MONSTERSPELL_STEAL:
            StealFromPlayer(*CurrentPlayer)
            If get_chance(#CHANCE_PLAYER_RESIST) > PlayerGetMagicResistance(*CurrentPlayer) + 100
              StealFromPlayer(*CurrentPlayer)
            EndIf
            
            ; Steal Mana
          Case #MONSTERSPELL_DRAIN_MANA:
            LabyPlaySound(#SOUND_DARKNESS)
            sternchen(156,156,1)
            message("MESSAGE_0031",#COLOR_BLUE)
            damage = myRand(#RNG_MONSTER_DAMAGE,monster(MonsterID)\spellpower + 1) + 2
            damage = damage * DamageFactor
            *CurrentPlayer\Mana = *CurrentPlayer\Mana - damage
            If *CurrentPlayer\Mana < 0
              *CurrentPlayer\Mana = 0
            EndIf
            
            ; Drain life
          Case #MONSTERSPELL_DRAIN_LIFE:
            LabyPlaySound(#SOUND_DARKNESS)
            For j = 1 To 5
              For i = 1 To 4
                RenderScene()
                If i = 1
                  ClipSprite(#SPRITE_TILESET_ANIMATIONEN, 80, 40, 39, 39)
                EndIf
                If i = 2
                  ClipSprite(#SPRITE_TILESET_ANIMATIONEN, 120, 40, 39, 39)
                EndIf
                If i = 3
                  ClipSprite(#SPRITE_TILESET_ANIMATIONEN, 1, 80, 39, 39)
                EndIf
                If i = 4
                  ClipSprite(#SPRITE_TILESET_ANIMATIONEN, 40, 80, 39, 39)
                EndIf
                DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156, 156)
                EndScreenDelay()
              Next
            Next
            message("MESSAGE_0032",#COLOR_BLUE)
            damage.w = myRand(#RNG_MONSTER_DAMAGE,monster(MonsterID)\spellpower + 1) + 2
            DamagePlayer( *CurrentPlayer, damage, #DAMAGE_TYPE_DRAIN, #ROD_DRAIN_LIFE )
            damage = damage * DamageFactor
            If Not *CurrentPlayer\SkillsKnown[#SKILL_VAMPIRISM]
              *monster\hp = *monster\hp + damage
              If *monster\hp > monster(MonsterID)\life
                *monster\hp = monster(MonsterID)\life
              EndIf
            EndIf
            
            ; Frostball ?
          Case #MONSTERSPELL_FROSTBALL:
            LabyPlaySound(#SOUND_FLAME)
            message("MESSAGE_0027",#COLOR_BLUE)
            animate_projectile(4,-1)
            damage.w = myRand(#RNG_MONSTER_DAMAGE,monster(MonsterID)\spellpower + 1) + 2
            damage = damage * DamageFactor
            
            DamagePlayer(*CurrentPlayer, damage, #DAMAGE_TYPE_ICE, #ROD_FROSTBALL )
            
            ; Teleport ?
          Case #MONSTERSPELL_TELEPORT:
            If Not spell_active(#SPELL_TELEPORT_SHIELD)
              
              LabyPlaySound(#SOUND_DARKNESS)
              message("MESSAGE_0521",#COLOR_BLUE)
              
              ;Teleport animation
              For i = 1 To 8
                RenderScene()
                ClipSprite(#SPRITE_TILESET_FX, i*31-31, 12*31+11, 31, 31)
                DisplayTransparentSprite(#SPRITE_TILESET_FX, 160, 160)
                EndScreenDelay()
              Next
              For i = 1 To 8
                RenderScene()
                ClipSprite(#SPRITE_TILESET_FX, i*31-31, 13*31+11, 31, 31)
                DisplayTransparentSprite(#SPRITE_TILESET_FX, 160, 160)
                EndScreenDelay()
              Next
              
              ;Move player back to entrance
              *CurrentPlayer\character_x = *Level\Entrance\x 
              *CurrentPlayer\character_y = *Level\Entrance\y
              *CurrentPlayer\OldPosition\x = *Level\Entrance\x 
              *CurrentPlayer\OldPosition\y = *Level\Entrance\y
              laby_screen()
              
              ;End animation
              For i = 1 To 8
                RenderScene()
                ClipSprite(#SPRITE_TILESET_FX, i*31-31, 12*31+11, 31, 31)
                DisplayTransparentSprite(#SPRITE_TILESET_FX, 160, 160)
                EndScreenDelay()
              Next
              For i = 1 To 8
                RenderScene()
                ClipSprite(#SPRITE_TILESET_FX, i*31-31, 13*31+11, 31, 31)
                DisplayTransparentSprite(#SPRITE_TILESET_FX, 160, 160)
                EndScreenDelay()
              Next
            Else
              message("MESSAGE_1050", #COLOR_PURPLE)
            EndIf
            
            ; Dispel
          Case #MONSTERSPELL_DISPEL:
            LabyPlaySound(#SOUND_DARKNESS)
            sternchen(156,156,3)
            message("MESSAGE_0594",#COLOR_BLUE)
            TerminateEnchantment(#PB_Any)
            laby_screen()
            
            ; Firelance
          Case #MONSTERSPELL_FIRELANCE
            LabyPlaySound(#SOUND_FLAME2)
            message("MESSAGE_0756",#COLOR_BLUE)
            Protected x_diff.w, y_diff.w
            If spell_x > 0
              x_diff.w = -1
              y_diff.w = 0
            ElseIf spell_x < 0
              x_diff.w = 1
              y_diff.w = 0
            ElseIf spell_y > 0
              x_diff.w = 0
              y_diff.w = -1
            Else
              x_diff.w = 0
              y_diff.w = 1
            EndIf
            
            Protected range.w = iAbs(spell_x) + iAbs(spell_y) + #HALF_MATRIX_SIZE
            
            ;draw flames
            For i = 1 To range
              DrawTile(0, #FIELD_FIRE3,#HALF_MATRIX_SIZE+spell_x+i*x_diff,#HALF_MATRIX_SIZE+spell_y+i*y_diff, 1, 1)
            Next
            EndScreenDelay(Options\delay_animation)
            
            
            laby_screen()
            For i = 1 To range
              
              ;attack monsters
              Protected save_spell_x.w = spell_x
              Protected save_spell_y.w = spell_y
              damage = myRand(#RNG_MONSTER_DAMAGE,monster(MonsterID)\spellpower + 1) + 2
              spell_x = spell_x+i*x_diff
              spell_y = spell_y+i*y_diff
              DamageTile(*CurrentPlayer\character_x + spell_x, *CurrentPlayer\character_y + spell_y, *Level, damage, #DAMAGE_TYPE_FIRE)
              spell_x = save_spell_x
              spell_y = save_spell_y

              ForEach PlayerList()
                
                ;Skip dead players
                If PlayerList()\Status <> #PLAYERSTATUS_ALIVE
                  Continue
                EndIf
                
                ; attack characters
                If (PlayerList()\character_x = *CurrentPlayer\character_x+spell_x+i*x_diff And PlayerList()\character_y = *CurrentPlayer\character_y + spell_y+i*y_diff And PlayersOnSameLevel(PlayerList(), *CurrentPlayer))
                  damage.w = myRand(#RNG_MONSTER_DAMAGE,monster(MonsterID)\spellpower + 1) + 2
                  damage = damage * ( 100 - PlayerGetMagicResistance(PlayerList()) ) / 100
                  DamagePlayer(PlayerList(), damage, #DAMAGE_TYPE_FIRE, #ROD_FIRELANCE )
                EndIf           
              Next

            Next
            
            
            ;Thunderbolt spell  
          Case #MONSTERSPELL_THUNDERBOLT:
            
            LabyPlaySound(#SOUND_BLITZ)
            animate_projectile(6,-1)
            
            damage = myRand(#RNG_MONSTER_DAMAGE,monster(MonsterID)\spellpower + 2) + 1
            damage = damage * DamageFactor
            
            DamagePlayer( *CurrentPlayer, damage, #DAMAGE_TYPE_LIGHTNING, #ROD_LIGHTNING )
            
            ; Healing?
          Case #MONSTERSPELL_HEALING:
            
            ;Target ourselves initially
            Protected *Target.monster_type = *monster
            
            ;Find someone to heal! (We heal ourselves first)
            If *monster\hp = monster(MonsterID)\life
              For i = -monster(*Monster\number)\reichweite To monster(*Monster\number)\reichweite
                Protected *CheckTarget.monster_type 
                
                ;Check X direction
                *CheckTarget = GetTileMonster(*Monster\x + i, *Monster\y, *Level)
                If *CheckTarget And *CheckTarget\hp < monster(*CheckTarget\number)\life
                  ;Only heal living monsters
                  If Not MonsterHasType(*CheckTarget\number, #TYPE_UNDEAD) And Not MonsterHasType(*CheckTarget\number, #TYPE_CONSTRUCT) And Not MonsterHasType(*CheckTarget\number, #TYPE_GHOST)
                    ;Can we see the monster?
                    If CheckLineOfSight( x, y, *CheckTarget\x, *CheckTarget\y, *Level, monster(*CheckTarget\number)\reichweite )
                      *Target = *CheckTarget
                      Break 
                    EndIf
                  EndIf
                EndIf
              Next
            EndIf
            
            ;Monster on screen?
            If IsOnScreen(*Target\x, *Target\y, *CurrentPlayer)
              
              ;Tell players what happened
              message("MESSAGE_0981",#COLOR_BLUE)
              LabyPlaySound(#SOUND_HOLY)
              
              ;Heal animation
              Protected offset_x.w = *Target\x - *CurrentPlayer\character_x
              Protected offset_y.w = *Target\y - *CurrentPlayer\character_y
              For j = 1 To 5
                For i = 1 To 4
                  RenderScene()
                  ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40-40, 1, 39, 39)
                  DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 160+32*offset_x, 160+32*offset_y)
                  EndScreenDelay()
                Next
              Next
            EndIf
            
            ;Now heal the target!
            Protected healing.w = 2 * myRand(#RNG_MONSTER_DAMAGE,monster(*Monster\number)\spellpower + 1) + 1
            *Target\hp = Min( *Target\hp + healing, monster(*Target\number)\life )
            
            
            ;Summon monster spell
          Case #MONSTERSPELL_SUMMON_MONSTER
            Protected waterMonster.w = MonsterHasType( MonsterID, #TYPE_WATER )
            Protected monsterLevel.w = (monster(MonsterID)\minlevel / 2) + monster(MonsterID)\spellpower
            Protected randmonster.w
            If waterMonster
              randMonster = GenerateRandomMonster( monsterLevel, #RANDOM_WATER_MONSTER )
            Else
              randMonster = GenerateRandomMonster( monsterLevel, #RANDOM_LAND_MONSTER )             
            EndIf
            
            range = monster(MonsterID)\reichweite
            Protected summonerX.w = *monster\x
            Protected summonerY.w = *monster\y
            
            Protected playerX.w = *CurrentPlayer\character_x
            Protected playerY.w = *CurrentPlayer\character_y
            
            Protected success.b = #False
            Protected spawnX.w = 0
            Protected spawnY.w = 0
            Protected tryX.w, tryY.w
            ;Find out where we can spawn the monster
            For tryX = 0 To range
              For tryY = 0 To range
                
                ;Check one direction
                spawnX = playerX+tryX
                spawnY = playerY+tryY
                If TileIsFreeForMonster(x, y, *Level, waterMonster )
                  If CheckLineOfSight( summonerX, summonerY, spawnX, spawnY, *Level, range )
                    success = #True
                    Break 2
                  EndIf
                EndIf
                
                ;Try opposite direction
                spawnX = playerX-tryX
                spawnY = playerY-tryY
                If TileIsFreeForMonster(x, y, *Level, waterMonster )
                  If CheckLineOfSight( summonerX, summonerY, spawnX, spawnY, *Level, range )
                    success = #True
                    Break 2
                  EndIf
                EndIf
              Next
            Next
            
            ;Did we find somewhere we could spawn it?
            If success And randMonster > -1
              LabyPlaySound(#SOUND_CHAOS)
              message("MESSAGE_0982",#COLOR_BLUE)
              
              ;Spawn it!
              SpawnMonster( spawnX, spawnY, *Level, randMonster, monster(randMonster)\life, #MONSTERSTATUS_NORMAL, 0, 0 ,#False)
              
              ;Monster on screen?
              If IsOnScreen(spawnX, spawnY, *CurrentPlayer)   
                
                ;Magic sparks
                offset_x = spawnX - *CurrentPlayer\character_x
                offset_y = spawnY - *CurrentPlayer\character_y
                For j = 1 To 2
                  For i = 1 To 4
                    RenderScene()
                    ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40-40, 120, 39, 39)
                    DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 160+32*offset_x, 160+32*offset_y)
                    EndScreenDelay()
                  Next
                Next
              EndIf
            EndIf
            
        EndSelect
        
      EndIf
  EndSelect
  
  ;Finished!
  If miss
    ProcedureReturn #False
  Else
    ProcedureReturn #True
  EndIf
  
EndProcedure

; -------------------------------------------------------------------------------
; This does the actual attack on the specified monster
Procedure PlayerCheckRangedAttack(*Player.character_data, *monster.monster_type, attack.w, critical.w, min_damage.w, max_damage.w, Enchantments.q )
  Protected mon_no.w, xPos.w, yPos.w
  Protected invisible.b, noVision.b, soulSeeker.b, magical.b
  
  ;Make life easier
  mon_no = *monster\number
  xPos = *monster\x - *Player\character_x
  yPos = *monster\y - *Player\character_y
  
  Protected MonStatus.l = *monster\status
  
  If PlayerHasEnchantment(*Player, #SPELL_INVISIBILITY) = 1 And
     (Not MonsterHasTrait(*Monster\number, #MONSTERABILITY_CAN_SEE_INVISIBILE) )
    ;if player is invisible, it's the same as blind monster
    MonStatus = #MONSTERSTATUS_BLIND
  EndIf
  
  ;calculate in monster defense
  Select MonStatus
    Case  #MONSTERSTATUS_SCHLAEFT,#MONSTERSTATUS_BLIND,#MONSTERSTATUS_AURORA
      ;do nothing, those monsters can't dodge attacks 
    Case  #MONSTERSTATUS_SCHWARM
      ;swarmend monsters get their dodge halved
      attack - (monster(mon_no)\abwehr*5)
    Default
      attack - (monster(mon_no)\abwehr*10)
  EndSelect
  
  ; Headhunter (bonus vs humanoids)
  If MonsterHasType(mon_no, #TYPE_HUMAN) And *Player\SkillsKnown[#SKILL_KOPFGELDJAEGER]
    attack = attack + 30
    min_damage = min_damage + 3
    max_damage = max_damage + 3
  EndIf
  
  ; Ghost hunter (bonus vs ghosts)
  If MonsterHasType(mon_no, #TYPE_GHOST) And *Player\SkillsKnown[#SKILL_GEISTERJAEGER]
    attack = attack + 50
    min_damage = min_damage + 5
    max_damage = max_damage + 5
  EndIf
  
  ; Goblin Lore (bonus vs goblins)
  If MonsterHasType(mon_no, #TYPE_GOBLINOID)
    attack = attack + *Player\goblinlehre * 20
    min_damage = min_damage + *Player\goblinlehre * 2 
    max_damage = max_damage + *Player\goblinlehre * 2
  EndIf
  
  ; Spider lore bonus
  If MonsterHasType(mon_no, #TYPE_SPIDER)
    attack = attack + *Player\spinnenlehre * 20
    min_damage = min_damage + *Player\spinnenlehre * 2
    max_damage = max_damage + *Player\spinnenlehre * 2
  EndIf
  
  ; Undead lore bonus
  If MonsterHasType(mon_no, #TYPE_UNDEAD)
    attack = attack + *Player\untotenlehre * 20
    min_damage = min_damage + *Player\untotenlehre * 2
    max_damage = max_damage + *Player\untotenlehre * 2
    
    ; Paladin? (bonus vs undead)
    If *Player\SkillsKnown[#SKILL_PALADIN]
      attack = attack + 30
      min_damage = min_damage + 3
      max_damage = max_damage + 3
    EndIf
  EndIf
  
  ; Animal lore bonus
  If MonsterHasType(mon_no, #TYPE_ANIMAL)
    attack = attack + *Player\tierkunde * 20
    min_damage = min_damage + *Player\tierkunde * 2
    max_damage = max_damage + *Player\tierkunde * 2
    ; Hunter? (bonus vs animals)
    If *Player\SkillsKnown[#SKILL_HUNTER]
      attack = attack + 30
      min_damage = min_damage + 3
      max_damage = max_damage + 3
    EndIf
  EndIf
  
  ; Plant lore bonus
  If MonsterHasType(mon_no, #TYPE_PLANT)
    attack = attack + *Player\pflanzenlehre * 20
    min_damage = min_damage + *Player\pflanzenlehre * 2
    max_damage = max_damage + *Player\pflanzenlehre * 2
  EndIf
  
  ; Demon lore bonus
  If MonsterHasType(mon_no, #TYPE_DEMON)
    attack = attack + *Player\demonlore * 20
    min_damage = min_damage + *Player\demonlore * 2
    ; Demonslayer Sword bonus?
    If (Enchantments & #ENCHANT_DEMONSLAYER)
      attack = attack + 70
      min_damage = min_damage + 7
      max_damage = max_damage + 7
    EndIf
  EndIf
  
  ; Dragonlsayer sword bonus?
  If MonsterHasType(mon_no, #TYPE_DRAGON) And (Enchantments & #ENCHANT_DRAGONSLAYER)
    attack = attack + 70
    min_damage = min_damage + 7
    max_damage = max_damage + 7
  EndIf
  

  attack = Limit(attack, 1, 99)
  
  ;Magical?
  magical = #False
  If (Enchantments & #ENCHANT_MAGIC) Or (*Player\SkillsKnown[#SKILL_GEISTERJAEGER])
    magical = #True
  EndIf
  
  ;Truestrike?
  soulSeeker = #False
  If Enchantments & #ENCHANT_TRUESTRIKE
    soulSeeker = #True
  EndIf
  
  ;Monster can only be hurt by magical ammunition?
  If (MonsterHasTrait(mon_no, #MONSTERABILITY_UNVERWUNDBAR)) And (Not magical)
    LOG_DEBUG("Ranged enchantments blocked: "+Bin(Enchantments)+" mag.var.: "+Str(magical))
    message("MESSAGE_0736",#COLOR_RED)
    ProcedureReturn
  EndIf
  
  ;Are we shooting into the darkness and cannot see the target?
  noVision = #False
  If matrix(#HALF_MATRIX_SIZE+xPos,#HALF_MATRIX_SIZE+yPos) < 2
    noVision = #True
  EndIf
  
  ;Invisible Monster?
  If Not noVision
    If spell_active(#SPELL_VIEW_INVISIBLE) Or spell_active(#SPELL_GHOSTDANCE) Or *Player\SkillsKnown[#SKILL_MONSTER_SPUEREN]
      invisible = #False
    Else
      invisible = MonsterHasTrait(mon_no, #MONSTERABILITY_UNSICHTBAR)
    EndIf
  EndIf
  
  ;Blind shot skill
  If *Player\SkillsKnown[#SKILL_ACCURACY] Or soulSeeker
    noVision = #False
    invisible = #False
  EndIf
  
  Protected Chance.w = get_chance(#CHANCE_PERCENT)
  
  ;80% miss chance on monsters we cannot see (unless it is a Soul Seeking arrow or we have Blind Shot skill)
  If (noVision Or invisible) And (Chance > 50)
    If noVision
      AddMessage(*Player, GetString("MESSAGE_BLIND_ATTACK"), #COLOR_RED)  ;normal miss
    Else
      message("MESSAGE_0441", #COLOR_RED)  ;invisible miss
    EndIf
    *Player\Speed = 0
    ProcedureReturn
  EndIf
  
  ;Soul Seeker arrows always hit
  If soulSeeker
    attack = 100
  EndIf
  
  ;Check if it hits
  If Chance < attack
    ;Critical hit?
    If MonsterHasTrait(mon_no,#MONSTERABILITY_RES_CRITICAL)
      critical = #False
    Else
      
      ;Now check if it actually is a critical hit
      If get_chance(#CHANCE_CRITICAL) >= critical
        critical = #False
      EndIf
    EndIf
    
    ;Instant kill
    If critical
      DamageMonster(*Player, *monster, 0, #DAMAGE_TYPE_CRITICAL, Enchantments)
    Else  
      
      ;Deal the damage
      ;LOG_DEBUG("CheckRanged ench: "+Bin(Enchantments))
      DamageMonster(*Player, *monster, myRand(#RNG_PLAYER_DAMAGE,max_damage-min_damage) + min_damage, #DAMAGE_TYPE_NORMAL, Enchantments)
    EndIf
  Else
    ;Miss!
    AddMessage(*Player, GetString("MESSAGE_0016") + " (" + Str(Chance) + " of " +  attack + ")", #COLOR_RED)
    
  EndIf
  
EndProcedure

; -------------------------------------------------------------------------------
; This fires an arrow in the direction the player is facing and will hit the first monster it
; encounters or until it hits a wall or goes out of range.
Procedure FireRangedWeapon(*Player.character_data, attackGround.b = #False )
  Protected zenArchery.b = #False, Bow.b = #False
  Protected Enchantments.q, AmmoID.w, WeaponID.w
  Protected i.w
  Protected *Level.World = PlayerGetInLevel(*Player)
  
  Shared spell_x, spell_y
  
  ;Player wants to target a specific area
  If attackGround
    If select_field(#LOS_IMPASSABLE_TILE | #LOS_NOTUNNEL)
      If spell_x < 0
        *Player\face = 3    ;Left
      EndIf
      If spell_x > 0
        *Player\face = 1    ;Right
      EndIf
      If spell_y < 0
        *Player\face = 0    ;Up
      EndIf
      If spell_y > 0
        *Player\face = 2    ;Down
      EndIf
    Else ; selection has been canceld
      ProcedureReturn
    EndIf
  EndIf
  
  ;Check ranged weapon
  ranged_basic(*Player, @ranged_combat.ranged_combat_struct, 1)
  WeaponID = ranged_weapon(*Player, @ranged_combat.ranged_combat_struct, 1)
  
  ;Check ammunition
  If WeaponID
    ;Is it a bow?
    If *Player\Inventory[WeaponID]
      If *Player\Inventory[WeaponID]\ItemID <> #OBJECT_SCHLEUDER And item(*Player\Inventory[WeaponID]\ItemID)\type = #ITEMTYPE_BOW
        Bow = #True
      EndIf
    EndIf
    AmmoID = ranged_ammunition(*Player, @ranged_combat.ranged_combat_struct, WeaponID)
  EndIf
  
  ;Arcane Shot skill used
  If attackGround = 2 And *Player\SkillsKnown[#SKILL_ARCANE_SHOT] And *Player\Mana >= 1
    ;Summon the projectile
    *Player\Mana - 1
    AmmoID = -1
    
    ;Spell Power increases ammunition bonuses
    ranged_combat\attack = ranged_combat\attack + PlayerGetSpellPower(*Player, 0)
    ranged_combat\min_damage = ranged_combat\min_damage + PlayerGetSpellPower(*Player, 0)*2
    ranged_combat\max_damage = ranged_combat\max_damage + PlayerGetSpellPower(*Player, 0)*3
    
    ;Tell them what happened
    message("MESSAGE_0983", #COLOR_BLUE)
    ;LabyPlaySound(#SOUND_CHAOS)      
    ;Sternchen(160, 160, 3)
  ElseIf ammoID
    ;Cost one ammo!
    ;*Player\Inventory[ammoID]\status - 1
  EndIf
  
  ;Now fire if everything is in order!
  If WeaponID And AmmoID
    ; final adjustments
    ranged_final(*Player, @ranged_combat.ranged_combat_struct)
    
    ;Zen Archery skill allows to shoot twice if monster survives the first shot
    If *Player\SkillsKnown[#SKILL_ZEN_BOGEN]
      zenArchery = 2 ;max numer of shots
    Else 
      zenArchery = 1
    EndIf
    
    ;Combine enchantments from both weapon and ammunition
    Enchantments = *Player\Inventory[WeaponID]\Enchantments
    
    ;LOG_DEBUG("Ranged enchantments weapon: "+Bin(Enchantments))
    
    ;Arcane Shot works as a normal magical arrow
    If ammoID = -1
      Enchantments = Enchantments | #ENCHANT_MAGIC
    Else
      Enchantments = Enchantments | *Player\Inventory[AmmoID]\Enchantments
      ;LOG_DEBUG("Ranged enchantments Ammu: "+Bin(*Player\Inventory[AmmoID]\Enchantments))
    EndIf
    
   
    ;Armor piercing?
    If spell_active(#SPELL_BREAKER)
      Enchantments = Enchantments | #ENCHANT_PIERCING
    EndIf
    
   
    ;Direction
    Protected xdir.w = 0
    Protected ydir.w = 0
    Select *Player\face
      Case 0 ;up
        ydir = -1
      Case 1 ;right
        xdir = 1
      Case 2 ;down
        ydir = 1
      Case 3 ;left
        xdir = -1
    EndSelect
    
    ;Arrow
    If ammoID = -1
      ClipSprite(#SPRITE_TILESET_PROJEKTILE, *Player\face*32, 10*32, 32, 32)
    ElseIf Bow
      ClipSprite(#SPRITE_TILESET_PROJEKTILE, *Player\face*32, 3*32, 32, 32)
    EndIf
    
    While zenArchery
    
      ;LabyPlaySound effect
      LabyPlaySound(#SOUND_BOW)
      
      ;Start position
      Protected xPos.w = *Player\character_x + spell_x
      Protected yPos.w = *Player\character_y + spell_y
      Protected hitwall.w = 0
      Protected *Monster.monster_type
      
      If attackGround
        *Monster.monster_type = GetTileMonster(xPos, yPos, *Level)
      Else
        For i = 0 To 5
          spell_x = i*xdir
          spell_y = i*ydir
          xPos = *Player\character_x + spell_x
          yPos = *Player\character_y + spell_y
          ;Check if there is a monster there
          *Monster.monster_type = GetTileMonster(xPos, yPos, *Level)
          If *Monster
            Break
          EndIf
          If TileIsImpassable(xPos, yPos, *Level)
            hitwall = 16
            Break
          EndIf
        Next i
      EndIf
      
      ;Animate the projectile
      If ammoID = -1 ;arcane shot
        animate_projectile(15, 1, hitwall)
      ElseIf bow ;normal arrow
        animate_projectile(5, 1, hitwall)
      Else
        If (AmmoID > 0) And *Player\Inventory[AmmoID]\ItemID = #OBJECT_STAHLKUGELN
          animate_projectile(16, 1, hitwall) ;steel ball
        Else
          animate_projectile(11, 1, hitwall) ;stone default
        EndIf
      EndIf
      
      If hitwall
        LabyPlaySound(#SOUND_CRACK)
      EndIf
      
      If *Monster
        ;LOG_DEBUG("weapon+Ammu: "+Bin(Enchantments)+" zen:"+Str(zenArchery))
        PlayerCheckRangedAttack(*Player, *Monster, ranged_combat\attack, ranged_combat\critical, ranged_combat\min_damage, ranged_combat\max_damage, Enchantments )
      EndIf
      
      ;Explosive Arrows
      If Enchantments & #ENCHANT_EXPLODING
        SpawnExplosion(*Player, xPos, yPos, ranged_combat\min_damage ,#FIELD_FIRE3, 1)
      EndIf
      
      ;Ice Arrow?
      If Enchantments & #ENCHANT_ICERAY
        SpawnRay(*Player, xPos, yPos, xDir, yDir, ranged_combat\min_damage, #FIELD_SNOW)
      EndIf
      
      
      ;Did it survive? Then do Zen Archery!
      If GetTileMonster(xPos, yPos, *Level)
        zenArchery - 1
      Else
        zenArchery = 0
      EndIf
    
    Wend
    
    *Player\EndTurn = #True
    Disrupt_Invisibility(*Player)
    
    If AmmoID > 0
      *Player\Inventory[AmmoID]\amount -1
      If *Player\Inventory[AmmoID]\amount < 1
        RemoveInventoryItem(AmmoID)
        message("MESSAGE_0263",#COLOR_WHITE)
      EndIf
    EndIf
    
  Else
    ;No valid ranged attack!
    message("MESSAGE_0014",#COLOR_RED)
  EndIf
  
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 513
; FirstLine = 489
; Folding = --
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
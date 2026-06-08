; ------------------------------------------------------------------------------------------
;
; check_spells.pbi
;
; ------------------------------------------------------------------------------------------

; ------------------------------------------------------------------------------------------
Procedure IncreaseCastCount(*Player.character_data, SpellID.w, *Level.World)
  Protected Key$ = Str(SpellID) + ":" + Str(*Level\DungeonID) + ":" + Str(*Level\DungeonLevel)
  Protected i.w
  
  ;Global or individual cast limit?
  If spells(SpellID)\MaxCastPerLevel <= #GLOBAL_SPELL_LIMIT
    ForEach PlayerList()
      PlayerList()\SpellLimit(Key$) + #GLOBAL_SPELL_LIMIT
    Next
  Else
    *Player\SpellLimit(Key$) + 1
  EndIf
  
EndProcedure
; ------------------------------------------------------------------------------------------
;Returns #True if the specified player can cast the spell in concordance with spell limits
Procedure IsValidCastLimit(*Player.character_data, SpellID.w, *Level.World)
  Protected Key$
  
  ;Is there no cast limit on this spell?
  If Not spells(SpellID)\MaxCastPerLevel
    ProcedureReturn #True
  EndIf
  
  ;Spell compendium?
  If Not *Level
    ProcedureReturn #True
  EndIf
  
  ;Create map key
  Key$ = Str(SpellID) + ":" + Str(*Level\DungeonID) + ":" + Str(*Level\DungeonLevel)
  
  ;Never cast before?
  If Not FindMapElement(*Player\SpellLimit(), Key$)
    ProcedureReturn #True
;    PrintN(Key$+" not casted in this level yet")
;  Else
;    PrintN(Key$+" casted in this level :"+Str(*Player\SpellLimit()))
;    ForEach *Player\SpellLimit()
;      PrintN(MapKey(*Player\SpellLimit()) + " = " + Str(*Player\SpellLimit()) )
;    Next 
  EndIf
  
  ;Global limit?
  If spells(SpellID)\MaxCastPerLevel <= #GLOBAL_SPELL_LIMIT

    If *Player\SpellLimit() <= spells(SpellID)\MaxCastPerLevel
      ProcedureReturn #False
    EndIf
  
  ;Check individual cast limit
  ElseIf *Player\SpellLimit() >= spells(SpellID)\MaxCastPerLevel
    ProcedureReturn #False
  EndIf
  
  ;All good!
  ProcedureReturn #True
EndProcedure

; ------------------------------------------------------------------------------------------
;Cast the specified spell and handles all the appropiate effects (mana cost, turn end, metamagic, etc.)
Procedure PlayerCastSpell(*Player.character_data, SpellID.w, ItemSpell.b = #False, IgnoreCastLimit.b = #False)
  
  Shared frame, spell_x, spell_y, blocked, item_spell
  Shared xPos.w, yPos.w
  
  Protected duration.w, spell.w, i.l,j.w,x.w,y.w , x1.w, x2.w, y1.w, y2.w
  Protected special.b, gain.w, power.w, actual_power.l, attackable_field.b
  Protected *Level.World
  Protected *Monster.monster_type
  Protected *Item.item_type
  Protected *Target.character_data
  Protected SacrificeItem.w, tile.w
  Protected min_damage.w, max_damage.w, posx.w, posy.w, testfield.w
  Protected type.w, NoReagent.w
  
  ;Dont bother casting invalid spells
  If SpellID <= 0 Or SpellID >= #NR_OF_SPELLS
    LOG_WARNING("Cast Spell called with invalid SpellID: "+Str(SpellID))
    ProcedureReturn #False
  EndIf
  
  ;Make sure that summmoned monsters dont shapeshift or cast summoning spells
  If *Player\creature_typ And (spells(SpellID)\shapechanging Or spells(SpellID)\summoning)
    message("MESSAGE_1099", #COLOR_RED)
    ProcedureReturn #False
  EndIf
  
  ;Get pointer to current level
  *Level = PlayerGetInLevel(*Player)
  
  NoReagent = ItemSpell
  If ItemSpell < 0 ;make scroll triggered spells still require reagents
    NoReagent = #False
    ItemSpell = -ItemSpell
  EndIf
  
  ;Get active spell
  spell = SpellID
  item_spell = ItemSpell
  
  ;Do we have enough mana? (not needed with item spells)
  If (Not ItemSpell) And *Player\Mana < GetSpellCost(*Player, SpellID)
    message("MESSAGE_0194", #COLOR_BLUE)
    LOG_DEBUG("Mana:"+Str(*Player\Mana)+" Cost:"+Str(GetSpellCost(*Player, SpellID)))
    ProcedureReturn #False
  EndIf
  
  ;Limit on how many times we can cast this spell?
  If (Not IgnoreCastLimit) And (Not IsValidCastLimit(*Player, SpellID, *Level))
    AddMessage(*Player, ReplaceString(GetString("MESSAGE_0049"), "#", Str(iAbs(spells(SpellID)\MaxCastPerLevel))), #COLOR_RED)
    ProcedureReturn #False
  EndIf
  
  ;Need to sacrifice an item to cast this spell?
  If spells(SpellID)\NeedReagent And (Not NoReagent)
    SacrificeItem = SacrificeItem( spells(SpellID)\NeedReagent, spells(SpellID)\minValue )
    If Not SacrificeItem
      ProcedureReturn #False
    EndIf
  EndIf
  
  ;allow only one active meta-magic spell
  If spells(SpellID)\duration = #META_MAGIC
    terminate_meta_magic()
  EndIf
  
  ;0 on failure, 1 on success, 2 on special success and -1 on abort
  special = -1
  
  Select spell
      
    Case #SPELL_HEAL
      special = GetCastSuccess(SpellID)
      If special
        
        ;Spell effect
        LabyPlaySound(#SOUND_HOLY)
        For j = 1 To 5
          For i = 1 To 4
            RenderScene()
            ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40-40, 1, 39, 39)
            DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156, 156)
            EndScreenDelay()
          Next
        Next
        
        ;Now heal some
        gain.w = myRand(#RNG_PLAYER_DAMAGE,3) + special * PlayerGetSpellPower(*Player, SpellID) * 2 * PlayerGetSpellWeaving(*Player)
        HealPlayer(*Player, gain)
        
        laby_screen()
        
      EndIf
      
    Case #SPELL_HEAL_OTHERS
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_PLAYER)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
            
          ;Which player?
          *Target = #Null
          ForEach PlayerList()
              
            ;Don't heal dead players
            If PlayerList()\Status <> #PLAYERSTATUS_ALIVE
              Continue
            EndIf
              
            ;On the same level?
            If Not PlayersOnSameLevel(*Player, PlayerList())
              Continue
            EndIf
              
            If *Player\character_x + spell_x = PlayerList()\character_x And *Player\character_y + spell_y = PlayerList()\character_y
              *Target = PlayerList()  
            EndIf
              
          Next
            
          If *Target
            special = GetCastSuccess(SpellID)
            If special
              gain = myRand(#RNG_PLAYER_DAMAGE,3) + special * PlayerGetSpellPower(*Player, SpellID) * 2 * PlayerGetSpellWeaving(*Player)
              HealPlayer(*Target, gain)
              
              LabyPlaySound(#SOUND_HOLY)
              For j = 1 To 5
                For i = 1 To 4                  
                  RenderScene()
                  ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40-40, 1, 39, 39)
                  DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156+spell_x*32,156+spell_y*32)
                  EndScreenDelay()
                Next
              Next
            EndIf
          Else
            message("MESSAGE_0246",#COLOR_BLUE)
          EndIf
          laby_screen()
            
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_IDENTIFY
      special = GetCastSuccess(SpellID)
      If special
        
        ;Spell effects
        LabyPlaySound(#SOUND_CHAOS)
        Sternchen(160, 160, 4)
        
        ;Identify everything in inventory
        For i = 1 To *Player\MaxInventory
          *Item = *Player\Inventory[i]
          
          ;No item in this slot?
          If Not *Item
            Continue
          EndIf
          
          ;Already identified?
          If *Item\Identified
            Continue
          EndIf
          type = item(*Item\ItemID)\type
          ;Identify this one
          If (type = #ITEMTYPE_MUSHROOM Or type = #ITEMTYPE_POTION ) Or ( type = #ITEMTYPE_SCROLL And Not *Player\SkillsKnown[#SKILL_ILLITERATE] )
            *Item\Identified = #True
            AddMessage(*Player, GetString(spells(#SPELL_IDENTIFY)\hash + "_name" ) + ": " + GetItemName(*Item, #True), #COLOR_PURPLE)
            If type = #ITEMTYPE_SCROLL
              *Player\SpellsKnown[*Item\Status] = *Player\SpellsKnown[*Item\Status] | #L_SCROLLNAME  ;learned this scroll type
            Else
              *Player\know_item[*Item\ItemID] = #True ;item is identified,so we learn to recognise
            EndIf
          EndIf
          
        Next i
      EndIf
      
    Case #SPELL_HEAL_CREATURE
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_CREATURE)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
            
          *Target = #Null
            
          ;Which creature?
          ForEach PlayerList()
            If PlayerList()\Status <> #PLAYERSTATUS_ALIVE
              Continue
            EndIf
              
            ;Only allow creatures
            If Not PlayerList()\creature_typ
              Continue
            EndIf
              
            ;On the same level?
            If Not PlayersOnSameLevel(PlayerList(), *Player)
              Continue
            EndIf
              
            If *Player\character_x + spell_x = PlayerList()\character_x And *Player\character_y + spell_y = PlayerList()\character_y
              *Target = PlayerList()
            EndIf
              
          Next
            
          If *Target
            special = GetCastSuccess(SpellID)
            If special
              gain = myRand(#RNG_PLAYER_DAMAGE,3) + special * PlayerGetSpellPower(*Player, SpellID) * 2 * PlayerGetSpellWeaving(*Player)
              HealPlayer(*Target, gain)
              
              LabyPlaySound(#SOUND_HOLY)
              For j = 1 To 5
                For i = 1 To 4
                  RenderScene()
                  ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40-40, 1, 39, 39)
                  DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156+spell_x*32,156+spell_y*32)
                  EndScreenDelay()
                Next
              Next
            EndIf
          Else
            message("MESSAGE_0246",#COLOR_BLUE)
          EndIf
          laby_screen()
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_CURE_CREATURE_POISON
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_CREATURE)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
            
          ;Which creature?
          ForEach PlayerList()
            If PlayerList()\Status <> #PLAYERSTATUS_ALIVE
              Continue
            EndIf
              
            ;Only allow creatures
            If Not PlayerList()\creature_typ
              Continue
            EndIf
              
            ;On the same level?
            If Not PlayersOnSameLevel(PlayerList(), *Player)
              Continue
            EndIf
              
            If *Player\character_x + spell_x = PlayerList()\character_x And *Player\character_y + spell_y = PlayerList()\character_y
              *Target = PlayerList()
            EndIf
              
          Next
            
          If *Target
            special = GetCastSuccess(SpellID)
            If special
              *Target\poison = 0
              
              LabyPlaySound(#SOUND_HOLY)
              For j = 1 To 5
                For i = 1 To 4
                  RenderScene()
                  ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40-40, 1, 39, 39)
                  DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156+spell_x*32,156+spell_y*32)
                  EndScreenDelay()
                Next
              Next
            EndIf
          Else
            message("MESSAGE_0246",#COLOR_BLUE)
          EndIf
          laby_screen()
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_REMOVE_OTHERS_POISON
      
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_PLAYER)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
            
          ;Which player?
          *Target = #Null
          ForEach PlayerList()
              
            ;Don't heal dead players
            If PlayerList()\Status <> #PLAYERSTATUS_ALIVE
              Continue
            EndIf
              
            ;On the same level?
            If Not PlayersOnSameLevel(*Player, PlayerList())
              Continue
            EndIf
              
            If *Player\character_x + spell_x = PlayerList()\character_x And *Player\character_y + spell_y = PlayerList()\character_y
              *Target = PlayerList()  
            EndIf
              
          Next
            
          If *Target
              
            special = GetCastSuccess(SpellID)
            If special
              LabyPlaySound(#SOUND_HOLY)
              For j = 1 To 5
                For i = 1 To 4
                  RenderScene()
                  ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40-40, 1, 39, 39)
                  DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156+spell_x*32,156+spell_y*32)
                  EndScreenDelay()
                Next
              Next
              If PlayerHasSpellSchool(*Player, #SCHOOL_WHITE)
                *Target\poison = 0
              Else
                *Target\poison - special * PlayerGetSpellPower(*Player, SpellID)
                If *Target\poison < 0
                  *Target\poison = 0
                EndIf
              EndIf
            EndIf  
          Else
            message("MESSAGE_0246",#COLOR_BLUE)
          EndIf
          laby_screen()
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_BREAK_OTHERS_CURSES
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_PLAYER)
        blocked = 0
        los() 
        If blocked = 0
            
          ;Which player?
          *Target = #Null
          ForEach PlayerList()
              
            ;Don't heal dead players
            If PlayerList()\Status <> #PLAYERSTATUS_ALIVE
              Continue
            EndIf
              
            ;On the same level?
            If Not PlayersOnSameLevel(*Player, PlayerList())
              Continue
            EndIf
              
            If *Player\character_x + spell_x = PlayerList()\character_x And *Player\character_y + spell_y = PlayerList()\character_y
              *Target = PlayerList()  
            EndIf
              
          Next
            
          If *Target
            special = GetCastSuccess(SpellID)
            If special
              If PlayerHasSpellSchool(*Player, #SCHOOL_WHITE)
                PlayerRemoveCurse(*Target)
              Else
                PlayerReduceCurse(*Target, special * PlayerGetSpellPower(*Player, SpellID) )
              EndIf
              
              LabyPlaySound(#SOUND_HOLY)
              For j = 1 To 5
                For i = 1 To 4
                  RenderScene()
                  ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40-40, 1, 39, 39)
                  DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156+spell_x*32,156+spell_y*32)
                  EndScreenDelay()
                Next
              Next
            EndIf
          Else
            message("MESSAGE_0246",#COLOR_BLUE)
          EndIf
          laby_screen()
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_TRUE_HEALING
      special = GetCastSuccess(SpellID)
      If special
        *Player\Lifepoints = PlayerGetMaxLife(*Player)
        LabyPlaySound(#SOUND_HOLY)
        For j = 1 To 5
          For i = 1 To 4
            RenderScene()
            ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40-40, 1, 39, 39)
            DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156, 156)
            EndScreenDelay()
          Next
        Next
        laby_screen()
      EndIf
      
    Case #SPELL_EASE_PAIN
      special = GetCastSuccess(SpellID)
      If special
        gain = myRand(#RNG_PLAYER_DAMAGE,3) + special * PlayerGetSpellPower(*Player, SpellID) * 3 * PlayerGetSpellWeaving(*Player)
        *Player\Lifepoints = *Player\Lifepoints + gain
        If *Player\Lifepoints > PlayerGetMaxLife(*Player)
          *Player\Lifepoints = PlayerGetMaxLife(*Player)
        EndIf
        LabyPlaySound(#SOUND_HOLY)
        For j = 1 To 5
          For i = 1 To 4
            RenderScene()
            ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40-40, 1, 39, 39)
            DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156, 156)
            EndScreenDelay()
          Next
        Next
        laby_screen()
      EndIf
      
    Case #SPELL_CHAOS
      special = GetCastSuccess(SpellID)
      If special
        Protected Cspell.w
        
        LabyPlaySound(#SOUND_CHAOS)
        sternchen(160,160,6)
        Repeat
          Cspell = MyRand(#CHANCE_PERCENT,#NR_OF_SPELLS-1)+1
        Until spells(Cspell)\Level = 1 And Cspell <> #SPELL_CHAOS And spells(Cspell)\duration <> #ENDLESS And spells(Cspell)\school > 0 And (#EXTENDED_VERSION Or Not spells(Cspell)\ExendedOnly)
        
        ;Display which spell this is
        nachricht7( GetString(spells(Cspell)\hash + "_name" ), #COLOR_BLUE)
        
        ; no mana needed + 100% success for triggered spell
        PlayerCastSpell(*Player, Cspell, - PlayerGetSpellPower(*player, #SPELL_CHAOS))
      EndIf
      
    Case #SPELL_TRANSMIGRATION
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_CHAOS)
        sternchen(160,160,6)
        
        ;do check because of life boosting items
        *Player\Lifepoints = Min( *Player\MaxLifepoints, *Player\Lifepoints )
        
        GenerateStatchecksum(*Player, #False) ;check stats against manipulation
        ;Now swap mana and life!
        Swap *Player\Lifepoints, *Player\Mana
        Swap *Player\MaxLifepoints, *Player\MaxMana
        Swap *Player\LifeGain, *Player\ManaGain
        GenerateStatchecksum(*Player, #True) ;set new checksum after legal stat change
      EndIf
      
    Case #SPELL_RESURRECTION
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_HOLY)
        For j = 1 To 5
          For i = 1 To 4
            RenderScene()
            ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40-40, 1, 39, 39)
            DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156, 156)
            EndScreenDelay()
          Next
        Next
        
        ForEach PlayerList()
          
          ;Is it dead?
          If PlayerList()\Status <> #PLAYERSTATUS_DEAD
            Continue
          EndIf
          
          ;Don't ressurect creatures
          If PlayerList()\creature_typ
            Continue
          EndIf
          
          PlayerList()\status = #PLAYERSTATUS_ALIVE
          GenerateStatchecksum(PlayerList(), #False) ;check stats against manipulation
          PlayerList()\MaxLifepoints = PlayerList()\MaxLifepoints / 2
          PlayerList()\Lifepoints = PlayerGetMaxLife(PlayerList())
          GenerateStatchecksum(PlayerList(), #True) ;set new checksum after legal stat change
          
        Next
        
        laby_screen()
      EndIf
      
    Case #SPELL_MOONLIGHT
      special = GetCastSuccess(SpellID)
      If special
        power.w = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_LESSER_LIGHT)
        sternchen(156,156,5)
        new_active_spell(SpellID, 3, power, 0)
      EndIf
      
    Case #SPELL_CONCENTRATION
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_DING)
        sternchen(156,156,5)
        new_active_spell(#SPELL_CONCENTRATION,3+actual_power/4,power,0)
      EndIf
      
    Case #SPELL_PRECISION
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_DING)
        sternchen(156,156,5)
        new_active_spell(#SPELL_PRECISION,5+actual_power/2,power,0)
      EndIf
      
    Case #SPELL_TUNNEL
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_LAAA)
        sternchen(156,156,6)
        new_active_spell(SpellID,1,#META_MAGIC,0)
      EndIf
      
    Case #SPELL_EXTEND_2
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_LAAA)
        sternchen(156,156,6)
        new_active_spell(SpellID,1,#META_MAGIC,0)
      EndIf
      
    Case #SPELL_QUICKSPELL
      If *Player\speed > 5
        special = GetCastSuccess(SpellID)
        If special
          LabyPlaySound(#SOUND_LAAA)
          sternchen(156,156,6)
          new_active_spell(SpellID,1,#META_MAGIC,0)
        EndIf
      Else
        nachricht7( ReplaceString(GetString("MESSAGE_lacking_Steps"), "#s", "6"), #COLOR_RED)
      EndIf
      
    Case #SPELL_PENETRATION
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_LAAA)
        sternchen(156,156,6)
        new_active_spell(SpellID,1,#META_MAGIC,0)
      EndIf
      
    Case #SPELL_FORK
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_LAAA)
        sternchen(156,156,6)
        new_active_spell(SpellID,1,#META_MAGIC,0)
      EndIf
      
    Case #SPELL_BREAKER
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_LAAA)
        sternchen(156, 156, 6)
        power = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
        new_active_spell(SpellID, 1, power, 0)
      EndIf
      
    Case #SPELL_REGENERATION
      If *Player\SkillsKnown[#SKILL_VAMPIRISM]
        message("MESSAGE_0127", #COLOR_RED)
      Else
        special = GetCastSuccess(SpellID)
        If special
          power.w = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
          LabyPlaySound(#SOUND_HOLY)
          sternchen(156,156,3)
          new_active_spell(SpellID,1,power,0)
        EndIf
      EndIf
      
    Case #SPELL_WINDMASTER
      special = GetCastSuccess(SpellID)
      If special
        power.w = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_WIND)
        sternchen(156,156,4)
        new_active_spell(SpellID,1,power,0)
      EndIf
      
    Case #SPELL_ETHERALNESS
      special = GetCastSuccess(SpellID)
      If special
        ;power = special * ( 1 + PlayerGetSpellPower(*Player, SpellID) / 10 )
        LabyPlaySound(#SOUND_DARKNESS)
        
        ;Spell effect
        For i = 0 To 4
          RenderScene()
          ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40, 120, 39, 39)
          DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 160, 160)
          EndScreenDelay()
        Next
        ;new_active_spell(SpellID, 1, power)
        terminate_meta_magic()
        TerminateEnchantment(#SPELL_TIMESTOP,#PB_Any) ;that'd be OP else
        Protected *Enc.ActiveEnchantment
        *Enc = AddElement( *Player\Enchantments() )
        *Enc\SpellID = SpellID
        *Enc\Power = 1
        *Enc\Source = 0
        *Enc\Duration = 2
        *Player\EndTurn = #True
      EndIf
      
    Case #SPELL_SELF_HYPNOSIS
      special = GetCastSuccess(SpellID)
      If special
        power.w = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_HOLY)
        
        ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40-40, 120, 39, 39)
        DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 160, 160+32)
        
        new_active_spell(SpellID,1,power,0)
      EndIf
      
    Case #SPELL_LIFEBOND
      special = GetCastSuccess(SpellID)
      If special
        power.w = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_HOWL)
        sternchen(156,156,3)
        new_active_spell(SpellID,1,power,0)
      EndIf
      
    Case #SPELL_SHOCK
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_BLITZ)
        sternchen(156,156,6)
        new_active_spell(SpellID,actual_power,power,0)
      EndIf
      
    Case #SPELL_BATSHAPE, #SPELL_WOLFSHAPE, #SPELL_BIRDSHAPE, #SPELL_CATSHAPE, #SPELL_DRAGONSHAPE, #SPELL_BATSHAPE_VAMPIRE
      If SpellID = #SPELL_BATSHAPE_VAMPIRE
        special = 1
      Else
        special = GetCastSuccess(SpellID)
      EndIf
      If special
        LabyPlaySound(#SOUND_DING)
        sternchen(160,160,5)
        new_active_spell(SpellID, 1, spells(SpellID)\duration * PlayerGetSpellPower(*Player, SpellID) * special * PlayerGetSpellWeaving(*Player), 0)
        *Player\Lifepoints = limit(*Player\Lifepoints,1,PlayerGetMaxLife(*Player))
      EndIf
      
    Case #SPELL_SYPHON
      special = GetCastSuccess(SpellID)
      If special
        power.w = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_DARKNESS)
        sternchen(160,160,4)
        new_active_spell(#SPELL_SYPHON,3,power,0)
      EndIf
      
    Case #SPELL_BREAK_CURSE
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_HOLY)
        sternchen(160,160,5)
        If PlayerHasSpellSchool(*Player, #SCHOOL_WHITE)
          PlayerRemoveCurse(*Player)
        Else
          PlayerReduceCurse(*Player, special * PlayerGetSpellPower(*Player, SpellID) )
        EndIf
      EndIf
      
    Case #SPELL_BREATH_OF_WINTER
      special = GetCastSuccess(SpellID)
      If special
        power.w = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_DING)
        sternchen(160,160,5)
        new_active_spell(#SPELL_BREATH_OF_WINTER,1 + PlayerGetSpellPower(*Player, SpellID)/4, power)
      EndIf
      
    Case #SPELL_FIREAURA
      special = GetCastSuccess(SpellID)
      If special
        power.w = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_FLAME)
        sternchen(160,160,6)
        new_active_spell(#SPELL_FIREAURA, 1 + PlayerGetSpellPower(*Player, SpellID)/4, power)
      EndIf
      
    Case #SPELL_SOUL_OF_FIRE
      special = GetCastSuccess(SpellID)
      If special
        duration = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_FLAME)
        sternchen(160, 160, 5)
        new_active_spell(SpellID, 1, duration)
      EndIf
      
    Case #SPELL_SENSE_TRAPS
      special = GetCastSuccess(SpellID)
      If special
        power.w = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_DING)
        sternchen(160,160,5)
        new_active_spell(#SPELL_SENSE_TRAPS,1,power,0)
      EndIf
      
    Case #SPELL_FIRESHIELD
      special = GetCastSuccess(SpellID)
      If special
        actual_power = PlayerGetSpellPower(*Player, SpellID)
        duration.w = special * spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        actual_power = Min(20 + 5 * actual_power, 100 )
        LabyPlaySound(#SOUND_FLAME)
        sternchen(160,160,5)
        new_active_spell(SpellID,actual_power,duration,0)
      EndIf
      
    Case #SPELL_ICESHIELD
      special = GetCastSuccess(SpellID)
      If special
        actual_power = PlayerGetSpellPower(*Player, SpellID)
        duration.w = special * spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        actual_power = Min(20 + 5 * actual_power, 100 )
        LabyPlaySound(#SOUND_DING)
        sternchen(160,160,5)
        new_active_spell(SpellID,actual_power,duration,0)
      EndIf
      
    Case #SPELL_INVULNERABILITY
      special = GetCastSuccess(SpellID)
      If special
        power.w = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_DING)
        sternchen(160,160,5)
        new_active_spell(SpellID,1,power,0)
      EndIf
      
    Case #SPELL_TRUE_STRIKE
      special = GetCastSuccess(SpellID)
      If special
        power = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID)
        LabyPlaySound(#SOUND_EERIE)
        sternchen(160,160,5)
        new_active_spell(SpellID, 1, power)
      EndIf
      
    Case #SPELL_ILLUSION
      special = GetCastSuccess(SpellID)
      If special
        TerminateEnchantment(#SPELL_INVISIBILITY,#PB_Any) ;that'd be OP else
        power.w = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_CHAOS)
        sternchen(160,160,5)
        new_active_spell(SpellID,1,power,0)
      EndIf
      
    Case #SPELL_MIGHT
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_FLAME)
        sternchen(160,160,5)
        new_active_spell(SpellID,3+actual_power/4,power,0)
      EndIf
      
    Case #SPELL_LUCK_SPELL
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_SUCCESS)
        sternchen(160,160,5)
        new_active_spell(SpellID,3+actual_power/4,power,0)
      EndIf
      
    Case #SPELL_BLESSINGS_OF_THE_STARS
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        duration = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_JINGLE)
        sternchen(160,160,5)
        new_active_spell(SpellID, 1 + (actual_power/5), duration, 0)
      EndIf
      
    Case #SPELL_POWER_STRIKE
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_SUCCESS)
        sternchen(160,160,5)
        new_active_spell(SpellID,actual_power,power,0)
      EndIf
      
    Case #SPELL_VIEW_INVISIBLE
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_SUCCESS)
        sternchen(160,160,5)
        new_active_spell(SpellID,actual_power,power,0)
      EndIf
      
    Case #SPELL_INVISIBILITY
      special = GetCastSuccess(SpellID)
      If special
        TerminateEnchantment(#SPELL_ILLUSION,#PB_Any) ;that'd be OP else
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_SUCCESS)
        sternchen(160,160,5)
        new_active_spell(SpellID,1,power,0)
      EndIf
      
    Case #SPELL_ENHANCE_CREATURE_1
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_SUCCESS)
        sternchen(160,160,5)
        new_active_spell(SpellID,actual_power,power,0)
      EndIf
      
    Case #SPELL_ENHANCE_CREATURE_2
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_SUCCESS)
        sternchen(160,160,5)
        new_active_spell(SpellID,actual_power,power,0)
      EndIf
      
    Case #SPELL_ENHANCE_CREATURE_3
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_SUCCESS)
        sternchen(160,160,5)
        new_active_spell(SpellID,actual_power,power,0)
      EndIf
      
    Case #SPELL_ENHANCE_CREATURE_4
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_SUCCESS)
        sternchen(160,160,5)
        new_active_spell(SpellID,actual_power,power,0)
      EndIf
      
    Case #SPELL_POLARLIGHT
      special = GetCastSuccess(SpellID)
      If special
        power.w = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_LIGHT)
        sternchen(160,160,5)
        new_active_spell(SpellID, 5, power, 0)
      EndIf
      
    Case #SPELL_SUNLIGHT
      special = GetCastSuccess(SpellID)
      If special
        power.w = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_GREATER_LIGHT)
        sternchen(160,160,5)
        new_active_spell(SpellID, 8, power, 0)
      EndIf
      
    Case #SPELL_TRUE_LIGHT
      special = GetCastSuccess(SpellID)
      If special
        power.w = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_GREATER_LIGHT)
        sternchen(160,160,5)
        LabyPlaySound(#SOUND_DING)
        new_active_spell(SpellID, #ENDLESS, power, 0)
      EndIf
      
    Case #SPELL_WILL_OF_THE_WHIP
      special = GetCastSuccess(SpellID)
      If special
        power.w = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_LIGHT)
        sternchen(160,160,5)
        new_active_spell(SpellID, 4, power, 0)
      EndIf
      
    Case #SPELL_MIDAS_TOUCH
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_DING)
        vergolden()
      EndIf
      
    Case #SPELL_SHOW_TRAPS
      special = GetCastSuccess(SpellID)
      If special
        actual_power = 12 + special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player) * 12
        actual_power = NeighbourRoundUp(actual_power)

        LabyPlaySound(#SOUND_LAAA)
        faechergrafik(RGB(128,128,128))
        For i = 0 To actual_power
          x = *Player\character_x + neighbour(i)\x
          y = *Player\character_y + neighbour(i)\y
          If ValidLevelBounds(x, y, *Level)
            testfield = GetTileForeground(x, y, *Level)
            If fields(testfield)\IsTrap
              If GetTileStat2(x, y, *Level) < 80 And GetTileStat2(x, y, *Level) > -1
                ScoreEvent(*Player, #SCORE_TRAP_DETECT)
                GetTile(x,y, *Level)\stat2 = -1
              EndIf
            EndIf
          EndIf
        Next i
      EndIf
      
    Case #SPELL_EXORCISM
      special = GetCastSuccess(SpellID)
      
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        LabyPlaySound(#SOUND_LAAA)
        faechergrafik(RGB(230,230,230), RGB(0,0,0))
        
        actual_power = 20 + special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player) * 8
        actual_power = NeighbourRoundUp(actual_power)
        For i = 0 To actual_power
          x = *Player\character_x + neighbour(i)\x
          y = *Player\character_y + neighbour(i)\y
          If ValidLevelBounds(x, y, *Level)
            *Monster = GetTileMonster(x, y, *Level)
            If *Monster And MonsterHasType( *Monster\number, #TYPE_UNDEAD )
              LabyPlaySound(#SOUND_OW)
              KillMonster(*Monster)
            EndIf
          EndIf
        Next i

      EndIf
      
    Case #SPELL_BANISH_FIRE
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        LabyPlaySound(#SOUND_LAAA)
        faechergrafik(RGB(0,0,255))
        x1.w = *Player\character_x - actual_power * 2 * PlayerGetSpellWeaving(*Player)
        y1.w = *Player\character_y - actual_power * 2 * PlayerGetSpellWeaving(*Player)
        x2.w = *Player\character_x + actual_power * 2 * PlayerGetSpellWeaving(*Player)
        y2.w = *Player\character_y + actual_power * 2 * PlayerGetSpellWeaving(*Player)
        If x1 < 0
          x1 = 0
        EndIf
        If y1 < 0
          y1 = 0
        EndIf
        If x2 > *Level\Size
          x2 = *Level\Size
        EndIf
        If y2 > *Level\Size
          y2 = *Level\Size
        EndIf
        For i = x1 To x2
          For j = y1 To y2
            testfield.w = GetTileForeground(i, j, *Level) 
            If testfield = #FIELD_FIRE1 Or testfield = #FIELD_FIRE2 Or testfield = #FIELD_CAMPFIRE
              ClearTile(i,j, *Level)
            EndIf
          Next
        Next
      EndIf
      
    Case #SPELL_CALM
      special = GetCastSuccess(SpellID)
      If special
        actual_power = 12 + special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player) * 12
        actual_power = NeighbourRoundUp(actual_power)
        LabyPlaySound(#SOUND_JINGLE)
        faechergrafik(RGB(0,255,0), RGB(0,0,255))
        For i = 0 To actual_power
          x = *Player\character_x + neighbour(i)\x
          y = *Player\character_y + neighbour(i)\y
          If ValidLevelBounds(x, y, *Level)
            *Monster = GetTileMonster(x,y, *Level) 
            If *Monster And *Monster\status = #MONSTERSTATUS_ALERT
              If Not CheckMonsterMagicResist(*Monster)
                *Monster\status = #MONSTERSTATUS_NORMAL
              EndIf
            EndIf
          EndIf
        Next i
      EndIf
      
    Case #SPELL_CALL_OF_THE_SIREN
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player) * 8
        actual_power = NeighbourRoundUp(12+actual_power)
        LabyPlaySound(#SOUND_SCREAMING_WOMAN)
        faechergrafik(RGB(0,255,0), RGB(255,0,0))
        For i = 0 To actual_power
          x = *Player\character_x + neighbour(i)\x
          y = *Player\character_y + neighbour(i)\y
          If ValidLevelBounds(x, y, *Level)
            *Monster = GetTileMonster(x,y, *Level) 
            If *Monster And 
               (Not MonsterHasTrait(*Monster\number, #MONSTERABILITY_CHARMIMMUNE) ) And
               (Not MonsterHasTrait(*Monster\number, #MONSTERABILITY_DEAF) )
              If Not CheckMonsterMagicResist(*Monster)
                *Monster\status = #MONSTERSTATUS_FREUND
                *Monster\duration = actual_power
                ScoreEvent(*Player, #SCORE_MONSTER_CHARM)
              EndIf
            EndIf
          EndIf
        Next i
      EndIf
      
    Case #SPELL_REMOVE_TRAPS
      special = GetCastSuccess(SpellID)
      If special
        actual_power = 144 + special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player) * 48
        actual_power = NeighbourRoundUp(actual_power)
        LabyPlaySound(#SOUND_LAAA)
        faechergrafik(RGB(255,255,0))
        For i = 0 To actual_power
          x = *Player\character_x + neighbour(i)\x
          y = *Player\character_y + neighbour(i)\y
          If ValidLevelBounds(x, y, *Level)
            testfield = GetTileForeground(x, y, *Level)
            If fields(testfield)\IsTrap
              cleartile(x,y, *Level)
              ScoreEvent(*Player, #SCORE_TRAP_DISARMED)
            EndIf
          EndIf
        Next i
      EndIf
      
    Case #SPELL_REMOVE_RUNES
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        LabyPlaySound(#SOUND_LAAA)
        faechergrafik(RGB(0,0,0))
        x1.w = *Player\character_x - actual_power * 2 * PlayerGetSpellWeaving(*Player)
        y1.w = *Player\character_y - actual_power * 2 * PlayerGetSpellWeaving(*Player)
        x2.w = *Player\character_x + actual_power * 2 * PlayerGetSpellWeaving(*Player)
        y2.w = *Player\character_y + actual_power * 2 * PlayerGetSpellWeaving(*Player)
        If x1 < 0
          x1 = 0
        EndIf
        If y1 < 0
          y1 = 0
        EndIf
        If x2 > *Level\Size
          x2 = *Level\Size
        EndIf
        If y2 > *Level\Size
          y2 = *Level\Size
        EndIf
        For i = x1 To x2
          For j = y1 To y2
            tile.w = GetTileForeground(i, j, *Level)
            If tile = #FIELD_RUNE1 Or tile = #FIELD_RUNE2 Or tile = #FIELD_RUNE3
              cleartile(i,j, *Level)
            EndIf
          Next
        Next
      EndIf
      
    Case #SPELL_SHIELD
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        LabyPlaySound(#SOUND_DING)
        sternchen(160,160,2)
        duration = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        actual_power = myRand(#RNG_PLAYER_DAMAGE,3) + actual_power * 2 * PlayerGetSpellWeaving(*Player)
        
        new_active_spell(#SPELL_SHIELD,actual_power,duration,0)
      EndIf
      
    Case #SPELL_WHITE_PROTECTION
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        LabyPlaySound(#SOUND_LESSER_LIGHT)
        sternchen(160,160,4)
        duration = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        
        ;actual_power = myRand(#RNG_PLAYER_DAMAGE,3) + actual_power * 3 * PlayerGetSpellWeaving(*Player)
        
        new_active_spell(#SPELL_WHITE_PROTECTION, MyRand(#RNG_MONSTER_DAMAGE,4), duration, 0)
      EndIf
      
    Case #SPELL_VAMPIRIC_AURA
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        LabyPlaySound(#SOUND_EERIE)
        sternchen(160,160,2)
        duration = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        new_active_spell(SpellID, actual_power + PlayerGetSpellWeaving(*Player), duration, 0)
      EndIf
      
      
    Case #SPELL_TELEPORT_SHIELD
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        LabyPlaySound(#SOUND_DING)
        sternchen(160, 160, 2)
        duration = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        new_active_spell(#SPELL_TELEPORT_SHIELD, 1, duration, 0)
      EndIf
      
    Case #SPELL_REVERSE_TIME
      Protected mana.w = *Player\Mana
      special = GetCastSuccess(SpellID)
      If special
        DoPlayerTimeTravel(*Player)
      EndIf
      
      ;The player cannot regain mana through this spell!
      *Player\Mana = mana
      
      
    Case #SPELL_TIMESTOP
      special = GetCastSuccess(SpellID)
      
      If special
        stop_songs()
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        LabyPlaySound(#SOUND_TIMEGATE)
        sternchen(160, 160, 1)
        sternchen(160, 160, 2)
        sternchen(160, 160, 3)
        sternchen(160, 160, 4)
        sternchen(160, 160, 5)
        duration = actual_power/5 + PlayerGetSpellWeaving(*Player)
        ;active_spell procedure actually caps the duration the hard way
        new_active_spell(#SPELL_TIMESTOP, 1, duration, 0)
      EndIf
      
      
    Case #SPELL_ALTERNATE_TIMELINE
      special = GetCastSuccess(SpellID)
      If special
        
        ;Are we already in an alternative timeline? Dont allow this more than once!
        If *Level\AlternateTimeline
          LabyPlaySound(#SOUND_BOTCH)
          message("MESSAGE_0048", #COLOR_RED)
          special = -1
        Else
          Protected *OldTimeline.World
          Protected *AlternateTimeline.World
          Protected PreviousLevelType.w, NextLevelType.w, LevelID.w, DungeonID.w, Size.w, DungeonLevel.w, PlayersExplored.u
          
          LabyPlaySound(#SOUND_TIMEGATE)
          
          ;Fill screen with stars!
          laby_screen()
          For i = 0 To 100
            For j = 0 To 100
              ClipSprite(#SPRITE_TILESET_STARS, 4*9, 9*Random(7), 9, 9)
              DisplayTransparentSprite(#SPRITE_TILESET_STARS, Random(640), Random(480))
            Next
            EndScreenDelay()
          Next
          
          ;Fade in blue
          For i = 0 To 100
            DisplayRGBFilter(0, 0, 640, 480, 0, 0, i)
            EndScreenDelay()
          Next
          
          ;Get data from old timeline to generate the new
          *OldTimeline = PlayerGetInLevel(*Player)
          PreviousLevelType = GetTile(*OldTimeline\Entrance\x, *OldTimeline\Entrance\y, *OldTimeline)\stat1
          NextLevelType = GetTile(*OldTimeline\Exit\x, *OldTimeline\Exit\y, *OldTimeline)\stat1
          LevelID = *OldTimeline\LevelID
          DungeonID = *OldTimeline\DungeonID
          Type = *OldTimeline\LevelType
          Size = *OldTimeline\Size
          DungeonLevel = *OldTimeline\DungeonLevel
          PlayersExplored = *OldTimeline\PlayersExplored
          ;number of charges left for sanctum and nexus
          Protected Nexus.w = 0, Sanctum.w = 0
          For i = 0 To ArraySize(*OldTimeline\Tiles())
            If *OldTimeline\Tiles(i)\Foreground = #FIELD_NEXUS
              Nexus = *OldTimeline\Tiles(i)\stat1
            ElseIf *OldTimeline\Tiles(i)\Foreground = #FIELD_SANKTUM
              Sanctum = *OldTimeline\Tiles(i)\stat1
            EndIf  
          Next i
          
          ForEach *OldTimeline\RoomList()
            ;unexplored room
            If GetTileForeground(*OldTimeline\RoomList()\x, *OldTimeline\RoomList()\y, *OldTimeline) = #FIELD_QUESTIONMARK
              If MapsLoaded(*OldTimeline\RoomList()\type$)\ContainsStaffPiece ;staff piece room
                ;so make game place staff piece room here again
                Game\NextStaffPiece = DungeonLevel
                Game\StaffPieceNumber - 1
              EndIf
            EndIf
          Next
          
          ;Remove old timeline
          FreeWorld(*OldTimeline)
          DeleteMapElement(Game\DungeonList(DungeonID)\LevelList(), Str(LevelID))

          ;change the dungeon seed so level layout will be different
          Game\DungeonList(DungeonID)\DungeonSeed + 1
          ;Create the new timeline             
          *AlternateTimeline = GenerateLevel(DungeonID, LevelID, Size, DungeonLevel, Type, PreviousLevelType, #False)
          *AlternateTimeline\AlternateTimeline = #True
          *AlternateTimeline\PlayersExplored = PlayersExplored
          SetTile(*AlternateTimeline\Exit\x, *AlternateTimeline\Exit\y, *AlternateTimeline, *AlternateTimeline\FloorType, GetExitTileID(NextLevelType), NextLevelType)
          
          ;set the charges for sanctum and nexus according to the old ones
          For i = 0 To ArraySize(*AlternateTimeline\Tiles())
            If *AlternateTimeline\Tiles(i)\Foreground = #FIELD_NEXUS
              *AlternateTimeline\Tiles(i)\stat1 = Nexus
              If Nexus = 0
                *AlternateTimeline\Tiles(i)\Foreground = #FIELD_EMPTY
              EndIf
            ElseIf *AlternateTimeline\Tiles(i)\Foreground = #FIELD_SANKTUM
              *AlternateTimeline\Tiles(i)\stat1 = Sanctum
              If Sanctum = 0
                *AlternateTimeline\Tiles(i)\Foreground = #FIELD_EMPTY
              EndIf
            EndIf  
          Next i
          
          ;Move all players into the alternative timeline!
          ForEach PlayerList()
            If PlayersOnSameLevel(PlayerList(), *Player)
              PlayerList()\character_x = *AlternateTimeline\Entrance\x
              PlayerList()\character_y = *AlternateTimeline\Entrance\y
            EndIf
          Next
          
          ;Fade out blue
          For i = 254 To 0 Step -2
            laby_screen(#False, #False)
            DisplayRGBFilter(0, 0, 640, 480, 0, 0, i)
            EndScreenDelay()
          Next
        EndIf
      EndIf
      
    Case #SPELL_CHRONOSHIELD
      special = GetCastSuccess(SpellID)
      If special
        actual_power = PlayerGetSpellPower(*Player, SpellID)
        LabyPlaySound(#SOUND_WIND)
        Sternchen(160, 160, 3)
        duration.w = special * spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        power.w =  20 + actual_power + PlayerGetSpellWeaving(*Player) + special * 10
        new_active_spell(#SPELL_CHRONOSHIELD, power, duration, 0)
      EndIf
      
      
    Case #SPELL_STONESKIN
      special = GetCastSuccess(SpellID)
      If special
        actual_power = PlayerGetSpellPower(*Player, SpellID)
        duration = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        actual_power = 1 + ( special * actual_power ) / 2 + PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_EARTH)
        sternchen(160,160,4)
        new_active_spell(#SPELL_STONESKIN, actual_power, duration, 0)
      EndIf
      
    Case #SPELL_STONE_TO_FLESH
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_PLAYER)
        xPos = *Player\character_x + spell_x
        yPos = *Player\character_y + spell_y
        
        ;Find first petrified player in the selected field
        *Target = #Null
        ForEach PlayerList()
          ;Only affect petrified players
          If PlayerList()\Status <> #PLAYERSTATUS_PETRIFIED
            Continue
          EndIf
          
          ;Found our target?
          If PlayersOnSameLevel(*Player, PlayerList()) And PlayerList()\character_x = xPos And PlayerList()\character_y = yPos
            *Target = PlayerList()
            Break
          EndIf
        Next
        
        ;Did we find us a target?
        If *Target
          special = GetCastSuccess(SpellID)
          If special
            LabyPlaySound(#SOUND_EARTH)
            sternchen(160+32*spell_x,160+32*spell_y,5)
            *Target\Status = #PLAYERSTATUS_ALIVE
          EndIf
        Else
          message("MESSAGE_1049", #COLOR_RED) ;invalid target
        EndIf
      EndIf
      
      
    Case #SPELL_PROTECTION_LIGHTNING
      special = GetCastSuccess(SpellID)
      If special
        actual_power = PlayerGetSpellPower(*Player, SpellID)
        power.w = special * spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        actual_power = Min(20 + 5 * actual_power, 100 )
        LabyPlaySound(#SOUND_DING)
        sternchen(160,160,2)
        new_active_spell(SpellID,actual_power,power,0)
      EndIf
      
      
    Case #SPELL_PROTECTION_PETRIFY
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_DING)
        sternchen(160,160,2)
        new_active_spell(SpellID,actual_power,power,0)
      EndIf
      
      
    Case #SPELL_POISON_PROTECTION
      special = GetCastSuccess(SpellID)
      If special
        actual_power = PlayerGetSpellPower(*Player, SpellID)
        power.w = special * spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        actual_power = Min(20 + 5 * actual_power, 100 )
        LabyPlaySound(#SOUND_DING)
        sternchen(160,160,7)
        new_active_spell(SpellID,actual_power,power,0)
      EndIf
      
      
    Case #SPELL_REINCARNATION
      special = GetCastSuccess(SpellID)
      If special
        actual_power = PlayerGetSpellPower(*Player, SpellID)
        duration = special * spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_JINGLE)
        sternchen(160,160,7)
        new_active_spell(SpellID, 1, duration)
      EndIf
      
      
    Case #SPELL_CURE_POISON
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_HOLY)
        For j = 1 To 5
          For i = 1 To 4
            RenderScene()
            ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40-40, 1, 39, 39)
            DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156, 156)
            EndScreenDelay()
          Next
        Next
        If PlayerHasSpellSchool(*Player, #SCHOOL_WHITE)
          *Player\poison = 0
        Else
          *Player\poison - special * PlayerGetSpellPower(*Player, SpellID) * 2
          If *Player\poison < 0
            *Player\poison = 0
          EndIf
        EndIf
      EndIf
      
      
    Case #SPELL_HEAL_DISEASE
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_HOLY)
        For j = 1 To 5
          For i = 1 To 4
            RenderScene()
            ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40-40, 1, 39, 39)
            DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156, 156)
            EndScreenDelay()
          Next
        Next
        *Player\krankheit = 0
        *Player\krankheitdauer = 0
      EndIf
      
      
    Case #SPELL_EARTHEN_STRENGTH
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_DING)
        sternchen(160,160,2)
        new_active_spell(SpellID,3+actual_power/4,power,0)
      EndIf
      
      
    Case #SPELL_TERMINUS
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_DING)
        sternchen(160,160,2)
        
        ForEach *Player\Enchantments()
          If *Player\Enchantments()\Duration <> #ENDLESS
            *Player\Mana + special
            DeleteEnchantment(*Player)
          EndIf
        Next
        
        If *Player\Mana > PlayerGetMaxMana(*Player)
          *Player\Mana = PlayerGetMaxMana(*Player)
        EndIf
      EndIf
      
      
    Case #SPELL_MAGIC_FLAME
      special = GetCastSuccess(SpellID)
      If special
        power.w = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_FLAME)
        
        ;Spell effect
        For x = 0 To 8
          RenderScene()
          ClipSprite(#SPRITE_TILESET_FX, x*31, 20*32, 31, 31)
          DisplayTransparentSprite(#SPRITE_TILESET_FX, 160, 160)
          EndScreenDelay(Options\delay_animation)
        Next
        
        new_active_spell(SpellID, 4, power, 0)
      EndIf
      
      
    Case #SPELL_STARLIGHT
      special = GetCastSuccess(SpellID)
      If special
        power.w = spells(SpellID)\duration * special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_LESSER_LIGHT)
        sternchen(160,160,5)
        new_active_spell(SpellID, 4, power, 0)
      EndIf
      
      
    Case #SPELL_WARD_AGAINST_MAGIC
      special = GetCastSuccess(SpellID)
      If special
        actual_power = PlayerGetSpellPower(*Player, SpellID)
        duration.w = special * spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        actual_power = Min(20 + 5 * actual_power, 100 )
        LabyPlaySound(#SOUND_SUCCESS)
        sternchen(160,160,6)
        new_active_spell(SpellID, actual_power, duration, 0)
      EndIf
      
      
    Case #SPELL_COUNTERSPELL
      special = GetCastSuccess(SpellID)
      If special
        power = PlayerGetSpellPower(*Player, SpellID)
        duration = (power + spells(SpellID)\duration + special) * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_SUCCESS)
        sternchen(160,160,6)
        new_active_spell(SpellID, power * special, duration, 0)
      EndIf
      
      
    Case #SPELL_WARD_AGAINST_MISSILES
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_SUCCESS)
        sternchen(160,160,6)
        new_active_spell(SpellID,actual_power,power,0)
      EndIf
      
      
    Case #SPELL_WITCH_SIGHT
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_SUCCESS)
        sternchen(160,160,6)
        new_active_spell(SpellID, actual_power, power,0)
      EndIf
      
      
    Case #SPELL_EXTEND
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID) * 6 * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_SUCCESS)
        sternchen(160,160,6)
        i = 0
        ForEach *Player\Enchantments()
          If *Player\Enchantments()\Duration > 0 And *Player\Enchantments()\Source = 0
            i+1 ;count the number of extendable spells
          EndIf
        Next
        actual_power = actual_power * duration_factor() ;stable/short magic
        If spell_active(#SPELL_EXTEND_2) > 0
          actual_power = actual_power / 2 ;don't let stabilize meta magic work
        EndIf
        
        i = Max(1, i)
        power = actual_power % i ;get the extends lost to rounding form the division
        actual_power = actual_power / i ;divide the extra duration evenly on all
        
        ForEach *Player\Enchantments()
          
          ;Don't allow the extending of Time Stop
          If *Player\Enchantments()\SpellID = #SPELL_TIMESTOP
            Continue
          EndIf
          
          If *Player\Enchantments()\Duration > 0 And *Player\Enchantments()\Source = 0
            Protected new_duration.l = *Player\Enchantments()\Duration+actual_power
            If power
              new_duration = new_duration + 1
              power = power - 1
            EndIf
            If new_duration > 9999
              new_duration = 9999
            EndIf
            *Player\Enchantments()\Duration = new_duration
          EndIf
        Next
        GenerateEffectList(*Player)
      EndIf
      
      
    Case #SPELL_VANISH
      If Not HasLevelMod(*Level,#LEVELMOD_TELEPORTSPERRE)
        special = GetCastSuccess(SpellID)
        If special
          LabyPlaySound(#SOUND_WIND)
          sternchen(160,160,4)
          Repeat
            x=MyRand(#CHANCE_PERCENT,*Level\Size-3)+2
            y=MyRand(#CHANCE_PERCENT,*Level\Size-3)+2
          Until Not TileIsImpassable(x, y, *Level)
          *Player\character_x = x
          *Player\character_y = y
          *Player\OldPosition\x = x
          *Player\OldPosition\y = y
        EndIf
      Else
        message("MESSAGE_0815",#COLOR_BLUE)
      EndIf
      
      
    Case #SPELL_TRAP_ALERT
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_HARP)
        sternchen(160,160,5)
        new_active_spell(SpellID,2+actual_power/4,power,0)
      EndIf
      
      
    Case #SPELL_SENSE_EARTH
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_HARP)
        DisplayAutomap(4)
      EndIf
      
      
    Case #SPELL_STARSIGHT
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_HARP)
        For x = 0 To *Level\Size ;mark all tiles as seen
          For y = 0 To *Level\Size
            SetAutomapTileExplored(x, y, *Level, 1)
          Next y
        Next x
        DisplayAutomap(3)
      EndIf
      
    Case #SPELL_FIND_NEXUS
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_HARP)
        DisplayAutomap(5)
      EndIf
      
    Case #SPELL_FIND_SANCTUM
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_HARP)
        DisplayAutomap(6)
      EndIf
      
    Case #SPELL_MAGIC_APPLE
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_CHAOS)
        sternchen(160,160,6)
        AddBackpackItem( *Player, SpawnItem(#OBJECT_APFEL_GRUEN, 1, 0, 0, #PB_Default, spells(SpellID)\duration * PlayerGetSpellPower(*Player, SpellID) * special * duration_factor() ), #ITEM_GET_SELFMADE )
      EndIf
      
    Case #SPELL_ELDRITCH_SWORD,#SPELL_ELDRITCH_HAMMER,#SPELL_ELDRITCH_SPEAR,#SPELL_ELDRITCH_AXE,#SPELL_ELDRITCH_DAGGER,#SPELL_ELDRITCH_STAFF,#SPELL_ELDRITCH_HALBERD,#SPELL_ELDRITCH_RAPIER
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_CHAOS)
        sternchen(160,160,6)
        duration = spells(SpellID)\Duration * PlayerGetSpellPower(*Player, spell) * special * PlayerGetSpellWeaving(*Player) * duration_factor()
        Protected itemID.w
        Select spell
          Case #SPELL_ELDRITCH_SWORD: itemID = #OBJECT_ELDRITCH_SWORD
          Case #SPELL_ELDRITCH_HAMMER: itemID = #OBJECT_ELDRITCH_HAMMER
          Case #SPELL_ELDRITCH_SPEAR: itemID = #OBJECT_ELDRITCH_SPEAR
          Case #SPELL_ELDRITCH_AXE: itemID = #OBJECT_ELDRITCH_AXE
          Case #SPELL_ELDRITCH_DAGGER: itemID = #OBJECT_ELDRITCH_DAGGER
          Case #SPELL_ELDRITCH_STAFF: itemID = #OBJECT_ELDRITCH_STAFF
          Case #SPELL_ELDRITCH_HALBERD: itemID = #OBJECT_ELDRITCH_HALBERD
          Case #SPELL_ELDRITCH_RAPIER: itemID = #OBJECT_ELDRITCH_RAPIER
        EndSelect
        
        ;Spawn the weapon itself
        *Item = SpawnItem(itemID, 1, 0, 0, #PB_Default, duration, #ENCHANT_MAGIC)        
        
        power = PlayerGetSpellPower(*Player, SpellID) + (special-1)*10 ;* PlayerGetSpellWeaving(*Player)
        ;power = Limit(Round(power/5, #PB_Round_Down), 0, #NR_OF_ENCHANTS-1)   
        
        ;Add some enchants (only for true warlocks)
        If PlayerHasSpellSchool(*Player, #SCHOOL_WARLOCK)
          EnchantWeaponSpell(*Item, power)
        EndIf
        
        ;power = #False
        ;If ( ListSize(PlayerList()) = 1 ) Or ( PlayerHasMagicWeapon(*Player) = 0 )
        ;  power = #True ;auto equip the summoned weapon
        ;EndIf
        AddBackpackItem(*Player, *Item, #ITEM_GET_SELFMADE, #GETITEM_EQUIP)
      EndIf
      
    Case #SPELL_TIME_SNATCH
      special = GetCastSuccess(SpellID)
      If special
        
        LabyPlaySound(#SOUND_CHAOS)
        sternchen(160, 160, 2)
        sternchen(160, 160, 4)
        duration = spells(SpellID)\Duration * PlayerGetSpellPower(*Player, spell) * special * PlayerGetSpellWeaving(*Player) * duration_factor()
        
        ;Snatch random item from the future
        Select get_chance(#CHANCE_TREASURE)
            
            ;Laser Rifle (33%)
          Case 0 To 33
            ItemID = #OBJECT_LASER_RIFLE
            AddBackpackItem( *Player,  SpawnItem(ItemID, 1, 10, 0, #PB_Default, duration),#ITEM_GET_SILENT, #GETITEM_QUICKSLOT )
            
            ;5 Grenades (33%)
          Case 34 To 66
            ItemID = #OBJECT_GRENADE
            AddBackpackItem( *Player,  SpawnItem(ItemID, 5, 0, 0, #PB_Default, duration),#ITEM_GET_SILENT, #GETITEM_QUICKSLOT )
            
            ;Force Shield (33%)
          Case 67 To 100
            ItemID = #OBJECT_FORCE_SHIELD
            AddBackpackItem( *Player,  SpawnItem(ItemID, 1, 3, 0, #PB_Default, duration),#ITEM_GET_SILENT, #GETITEM_QUICKSLOT )
            
        EndSelect
        
        ;Tell them what they got
        AddMessage(*Player, GetString(spells(#SPELL_TIME_SNATCH)\hash + "_name" ) + ": " + GetString(item(ItemID)\hash + "_name"), #COLOR_PURPLE)
      EndIf
      
    Case #SPELL_ELDRITCH_SHIELD
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_CHAOS)
        For j = 1 To 2
          For i = 1 To 8
            RenderScene()
            ClipSprite(#SPRITE_TILESET_FX, i*31-31, 2*31, 31, 31)
            DisplayTransparentSprite(#SPRITE_TILESET_FX, 160, 160)
            EndScreenDelay()
          Next
        Next
        
        duration = spells(SpellID)\Duration * PlayerGetSpellPower(*Player, spell) * special * PlayerGetSpellWeaving(*Player) * duration_factor()
        AddBackpackItem( *Player,  SpawnItem(#OBJECT_REGENBOGENSCHILD, 1, 0, 0, #PB_Default, duration),#ITEM_GET_SELFMADE, #GETITEM_EQUIP )
      EndIf
      
      
    Case #SPELL_MAGIC_ARROWS
      If GetBackpackspace(*Player)
        special = GetCastSuccess(SpellID)
        If special
          LabyPlaySound(#SOUND_CHAOS)
          sternchen(160,160,6)
          power = PlayerGetSpellPower(*Player, spell) * special * PlayerGetSpellWeaving(*Player)
          duration = spells(SpellID)\Duration * power * duration_factor()
          AddBackpackItem( *Player,  SpawnItem(#OBJECT_KOECHER, item(#OBJECT_KOECHER)\attri1 + power, 0, -1, #PB_Default, duration),#ITEM_GET_SELFMADE, #GETITEM_EQUIP )
        EndIf
      Else
        message("MESSAGE_0428",#COLOR_WHITE)
      EndIf
      
    Case #SPELL_MAGICAL_ARMOR
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_CHAOS)
        sternchen(160,160,6)
        duration = spells(SpellID)\Duration * PlayerGetSpellPower(*Player, spell) * special * PlayerGetSpellWeaving(*Player) * duration_factor()
        AddBackpackItem( *Player,  SpawnItem(#OBJECT_ZAUBERRUESTUNG1, 1, 0, 0, #PB_Default, duration),#ITEM_GET_SELFMADE, #GETITEM_EQUIP )
      EndIf
      
      
    Case #SPELL_MAGIC_BOW
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_CHAOS)
        sternchen(160,160,6)
        duration = spells(SpellID)\Duration * PlayerGetSpellPower(*Player, spell) * special * PlayerGetSpellWeaving(*Player) * duration_factor()
        AddBackpackItem( *Player,  SpawnItem(#OBJECT_ZAUBERBOGEN, 1, 0, 0, #PB_Default, duration),#ITEM_GET_SELFMADE ,#GETITEM_EQUIP)
      EndIf
      
      
    Case #SPELL_CREATE_BROOMSTICK
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_CHAOS)
        sternchen(160,160,6)
        AddBackpackItem( *Player, SpawnItem(#OBJECT_BESEN),#ITEM_GET_SELFMADE)
      EndIf
      
      
    Case #SPELL_REFRESH
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_GULP)
        For i = 1 To 8
          RenderScene()
          ClipSprite(#SPRITE_TILESET_FX, i*31-31, 10*31+9, 31, 31)
          DisplayTransparentSprite(#SPRITE_TILESET_FX, 160, 160)
          EndScreenDelay()
        Next
        For i = 1 To 8
          RenderScene()
          ClipSprite(#SPRITE_TILESET_FX, i*31-31, 11*31+9, 31, 31)
          DisplayTransparentSprite(#SPRITE_TILESET_FX, 160, 160)
          EndScreenDelay()
        Next
        DoPlayerDrink(*Player, 60)
      EndIf
      
    Case #SPELL_SONG_OF_PROTECTION,#SPELL_LULLABY_OF_SLEEP,#SPELL_HYMN_OF_DEATH,#SPELL_SONG_OF_WEALTH
      
      If no_timestop(*Player)
        LabyPlaySound(#SOUND_SUCCESS)
        sternchen(156,156,5)
        stop_songs()
        new_active_spell(SpellID,1,#ENDLESS,-2)
        special = 1
      EndIf
      
      
    Case #SPELL_SONG_OF_TRAVELS
      
      If no_timestop(*Player)
        LabyPlaySound(#SOUND_WIND)
        sternchen(160,160,5)
        stop_songs()
        new_active_spell(SpellID, 2, #ENDLESS, -2)
        special = 1
      EndIf
      
    Case #SPELL_SONG_OF_BATTLES,#SPELL_SONG_OF_HOPE,#SPELL_SONG_OF_LONELINESS,#SPELL_SONG_OF_DEATH,#SPELL_SONG_OF_MAGIC,#SPELL_GHOSTDANCE
      
      If no_timestop(*Player)
        LabyPlaySound(#SOUND_HARP)
        sternchen(160,160,1)
        stop_songs()
        new_active_spell(SpellID,1,#ENDLESS, -2)
        special = 1
      EndIf
      
     
    Case #SPELL_SONG_OF_LIFE
      If *Player\SkillsKnown[#SKILL_VAMPIRISM]
        message("MESSAGE_0127", #COLOR_RED)
      ElseIf no_timestop(*Player)
        LabyPlaySound(#SOUND_HARP)
        sternchen(160,160,1)
        stop_songs()
        new_active_spell(SpellID,1,#ENDLESS, -2)
        special = 1
      EndIf
      
    Case #SPELL_HELPFUL_WINDS
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_WIND)
        sternchen(160,160,5)
        new_active_spell(SpellID, 2 + actual_power / 2, power)
      EndIf
      
    Case #SPELL_HASTE
      If select_field(#True, #PB_Any, #SELECT_PLAYER)

        ;Which player?
        *Target = #Null
        ForEach PlayerList()
          
          ;No dead players
          If PlayerList()\Status <> #PLAYERSTATUS_ALIVE
            Continue
          EndIf
          
          ;On the same level?
          If Not PlayersOnSameLevel(*Player, PlayerList())
            Continue
          EndIf
          
          If *Player\character_x + spell_x = PlayerList()\character_x And *Player\character_y + spell_y = PlayerList()\character_y
            *Target = PlayerList()  
          EndIf
          
        Next
        
        ;Apply spell
        If *Target
          special = GetCastSuccess(SpellID)
          If special
            actual_power = special * PlayerGetSpellPower(*Player, SpellID)
            power = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
            LabyPlaySound(#SOUND_WIND)     
            sternchen(156+spell_x*32,156+spell_y*32, 5)
            new_active_spell(SpellID, 1, power, 0, *Target)
          EndIf
        Else
          message("MESSAGE_0246",#COLOR_BLUE)
        EndIf
        laby_screen()    
        
        
      EndIf
      
    Case #SPELL_1000_BLADES
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_EVASION)
        sternchen(160,160,5)
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        new_active_spell(SpellID,actual_power,power,0)
      EndIf
      
      
    Case #SPELL_FLY
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_WIND)
        sternchen(160,160,5)
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        new_active_spell(SpellID,actual_power,power,0)
      EndIf
      
      
    Case #SPELL_WALK_ON_WATER
      special = GetCastSuccess(SpellID)
      If special
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        power.w = spells(SpellID)\duration * actual_power * PlayerGetSpellWeaving(*Player)
        LabyPlaySound(#SOUND_WIND)
        sternchen(160,160,5)
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        new_active_spell(SpellID,actual_power,power,0)
      EndIf
      
      
    Case #SPELL_DEAD_MANS_GOLD
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_BONES)
        special = GetCastSuccess(SpellID)
        If special
          LabyPlaySound(#SOUND_CHAOS)
          For j = 1 To 2
            For i = 1 To 8
              RenderScene()
              ClipSprite(#SPRITE_TILESET_FX, i*31-31, 6*31+4, 31, 31)
              DisplayTransparentSprite(#SPRITE_TILESET_FX, 160+spell_x*32, 160+spell_y*32)
              EndScreenDelay()
            Next
          Next
          
          tile = GetTile(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)\Foreground
          If tile = #FIELD_WATER_SKELETON
            SetTile(*Player\character_x + spell_x, *Player\character_y + spell_y,*Level, #FIELD_WATER_GOLD, 0)
          ElseIf fields(tile)\HasBones
            SetTile(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level, *Level\FloorType, #FIELD_GOLD)
          Else
            message("MESSAGE_1049", #COLOR_RED) ;invalid target!
          EndIf
        EndIf
      EndIf
      
      
    Case #SPELL_BANISH_ANIMALS
      banish_monster(#TYPE_ANIMAL)
      
    Case #SPELL_BANISH_UNDEAD
      banish_monster(#TYPE_UNDEAD)
      
    Case #SPELL_BANISH_GHOSTS
      banish_monster(#TYPE_GHOST)
      
    Case #SPELL_DESTROY_PLANT
      banish_monster(#TYPE_PLANT)
      
    Case #SPELL_DESTROY_GOLEM
      banish_monster(#TYPE_CONSTRUCT)
      
    Case #SPELL_BANISH_WATERMONSTER
      banish_monster(#TYPE_WATER)
      
    Case #SPELL_DIG_TREASURE
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_DIG_SITE)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          
          ; zaubern!
          special = GetCastSuccess(SpellID)
          If special
            ;Hidden treasure
            Dig_Treasure(xPos, yPos, *Level)
          EndIf ; success
        Else
          message("MESSAGE_0233",#COLOR_RED)
        EndIf
      EndIf
      
    Case #SPELL_NIGHTMARE
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_MONSTER_DIRECT)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          *Monster = GetTileMonster(xPos, yPos, *Level)
          If *Monster
            If *Monster\status = #MONSTERSTATUS_SCHLAEFT
              special = GetCastSuccess(SpellID)
              If special
                If Not CheckMonsterMagicResist(*Monster)
                  LabyPlaySound(#SOUND_SCREAMING_WOMAN)
                  sog()
                  KillMonster(*Monster)
                EndIf
              EndIf
            Else
              message("MESSAGE_1049", #COLOR_BLUE)
            EndIf
          Else
            message("MESSAGE_0600", #COLOR_RED)
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_RED)
        EndIf
      EndIf
      
    Case #SPELL_DESTROY_RUNE
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_RUNE)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          
          tile = GetTileForeground(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
          If tile = #FIELD_RUNE1 Or tile = #FIELD_RUNE2 Or tile = #FIELD_RUNE3
            ; zaubern!
            special = GetCastSuccess(SpellID)
            If special
              LabyPlaySound(#SOUND_CHAOS)
              sternchen(160+spell_x*32,160+spell_y*32,3)
              message("MESSAGE_0881",#COLOR_BLUE)
              cleartile(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
            EndIf
          Else
            message("MESSAGE_0882",#COLOR_BLUE)
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_FREEZE_WATER
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_WATER)
        tile = GetTileBackground(xPos, yPos, *Level)
        If tile = #FIELD_WATER Or tile = #FIELD_WATERMONSTER
            
          special = GetCastSuccess(SpellID)
          If special
            LabyPlaySound(#SOUND_ICE)
            sternchen(160+spell_x*32,160+spell_y*32,3)
            
            ;Determine radius
            power = (PlayerGetSpellPower(*Player, SpellID) * 4 * PlayerGetSpellWeaving(*Player)) * special
            power = NeighbourRoundUp(power)
            ;Turn the tile and all surrounding tiles to ice
            For i = 0 To power
              x = xPos + neighbour(i)\x
              y = yPos + neighbour(i)\y
              
              If GetTileBackground(x, y, *Level) = #FIELD_WATER
                SetTile(x, y,*Level,#FIELD_FROZEN_WATER)
              EndIf
            Next
          EndIf
        Else
          message("MESSAGE_0952",#COLOR_BLUE)
        EndIf
      EndIf
      
      
    Case #SPELL_LAVA_TO_ROCK
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_LAVA)
          
        If GetTileBackground(xPos, yPos, *Level) = #FIELD_LAVA
          special = GetCastSuccess(SpellID)
          If special
            LabyPlaySound(#SOUND_EARTH)
            sternchen(160+spell_x*32,160+spell_y*32,3)
            SetTile(xPos, yPos, *Level, #FIELD_CAVE2_EMPTY)
            
            ;Determine radius
            power = (PlayerGetSpellPower(*Player, SpellID)*2 + 4*PlayerGetSpellWeaving(*Player)) * special
            power = NeighbourRoundUp(power)
            ;Turn all tiles around it to Rock as well
            For i = 1 To power
              x = xPos + neighbour(i)\x
              y = yPos + neighbour(i)\y
              If GetTileBackground(x, y, *Level) = #FIELD_LAVA
                SetTile(x, y, *Level, #FIELD_CAVE2_EMPTY)
              EndIf
            Next
          EndIf        
        Else
          message("MESSAGE_1049", #COLOR_RED)
        EndIf
          
      EndIf
      
      
    Case #SPELL_WITHER
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_MONSTER_DIRECT)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          
          ; zaubern!
          special = GetCastSuccess(SpellID)
          If special
            *Monster = GetTileMonster(xPos, yPos, *Level)
            If *Monster
              If Not CheckMonsterMagicResist(*Monster)
                LabyPlaySound(#SOUND_DEATHMAGIC)
                sternchen(160+spell_x*32,160+spell_y*32,3)
                
                ;Kill monster if no hp is left
                i = *Monster\hp / 2
                If i
                  *Monster\hp = i
                Else
                  KillMonster(*Monster)
                EndIf
              EndIf
            Else
              message("MESSAGE_0600",#COLOR_BLUE)
            EndIf
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
      
    Case #SPELL_DIMENSIONAL_SWAP
      If Not HasLevelMod(*Level,#LEVELMOD_TELEPORTSPERRE)
        If select_field(#LOS_DIAGONAL, #PB_Any, #SELECT_MONSTER_DIRECT)
          ; zaubern!
          special = GetCastSuccess(SpellID)
          If special
            *Monster.monster_type = GetTileMonster(xPos, yPos, *Level)
            If *Monster And
              ( matrix(#HALF_MATRIX_SIZE+spell_x, #HALF_MATRIX_SIZE+spell_y) > 1 Or *Player\SkillsKnown[#SKILL_MONSTER_SPUEREN] )
              If Not CheckMonsterMagicResist(*Monster)
                LabyPlaySound(#SOUND_WIND)
                
                laby_screen()
                For i = 1 To 8
                  RenderScene()
                  ClipSprite(#SPRITE_TILESET_FX, i*31-31, 12*31+11, 31, 31)
                  DisplayTransparentSprite(#SPRITE_TILESET_FX, 160, 160)
                  ClipSprite(#SPRITE_TILESET_FX, i*31-31, 12*31+11, 31, 31)
                  DisplayTransparentSprite(#SPRITE_TILESET_FX, 160+spell_x*32, 160+spell_y*32)
                  EndScreenDelay()
                Next
                
                For i = 1 To 8
                  RenderScene()
                  ClipSprite(#SPRITE_TILESET_FX, i*31-31, 13*31+11, 31, 31)
                  DisplayTransparentSprite(#SPRITE_TILESET_FX, 160, 160)
                  ClipSprite(#SPRITE_TILESET_FX, i*31-31, 13*31+11, 31, 31)
                  DisplayTransparentSprite(#SPRITE_TILESET_FX, 160+spell_x*32, 160+spell_y*32)
                  EndScreenDelay()
                Next
                
                ;Move monster
                Swap GetTile( *Player\character_x, *Player\character_y, *Level)\Monster, GetTile( xPos, yPos, *Level)\Monster
                *Monster\x = *Player\character_x
                *Monster\y = *Player\character_y
                move_trigger(xPos, yPos, *Level, *Monster\x, *Monster\y)
                
                ;Move player
                *Player\character_x = xPos
                *Player\character_y = yPos
                *Player\OldPosition\x = xPos
                *Player\OldPosition\y = yPos
                
                laby_screen()
              EndIf
            Else
              message("MESSAGE_0600",#COLOR_BLUE)
            EndIf
          EndIf
        EndIf
      Else
        message("MESSAGE_0815",#COLOR_BLUE)
      EndIf
      
      
    Case #SPELL_STEAL_WATER
      spell_x = 0
      spell_y = 0
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_MONSTER_DIRECT)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          
          ; zaubern!
          special = GetCastSuccess(SpellID)
          If special
            *Monster.monster_type = GetTileMonster(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
            If *Monster
              If MonsterHasType( *Monster\number, #TYPE_PLANT )
                If Not CheckMonsterMagicResist(*Monster)
                  LabyPlaySound(#SOUND_SPLASH)
                  sternchen(160+spell_x*32,160+spell_y*32,3)
                  
                  ; Schaden
                  Protected damage.w = myRand(#RNG_PLAYER_DAMAGE,special * PlayerGetSpellPower(*Player, SpellID) + 1) + 1
                  damage = damage * PlayerGetSpellWeaving(*Player)
                  
                  Protected monsterLife.w = *Monster\hp
                  Protected survived.w = DamageMonster( *Player, *Monster, damage, #DAMAGE_TYPE_TRUE, #ENCHANT_MAGIC )
                  
                  ;Regain some thirst if we managed to hurt them
                  If Not survived Or monsterLife <> *Monster\hp
                    DoPlayerDrink(*Player, damage*2)
                  EndIf
                EndIf
              Else
                message("MESSAGE_0601",#COLOR_BLUE)
              EndIf
            Else
              message("MESSAGE_0600",#COLOR_BLUE)
            EndIf
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
      
    Case #SPELL_TOAD
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_MONSTER_DIRECT)
        blocked = 0
        los()            ; get blocked
        If blocked = 0
          
          ;Cast the spell!
          special = GetCastSuccess(SpellID)   ;Check if the spell was botched
          If special
            *Monster.monster_type = GetTileMonster(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
            If *Monster
              If Not MonsterHasType(*Monster\number, #TYPE_GHOST) And Not MonsterHasType(*Monster\number, #TYPE_CONSTRUCT) And Not MonsterHasType(*Monster\number, #TYPE_UNDEAD) And Not MonsterHasType(*Monster\number, #TYPE_PLANT)
                
                If Not CheckMonsterMagicResist(*Monster)
                  
                  ;Check if target resists the spell! (we can affect monsters with up to spell power * 10 life)
                  If PlayerGetSpellPower(*Player, spell) * 10 < *Monster\hp
                    message("MESSAGE_0312", #COLOR_BLUE)
                  Else
                    
                    ;Initial LabyPlaySound effect
                    LabyPlaySound(#SOUND_CHAOS)
                    
                    ;Animate spell effect (fade in cloud)
                    For i = 0 To 3
                      RenderScene()
                      ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40, 4*40, 40, 40)
                      DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 160+spell_x*32, 160+spell_y*32)
                      EndScreenDelay(Options\delay_animation)
                    Next
                    
                    ;Replace the monster with a toad!
                    SpawnMonster( *Player\character_x + spell_x, *Player\character_y + spell_y, *Level, GetMonsterIDByName("monsters/toad/") )
                    LabyPlaySound(#SOUND_FROGS)
                    
                    ;Animate spell effect (fade away cloud)
                    For i = 0 To 3
                      RenderScene()
                      ClipSprite(#SPRITE_TILESET_ANIMATIONEN, 120 - i*40, 4*40, 40, 40)
                      DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156+spell_x*32, 156+spell_y*32)
                      EndScreenDelay(Options\delay_animation)
                    Next
                    
                    ;Small end delay to see the result!
                    laby_screen()
                    LabyDelay(Options\delay_animation)
                  EndIf
                  
                EndIf
              Else
                message("MESSAGE_0200",#COLOR_BLUE)
              EndIf
            Else
              message("MESSAGE_0600",#COLOR_BLUE)
            EndIf
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
      
    Case #SPELL_BLOW_AWAY
      If select_field(#LOS_NORMAL, #PB_Any)
        blocked = los()
        If Not blocked
          
          ; zaubern!
          special = GetCastSuccess(SpellID)
          If special
            *Monster.monster_type = GetTileMonster(xPos, yPos, *Level)
            
            If *Monster
              If Not MonsterHasType(*Monster\number, #TYPE_PLANT) And Not MonsterHasType(*Monster\number, #TYPE_DEMON) And Not MonsterHasType(*Monster\number, #TYPE_GHOST) And Not MonsterHasTrait(*Monster\number, #MONSTERABILITY_BOSSMONSTER)
                If Not MonsterHasTrait(*monster\number, #MONSTERABILITY_WINDFEST)
                  If Not CheckMonsterMagicResist(*Monster)
                    LabyPlaySound(#SOUND_WIND)
                    sternchen(160+spell_x*32,160+spell_y*32,3)
                    power = PlayerGetSpellPower(*Player, SpellID)/4 + 4*PlayerGetSpellWeaving(*Player)
                    power = power * special
                    
                    ;select random dircetion in degree
                    Protected direction.w = MyRand(#CHANCE_PERCENT,359)
                    type = MonsterHasType(*Monster\number, #TYPE_WATER)
                    
                    x = xPos + power * Cos(Radian(direction))
                    y = yPos + power * Sin(Radian(direction))
                    
                    For i = 0 To max_neighbour_offset
                      x1 = x+neighbour(i)\x
                      y1 = y+neighbour(i)\y
                      If TileIsFreeForMonster(x1, y1, *Level, type)
                        Swap GetTile(xPos, yPos, *Level)\monster, GetTile(x1, y1, *Level)\monster
                        *Monster\x = x1
                        *Monster\y = y1
                        move_trigger(xPos, yPos, *Level, x1, y1)
                        Break
                      EndIf
                    Next i  
                  EndIf
                Else
                  message("MESSAGE_0834",#COLOR_BLUE)
                EndIf
              Else
                message("MESSAGE_0611",#COLOR_BLUE)
              EndIf
            Else
              message("MESSAGE_0600",#COLOR_BLUE)
            EndIf
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_TEMPORAL_RIFT
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_MONSTER_DIRECT)
        blocked = los()
        If Not blocked
          special = GetCastSuccess(SpellID)
          If special
            *Monster.monster_type = GetTileMonster(xPos, yPos, *Level)
            If *Monster
              If resists_banish(*Monster\number)
                nachricht7( ReplaceString(GetString("MESSAGE_banish_resisted"), "#m", GetString(monster(*Monster\number)\hash)), #COLOR_BLUE)
              Else
                If Not CheckMonsterMagicResist(*Monster)
                  LabyPlaySound(#SOUND_WIND)
                  sternchen(160+spell_x*32,160+spell_y*32,3)
                  AddElement(TemporalRift())
                  TemporalRift()\Monster = *Monster
                  GetTile(xPos, yPos, *Level)\Monster = #Null
                  TemporalRift()\minlevel = *Level\DungeonLevel+3+MyRand(#RNG_PLAYER_DAMAGE,2) ;minimum level to re-appear in
                  ;TemporalRift()\minlevel = 0 ;for testing
                  TemporalRift()\turnindex = MyRand(#CHANCE_PERCENT,99) ;randomized value to make monster re-appear unpredictively
                EndIf
              EndIf
            Else ;no monster
              message("MESSAGE_0600",#COLOR_BLUE)
            EndIf
          EndIf
        Else ;blocked
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_TALK_TO_ANIMALS
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_MONSTER_DIRECT)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          
          ; zaubern!
          special = GetCastSuccess(SpellID)
          If special
            *Monster = GetTileMonster(xPos, yPos, *Level)
            If *Monster
              If MonsterHasType(*Monster\number, #TYPE_ANIMAL)
                If Not CheckMonsterMagicResist(*Monster)
                  LabyPlaySound(#SOUND_CHAOS)
                  sternchen(160+spell_x*32,160+spell_y*32,3)
                  If *Monster\status = #MONSTERSTATUS_ALERT
                    message("MESSAGE_0599",#COLOR_BLUE)
                  Else
                    If get_chance(#CHANCE_MONSTER_RESIST)+3*special * PlayerGetSpellPower(*Player, SpellID) > (45 + *Level\DungeonLevel)
                      *Monster\status = #MONSTERSTATUS_FREUND
                      ScoreEvent(*Player, #SCORE_MONSTER_CHARM)
                      message("MESSAGE_0603",#COLOR_BLUE)
                      DisplayAutomap(7)
                    Else
                      *Monster\status = #MONSTERSTATUS_ALERT
                      message("MESSAGE_0599",#COLOR_BLUE)
                    EndIf
                  EndIf
                EndIf
              Else
                message("MESSAGE_0189",#COLOR_BLUE)
              EndIf
            Else
              message("MESSAGE_0600",#COLOR_BLUE)
            EndIf
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
      
    Case #SPELL_NEXUS
      If select_field(#LOS_NORMAL)
        special = GetCastSuccess(SpellID)
        If special
          If TileIsEmpty(xPos, yPos, *Level)
            LabyPlaySound(#SOUND_CHAOS)
            sternchen(160+spell_x*32,160+spell_y*32,3)
            SetTile(xPos, yPos, *Level, 0, #FIELD_NEXUS, 2)
          EndIf
        EndIf
      EndIf
      
   Case #SPELL_STAR_MONEY
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_DING)
        power = 1 + (PlayerGetSpellPower(*Player, SpellID) / 2 + PlayerGetSpellWeaving(*Player) )
        power = special * power
        gain = 4
        For i = 1 To power
          Protected count.w = 1
          Repeat
            j = MyRand(#CHANCE_PERCENT, power * gain)
            x = *Player\character_x + neighbour(j)\x
            y = *Player\character_y + neighbour(j)\y
            testfield = GetTileBackground(x,y, *Level)
            If Not ValidLevelBounds(x, y, *Level)
              gain = gain + 1 ;player is too close to border so increase the radius
            ElseIf TileIsEmpty(x, y, *Level)
              Break ;found free tile
            EndIf
            count = count + 1
          Until count > 1000
          If count <= 1000
            If testfield <> #FIELD_LAVA
              GetTile(x, y, *Level)\Foreground = #FIELD_GOLD
              If Random(1)
                LabyPlaySound(#SOUND_GOLD)
              Else
                LabyPlaySound(#SOUND_GOLD1)
              EndIf
              Delay(50+Random(200))
            EndIf
          Else
            Break ;no empty tiles found.. end the whole loop
          EndIf
        Next i
      EndIf
      
    Case #SPELL_RAIN
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_RAIN)
        rain()
        
        ;Remove all fire tiles!
        For x = 0 To *Level\Size
          For y = 0 To *Level\Size
            testfield = GetTileForeground(x,y, *Level) 
            If testfield = #FIELD_FIRE1 Or testfield = #FIELD_FIRE2 Or testfield = #FIELD_CAMPFIRE
              ClearTile(x, y, *Level)
            EndIf
          Next
        Next

        power = PlayerGetSpellPower(*Player, SpellID) * 5 * PlayerGetSpellWeaving(*Player)        
        For i = 1 To special * power
          count = 1
          Repeat
            x = MyRand(#CHANCE_PERCENT,*Level\Size-3)+2
            y = MyRand(#CHANCE_PERCENT,*Level\Size-3)+2
            testfield = GetTileBackground(x,y, *Level)
            If TileIsEmpty(x, y, *Level)
              Break
            EndIf
            count = count + 1
          Until count > 1000
          If count <= 1000 And ( Not fields(testfield)\water ) And testfield <> #FIELD_LAVA And testfield <> #FIELD_LAVA_FLOOR
            ;SetTile(x, y,*Level,*Level\FloorType, #FIELD_TRICKLE)
            GetTile(x, y, *Level)\Foreground = #FIELD_TRICKLE
          EndIf
        Next
        
      EndIf
      
    Case #SPELL_WORD_OF_DEATH
      banish_monster(#TYPE_HUMAN)
      
    Case #SPELL_VACUUM
      spell_x = 0
      spell_y = 0
      If select_field()   ; gibt spell_x und spell_y zurueck
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          special = GetCastSuccess(SpellID)
          If special
            *Monster = GetTileMonster(xPos, yPos, *Level)
            If *Monster
              If Not CheckMonsterMagicResist(*Monster)
                If Not MonsterHasType(*Monster\number, #TYPE_UNDEAD) And Not MonsterHasType(*Monster\number, #TYPE_DEMON) And Not MonsterHasType(*Monster\number, #TYPE_CONSTRUCT) And Not MonsterHasType(*Monster\number, #TYPE_GHOST)
                  
                  ;Kill it if not a bossmonster!
                  If MonsterHasTrait(*Monster\number, #MONSTERABILITY_BOSSMONSTER)
                    message("MESSAGE_1105", #COLOR_BLUE)
                  Else
                    LabyPlaySound(#SOUND_WIND)
                    For i = 1 To 8
                      RenderScene()
                      ClipSprite(#SPRITE_TILESET_FX, i*31-31, 0, 31, 31)
                      DisplayTransparentSprite(#SPRITE_TILESET_FX, 160+spell_x*32, 160+spell_y*32)
                      EndScreenDelay()
                    Next
                    For i = 1 To 8
                      RenderScene()
                      ClipSprite(#SPRITE_TILESET_FX, i*31-31, 31, 31, 31)
                      DisplayTransparentSprite(#SPRITE_TILESET_FX, 160+spell_x*32, 160+spell_y*32)
                      EndScreenDelay()
                    Next
                    KillMonster(*Monster)
                  EndIf
                Else
                  message("MESSAGE_0503",#COLOR_BLUE)
                EndIf
              EndIf
            EndIf
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
      
    Case #SPELL_PETRIFY
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_MONSTER_DIRECT)
        special = GetCastSuccess(SpellID)
        If special
          *Monster = GetTileMonster(xPos, yPos, *Level)
          If *Monster
            If Not CheckMonsterMagicResist(*Monster)
              If Not MonsterHasTrait(*monster\number, #MONSTERABILITY_STEINFEST)
                
                ;Kill it if not a bossmonster!
                If MonsterHasTrait(*Monster\number, #MONSTERABILITY_BOSSMONSTER)
                  message("MESSAGE_1105", #COLOR_BLUE)
                Else
                  LabyPlaySound(#SOUND_EARTH)
                  
                  ;Petrify effect
                  For i = 2 To 32 Step 2
                    ClipSprite(GetGrayscaleSprite(monster(*Monster\number)\sprite), 0, 32-i, 32, i )
                    DisplayTransparentSprite(GetGrayscaleSprite(monster(*Monster\number)\sprite), 160 + spell_x * 32, 160 + spell_y*32 + (32-i))
                    EndScreenDelay(Options\delay_animation2)
                  Next
                  
                  KillMonster(*Monster, #True)
                EndIf
              Else
                message("MESSAGE_0266", #COLOR_BLUE)
              EndIf
            EndIf
          EndIf
        EndIf
      EndIf
      
    Case #SPELL_AURORA
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_GREATER_LIGHT)
        
        ;Aurora effect
        new_active_spell(#SPELL_AURORA, 1, 1)
        laby_screen()
        For i = 0 To 50
          
          If i & 1
            DisplayRGBFilter(0, 0, 350, 350, Random(5), Random(5), Random(5))
          EndIf
          
          For j = 0 To 50
            ClipSprite(#SPRITE_TILESET_STARS, 4*9, 9*Random(7), 9, 9)
            DisplayTransparentSprite(#SPRITE_TILESET_STARS, 5*32+Random(32*11)-32*5, 5*32+Random(32*11)-32*5)
          Next
          EndScreenDelay()
        Next
        
        ;Apply blindness effect
        duration = special * spells(#SPELL_AURORA)\duration * duration_factor()
        For x = -#HALF_MATRIX_SIZE To #HALF_MATRIX_SIZE
          For y = -#HALF_MATRIX_SIZE To #HALF_MATRIX_SIZE
            *Monster = GetTileMonster(*Player\character_x+x, *Player\character_y+y, *Level)
            If *Monster And Not CheckMonsterMagicResist(*Monster) And Not MonsterHasTrait(*Monster\number, #MONSTERABILITY_BLIND_IMMUNE) And Not MonsterHasType(*Monster\number, #TYPE_PLANT)
              *Monster\status = #MONSTERSTATUS_BLIND
              *Monster\duration = duration
            EndIf
          Next y
        Next x
        
        ;Remove aurora effect from the player now
        ForEach *Player\Enchantments()
          If *Player\Enchantments()\SpellID = #SPELL_AURORA
            DeleteElement(*Player\Enchantments())
            Break
          EndIf
        Next
        GenerateEffectList(*CurrentPlayer)
        laby_screen()
        
      EndIf
      
      
    Case #SPELL_ETERNAL_WINTER
      If select_field(#LOS_NORMAL, #PB_Any)
        special = GetCastSuccess(SpellID)
        If special
          *Monster = GetTileMonster(xPos, yPos, *Level)
          If *Monster
            If Not CheckMonsterMagicResist(*Monster) And Not MonsterHasTrait(*Monster\number, #MONSTERABILITY_BOSSMONSTER)
              If get_chance(#CHANCE_MONSTER_RESIST) <= (100 - monster(*Monster\number)\coldResistance)
                LabyPlaySound(#SOUND_ICE)
                sternchen(160+spell_x*32,160+spell_y*32,7)
                KillMonster(*Monster, #True)
                
                ;Place an ice tile where the monster was
                If TileIsEmpty(xPos, yPos, *Level)
                  If TileIsWater(xPos, yPos, *Level)
                    SetTile(xPos, yPos, *Level, #FIELD_FROZEN_WATER, #FIELD_ICE)
                  Else
                    SetTile(xPos, yPos, *Level, 0, #FIELD_ICE)
                  EndIf
                EndIf
              Else
                message("MESSAGE_0267",#COLOR_BLUE)
              EndIf
            EndIf
          Else
            message("MESSAGE_1049", #COLOR_BLUE)
          EndIf
        EndIf
      EndIf
      
      
    Case #SPELL_DESTROY_TRAP
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_TRAP)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          testfield = GetTileForeground(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
          If fields(testfield)\IsTrap And GetTileStat2(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level) < 0
            special = GetCastSuccess(SpellID)
            If special
              LabyPlaySound(#SOUND_SUCCESS)
              sternchen(160+spell_x*32,160+spell_y*32,3)
              ClearTile(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
              ScoreEvent(*Player, #SCORE_TRAP_DISARMED)
              message("MESSAGE_0953", #COLOR_BLUE )
            EndIf
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
      
    Case #SPELL_NEUTRALIZE_POISON
      If select_field()
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          special = GetCastSuccess(SpellID)
          If special
            count.w = 5 + PlayerGetSpellPower(*Player, SpellID) * special * 2 * PlayerGetSpellWeaving(*Player)
            Protected limit.w = NeighbourRoundUp(12 * count)
             
            LabyPlaySound(#SOUND_SUCCESS)
            ;sternchen(160+spell_x*32,160+spell_y*32,3)
            For i = 0 To limit
              x = *Player\character_x + spell_x + neighbour(i)\x
              y = *Player\character_y + spell_y + neighbour(i)\y
              If ValidLevelBounds(x,y, *Level)
                If GetTileForeground(x,y, *Level) = #FIELD_POISONEOUS
                  tile.w = GetTileStat2(x,y, *Level)
                  SetTile(x,y,*Level,tile)
                  count - 1
                  If count = 0
                    Break
                  EndIf
                EndIf
              EndIf
            Next
          EndIf
        EndIf
      EndIf
      
      
    Case #SPELL_CHARM
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_MONSTER_DIRECT)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          *Monster = GetTileMonster(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
          If *Monster
            special = GetCastSuccess(SpellID)
            If special
              If Not CheckMonsterMagicResist(*Monster)
                If Not MonsterHasTrait(*Monster\number, #MONSTERABILITY_CHARMIMMUNE)
                  LabyPlaySound(#SOUND_CHAOS)
                  sternchen(160+spell_x*32,160+spell_y*32,3)
                  *Monster\status = #MONSTERSTATUS_FREUND
                  *Monster\duration = 0 ;permanent
                  ScoreEvent(*Player, #SCORE_MONSTER_CHARM)
                Else
                  message("MESSAGE_0200",#COLOR_BLUE)
                EndIf
              EndIf
            EndIf
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
      
    Case #SPELL_FUTURESIGHT
      If select_field(#LOS_NONE, #PB_Any, #SELECT_QUESTIONMARK)
          
        ;Spell only works on a question mark tile
        If GetTileForeground(xPos, yPos, *Level) = #FIELD_QUESTIONMARK
            
          special = GetCastSuccess(SpellID)
          If special
            LabyPlaySound(#SOUND_CHAOS)
            Sternchen(160, 160, 3)

            ;Find out which room this is!
            ForEach *Level\RoomList()
              If xPos >= *Level\RoomList()\x And xPos <= *Level\RoomList()\x + 8
                If yPos >= *Level\RoomList()\y And yPos <= *Level\RoomList()\y + 8
                  ;Found you!
                  Break
                EndIf  
              EndIf  
            Next
            
            ;Now describe it!
            DescribeRoomContent( *Level\RoomList()\Type$ )
          EndIf
        Else
          message("MESSAGE_1049", #COLOR_BLUE)
        EndIf
      EndIf
      
      
    Case #SPELL_MONSTEREYE
      special = GetCastSuccess(SpellID)
      If special
        ExamineTile(#True)
      EndIf
      
      
    Case #SPELL_PORTAL
      If select_field(#LOS_IMPASSABLE_TILE, #PB_Any, #SELECT_WALL)
        If Not HasLevelMod(*Level,#LEVELMOD_UNZERSTOERBARE_WAENDE)
          
          If GetTileStat1(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level) = 1
            message("MESSAGE_0334",#COLOR_BLUE)
          Else
            testfield = GetTileBackground(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
            If testfield = *Level\WallType Or testfield = #FIELD_SECRET_DOOR
              
              special = GetCastSuccess(SpellID)
              If special
                LabyPlaySound(#SOUND_EARTH)
                sternchen(160+spell_x*32,160+spell_y*32,4)
                SetTile(xPos, yPos, *Level, *Level\FloorType)
                los_matrix(-1,-1) ;clear los matrix
              EndIf
            Else  ; Mauer ?
              message("MESSAGE_0264",#COLOR_BLUE)
            EndIf
          EndIf
          
        Else
          message("MESSAGE_0812",#COLOR_BLUE)
        EndIf
      EndIf
      
      
    Case #SPELL_BREAK_BOWLDER
      If select_field(#LOS_IMPASSABLE_TILE, #PB_Any, #SELECT_BOULDER)
        If GetTileForeground(xPos, yPos, *Level) = #FIELD_ROCK
          
          special = GetCastSuccess(SpellID)
          If special
            sternchen(160+spell_x*32,160+spell_y*32,4)
            Destroy_Boulder(xPos, yPos, *Level)
            message("MESSAGE_0247",#COLOR_WHITE)
          EndIf
        EndIf
      EndIf
      
      
    Case #SPELL_FEATHERFALL
      special = GetCastSuccess(SpellID)
      If special
        sternchen(160,160,6)
        If GetTileForeground(*Player\character_x, *Player\character_y, *Level) = #FIELD_SHAFT
          LabyPlaySound(#SOUND_WIND)
          message("MESSAGE_0193",#COLOR_BLUE)
          PlayerEnterLevel(*Player, *Level\Exit\x, *Level\Exit\y)
        EndIf
      EndIf
      
      
    Case #SPELL_DARK_MANA
      tile = GetTileForeground(*Player\character_x, *Player\character_y, *Level)
      If fields(tile)\HasBones
        special = GetCastSuccess(SpellID)
        If special
          LabyPlaySound(#SOUND_DARKNESS)
          For j = 1 To 2
            For i = 1 To 8
              RenderScene()
              ClipSprite(#SPRITE_TILESET_FX, i*31-31, 6*31+4, 31, 31)
              DisplayTransparentSprite(#SPRITE_TILESET_FX, 160, 160)
              EndScreenDelay()
            Next
          Next
          If tile = #FIELD_WATER_SKELETON
            SetTile(*Player\character_x, *Player\character_y, *Level, #FIELD_WATER)
          Else
            Cleartile(*Player\character_x, *Player\character_y, *Level)
          EndIf
          ;spell cost will be subtracted later so add them in here
          *Player\Mana = *Player\Mana + spells(SpellID)\cost + special * (1 + PlayerGetSpellPower(*Player, SpellID) / 11)
          If *Player\Mana > PlayerGetMaxMana(*Player) + spells(SpellID)\cost
            *Player\Mana = PlayerGetMaxMana(*Player) + spells(SpellID)\cost
          EndIf
        EndIf
      Else
        message("MESSAGE_0182",#COLOR_BLUE)
      EndIf
      
    Case #SPELL_DRAIN_LIFE
      spell_x = 0
      spell_y = 0
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_MONSTER_DIRECT)   ; gibt spell_x und spell_y zurueck
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          special = GetCastSuccess(SpellID)
          If special
            damage.w = special * PlayerGetSpellPower(*Player, SpellID)
            LabyPlaySound(#SOUND_DARKNESS)
            sog()
            ; Schaden
            damage = (myRand(#RNG_PLAYER_DAMAGE,damage) + damage)  * PlayerGetSpellWeaving(*Player)
            *Monster.monster_type = GetTileMonster(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
            If *Monster
              If Not MonsterHasType(*Monster\number, #TYPE_UNDEAD) And Not MonsterHasType(*Monster\number, #TYPE_CONSTRUCT) And Not MonsterHasType(*Monster\number, #TYPE_GHOST)
                If Not CheckMonsterMagicResist(*Monster)
                  
                  ;Cannot drain more life than the target has!
                  damage = Min(damage, *Monster\hp)
                  
                  ;Damage monster
                  DamageMonster( *Player, *Monster, damage, #DAMAGE_TYPE_MAGIC, #ENCHANT_MAGIC )
                  
                  ;Heal player
                  HealPlayer(*Player, damage)
                  
                Else
                  message("MESSAGE_0735",#COLOR_BLUE)
                EndIf
              EndIf
            EndIf
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_SPARK
      special = attackspell(SpellID, *Player, 1, #SOUND_FLAME, #DAMAGE_TYPE_FIRE)
      
    Case #SPELL_DRAGONFIRE
      special = attackspell(SpellID, *Player, 3, #SOUND_FLAME2, #DAMAGE_TYPE_FIRE)
      
    Case #SPELL_POISON_BOLT
      If select_field()
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          special = GetCastSuccess(SpellID)
          If special
            duration.w = (special * PlayerGetSpellPower(*Player, SpellID) * spells(SpellID)\duration * PlayerGetSpellWeaving(*Player))+5
            LabyPlaySound(#SOUND_OW)
            animate_projectile(10)
            *Monster = GetTileMonster(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
            If *Monster
              If Not CheckMonsterMagicResist(*Monster)
                MonsterAddPoison(*monster, duration)
              EndIf
            Else
              message("MESSAGE_0600",#COLOR_BLUE)
            EndIf
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
      
    Case #SPELL_BLIND
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_MONSTER_DIRECT)
        special = GetCastSuccess(SpellID)
        If special
          duration.w = (special * PlayerGetSpellPower(*Player, SpellID) * spells(SpellID)\duration * PlayerGetSpellWeaving(*Player))
          LabyPlaySound(#SOUND_OW)
          animate_projectile(2)
          *Monster = GetTileMonster(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
          If *Monster
            If Not MonsterHasTrait(*Monster\number, #MONSTERABILITY_BLIND_IMMUNE) And Not MonsterHasType(*Monster\number, #TYPE_PLANT)
              If Not CheckMonsterMagicResist(*Monster)
                
                ;Spell effect
                LabyPlaySound(#SOUND_DARKNESS)
                For x = 0 To 8
                  RenderScene()
                  ClipSprite(#SPRITE_TILESET_FX, x*31, 19*32, 31, 31)
                  DisplayTransparentSprite(#SPRITE_TILESET_FX, 160 + spell_x * 32, 160 + spell_y * 32)
                  EndScreenDelay(Options\delay_animation*2)
                Next              
                
                ;Limit duration to 100 rounds
                If duration > 99
                  duration = 100
                EndIf
                
                ;Apply blindness
                *Monster\status = #MONSTERSTATUS_BLIND
                *Monster\duration = duration
              EndIf
            Else
              ;Target is immune to blindness!
              AddMessage(*Player, GetString("MESSAGE_TARGET_IS_IMMUNE") + " (" + GetString(spells(#SPELL_BLIND)\hash) + ")", #COLOR_RED)
            EndIf
          Else
            message("MESSAGE_0600",#COLOR_BLUE)
          EndIf
        EndIf
      EndIf
      
      
    Case #SPELL_SLEEP
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_MONSTER_DIRECT)
        special = GetCastSuccess(SpellID)
        If special
          LabyPlaySound(#SOUND_DARKNESS)
          
          *Monster = GetTileMonster(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
          If *Monster
            If Not CheckMonsterMagicResist(*Monster)
              If MonsterHasTrait(*Monster\number,#MONSTERABILITY_SLEEPIMMUNE)
                message("MESSAGE_0480",#COLOR_BLUE)
              Else
                If MonsterHasTrait(*Monster\number, #MONSTERABILITY_BOSSMONSTER)
                  message("MESSAGE_1105", #COLOR_BLUE)
                Else
                  
                  ;Spell effect
                  For y = 0 To 1
                    For x = 0 To 8
                      RenderScene()
                      ClipSprite(#SPRITE_TILESET_FX, x*31, 17*32 + y*32, 31, 31)
                      DisplayTransparentSprite(#SPRITE_TILESET_FX, 160 + spell_x * 32, 160 + spell_y * 32)
                      EndScreenDelay(Options\delay_animation)
                    Next
                  Next
                  
                  ;Now apply actual sleep effect
                  *Monster\status = #MONSTERSTATUS_SCHLAEFT
                  LabyPlaySound(#SOUND_SLEEP)
                EndIf
              EndIf
            EndIf
          Else
            message("MESSAGE_0600",#COLOR_BLUE)
          EndIf
        EndIf
      EndIf
      
    Case #SPELL_SLEEP_POWDER
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_MONSTER_DIRECT)
        *Monster = GetTileMonster(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
        If *Monster
          If MonsterHasTrait(*Monster\number,#MONSTERABILITY_SLEEPIMMUNE)
            message("MESSAGE_0480",#COLOR_BLUE)
          Else
            If MonsterHasTrait(*Monster\number, #MONSTERABILITY_BOSSMONSTER)
              message("MESSAGE_1105", #COLOR_BLUE)
            Else
              animate_projectile(134)
              ;Now apply actual sleep effect
              *Monster\status = #MONSTERSTATUS_SCHLAEFT
              RenderScene()
              LabyPlaySound(#SOUND_SLEEP)
            EndIf
          EndIf
        Else
          message("MESSAGE_0600",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_SWARM
      If select_field()
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          special = GetCastSuccess(SpellID)
          If special
            duration.w = special * PlayerGetSpellPower(*Player, SpellID) * PlayerGetSpellWeaving(*Player)
            LabyPlaySound(#SOUND_DARKNESS)
            sternchen(160 + spell_x * 32, 160 + spell_y * 32, 6)
            *Monster = GetTileMonster(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
            If *Monster
              If Not CheckMonsterMagicResist(*Monster)
                If duration > 99
                  duration = 99
                EndIf 
                
                *Monster\status = #MONSTERSTATUS_SCHWARM
                *Monster\duration = duration
              EndIf
            Else
              message("MESSAGE_0600",#COLOR_BLUE)
            EndIf
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
      
    Case #SPELL_TELEKINESIS
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_COLLECTABLE)
        special = GetCastSuccess(SpellID)
        If special
          LabyPlaySound(#SOUND_WIND)
          
          Select GetTileBackground(xPos, yPos, *Level)
            Case #FIELD_WATER_GOLD
              gold(xPos, yPos)
            Case #FIELD_WATER_CHEST, #FIELD_WATER_GREEN_CHEST
              chest(xPos, yPos)
          EndSelect
          
          Select GetTileForeground(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
            Case #FIELD_GOLD
              gold(xPos, yPos)
            Case #FIELD_CHEST, #FIELD_BLUECHEST2, #FIELD_GREENCHEST2
              chest(xPos, yPos)
          EndSelect
          
          If GetTileItem(xPos, yPos, *Level)
            objekt(xPos, yPos)
          EndIf
          
        EndIf
      EndIf
      
      
    Case #SPELL_FLAMEBURST
      If select_field(#LOS_NORMAL)
        special = GetCastSuccess(SpellID)
        If special
          LabyPlaySound(#SOUND_FLAME2)
          If spell_x > 0
            Protected x_diff.w = 1
            Protected y_diff.w = 0
          ElseIf spell_x < 0
            x_diff.w = -1
            y_diff.w = 0
          ElseIf spell_y > 0
            x_diff.w = 0
            y_diff.w = 1
          Else
            x_diff.w = 0
            y_diff.w = -1
          EndIf
          ;draw flames
          For i = 1 To 5
            If TileIsImpassable(*Player\character_x+i*x_diff, *Player\character_y+i*y_diff, *Level)
              Break
            EndIf
            DrawTile(0, #FIELD_FIRE3, #HALF_MATRIX_SIZE+i*x_diff,#HALF_MATRIX_SIZE+i*y_diff, 1, 1)
          Next
          end_screen()
          LabyDelay(Options\delay_animation)
          laby_screen()
          ; Schaden
          For i = 1 To 5
            If TileIsImpassable(*Player\character_x+i*x_diff, *Player\character_y+i*y_diff, *Level)
              Break
            EndIf
            damage = damage(spell, special)
            spell_x = i*x_diff
            spell_y = i*y_diff
            DamageTile(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level, damage, #DAMAGE_TYPE_FIRE)
          Next
        EndIf
      EndIf
      
      
    Case #SPELL_FIREBALL
      If select_field(#LOS_NORMAL)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          special = GetCastSuccess(SpellID)
          If special
            damage.w = damage(spell, special)
            LabyPlaySound(#SOUND_FLAME2)
            animate_projectile(13)
            ; Zielbereich mit Flammen fuellen
            For y=spell_y-1+#HALF_MATRIX_SIZE To spell_y+1+#HALF_MATRIX_SIZE
              For x=spell_x-1+#HALF_MATRIX_SIZE To spell_x+1+#HALF_MATRIX_SIZE
                DrawTile(#FIELD_FIRE3, 0, x, y, 1, 1)
              Next
            Next
            LabyPlaySound(#SOUND_FIREBALL)
            end_screen()
            LabyDelay(Options\delay_animation)
            laby_screen()
            For i = 1 To 9
              Select (i)
                Case 2: spell_x = spell_x - 1
                  spell_y = spell_y - 1
                Case 3: spell_x = spell_x + 1
                Case 4: spell_x = spell_x + 1
                Case 5: spell_y = spell_y + 1
                  spell_x = spell_x - 2
                Case 6: spell_x = spell_x + 2
                Case 7: spell_y = spell_y + 1
                  spell_x = spell_x - 2
                Case 8: spell_x = spell_x + 1
                Case 9: spell_x = spell_x + 1
              EndSelect
              DamageTile(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level, damage, #DAMAGE_TYPE_FIRE)
            Next
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
      
    Case #SPELL_INFERNO
      special = GetCastSuccess(SpellID)
      If special
        
        Protected Dim ActiveDirection.b(4)
        
        ;Spawn up to 4 fireballs (up to one for each direction)
        For i = 1 To 4
          If Not TileIsImpassable(*Player\character_x+neighbour(i)\x, *Player\character_y+neighbour(i)\y, *Level)
            ActiveDirection(i) = #True
          EndIf
        Next
        
        ;LabyPlaySound effect
        LabyPlaySound(#SOUND_FLAME2)
        
        ;Make each fireball move
        For i = 0 To #HALF_MATRIX_SIZE-1
          Protected Finished.b = #True
          RenderScene()
          
          ;Loop through each fireball
          For j = 1 To 4
            If ActiveDirection(j)
              Finished = #False
              
              ;Big fireball
              ClipSprite(#SPRITE_TILESET_PROJEKTILE, 3*32, 6*32, 32, 32)
              DisplayTransparentSprite(#SPRITE_TILESET_PROJEKTILE, 160 + i*32*neighbour(j)\x, 160 + i*32*neighbour(j)\y)
              
              ;Where are we now?
              xPos = *Player\character_x + i*neighbour(j)\x
              yPos = *Player\character_y + i*neighbour(j)\y
              
              ;Did we hit something?
              *Monster = GetTileMonster(xPos, yPos, *Level)
              If TileIsImpassable(xPos, yPos, *Level) Or *Monster
                ActiveDirection(j) = #False
                
                ;Explosion
                For x = -1 To 1
                  For y = -1 To 1
                    DrawTile(#FIELD_FIRE3, 0, #HALF_MATRIX_SIZE + xPos-*Player\character_x + x, #HALF_MATRIX_SIZE + yPos-*Player\character_y + y, 1, 1)
                  Next
                Next
                
                LabyPlaySound(#SOUND_FIREBALL)
                end_screen()
                
                ;Deal damage
                For x = -1 To 1
                  For y = -1 To 1
                    spell_x = i*neighbour(j)\x + x
                    spell_y = i*neighbour(j)\y + y
                    If ValidLevelBounds(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
                      DamageTile(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level, damage(spell, special), #DAMAGE_TYPE_FIRE)
                    EndIf
                  Next
                Next
                
              EndIf
            EndIf
          Next
          
          ;Done with this frame
          end_screen()
          LabyDelay(Options\delay_animation)
          
          ;Have all exploded now?
          If Finished
            Break
          EndIf
        Next
        
      EndIf
      
    Case #SPELL_METEOR
      If select_field(#LOS_NONE, #PB_Any)
        
        special = GetCastSuccess(SpellID)
        If special
          damage.w = damage(spell, special)
          power = damage / 3 ;1/3 fire damage
          damage = damage - power ;the rest as physical
          LabyPlaySound(#SOUND_CANNON2)
          ; Zielbereich mit Felsen fuellen
          For y=spell_y-1+#HALF_MATRIX_SIZE To spell_y+1+#HALF_MATRIX_SIZE
            For x=spell_x-1+#HALF_MATRIX_SIZE To spell_x+1+#HALF_MATRIX_SIZE
              DrawTile(#FIELD_ROCK, 0, x, y, 1, 1)
            Next
          Next
          end_screen()
          LabyDelay(Options\delay_animation)
          laby_screen()
          For i = 0 To 8
            x = xpos + neighbour(i)\x
            y = ypos + neighbour(i)\y
            DamageTile(x, y, *Level, damage, #DAMAGE_TYPE_NORMAL)
            If power
              DamageTile(x, y, *Level, power, #DAMAGE_TYPE_FIRE)
            EndIf
          Next
        EndIf
      EndIf
      
    Case #SPELL_CLOUD_OF_DEATH
      If select_field()
        special = GetCastSuccess(SpellID)
        If special
          special = special * PlayerGetSpellPower(*Player, SpellID)
          LabyPlaySound(#SOUND_HOWL)
          
          ; Zielbereich mit Skeletten fuellen
          For y=spell_y-1+#HALF_MATRIX_SIZE To spell_y+1+#HALF_MATRIX_SIZE
            For x=spell_x-1+#HALF_MATRIX_SIZE To spell_x+1+#HALF_MATRIX_SIZE
              DrawTile(#FIELD_SKELETON, 0, x, y, 1, 1)
            Next
          Next
          
          end_screen()
          LabyDelay(Options\delay_animation)
          laby_screen()
          
          ; Schaden
          For i = 1 To 9
            Select (i)
              Case 2: spell_x = spell_x - 1
                spell_y = spell_y - 1
              Case 3: spell_x = spell_x + 1
              Case 4: spell_x = spell_x + 1
              Case 5: spell_y = spell_y + 1
                spell_x = spell_x - 2
              Case 6: spell_x = spell_x + 2
              Case 7: spell_y = spell_y + 1
                spell_x = spell_x - 2
              Case 8: spell_x = spell_x + 1
              Case 9: spell_x = spell_x + 1
            EndSelect
            
            *Monster = GetTileMonster(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
            If *Monster
              If Not CheckMonsterMagicResist(*Monster)
                
                ;Spell effect
                ClipSprite(#SPRITE_TILESET_PROJEKTILE, 0*32, 7*32, 32, 32)
                DisplayTransparentSprite(#SPRITE_TILESET_PROJEKTILE, 160+ spell_x*32, 160 + spell_y*32)
                
                ;Kill any monster with less than the specified life
                If *Monster\hp < special * 3 * PlayerGetSpellWeaving(*Player)
                  KillMonster(*Monster)
                EndIf
                
              EndIf
            EndIf
          Next
        EndIf
      EndIf
      
    Case #SPELL_FIREBOLT
      special = attackspell(SpellID, *Player, 131, #SOUND_FLAME, #DAMAGE_TYPE_FIRE)
      
    Case #SPELL_MENTAL_BOLT
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_MONSTER_DIRECT) 
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          special = GetCastSuccess(SpellID)
          If special
            special = special * PlayerGetSpellPower(*Player, SpellID)
            damage.w = myRand(#RNG_PLAYER_DAMAGE,special*2) + special
            LabyPlaySound(#SOUND_FLAME)
            
            ;Spell animation
            For i = 1 To 8
              RenderScene()
              ClipSprite(#SPRITE_TILESET_FX, i*31-31, 0, 31, 31)
              DisplayTransparentSprite(#SPRITE_TILESET_FX, 160+spell_x*32, 160+spell_y*32)
              EndScreenDelay()
            Next
            For i = 1 To 8
              RenderScene()
              ClipSprite(#SPRITE_TILESET_FX, i*31-31, 31, 31, 31)
              DisplayTransparentSprite(#SPRITE_TILESET_FX, 160+spell_x*32, 160+spell_y*32)
              EndScreenDelay()
            Next
            
            ; Schaden
            damage = damage * PlayerGetSpellWeaving(*Player) 
            *Monster.monster_type = GetTileMonster(xPos, yPos, *Level )
            If *Monster
              If Not CheckMonsterMagicResist(*Monster)
                DamageMonster( *Player, *Monster, damage, #DAMAGE_TYPE_MAGIC, #ENCHANT_MAGIC)
              EndIf
            EndIf
          EndIf
        EndIf
      EndIf
      
    Case #SPELL_DISINTEGRATION
      If select_field(#LOS_IMPASSABLE_TILE)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          special = GetCastSuccess(SpellID)
          If special
            
            ;Spell effect and LabyPlaySound
            LabyPlaySound(#SOUND_CHAOS)
            For j = 1 To 3
              For i = 1 To 8
                RenderScene()
                ClipSprite(#SPRITE_TILESET_FX, i*31-31, 7*31+4, 31, 31)
                DisplayTransparentSprite(#SPRITE_TILESET_FX, 160+spell_x*32, 160+spell_y*32)
                EndScreenDelay()
              Next
            Next
            LabyPlaySound(#SOUND_SAND)
            
            ;Damage any monster that might be standing there
            damage = damage(spell, special)
            *Monster = GetTileMonster(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level )
            If *Monster
              If CheckMonsterMagicResist(*Monster)
                damage = -1
              Else
                DamageMonster( *Player, *Monster, damage, #DAMAGE_TYPE_LIGHTNING, #ENCHANT_MAGIC)
              EndIf
            EndIf
            
            ;if it was was not dispelled, then disintergrate the field as well
            If damage > -1 
              tile = GetTileForeground(xPos, yPos, *Level)
              TileRemoveItem(xPos, yPos, *Level) ;remove item?
              
              If Not fields(tile)\Indestructible
                If TileIsWater(xPos, yPos, *Level)
                  SetTile(xPos, yPos,*Level,#FIELD_WATER)
                Else
                  ClearTile(xPos, yPos, *Level)
                EndIf
              EndIf
              
            EndIf
            
          EndIf
        EndIf
      EndIf
      
    Case #SPELL_DISINTEGRATION_FIELD
      If select_field(#LOS_IMPASSABLE_TILE)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          special = GetCastSuccess(SpellID)
          If special
            
            ;Spell effect and LabyPlaySound
            LabyPlaySound(#SOUND_CHAOS)
            For j = 1 To 3
              For i = 1 To 8
                RenderScene()
                ClipSprite(#SPRITE_TILESET_FX, i*31-31, 7*31+4, 31, 31)
                For x = -1 To 1
                  For y = -1 To 1
                    DisplayTransparentSprite(#SPRITE_TILESET_FX, 160+spell_x*32 + 32*x, 160+spell_y*32 + 32*y)
                  Next
                Next
                EndScreenDelay()
              Next
            Next
            LabyPlaySound(#SOUND_SAND)
            
            ;Apply effect to anyone and anything in the area
            For x = -1 To 1
              For y = -1 To 1
                If Not ValidLevelBounds(xPos + x, yPos + y, *Level)
                  Continue
                EndIf
                ;Damage any monster that might be standing there
                damage = damage(SpellID, special)
                *Monster.monster_type = GetTileMonster(xPos + x, yPos + y, *Level )
                If *Monster
                  If Not CheckMonsterMagicResist(*Monster)
                    DamageMonster( *Player, *Monster, damage, #DAMAGE_TYPE_LIGHTNING, #ENCHANT_MAGIC)
                  Else
                    damage = -1
                  EndIf
                EndIf
                
                ;if it was was not dispelled, then desintegrate the field as well
                If damage > -1 
                  TileRemoveItem(xPos + x, yPos + y, *Level) ;remove item?
                  
                  If Not fields( GetTileForeground(xPos + x, yPos + y, *Level) )\Indestructible
                    If TileIsWater(xPos + x, yPos + y, *Level)
                      SetTile(xPos + x, yPos + y, *Level, #FIELD_WATER)
                    Else
                      ClearTile(xPos + x, yPos + y, *Level)
                    EndIf
                  EndIf
                  
                EndIf
                
              Next
            Next
            
          EndIf
        EndIf
      EndIf
      
    Case #SPELL_VORTEX
      If select_field()
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          special = GetCastSuccess(SpellID)
          If special
            LabyPlaySound(#SOUND_CHAOS)
            sog()
            ; Schaden
            damage.w = damage(spell, special)
            *Monster = GetTileMonster(xPos, yPos, *Level )
            If *Monster
              If Not CheckMonsterMagicResist(*Monster)
                DamageMonster( *Player, *Monster, damage, #DAMAGE_TYPE_MAGIC, #ENCHANT_MAGIC)
              EndIf
            EndIf
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_BALANCE
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_MONSTER_DIRECT)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          
          ;need monster to target
          *Monster = GetTileMonster(xPos, yPos, *Level )
          If *Monster
            special = GetCastSuccess(SpellID)
            If special
              If Not CheckMonsterMagicResist(*Monster)
                damage = PlayerGetMaxLife(*Player) - *Player\Lifepoints
                LabyPlaySound(#SOUND_EERIE)
                RenderScene()
                ClipSprite(#SPRITE_TILESET_PROJEKTILE, 0, 8*32, 32, 32)
                DisplayTransparentSprite(#SPRITE_TILESET_PROJEKTILE, 160+spell_x*32, 158+spell_y*32)
                EndScreenDelay(Options\delay_animation*2)
                DamageMonster( *Player, *Monster, 2*damage, #DAMAGE_TYPE_TRUE, #ENCHANT_MAGIC)
              EndIf
            EndIf
            
          Else
            message("MESSAGE_1049", #COLOR_BLUE) 
          EndIf
          
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_COSMIC_BLAST
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_MONSTER_DIRECT)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          
          ;need monster to target
          *Monster.monster_type = GetTileMonster(xPos, yPos, *Level )
          If *Monster
            
            special = GetCastSuccess(SpellID)
            If special
              
              If Not CheckMonsterMagicResist(*Monster)
                ;Fire
                LabyPlaySound(#SOUND_FIREBALL)
                RenderScene()
                ClipSprite(#SPRITE_TILESET_PROJEKTILE, 0, 4*32, 32, 32)
                DisplayTransparentSprite(#SPRITE_TILESET_PROJEKTILE, 160+spell_x*32, 158+spell_y*32)
                EndScreenDelay(Options\delay_animation*2)
                DamageMonster( *Player, *Monster, damage(spell, special)/2, #DAMAGE_TYPE_FIRE, #ENCHANT_MAGIC)
                
                ;Cold
                LabyPlaySound(#SOUND_ICE)
                RenderScene()
                ClipSprite(#SPRITE_TILESET_PROJEKTILE, 0, 8*32, 32, 32)
                DisplayTransparentSprite(#SPRITE_TILESET_PROJEKTILE, 160+spell_x*32, 158+spell_y*32)
                EndScreenDelay(Options\delay_animation*2)
                If GetTileMonster(xPos, yPos, *Level )  ;only if monster is still alive
                  DamageMonster( *Player, *Monster, damage(spell, special)/2, #DAMAGE_TYPE_ICE, #ENCHANT_MAGIC)
                EndIf
                
                ;Lightning
                LabyPlaySound(#SOUND_BLITZ)
                RenderScene()
                ClipSprite(#SPRITE_TILESET_PROJEKTILE, 32, 8*32, 32, 32)
                DisplayTransparentSprite(#SPRITE_TILESET_PROJEKTILE, 160+spell_x*32, 158+spell_y*32)
                EndScreenDelay(Options\delay_animation*2)
                If GetTileMonster(xPos, yPos, *Level )  ;only if monster is still alive
                  DamageMonster( *Player, *Monster, damage(spell, special)/2, #DAMAGE_TYPE_LIGHTNING, #ENCHANT_MAGIC)
                EndIf
              EndIf
            EndIf
            
          Else
            message("MESSAGE_1049", #COLOR_BLUE) 
          EndIf
          
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_LIGHTNING_BOLT
      special = attackspell(SpellID, *Player, 6, #SOUND_BLITZ, #DAMAGE_TYPE_LIGHTNING)
      
    Case #SPELL_FROSTBOLT
      special = attackspell(SpellID, *Player, 4, #SOUND_ICE, #DAMAGE_TYPE_ICE)
      
    Case #SPELL_TELEPORT
      If Not HasLevelMod(*Level,#LEVELMOD_TELEPORTSPERRE)
        If select_field(#LOS_NONE, #PB_Any, #SELECT_FREE_TILE)
          
          special = GetCastSuccess(SpellID)
          If special
            LabyPlaySound(#SOUND_EVASION)
            
            For j = 1 To 2
              For i = 1 To 8
                RenderScene()
                ClipSprite(#SPRITE_TILESET_FX, i*31-31, 12*31+11, 31, 31)
                DisplayTransparentSprite(#SPRITE_TILESET_FX, 160, 160)
                EndScreenDelay()
              Next i
            Next j
          
            For i = 0 To max_neighbour_offset
              If Not TileIsImpassable(xPos+neighbour(i)\x, yPos+neighbour(i)\y, *Level)
                *Player\character_x = xPos + neighbour(i)\x
                *Player\character_y = yPos + neighbour(i)\y
                Break
              EndIf
            Next i  
              
            For j = 1 To 2
              For i = 1 To 8
                RenderScene()
                ClipSprite(#SPRITE_TILESET_FX, i*31-31, 12*31+11, 31, 31)
                DisplayTransparentSprite(#SPRITE_TILESET_FX, 160, 160)
                EndScreenDelay()
              Next i
            Next j
              
            laby_screen()
          EndIf
        EndIf
      Else
        message("MESSAGE_0815",#COLOR_BLUE)
      EndIf
      
    Case #SPELL_CREATE_ANCHOR
      If Not HasLevelMod(*Level,#LEVELMOD_TELEPORTSPERRE)
        
        If select_field(#LOS_NORMAL, #PB_Any, #SELECT_FREE_TILE)
          
          If TileIsEmpty(xPos, yPos, *Level)
            special = GetCastSuccess(SpellID)
            If special
              
              LabyPlaySound(#SOUND_CHAOS)
              sternchen(160, 160,3)
              If CastAnchorSpell(*Player, xPos, yPos, *Level)
                sternchen(160 + spell_x*32, 160 + spell_y*32, 5)
              Else
                special = -1 ;Abort casting
              EndIf
              
            EndIf   
            
          Else
            message("MESSAGE_0632",#COLOR_BLUE)
          EndIf
        EndIf  
      Else
        message("MESSAGE_0815",#COLOR_BLUE)
      EndIf
      
    Case #SPELL_DEHYDRATION
      If select_field(#LOS_NORMAL)
        special = GetCastSuccess(SpellID)
        If special
          special = special * PlayerGetSpellPower(*Player, SpellID)
          damage.w = myRand(#RNG_PLAYER_DAMAGE,special) + special * 2
          LabyPlaySound(#SOUND_SAND)
          sternchen(160 + spell_x * 32, 160 + spell_y * 32, 6)
          ; Schaden
          damage = damage * PlayerGetSpellWeaving(*Player) 
          
          *Monster = GetTileMonster(xPos, yPos, *Level )
          If *Monster
            If Not MonsterHasTrait(*Monster\number,#MONSTERABILITY_TROCKEN)
              If Not CheckMonsterMagicResist(*Monster)
                DamageMonster( *Player, *Monster, damage, #DAMAGE_TYPE_TRUE, #ENCHANT_MAGIC)
              EndIf
            Else
              message("MESSAGE_0268",#COLOR_BLUE)
            EndIf
          EndIf
          
          ;Turn water tile into land tile!
          Select GetTileBackground(xPos, yPos, *Level)
            Case #FIELD_WATER, #FIELD_WATERMONSTER, #FIELD_PARTIALLY_WATER
              ClearTile(xPos, yPos, *Level)  
              
            Case #FIELD_WATER_SKELETON
              SetTile(xPos, yPos, *Level, *Level\FloorType, #FIELD_SKELETON, GetTileStat1(xPos, yPos, *Level) )
              
            Case #FIELD_WATER_CHEST
              SetTile(xPos, yPos, *Level, *Level\FloorType, #FIELD_CHEST, GetTileStat1(xPos, yPos, *Level))
              
            Case #FIELD_WATER_GREEN_CHEST
              SetTile(xPos, yPos, *Level, *Level\FloorType, #FIELD_GREENCHEST1, GetTileStat1(xPos, yPos, *Level))
              
            Case #FIELD_WATER_GOLD
              SetTile(xPos, yPos, *Level, *Level\FloorType, #FIELD_GOLD)
          EndSelect
          
          ;Dry away water trickles
          If GetTileForeground(xPos, yPos, *Level) = #FIELD_TRICKLE
            ClearTile(xPos, yPos, *Level)
          EndIf
          
        EndIf
      EndIf
      
    Case #SPELL_ARCANE_BOLT
      special = attackspell(SpellID, *Player, 2, #SOUND_FLAME, #DAMAGE_TYPE_MAGIC)
      
    Case #SPELL_OPEN
      If select_field(#LOS_IMPASSABLE_TILE, #PB_Any, #SELECT_LOCK)
        testfield = GetTileForeground(xPos, yPos, *Level)
          
        ;Valid tile?
        If testfield = #FIELD_DOOR2 Or testfield = #FIELD_BLUECHEST1 Or testfield = #FIELD_PORTCULIS2
          special = GetCastSuccess(SpellID)
          If special
            
            ;Spell effect
            For j = 1 To 2
              For i = 1 To 8
                RenderScene()
                ClipSprite(#SPRITE_TILESET_FX, i*31-31, 4*31+4, 31, 31)
                DisplayTransparentSprite(#SPRITE_TILESET_FX, 160+spell_x*32, 160+spell_y*32)
                EndScreenDelay()
              Next
            Next
            
            ;Open it!
            Select testfield
                
                ;Door?
              Case #FIELD_DOOR2
                ; reinforced?
                If GetTileStat1(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level) = 1 
                  message("MESSAGE_0524",#COLOR_BLUE)
                Else
                  LabyPlaySound(#SOUND_KEY)
                  GetTile(xPos, yPos, *Level)\Stat1 = 2   ;Unlocked
                  ScoreEvent(*Player, #SCORE_UNLOCK_DOOR)
                EndIf
                
                ;Chest?
              Case #FIELD_BLUECHEST1
                LabyPlaySound(#SOUND_KEY)
                GetTile(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)\Foreground = #FIELD_BLUECHEST2
                ScoreEvent(*Player, #SCORE_UNLOCK_CHEST)
                ;Gate?
              Case #FIELD_PORTCULIS2
                LabyPlaySound(#SOUND_CHAIN)
                GetTile(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)\Foreground = #FIELD_PORTCULIS1
                
            EndSelect
          EndIf            
        Else
          special = -1
          message("MESSAGE_1049", #COLOR_BLUE)
        EndIf
          
      EndIf
      
    Case #SPELL_FEAR
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_MONSTER_DIRECT)
        special = GetCastSuccess(SpellID)
        If special
          *Monster = GetTileMonster(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level )
          If *Monster
            If Not CheckMonsterMagicResist(*Monster)
              ;Is it immune to fear?
              If Not MonsterHasTrait(*Monster\number, #MONSTERABILITY_FEARIMMUNE)
                ;Fancy spell effects
                LabyPlaySound(#SOUND_DARKNESS)
                sternchen(156+spell_x*32,156+spell_y*32,7)
                
                ;Make monster afraid!
                *Monster\Fear = 2 + PlayerGetSpellPower(*Player, spell) * special * PlayerGetSpellWeaving(*Player)
              Else
                ;Fear Immune
                message("MESSAGE_0269",#COLOR_BLUE)
              EndIf
            EndIf
          EndIf
        EndIf
      EndIf
      
    Case #SPELL_SUMMON_HOMUNKULUS
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_FREE_TILE)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0 And TileIsFreeForMonster(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level, #False )
          special = GetCastSuccess(SpellID)
          If special
            LabyPlaySound(#SOUND_CHAOS)
            sternchen(156+spell_x*32,156+spell_y*32,7)
            SummonCreature(*Player, #CREATURE_HOMUNKULUS, special * PlayerGetSpellPower(*Player, spell) )
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_SUMMON_BIRD
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_FREE_TILE)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0 And TileIsFreeForMonster(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level, #False )
          special = GetCastSuccess(SpellID)
          If special
            LabyPlaySound(#SOUND_CHAOS)
            sternchen(156+spell_x*32,156+spell_y*32,7)
            SummonCreature(*Player, #CREATURE_BIRD, special * PlayerGetSpellPower(*Player, spell))
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_SUMMON_SKELETT
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_BONES)
        tile = GetTileForeground(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
        If fields(tile)\HasBones
          special = GetCastSuccess(SpellID)
          If special   
            LabyPlaySound(#SOUND_CHAOS)
            sternchen(156+spell_x*32,156+spell_y*32,7)
            xmod = spell_x
            ymod = spell_y
            DoRiseAnimation((creature(#CREATURE_SKELETON)\graphic)*8+5,#SPRITE_TILESET_MONSTERANIM)
            cleartile(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
            SummonCreature(*Player, #CREATURE_SKELETON, special * PlayerGetSpellPower(*Player, spell))
          EndIf
        Else
          message("MESSAGE_0182",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_SUMMON_TODESRITTER
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_BONES)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          tile = GetTileForeground(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
          If fields(tile)\HasBones
            special = GetCastSuccess(SpellID)
            If special   
              LabyPlaySound(#SOUND_CHAOS)
              sternchen(156+spell_x*32,156+spell_y*32,7)
              xmod = spell_x
              ymod = spell_y
              DoRiseAnimation((creature(#CREATURE_DEATH_KNIGHT)\graphic)*8+5,#SPRITE_TILESET_MONSTERANIM)
              cleartile(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
              SummonCreature(*Player, #CREATURE_DEATH_KNIGHT, special * PlayerGetSpellPower(*Player, spell))
            EndIf
          Else
            message("MESSAGE_0182",#COLOR_BLUE)
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_SUMMON_STARFAERIE
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_NEXUS)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          If GetTileForeground(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level) = #FIELD_NEXUS
            special = GetCastSuccess(SpellID)
            If special   
              LabyPlaySound(#SOUND_CHAOS)
              sternchen(156+spell_x*32,156+spell_y*32,7)
              xmod = spell_x
              ymod = spell_y
              DoRiseAnimation((creature(#CREATURE_STARFEARIE)\graphic)*8+5,#SPRITE_TILESET_MONSTERANIM)
              SummonCreature(*Player, #CREATURE_STARFEARIE, special * PlayerGetSpellPower(*Player, spell))
            EndIf
          Else
            message("MESSAGE_0183",#COLOR_BLUE)
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_SUMMON_TIGER
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_NEXUS)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          If GetTileForeground(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level) = #FIELD_NEXUS
            special = GetCastSuccess(SpellID)
            If special
              LabyPlaySound(#SOUND_CHAOS)
              sternchen(156+spell_x*32,156+spell_y*32,7)
              xmod = spell_x
              ymod = spell_y
              DoRiseAnimation((creature(#CREATURE_TIGRE)\graphic)*8+5,#SPRITE_TILESET_MONSTERANIM)
              SummonCreature(*Player, #CREATURE_TIGRE, special * PlayerGetSpellPower(*Player, spell))
            EndIf
          Else
            message("MESSAGE_0183",#COLOR_BLUE)
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_SUMMON_MUMMY
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_BONES)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          tile = GetTileForeground(xPos, yPos, *Level)
          If fields(tile)\HasBones
            special = GetCastSuccess(SpellID)
            If special  
              LabyPlaySound(#SOUND_CHAOS)
              sternchen(156+spell_x*32,156+spell_y*32,7)
              xmod = spell_x
              ymod = spell_y
              DoRiseAnimation((creature(#CREATURE_MUMMY)\graphic)*8+5,#SPRITE_TILESET_MONSTERANIM)
              cleartile(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
              SummonCreature(*Player, #CREATURE_MUMMY, special * PlayerGetSpellPower(*Player, spell))
            EndIf
          Else
            message("MESSAGE_0182",#COLOR_BLUE)
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_SUMMON_GOLEM
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_NEXUS)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          If GetTileForeground(xPos, yPos, *Level) = #FIELD_NEXUS
            special = GetCastSuccess(SpellID)
            If special   
              LabyPlaySound(#SOUND_CHAOS)
              sternchen(156+spell_x*32,156+spell_y*32,7)
              xmod = spell_x
              ymod = spell_y
              DoRiseAnimation((creature(#CREATURE_GOLEM)\graphic)*8+5,#SPRITE_TILESET_MONSTERANIM)
              SummonCreature(*Player, #CREATURE_GOLEM, special * PlayerGetSpellPower(*Player, spell))
            EndIf
          Else
            message("MESSAGE_0183",#COLOR_BLUE)
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_SUMMON_SATYR
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_NEXUS)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          If GetTileForeground(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level) = #FIELD_NEXUS
            special = GetCastSuccess(SpellID)
            If special
              LabyPlaySound(#SOUND_CHAOS)
              sternchen(156+spell_x*32,156+spell_y*32,7)
              xmod = spell_x
              ymod = spell_y
              DoRiseAnimation((creature(#CREATURE_SATYR)\graphic)*8+5,#SPRITE_TILESET_MONSTERANIM)
              SummonCreature(*Player, #CREATURE_SATYR, special * PlayerGetSpellPower(*Player, spell))
            EndIf
          Else
            message("MESSAGE_0183",#COLOR_BLUE)
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_FIREELEMENTAL
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_NEXUS)
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          If GetTileForeground(xPos, yPos, *Level) = #FIELD_NEXUS
            special = GetCastSuccess(SpellID)
            If special
              LabyPlaySound(#SOUND_CHAOS)
              sternchen(156+spell_x*32,156+spell_y*32,7)
              xmod = spell_x
              ymod = spell_y
              DoRiseAnimation((creature(#CREATURE_FIREELEMENTAL)\graphic)*8+5,#SPRITE_TILESET_MONSTERANIM)
              SummonCreature(*Player, #CREATURE_FIREELEMENTAL, special * PlayerGetSpellPower(*Player, spell))
            EndIf
          Else
            message("MESSAGE_0183",#COLOR_BLUE)
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_WATERELEMENTAL
      spell_x = 0
      spell_y = 0
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_NEXUS)   ; gibt spell_x und spell_y zurueck
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          If GetTileForeground(xPos, yPos, *Level) = #FIELD_NEXUS
            special = GetCastSuccess(SpellID)
            If special
              LabyPlaySound(#SOUND_CHAOS)
              sternchen(156+spell_x*32,156+spell_y*32,7)
              xmod = spell_x
              ymod = spell_y
              DoRiseAnimation((creature(#CREATURE_WATERELEMENTAL)\graphic)*8+5,#SPRITE_TILESET_MONSTERANIM)
              SummonCreature(*Player, #CREATURE_WATERELEMENTAL, special * PlayerGetSpellPower(*Player, spell))
            EndIf
          Else
            message("MESSAGE_0183",#COLOR_BLUE)
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_SUMMON_DEMON
      spell_x = 0
      spell_y = 0
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_NEXUS)   ; gibt spell_x und spell_y zurueck
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          If GetTileForeground(xPos, yPos, *Level) = #FIELD_NEXUS
            special = GetCastSuccess(SpellID)
            If special
              LabyPlaySound(#SOUND_DEMONLAUGH)
              sternchen(156+spell_x*32,156+spell_y*32,7)
              xmod = spell_x
              ymod = spell_y
              DoRiseAnimation((creature(#CREATURE_DEMON)\graphic)*8+5,#SPRITE_TILESET_MONSTERANIM)
              SummonCreature(*Player, #CREATURE_DEMON, special * PlayerGetSpellPower(*Player, spell))
            EndIf
          Else
            message("MESSAGE_0183",#COLOR_BLUE)
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_SUMMON_ANGEL
      spell_x = 0
      spell_y = 0
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_SANKTUM)   ; gibt spell_x und spell_y zurueck
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          If GetTileForeground(xPos, yPos, *Level) = #FIELD_SANKTUM
            special = GetCastSuccess(SpellID)
            If special
              LabyPlaySound(#SOUND_CHAOS)
              sternchen(156+spell_x*32,156+spell_y*32,7)
              xmod = spell_x
              ymod = spell_y
              DoRiseAnimation((creature(#CREATURE_ANGEL)\graphic)*8+5,#SPRITE_TILESET_MONSTERANIM)
              SummonCreature(*Player, #CREATURE_ANGEL, special * PlayerGetSpellPower(*Player, spell))
            EndIf
          Else
            message("MESSAGE_0554",#COLOR_BLUE)
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_SUMMON_DRAGON
      spell_x = 0
      spell_y = 0
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_FREE_TILE)   ; gibt spell_x und spell_y zurueck
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          special = GetCastSuccess(SpellID)
          If special
            LabyPlaySound(#SOUND_CHAOS)
            sternchen(156+spell_x*32,156+spell_y*32,7)
            xmod = spell_x
            ymod = spell_y
            DoRiseAnimation((creature(#CREATURE_DRAGON)\graphic)*8+5,#SPRITE_TILESET_MONSTERANIM)
            SummonCreature(*Player, #CREATURE_DRAGON, special * PlayerGetSpellPower(*Player, spell))
            LabyPlaySound(#SOUND_ROAR)
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_SUMMON_ELDER_FAY
      spell_x = 0
      spell_y = 0
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_NEXUS)   ; gibt spell_x und spell_y zurueck
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          If GetTileForeground(xPos, yPos, *Level) = #FIELD_NEXUS
            special = GetCastSuccess(SpellID)
            If special
              LabyPlaySound(#SOUND_CHAOS)
              sternchen(156+spell_x*32,156+spell_y*32,7)
              xmod = spell_x
              ymod = spell_y
              DoRiseAnimation((creature(#CREATURE_ELDER_FAY)\graphic)*8+5,#SPRITE_TILESET_MONSTERANIM)
              SummonCreature(*Player, #CREATURE_ELDER_FAY, special * PlayerGetSpellPower(*Player, spell))
            EndIf
          Else
            message("MESSAGE_0183",#COLOR_BLUE)
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_SUMMON_DJINNI
      spell_x = 0
      spell_y = 0
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_FREE_TILE)   ; gibt spell_x und spell_y zurueck
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          If TileIsFreeForMonster(*Player\character_x + spell_x, *Player\character_y + spell_y, *Level)
            special = GetCastSuccess(SpellID)
            If special
              LabyPlaySound(#SOUND_GENIE)
              sternchen(156+spell_x*32,156+spell_y*32,8)
              xmod = spell_x
              ymod = spell_y
              DoRiseAnimation((creature(#CREATURE_DJINNI)\graphic)*8+5,#SPRITE_TILESET_MONSTERANIM)
              SummonCreature(*Player, #CREATURE_DJINNI, special * PlayerGetSpellPower(*Player, spell))
            EndIf
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_DOPPELGANGER
      spell_x = 0
      spell_y = 0
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_NEXUS)   ; gibt spell_x und spell_y zurueck
        blocked = 0
        los()            ; gibt blocked zurueck
        If blocked = 0
          If GetTileForeground(xPos, yPos, *Level) = #FIELD_NEXUS
            
            special = GetCastSuccess(SpellID)
            If special
              LabyPlaySound(#SOUND_CHAOS)
              sternchen(156+spell_x*32,156+spell_y*32,7)
              xmod = spell_x
              ymod = spell_y
              DoRiseAnimation((*Player\Apperance)*8+5,#SPRITE_TILESET_CHARACTER)
              SummonCreature(*Player, #CREATURE_DOPPELGANGER, special * PlayerGetSpellPower(*Player, spell))
            EndIf
          Else
            message("MESSAGE_0183",#COLOR_BLUE)
          EndIf
        Else
          message("MESSAGE_0233",#COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_EARTHQUAKE
      special = attack_area(SpellID, *Player, #SOUND_EARTH, 9998, #False, #DAMAGE_TYPE_GROUND)
      
    Case #SPELL_SEA_OF_FLAMES
      special = attack_area(SpellID, *Player, #SOUND_FLAME2, #FIELD_FIRE3, #False, #DAMAGE_TYPE_FIRE)
      
    Case #SPELL_ARMAGEDDON
      special = attack_area(SpellID, *Player, #SOUND_FLAME2, #FIELD_FIRE3, #True, #DAMAGE_TYPE_FIRE)
      
    Case #SPELL_PESTILENCE
      special = attack_area(SpellID, *Player, #SOUND_HOWL, #FIELD_SKELETON, #True, #DAMAGE_TYPE_POISON)
      
    Case #SPELL_CHEAT_DEATH
      
      If *Player\Inventory[SacrificeItem]\ItemID = #OBJECT_EDELSTEIN_SCHWARZ
        special = GetCastSuccess(SpellID)
        If special
          LabyPlaySound(#SOUND_SUCCESS)
          AddBackpackItem( *Player,  SpawnItem(#OBJECT_HERZ1),#ITEM_GET_SELFMADE )
        EndIf
      Else
        message("MESSAGE_0638", #COLOR_BLUE)
      EndIf
      
    Case #SPELL_GENOCIDE
      If select_field(#LOS_NORMAL, #PB_Any, #SELECT_MONSTER_DIRECT)
        *Monster = GetTileMonster(xPos, yPos, *Level)
          
        If *Monster And
           Not ( MonsterHasTrait(*Monster\number, #MONSTERABILITY_UNIQUE) Or
           MonsterHasTrait(*Monster\number, #MONSTERABILITY_BOSSMONSTER) Or
           MonsterHasType(*Monster\number, #TYPE_UNDEAD) Or 
           MonsterHasType(*Monster\number, #TYPE_ANGEL) Or 
           MonsterHasType(*Monster\number, #TYPE_DEMON) Or 
           MonsterHasType(*Monster\number, #TYPE_CONSTRUCT) )
          special = GetCastSuccess(SpellID)
          If special And ( Not CheckMonsterMagicResist(*Monster) )
            LabyPlaySound(#SOUND_DARKNESS)
            Sternchen(160, 160, 5)
            If Not GenocideMonster( *Monster\number )
              special = -1
            EndIf
          EndIf 
        Else
          message("MESSAGE_0840", #COLOR_BLUE)
        EndIf
      EndIf
      
    Case #SPELL_ENERGY_OF_STONES
      special = GetCastSuccess(SpellID)
      If special
        LabyPlaySound(#SOUND_SUCCESS)
        message("MESSAGE_0043",#COLOR_BLUE)
        ;spell cost will be subtracted later so add them in here
        *Player\mana = PlayerGetMaxMana(*Player) + spells(SpellID)\cost
      EndIf
      
    Case #SPELL_SWORD_TO_PLOUGHSHARE
      
      special = GetCastSuccess(SpellID)
      If special
        Protected Value.w = ItemGetValue(*Player\Inventory[SacrificeItem])
        LabyPlaySound(#SOUND_SUCCESS)
        actual_power = special * PlayerGetSpellPower(*Player, SpellID)
        
        ;Gain bonus depending on value of item (stacks)
        If  Value >= 20
          actual_power+1
        EndIf
        If Value >= 40
          actual_power+1
        EndIf
        If Value >= 60
          actual_power+1
        EndIf
        If Value >= 300
          actual_power+3
        EndIf
        
        ;Limit power to max value
        actual_power = Limit(actual_power, 2, *Player\PowerLimit)
        
        ;Power * 10 is actual max value of nutrition
        actual_power*10
        
        ;find max nutricious food
        value = 0
        For i = 0 To ArraySize(RandomFoodItems())
          If item(RandomFoodItems(i)\ItemID)\attri1 > value
            ItemID = RandomFoodItems(i)\ItemID
            value = item(ItemID)\attri1
          EndIf
        Next i
        
        If actual_power/3 < value ;else we take best food to prevent endless loop
        
          ;Generate food item with nutrition between (act_power/3) and (act_power)
          Repeat
            ItemID = RandomFoodItems( MyRand(#RNG_PLAYER_DAMAGE, ArraySize(RandomFoodItems()) ) )\ItemID
          Until item(ItemID)\type = #ITEMTYPE_FOOD And
                item(ItemID)\attri1 < actual_power And
                item(ItemID)\attri1 > actual_power/3
          
        EndIf
        
        RemoveInventoryItem(SacrificeItem)
        SacrificeItem = 0
        ;Add item to backpack
        AddBackpackItem( *Player,  SpawnItem(ItemID),#ITEM_GET_SELFMADE )
      EndIf
      
    Case #SPELL_STARFIRE
      special = attack_area(SpellID, *Player, #SOUND_FLAME2, #FIELD_STARS2, #False, #DAMAGE_TYPE_FIRE)
      
    Case #SPELL_TIDAL_WAVE
      special = attack_area(SpellID, *Player, #SOUND_SPLASH, #FIELD_WATER, #False, #DAMAGE_TYPE_WATER)
      
    Case #SPELL_PRISMATIC_SPRAY
      special = attack_area(SpellID, *Player, #SOUND_FLAME, 9999, #False, #PB_Any)
      
    Case #SPELL_CALL_WINDS
      special = attack_area(SpellID, *Player, #SOUND_WIND, #FIELD_STARS3, #False, #DAMAGE_TYPE_FLY)
      
    Case #SPELL_WHIRLWIND
      special = attackspell(SpellID, *Player, 99, #SOUND_WIND, #DAMAGE_TYPE_AIR)
      
    Case #SPELL_HURRICANE
      If select_field()
        special = GetCastSuccess(SpellID)
        If special
          LabyPlaySound(#SOUND_STORM)
          
          ;Calculate the size of the storm
          Protected StormSize.b = (PlayerGetSpellWeaving(*Player) * 2 + PlayerGetSpellPower(*Player, spell)) / 4
          
          ;Limit to 4x4 storm!
          StormSize = Min(StormSize, 4)
          
          ;Display the hurricane
          For i = 0 To 16
            RenderScene()
            For x = -StormSize To StormSize
              For y = -StormSize To StormSize
                If IsOnScreen(xPos+ x, yPos + y, *Player)
                  ClipSprite(#SPRITE_TILESET_ANIMATIONEN, Random(3)*40, 200, 39, 39)
                  DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156+spell_x*32 + x*32, 156+spell_y*32 + y*32)
                EndIf
              Next
            Next
            LabyDelay(Options\delay_animation)
            end_screen()
          Next
          
          Protected NewList ShuffleList.Position()
          Protected do_shuffle.b = #True
          
          ;Damage monsters in the area
          For x = -StormSize To StormSize
            For y = -StormSize To StormSize
              If Not ValidLevelBounds(xPos + x, yPos + y, *Level)
                Continue
              EndIf
              
              DamageTile(xPos + x, yPos + y, *Level, damage(spell, special), #DAMAGE_TYPE_AIR, #True)
              
              ;Damage any monster that might be standing there
              *Monster = GetTileMonster(xPos + x, yPos + y, *Level)
              If *Monster And MonsterHasTrait(*Monster\number, #MONSTERABILITY_BOSSMONSTER)
                do_shuffle = #False
              EndIf
              
              If TileIsImpassable(xPos + x, yPos + y, *Level)
                do_shuffle = #False
              EndIf
              
              ;Build the shuffle list (floors, gold, water trickle, bones and chests are OK)
              Protected TileType.w = GetTileForeground(xPos + x, yPos + y, *Level)
              If do_shuffle And (TileType = 0 Or TileType = #FIELD_TRICKLE Or TileType = #FIELD_GOLD Or fields(TileType)\HasBones Or TileType = #FIELD_BLUECHEST1 Or TileType = #FIELD_BLUECHEST2 Or TileType = #FIELD_CHEST Or TileType = #FIELD_GREENCHEST1 Or TileType = #FIELD_GREENCHEST2 )
                AddElement(ShuffleList())
                ShuffleList()\x = xPos + x
                ShuffleList()\y = yPos + y
              EndIf
              
            Next
          Next
          
          ;Shuffle contents!
          Count = ListSize(ShuffleList()) - 1
          For i = 0 To Count*2
            SelectElement(ShuffleList(), MyRand(#CHANCE_PERCENT,Count))
            Protected *A.Position = ShuffleList()
            SelectElement(ShuffleList(), MyRand(#CHANCE_PERCENT,Count))
            Protected *B.Position = ShuffleList()
            SwapTiles(*A\x, *A\y, *B\x, *B\y, *Level)
          Next
          FreeList(ShuffleList())
          
        EndIf
      EndIf
      
    Case #SPELL_WEAK_POISON
      PlayerAddPoison(*CurrentPlayer, myRand(#RNG_MONSTER_DAMAGE,10)+1)
      message("MESSAGE_0040",#COLOR_GREEN)  
      
    Case #SPELL_STRONG_POISON
      PlayerAddPoison(*CurrentPlayer, myRand(#RNG_MONSTER_DAMAGE,15)+15)
      message("MESSAGE_0040",#COLOR_GREEN)  
      
    Case #SPELL_MANA_VOID
      LabyPlaySound(#SOUND_DARKNESS)
      *Player\Mana = 0
      Sternchen(160, 160, 3)
      message("MESSAGE_0222", #COLOR_GREEN)
      
    Case #SPELL_WEAKNESS
      Sternchen(160, 160, 5)
      PlayerAddCurse(*Player, #CURSE_WEAKNESS, 10)
      
    Case #SPELL_PARALYSIS
      Sternchen(160, 160, 3)
      PlayerAddCurse(*Player, #CURSE_PARALYSE, 10)
      
    Case #SPELL_MANA
      *Player\Mana = Min(*Player\Mana + myRand(#RNG_PLAYER_DAMAGE,10)+3, PlayerGetMaxMana(*Player))
      message("MESSAGE_0043",#COLOR_GREEN)
      
    Case #SPELL_GREATER_MANA
      *Player\Mana = PlayerGetMaxMana(*Player)
      message("MESSAGE_0043",#COLOR_GREEN)
      
    Case #SPELL_LEYLINES
      If *Player\Mana < PlayerGetMaxMana(*Player)
        ;no normal spell procedure
        special = -1
        ;Remove all active enchants
        TerminateEnchantment(#PB_Any)
        ;refill mana
        *Player\Mana = PlayerGetMaxMana(*Player)
        message("MESSAGE_0043",#COLOR_GREEN)
        LabyPlaySound(#SOUND_HARP)
        sternchen(160,160,3)
        GenerateEffectList(*Player)
        laby_screen()
        IncreaseCastCount(*Player, SpellID, *Level)
      EndIf
      
    Case #SPELL_FIRST_AID
      If *Player\Lifepoints < PlayerGetMaxLife(*Player)
        ;no normal spell procedure
        special = -1
        ;refill life
        *Player\Lifepoints = PlayerGetMaxLife(*Player)
        GenerateEffectList(*Player)
        LabyPlaySound(#SOUND_HOLY)
        For j = 1 To 5
          For i = 1 To 4
            RenderScene()
            ClipSprite(#SPRITE_TILESET_ANIMATIONEN, i*40-40, 1, 39, 39)
            DisplayTransparentSprite(#SPRITE_TILESET_ANIMATIONEN, 156, 156)
            EndScreenDelay()
          Next
        Next
        IncreaseCastCount(*Player, SpellID, *Level)
        laby_screen()
      EndIf
      
    Case #SPELL_HEROISM
      GivePlayerLevelUp(*Player)
      
    Case #SPELL_DIVINITY
      For i = 1 To 3
        GivePlayerLevelUp(*Player)
      Next
      
    Case #SPELL_GAIN_LIFE
      GenerateStatchecksum(*Player, #False) ;check stats against manipulation
      If *Player\MaxLifepoints < *Player\LifeLimit 
        *Player\MaxLifepoints + 1
        *Player\Lifepoints + 1
        LabyPlaySound(#SOUND_LEVELUP)
        AddMessage(*Player, GetString("MESSAGE_1076") + "1 " + GetString("PLAYER_STAT_4"), #COLOR_TEAL)
        GenerateStatchecksum(*Player, #True) ;set new checksum after legal stat change
      Else 
        message("MESSAGE_0038", #COLOR_BLUE)
      EndIf
      
    Case #SPELL_GAIN_MANA
      GenerateStatchecksum(*Player, #False) ;check stats against manipulation
      If *Player\MaxMana < *Player\ManaLimit
        *Player\MaxMana + 1
        *Player\Mana + 1
        LabyPlaySound(#SOUND_LEVELUP)
        AddMessage(*Player, GetString("MESSAGE_1076") + "1 " + GetString("PLAYER_STAT_8"), #COLOR_TEAL)
        GenerateStatchecksum(*Player, #True) ;set new checksum after legal stat change
      Else 
        message("MESSAGE_0038", #COLOR_BLUE)
      EndIf
      
    Case #SPELL_LOSE_LIFE
      GenerateStatchecksum(*Player, #False) ;check stats against manipulation
      If *Player\MaxLifepoints > 1
        *Player\MaxLifepoints - 1
        If *Player\Lifepoints > 1
          *Player\Lifepoints - 1
        EndIf
        LabyPlaySound(#SOUND_DEATH)
        AddMessage(*Player, GetString("MESSAGE_1077") + "1 " + GetString("PLAYER_STAT_4"), #COLOR_TEAL)
        GenerateStatchecksum(*Player, #True) ;set new checksum after legal stat change
      Else 
        message("MESSAGE_0038", #COLOR_BLUE)
      EndIf
      
    Case #SPELL_LOSE_MANA
      GenerateStatchecksum(*Player, #False) ;check stats against manipulation
      If *Player\MaxMana > 1
        *Player\MaxMana - 1
        If *Player\Mana > 1
          *Player\Mana - 1
        EndIf
        LabyPlaySound(#SOUND_DEATH)
        AddMessage(*Player, GetString("MESSAGE_1077") + "1 " + GetString("PLAYER_STAT_8"), #COLOR_TEAL)
        GenerateStatchecksum(*Player, #True) ;set new checksum after legal stat change
      Else 
        message("MESSAGE_0038", #COLOR_BLUE)
      EndIf
      
    Case #SPELL_GAIN_MAGIC_RESIST
      If Not *Player\SkillsKnown[#SKILL_MAGIESCHWAECHE]
        PlayerChangeResistance(*Player, #DAMAGE_TYPE_MAGIC, 1)
        AddMessage(*Player, GetString("MESSAGE_1076") + "1% " + GetString("MESSAGE_0703"), #COLOR_TEAL)
        LabyPlaySound(#SOUND_LEVELUP)
      Else 
        message("MESSAGE_0038", #COLOR_BLUE)
      EndIf
      
    Case #SPELL_GAIN_POISON_RESIST
      If Not *Player\SkillsKnown[#SKILL_GIFTSCHWAECHE]
        PlayerChangeResistance(*Player, #DAMAGE_TYPE_POISON, 1)
        AddMessage(*Player, GetString("MESSAGE_1076") + "1% " + GetString("MESSAGE_0787"), #COLOR_TEAL)
        LabyPlaySound(#SOUND_LEVELUP)
      Else 
        message("MESSAGE_0038", #COLOR_BLUE)
      EndIf
      
    Case #SPELL_LOSE_POISON_RESIST
      PlayerChangeResistance(*Player, #DAMAGE_TYPE_POISON, -1)
      AddMessage(*Player, GetString("MESSAGE_1077") + "1% " + GetString("MESSAGE_0787"), #COLOR_RED)
      LabyPlaySound(#SOUND_BOTCH)
      
    Case #SPELL_LOSE_MAGIC_RESIST
      PlayerChangeResistance(*Player, #DAMAGE_TYPE_MAGIC, -1)
      AddMessage(*Player, GetString("MESSAGE_1077") + "1% " + GetString("MESSAGE_0703"), #COLOR_RED)
      LabyPlaySound(#SOUND_BOTCH)
      
  EndSelect
  
  ;Was it cast at all? (-1 means aborted)
  If special <> -1
    
    ;Cost mana
    If Not ItemSpell
      *Player\Mana - GetSpellCost(*Player, SpellID)
    EndIf
    If *Player\mana > PlayerGetMaxMana(*Player)
      *Player\mana = PlayerGetMaxMana(*Player)
    EndIf

    If SpellID <> #SPELL_INVISIBILITY ;invis. shall not start in disrupted state
      Disrupt_Invisibility(*Player)
    EndIf

    If special ;was it cast successfully?
      ;Sacrifice the item
      If SacrificeItem
        If *Player\Inventory[SacrificeItem]\ItemID = #OBJECT_BEUTEL
          PlayerLoseGold(*Player, spells(SpellID)\minValue)
        Else
          RemoveInventoryItem(SacrificeItem)
        EndIf
      EndIf

      ;Keep track of how many spells we have cast
      If Not ItemSpell
        *Player\Statistics\SpellsCast + 1
      EndIf

      ;Is there a limit on how many times this spell can be cast?
      If special <> 0 And spells(SpellID)\MaxCastPerLevel And Not IgnoreCastLimit  
        IncreaseCastCount(*Player, SpellID, *Level)
      EndIf

      ;Fire spell specials
      If spells(SpellID)\school = #school_fire Or SpellID = #SPELL_STARFIRE Or SpellID = #SPELL_METEOR
        If spell_active(#SPELL_SOUL_OF_FIRE)
          HealPlayer(*Player, 2)
        EndIf
        ;get 1 Mana back with 50% effectively reducing costs by 1/2
        If *Player\SkillsKnown[#SKILL_ELEMENTARMAGIE] Or *Player\SkillsKnown[#SKILL_FEUERMAGIE]
          *Player\Mana + get_chance(#CHANCE_COINTOSS)
        EndIf
      EndIf
    
      ;Cast twice?
      If (Not ItemSpell) And spell_active(#SPELL_FORK) And SpellID <> #SPELL_FORK
        TerminateEnchantment(#SPELL_FORK, #PB_Any)
        PlayerCastSpell(*Player, SpellID)
      EndIf

    EndIf
   
    
    ;End turn for all but successful meta magic
    If spells(SpellID)\duration <> #META_MAGIC Or special = 0
      If PlayerHasEnchantment(*Player, #SPELL_QUICKSPELL)
        If *Player\speed > 5
          *Player\speed = *Player\speed - 5
        Else
          *Player\EndTurn = #True
        EndIf
      Else
        *Player\EndTurn = #True
      EndIf
      terminate_meta_magic()
      If *Player\weaving_reset_mode = #WEAVING_RESET_AFTER_USE And Not ItemSpell And spells(SpellID)\weavable
        *Player\spellweaving = 1
      EndIf
    EndIf
    
    item_spell = 0
    UpdateQuickbarSpells(*Player) ;grey or not
    ProcedureReturn #True
  EndIf
  
  item_spell = 0
  UpdateQuickbarSpells(*Player) ;grey or not
  ProcedureReturn #False
  
EndProcedure

; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 2568
; FirstLine = 2540
; Folding = -
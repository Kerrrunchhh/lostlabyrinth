
;Parameters to load a lost labyrinth SpriteID with
Enumeration
  #LABY_SPRITE_GRAYSCALE          = 1 << 0   ;Load SpriteID with grayscale support
  #LABY_SPRITE_TRANSCULENT        = 1 << 1   ;Load SpriteID with alpha support
  #LABY_SPRITE_SMALL              = 1 << 2   ;Load SpriteID with half size as well
  #LABY_IMAGE_NOT_SPRITE          = 1 << 3   ;Special load image mode
  #LABY_SPRITE_BLACK_TRANSPARENT  = 1 << 4   ;PB 6.30 Linux: convert opaque black pixels to alpha=0 (for old transparent-color tilesets)
EndEnumeration


Procedure LabyCatchSprite( SpriteID.i, PackFileID.i, Mode.u = 0 )

  Protected fname$, fsize.l
  fname$ = PackEntryName(PackFileID)
  fsize = PackEntrySize(PackFileID)
  Protected isJPEG.b = Bool(Right(LCase(fname$), 4) = ".jpg" Or Right(LCase(fname$), 5) = ".jpeg")

  Protected *Address
  *Address = AllocateMemory(fsize)
  If Not *Address
    LOG_WARNING("failed allocate memory for SpriteID ID: " + Str(SpriteID) + " name: " + fname$ + " size:" + Str(fsize))
    ProcedureReturn #False
  EndIf
  Protected packresult.l
  packresult = UncompressPackMemory(PackFileID, *Address, fsize, fname$)
  If packresult <> fsize
    LOG_WARNING("failed to unpack Sprite with ID: " + Str(SpriteID) + ", address 0x" + Str(*Address) + ", size:" + Str(fsize) + ", result:" + Str(packresult))
    FreeMemory(*Address)
    ProcedureReturn #False
  EndIf
    

  Protected ImageID.i
  Static NrOfSpritesLoaded.i

  ;Load Image instead of SpriteID
  If Mode & #LABY_IMAGE_NOT_SPRITE
    ImageID = SpriteID
    CatchImage(SpriteID, *Address)
  Else
    ;normal SpriteID loading
    ImageID.i = CatchImage(#PB_Any, *Address)
  EndIf

  ;Safe loading
  If Not IsImage(ImageID)
    ;LOG_WARNING("failed To load SpriteID with ID: " + Str(SpriteID) + ", pack size: " +  Str(PackFileSize()) + ", address 0x" + Str(*Address))
    LOG_WARNING("failed To load SpriteID with ID: " + Str(SpriteID) + ", address 0x" + Str(*Address))
    FreeMemory(*Address)
    ProcedureReturn #False
  EndIf
  
  If Mode & #LABY_IMAGE_NOT_SPRITE ;in image mode, we are done now
    FreeMemory(*Address)
    NrOfSpritesLoaded + 1
    ProcedureReturn #True
  EndIf

  ;Create the normal SpriteID
  ;CreateSprite(SpriteID, ImageWidth(ImageID), ImageHeight(ImageID))
  ;StartDrawing(SpriteOutput(SpriteID))
  ;  DrawImage(ImageID(ImageID), 0, 0)
  ;StopDrawing()
  If Mode & #LABY_SPRITE_TRANSCULENT
    CatchSprite(SpriteID, *Address, #PB_Sprite_AlphaBlending)
  Else
    CompilerIf #PB_Compiler_OS = #PB_OS_Linux
      If Mode & #LABY_SPRITE_BLACK_TRANSPARENT
        ; PB 6.30 Linux: this sprite was designed with the transparent-color approach
        ; (opaque black = transparent). Process the image to convert opaque black pixels
        ; to alpha=0 so DisplayTransparentSprite shows them as transparent via alpha channel.
        Protected _iw.i, _ih.i, _iy.i, _ix.i, _c.l
        _iw = ImageWidth(ImageID)
        _ih = ImageHeight(ImageID)
        If StartDrawing(ImageOutput(ImageID))
          DrawingMode(#PB_2DDrawing_AllChannels)
          For _iy = 0 To _ih - 1
            For _ix = 0 To _iw - 1
              _c = Point(_ix, _iy)
              If Red(_c) = 0 And Green(_c) = 0 And Blue(_c) = 0
                Plot(_ix, _iy, RGBA(0, 0, 0, 0))
              EndIf
            Next _ix
          Next _iy
          StopDrawing()
        EndIf
        CreateSprite(SpriteID, _iw, _ih, #PB_Sprite_AlphaBlending)
        If StartDrawing(SpriteOutput(SpriteID))
          DrawingMode(#PB_2DDrawing_AllChannels)
          DrawImage(ImageID(ImageID), 0, 0)
          StopDrawing()
        EndIf
      ElseIf isJPEG
        ; PB 6.30 Linux: CatchSprite on JPEG gives alpha=0 (JPEG has no alpha channel).
        ; Use CreateSprite+DrawImage instead so all pixels get alpha=255 from the image.
        CreateSprite(SpriteID, ImageWidth(ImageID), ImageHeight(ImageID), #PB_Sprite_AlphaBlending)
        If StartDrawing(SpriteOutput(SpriteID))
          DrawingMode(#PB_2DDrawing_AllChannels)
          DrawImage(ImageID(ImageID), 0, 0)
          StopDrawing()
        EndIf
      Else
        CatchSprite(SpriteID, *Address, #PB_Sprite_AlphaBlending)
      EndIf
    CompilerElse
      CatchSprite(SpriteID, *Address, #PB_Sprite_AlphaBlending)
    CompilerEndIf
  EndIf

  ;Generate small version of the SpriteID?
  If Mode & #LABY_SPRITE_SMALL
    Protected SmallSpriteID.i = CreateSprite(#PB_Any, ImageWidth(ImageID)/2, ImageHeight(ImageID)/2, #PB_Sprite_AlphaBlending)
  
    StartDrawing(SpriteOutput(SmallSpriteID))
      DrawImage(ImageID(ImageID), 0, 0, SpriteWidth(SmallSpriteID), SpriteHeight(SmallSpriteID))
    StopDrawing()
    
    SizedSprites(Str(SpriteID) + "/-1/-1") = SmallSpriteID
  EndIf
  
  ;Generate grayscale version of SpriteID?
  If Mode & #LABY_SPRITE_GRAYSCALE
    GetGrayscaleSprite(SpriteID)
  EndIf
  
  
  ;Generate 50% transparent version of SpriteID?
  If Mode & #LABY_SPRITE_TRANSCULENT
    Protected AlphaSprite.i = CreateSprite(#PB_Any, ImageWidth(ImageID), ImageHeight(ImageID), #PB_Sprite_AlphaBlending)

    StartDrawing(SpriteOutput(AlphaSprite))
      DrawAlphaImage(ImageID(ImageID), 0, 0, 128)
    StopDrawing()

    AlphaSprites(Str(SpriteID)+":128") = AlphaSprite
  EndIf
  
  ;Display how much we have loaded
  NrOfSpritesLoaded + 1
  If Not NrOfSpritesLoaded & 15
    LoadingScreen("Loading Graphics", "Sprite " + Str(NrOfSpritesLoaded) + " of " + Str(#NR_OF_SPRITES))
  EndIf  
  
  ;Successfully loaded!
  FreeImage(ImageID)
  FreeMemory(*Address)
  ProcedureReturn #True

EndProcedure

Procedure load_graphics()

  LOG_INFO("Loading graphics...")

  Structure gfx_map
    SpriteID.i
    mode.u
  EndStructure

  NewMap pack_map.gfx_map()

  pack_map( "../tiles/intro.png" )\SpriteID = #SPRITE_INTRO
  pack_map( "../tiles/extended.png" )\SpriteID = #SPRITE_EXTENDED
  pack_map( "../tiles/animationen.png" )\SpriteID = #SPRITE_TILESET_ANIMATIONEN
  pack_map( "../tiles/buttons.png" )\SpriteID = #SPRITE_TILESET_BUTTONS
  pack_map()\mode = #LABY_SPRITE_GRAYSCALE
  pack_map( "../tiles/buttons2.png" )\SpriteID = #SPRITE_TILESET_BUTTONS2
  pack_map()\mode = #LABY_SPRITE_GRAYSCALE
  pack_map( "../tiles/buttons3.png" )\SpriteID = #SPRITE_TILESET_BUTTONS3
  pack_map()\mode = #LABY_SPRITE_GRAYSCALE
  pack_map( "../tiles/buttons4.png" )\SpriteID = #SPRITE_TILESET_BUTTONS4
  pack_map()\mode = #LABY_SPRITE_GRAYSCALE
  pack_map( "../tiles/buttons5.png" )\SpriteID = #SPRITE_TILESET_BUTTONS5
  pack_map()\mode = #LABY_SPRITE_GRAYSCALE
  pack_map( "../tiles/buttons_back.png" )\SpriteID = #SPRITE_TILESET_BUTTONS_BACK
  pack_map( "../tiles/characters.png" )\SpriteID = #SPRITE_TILESET_CHARACTER
  pack_map()\mode = #LABY_SPRITE_GRAYSCALE | #LABY_SPRITE_TRANSCULENT | #LABY_SPRITE_SMALL
  pack_map( "../tiles/end.jpg" )\SpriteID = #SPRITE_TILESET_END
  pack_map( "../tiles/fsi1.jpg" )\SpriteID = #SPRITE_TILESET_FSI1
  pack_map( "../tiles/fsi2.jpg" )\SpriteID = #SPRITE_TILESET_FSI2
  pack_map( "../tiles/fsi3.jpg" )\SpriteID = #SPRITE_TILESET_FSI3
  pack_map( "../tiles/fsi4.jpg" )\SpriteID = #SPRITE_TILESET_FSI4
  pack_map( "../tiles/fsi5.jpg" )\SpriteID = #SPRITE_TILESET_FSI5
  pack_map( "../tiles/fsi6.jpg" )\SpriteID = #SPRITE_TILESET_FSI6
  pack_map( "../tiles/fsi7.jpg" )\SpriteID = #SPRITE_TILESET_FSI7
  pack_map( "../tiles/fsi8.jpg" )\SpriteID = #SPRITE_TILESET_FSI8
  pack_map( "../tiles/fsi9.jpg" )\SpriteID = #SPRITE_TILESET_FSI9
  pack_map( "../tiles/fsi10.jpg" )\SpriteID = #SPRITE_TILESET_FSI10
  pack_map( "../tiles/fsi11.jpg" )\SpriteID = #SPRITE_TILESET_FSI11
  pack_map( "../tiles/fsi13.jpg" )\SpriteID = #SPRITE_TILESET_FSI13
  pack_map( "../tiles/fsi14.jpg" )\SpriteID = #SPRITE_TILESET_FSI14
  pack_map( "../tiles/fsi18.jpg" )\SpriteID = #SPRITE_TILESET_FSI18
  pack_map( "../tiles/fsi19.jpg" )\SpriteID = #SPRITE_TILESET_FSI19
  pack_map( "../tiles/fsi20.jpg" )\SpriteID = #SPRITE_TILESET_FSI20
  pack_map( "../tiles/jewels.png" )\SpriteID = #SPRITE_TILESET_JEWELS
  pack_map( "../tiles/logo.png" )\SpriteID = #SPRITE_TILESET_LOGO
  pack_map( "../tiles/stars.png" )\SpriteID = #SPRITE_TILESET_STARS
  pack_map( "../tiles/tiles.png" )\SpriteID = #SPRITE_TILESET_LABYRINTH
  pack_map()\mode = #LABY_SPRITE_SMALL | #LABY_SPRITE_BLACK_TRANSPARENT
  pack_map( "../tiles/splash3.png" )\SpriteID = #SPRITE_TILESET_SPLASH3
  pack_map( "../tiles/items.png" )\SpriteID = #SPRITE_TILESET_ITEMS
  pack_map( "../tiles/monsteranim.png" )\SpriteID = #SPRITE_TILESET_MONSTERANIM
  pack_map()\mode = #LABY_SPRITE_GRAYSCALE | #LABY_SPRITE_TRANSCULENT | #LABY_SPRITE_SMALL
  pack_map( "../tiles/enchantments.png" )\SpriteID = #SPRITE_TILESET_ENCHANTMENTS
  pack_map( "../tiles/fx.png" )\SpriteID = #SPRITE_TILESET_FX
  pack_map( "../tiles/projektile.png" )\SpriteID = #SPRITE_TILESET_PROJEKTILE
  pack_map( "../tiles/body.png" )\SpriteID = #SPRITE_TILESET_BODY
  pack_map( "../tiles/monsterstatus.png" )\SpriteID = #SPRITE_TILESET_MONSTERSTATUS
  pack_map( "../tiles/rahmen_oben.png" )\SpriteID = #SPRITE_RAHMEN_OBEN
  pack_map( "../tiles/rahmen_oben2.png" )\SpriteID = #SPRITE_RAHMEN_OBEN2
  pack_map( "../tiles/rahmen_links.png" )\SpriteID = #SPRITE_RAHMEN_LINKS
  pack_map( "../tiles/rahmen_unten.png" )\SpriteID = #SPRITE_RAHMEN_UNTEN
  pack_map( "../tiles/rahmen_unten2.png" )\SpriteID = #SPRITE_RAHMEN_UNTEN2
  pack_map( "../tiles/rahmen_rechts.png" )\SpriteID = #SPRITE_RAHMEN_RECHTS
  pack_map( "../tiles/rahmen_mitte.png" )\SpriteID = #SPRITE_RAHMEN_MITTE
  pack_map( "../tiles/rahmen_schmal1.png" )\SpriteID = #SPRITE_RAHMEN_SCHMAL1
  pack_map( "../tiles/rahmen_schmal2.png" )\SpriteID = #SPRITE_RAHMEN_SCHMAL2
  pack_map( "../tiles/rahmen_waagrecht.png" )\SpriteID = #SPRITE_RAHMEN_WAAGRECHT
  pack_map( "../tiles/icons.png" )\SpriteID = #SPRITE_ICONS
  pack_map( "../tiles/mana.png" )\SpriteID = #SPRITE_MANA
  pack_map( "../tiles/elements.png" )\SpriteID = #SPRITE_ELEMENTS
  pack_map( "../tiles/fonts.png" )\SpriteID = #SPRITE_FONTS
  pack_map( "../tiles/swing.png" )\SpriteID = #SPRITE_SWING
  pack_map( "../tiles/numbers.png" )\SpriteID = #SPRITE_NUMBERS
  pack_map( "../tiles/mousepointers.png" )\SpriteID = #SPRITE_MOUSEPOINTER
  pack_map( "../tiles/lore.jpg" )\SpriteID = #SPRITE_BG_LORE
  pack_map( "../tiles/fsi23.jpg" )\SpriteID = #SPRITE_TILESET_FSI23
  pack_map( "../tiles/cleaner.png" )\SpriteID = #SPRITE_CLEANER
  pack_map( "../tiles/used_field.png" )\SpriteID = #SPRITE_USED_FIELD
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/fsi25.jpg" )\SpriteID = #SPRITE_TILESET_FSI25
  pack_map( "../tiles/help.jpg" )\SpriteID = #SPRITE_HELP
  pack_map( "../tiles/rain1.png" )\SpriteID = #SPRITE_RAIN1
  pack_map( "../tiles/rain2.png" )\SpriteID = #SPRITE_RAIN2
  pack_map( "../tiles/rain3.png" )\SpriteID = #SPRITE_RAIN3
  pack_map( "../tiles/credits_background_01.jpg" )\SpriteID = #SPRITE_CREDITS_BACKGROUND_01
  pack_map( "../tiles/credits_background_02.jpg" )\SpriteID = #SPRITE_CREDITS_BACKGROUND_02
  pack_map( "../tiles/credits_background_03.jpg" )\SpriteID = #SPRITE_CREDITS_BACKGROUND_03
  pack_map( "../tiles/credits_background_04.jpg" )\SpriteID = #SPRITE_CREDITS_BACKGROUND_04
  pack_map( "../tiles/credits_background_05.jpg" )\SpriteID = #SPRITE_CREDITS_BACKGROUND_05
  pack_map( "../tiles/credits_background_06.jpg" )\SpriteID = #SPRITE_CREDITS_BACKGROUND_06
  pack_map( "../tiles/credits_background_07.jpg" )\SpriteID = #SPRITE_CREDITS_BACKGROUND_07
  pack_map( "../tiles/credits_background_08.jpg" )\SpriteID = #SPRITE_CREDITS_BACKGROUND_08
  pack_map( "../tiles/credits_background_09.jpg" )\SpriteID = #SPRITE_CREDITS_BACKGROUND_09
  pack_map( "../tiles/credits_background_10.jpg" )\SpriteID = #SPRITE_CREDITS_BACKGROUND_10
  pack_map( "../tiles/credits_background_11.jpg" )\SpriteID = #SPRITE_CREDITS_BACKGROUND_11
  pack_map( "../tiles/credits_background_12.jpg" )\SpriteID = #SPRITE_CREDITS_BACKGROUND_12
  pack_map( "../tiles/credits_background_13.jpg" )\SpriteID = #SPRITE_CREDITS_BACKGROUND_13
  pack_map( "../tiles/credits_background_14.jpg" )\SpriteID = #SPRITE_CREDITS_BACKGROUND_14
  pack_map( "../tiles/credits_background_15.jpg" )\SpriteID = #SPRITE_CREDITS_BACKGROUND_15
  pack_map( "../tiles/credits_background_16.jpg" )\SpriteID = #SPRITE_CREDITS_BACKGROUND_16
  pack_map( "../tiles/deathgaze.png" )\SpriteID = #SPRITE_DEATHGAZE
  pack_map( "../tiles/negative_effect.png" )\SpriteID = #SPRITE_TILESET_NEGATIVE_EFFECTS
  pack_map()\mode = #LABY_SPRITE_GRAYSCALE | #LABY_SPRITE_SMALL
  pack_map( "../tiles/spells.png" )\SpriteID = #SPRITE_TILESET_SPELLS
  pack_map()\mode = #LABY_SPRITE_GRAYSCALE | #LABY_SPRITE_SMALL
  pack_map( "../tiles/skills.png" )\SpriteID = #SPRITE_TILESET_SKILLS
  pack_map()\mode = #LABY_SPRITE_GRAYSCALE | #LABY_SPRITE_SMALL
  pack_map( "../tiles/healthbar.png" )\SpriteID = #SPRITE_HEALTHBAR
  pack_map( "../tiles/book/book0022.png" )\SpriteID = #SPRITE_BOOK_01
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0024.png" )\SpriteID = #SPRITE_BOOK_02
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0026.png" )\SpriteID = #SPRITE_BOOK_03
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0028.png" )\SpriteID = #SPRITE_BOOK_04
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0030.png" )\SpriteID = #SPRITE_BOOK_05
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0032.png" )\SpriteID = #SPRITE_BOOK_06
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0034.png" )\SpriteID = #SPRITE_BOOK_07
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0036.png" )\SpriteID = #SPRITE_BOOK_08
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0038.png" )\SpriteID = #SPRITE_BOOK_09
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0040.png" )\SpriteID = #SPRITE_BOOK_10
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0042.png" )\SpriteID = #SPRITE_BOOK_11
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0044.png" )\SpriteID = #SPRITE_BOOK_12
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0046.png" )\SpriteID = #SPRITE_BOOK_13
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0048.png" )\SpriteID = #SPRITE_BOOK_14
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0050.png" )\SpriteID = #SPRITE_BOOK_15
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0052.png" )\SpriteID = #SPRITE_BOOK_16
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0054.png" )\SpriteID = #SPRITE_BOOK_17
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0056.png" )\SpriteID = #SPRITE_BOOK_18
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0058.png" )\SpriteID = #SPRITE_BOOK_19
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0060.png" )\SpriteID = #SPRITE_BOOK_20
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0062.png" )\SpriteID = #SPRITE_BOOK_21
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0064.png" )\SpriteID = #SPRITE_BOOK_22
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0066.png" )\SpriteID = #SPRITE_BOOK_23
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0068.png" )\SpriteID = #SPRITE_BOOK_24
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book0070.png" )\SpriteID = #SPRITE_BOOK_25
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/book/book_back.jpg" )\SpriteID = #SPRITE_BOOK_BACK
  pack_map()\mode = #LABY_SPRITE_TRANSCULENT
  pack_map( "../tiles/pointer.png" )\SpriteID = #SPRITE_POINTER
  pack_map( "../tiles/extended_reminder.png" )\SpriteID = #SPRITE_EXTENDED_REMINDER
  pack_map( "../tiles/trigger_signal.png" )\SpriteID = #SPRITE_TRIGGER_SIGNAL
  pack_map( "../tiles/trigger_action.png" )\SpriteID = #SPRITE_TRIGGER_ACTION
  pack_map( "../tiles/slider.png" )\SpriteID = #SPRITE_SLIDER
  pack_map( "../tiles/bookimage.png" )\SpriteID = #IMAGE_BOOKIMAGE
  pack_map()\mode = #LABY_IMAGE_NOT_SPRITE ;special, IMAGE not SpriteID
  pack_map( "../tiles/bookgold.png" )\SpriteID = #IMAGE_GOLDBAG
  pack_map()\mode = #LABY_IMAGE_NOT_SPRITE ;special, IMAGE not SpriteID
  pack_map( "../tiles/knight.png" )\SpriteID = #IMAGE_KNIGHT
  pack_map()\mode = #LABY_IMAGE_NOT_SPRITE ;special, IMAGE not SpriteID
  pack_map( "../tiles/edit.jpg" )\SpriteID = #SPRITE_EDIT
  pack_map( "../tiles/special.png" )\SpriteID = #SPRITE_SPECIAL
  pack_map( "../tiles/messagehistory.png" )\SpriteID = #SPRITE_MESSAGE_HISTORY
  pack_map( "../tiles/bubble1.png" )\SpriteID = #SPRITE_BUBBLE1
  pack_map( "../tiles/bubble2.png" )\SpriteID = #SPRITE_BUBBLE2
  pack_map( "../tiles/bubble3.png" )\SpriteID = #SPRITE_BUBBLE3
  pack_map( "../tiles/bubble4.png" )\SpriteID = #SPRITE_BUBBLE4
  pack_map( "../tiles/bubble5.png" )\SpriteID = #SPRITE_BUBBLE5
  pack_map( "../tiles/bubble6.png" )\SpriteID = #SPRITE_BUBBLE6
  pack_map( "../tiles/tutorial_movement.png" )\SpriteID = #IMAGE_TUTORIAL_MOVEMENT
  pack_map( "../tiles/tutorial_inventory.png" )\SpriteID = #IMAGE_TUTORIAL_INVENTORY
  pack_map( "../tiles/tutorial_skills.png" )\SpriteID = #IMAGE_TUTORIAL_SKILLS
  pack_map( "../tiles/tutorial_skills2.png" )\SpriteID = #IMAGE_TUTORIAL_SKILLS2
  pack_map( "../tiles/tutorial_magic.png" )\SpriteID = #IMAGE_TUTORIAL_MAGIC
  pack_map( "../tiles/tutorial_magic2.png" )\SpriteID = #IMAGE_TUTORIAL_MAGIC2
  pack_map( "../tiles/tutorial_bar.png" )\SpriteID = #IMAGE_TUTORIAL_BAR
  pack_map( "../tiles/tutorial_game.png" )\SpriteID = #IMAGE_TUTORIAL_GAME
  pack_map( "../tiles/tutorial_game2.png" )\SpriteID = #IMAGE_TUTORIAL_GAME2
  pack_map( "../tiles/tutorial_game3.png" )\SpriteID = #IMAGE_TUTORIAL_GAME3
  pack_map( "../tiles/fsi30.jpg" )\SpriteID = #SPRITE_TILESET_FSI30
  pack_map( "../tiles/grey1.png" )\SpriteID = #SPRITE_GREY_1
  pack_map( "../tiles/grey2.png" )\SpriteID = #SPRITE_GREY_2
  pack_map( "../tiles/grey3.png" )\SpriteID = #SPRITE_GREY_3
  pack_map("../tiles/item_tooltip.png")\SpriteID = #SPRITE_ITEM_TOOLTIP

  Protected PackFileID.i = 0
  
  UseZipPacker()
  If OpenPack(PackFileID, "graphics.zip")
    If ExaminePack(PackFileID)
    
      LOG_DEBUG("Image encoders initializing...")
      ;Encoder is used for generating screenshots
      UsePNGImageEncoder()
    
      ;We support JPEG and PNG format in addition to BMP
      UseJPEGImageDecoder()
      UsePNGImageDecoder()
    
      LOG_DEBUG("Loading sprites!...")

      Protected fname$, SpriteID.i, mode.u

      While NextPackEntry(PackFileID)
        fname$ = PackEntryName(PackFileID)
        If FindMapElement( pack_map(), fname$ )
          LOG_DEBUG("SpriteID: "+fname$+" -> ID: "+Str(pack_map()\SpriteID))
          LabyCatchSprite( pack_map()\SpriteID, PackFileID, pack_map()\mode)
        Else
          LOG_ERROR("Unable to load sprite: " + fname$)
        EndIf
      Wend

    Else
      LOG_ERROR("examine pack failed for graphics.zip")
    EndIf
    ;All finished! free resources
    ClosePack(0)
  Else 
    LOG_ERROR("Could not access graphics.zip! (game will crash soon)")
    Delay(2000)
  EndIf
  
  LOG_DEBUG("Successfully loaded SpriteIDs!")

  FreeMap(pack_map())
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 282
; FirstLine = 280
; Folding = -
; Markers = 121
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
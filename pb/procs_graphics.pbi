Global NewMap StringCache.i(768)

Structure TooltipStruct
  Pos.Position
  KeyCode.w
EndStructure
Global NewList TooltipList.TooltipStruct()

; ---------------------------------------------------------------------------------
;Initializes the graphics system and opens a window to render inside
Procedure InitializeGraphics()
  
  ;Initialize Sprite subsystem
  LOG_INFO("Initializing Hardware accelerated sprites")
  If Not InitSprite()
    LOG_ERROR("Unable to initialize sprite subsystem!")
  EndIf

  ;Load fonts
  CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    TinyFont = LoadFont(#PB_Any, "Microsoft YaHei", 7)
    SmallFont = LoadFont(#PB_Any, "Microsoft YaHei", 10)
    LargeFont = LoadFont(#PB_Any, "Microsoft YaHei", 14) 
  CompilerElse ;Linux fonts tend to be larger
    TinyFont = LoadFont(#PB_Any, "LabyFont.ttf", 7)
    SmallFont = LoadFont(#PB_Any, "LabyFont.ttf", 10)
    LargeFont = LoadFont(#PB_Any, "LabyFont.ttf", 14)
  CompilerEndIf
  
  MyFont = SmallFont
  
  If Not TinyFont Or Not SmallFont Or Not LargeFont
    LOG_ERROR("Unable to load font correctly")
  EndIf
  Delay(2000)
  
  ;Create a new window
  Select Options\VideoMode
      
    Case #VIDEO_WINDOWED
      
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
        MainWindowID = OpenWindow(#PB_Any, 0, 0, 640, 480, "Lost Labyrinth", #PB_Window_SystemMenu|#PB_Window_ScreenCentered|#PB_Window_MinimizeGadget|#PB_Window_TitleBar|#PB_Window_SizeGadget|#PB_Window_MaximizeGadget)
      CompilerElse
        MainWindowID = OpenWindow(#PB_Any, 0, 0, 640, 480, "Lost Labyrinth", #PB_Window_SystemMenu|#PB_Window_ScreenCentered|#PB_Window_MinimizeGadget|#PB_Window_TitleBar)
      CompilerEndIf
      
      If Not OpenWindowedScreen(WindowID(MainWindowID), 0, 0, 640, 480, #True, 0, 0, #PB_Screen_WaitSynchronization)
        LOG_ERROR("Could not open screen")
      EndIf
      
    Case #VIDEO_FULLSCREEN
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
        CallFunction(OpenLibrary(#PB_Any,"dwmapi.dll"),"DwmEnableComposition",0) ;Ugly hack to prevent full-screen from crashing
        If Not OpenScreen(640, 480, 32, "Lost Labyrinth", #PB_Screen_SmartSynchronization)
          LOG_WARNING("Fullscreen failed, falling back to windowed mode")
          MainWindowID = OpenWindow(#PB_Any, 0, 0, 640, 480, "Lost Labyrinth", #PB_Window_SystemMenu|#PB_Window_ScreenCentered|#PB_Window_MinimizeGadget|#PB_Window_TitleBar)
          OpenWindowedScreen(WindowID(MainWindowID), 0, 0, 640, 480, #True, 0, 0, #PB_Screen_WaitSynchronization)
        EndIf
      CompilerElse
        ; OpenScreen (SDL2 true fullscreen) opens on an unpredictable monitor with multi-monitor setups.
        ; Use a borderless window instead so the X11 window manager places it correctly.
        ; Find the monitor at desktop position (0,0) — the primary in standard Linux layouts.
        Define NbDesktops.i = ExamineDesktops()
        Define PrimX.i = 0, PrimY.i = 0, PrimW.i = 1920, PrimH.i = 1080
        Define i.i
        For i = 0 To NbDesktops - 1
          LOG_INFO("Desktop " + Str(i) + ": pos=" + Str(DesktopX(i)) + "," + Str(DesktopY(i)) + " size=" + Str(DesktopWidth(i)) + "x" + Str(DesktopHeight(i)))
          If DesktopX(i) = 0
            PrimX = DesktopX(i)
            PrimY = DesktopY(i)
            PrimW = DesktopWidth(i)
            PrimH = DesktopHeight(i)
          EndIf
        Next
        Define WinX.i = PrimX + (PrimW - 640) / 2
        Define WinY.i = PrimY + (PrimH - 480) / 2
        LOG_INFO("Opening fullscreen window, seed pos (" + Str(WinX) + "," + Str(WinY) + ")")
        MainWindowID = OpenWindow(#PB_Any, WinX, WinY, 640, 480, "Lost Labyrinth", #PB_Window_BorderLess | #PB_Window_Maximize)
        LOG_INFO("Window size after maximize: " + Str(WindowWidth(MainWindowID)) + "x" + Str(WindowHeight(MainWindowID)))
        If Not MainWindowID Or Not OpenWindowedScreen(WindowID(MainWindowID), 0, 0, 640, 480, #True, 0, 0, #PB_Screen_WaitSynchronization)
          LOG_WARNING("Fullscreen window failed, falling back to windowed mode")
          MainWindowID = OpenWindow(#PB_Any, 0, 0, 640, 480, "Lost Labyrinth", #PB_Window_SystemMenu|#PB_Window_ScreenCentered|#PB_Window_MinimizeGadget|#PB_Window_TitleBar)
          OpenWindowedScreen(WindowID(MainWindowID), 0, 0, 640, 480, #True, 0, 0, #PB_Screen_WaitSynchronization)
        EndIf
      CompilerEndIf
      
    Case #VIDEO_WIDESCREEN
      MainWindowID = OpenWindow(#PB_Any, 0, 0, 640, 480, "Lost Labyrinth", #PB_Window_BorderLess|#PB_Window_ScreenCentered|#PB_Window_Maximize)
      If Not MainWindowID Or Not OpenWindowedScreen(WindowID(MainWindowID), 0, 0, 640, 480, #True, 0, 0, #PB_Screen_WaitSynchronization)
        LOG_ERROR("Could not open screen")
      EndIf
      
  EndSelect
  
  ;Set quality
  SpriteQuality(Options\HighQuality)
  
  StartDrawing(ScreenOutput())
  Global NumberHeight.w = TextHeight("1234567890")
  CompilerIf #PB_Compiler_OS = #PB_OS_Linux
    NumberHeight = NumberHeight - 4
  CompilerEndIf
  
  ;DrawingFont(FontID(MyFont))
  ;LOG_INFO( "Text Height" + TextHeight("AQIJgqj") )
  ;Delay(9999)

  StopDrawing()
  
  ;Begin with a black screen
  ClearScreen(0)
  FlipBuffers()
  LOG_DEBUG("Finished initializing graphics!")
  
EndProcedure

; ---------------------------------------------------------------------------------
;TODO: This probably isnt needed anymore and should be removed
Procedure DisplayRGBFilter(x.w, y.w, width.w, height.w, r.w, g.w, b.w)
    ZoomSprite(#SPRITE_USED_FIELD, width, height)
    If r
      DisplayTransparentSprite(#SPRITE_USED_FIELD, x, y, r, RGB(255,0,0))
    EndIf
    If g
      DisplayTransparentSprite(#SPRITE_USED_FIELD, x, y, g, RGB(0,255,0))
    EndIf
    If b
      DisplayTransparentSprite(#SPRITE_USED_FIELD, x, y, b, RGB(0,0,255))
    EndIf
EndProcedure

; ---------------------------------------------------------------------------------
;Custom implementation of primitive frame drawing
Procedure MyFrameBox(x.w, y.w, width.w, height.w, color.l, opacity.w = 255, LineWidth.w = 1)
  ZoomSprite(#SPRITE_USED_FIELD, width, LineWidth)
  DisplayTransparentSprite(#SPRITE_USED_FIELD, x, y, opacity, color)
  DisplayTransparentSprite(#SPRITE_USED_FIELD, x, y+height-LineWidth, opacity, color)
  ZoomSprite(#SPRITE_USED_FIELD, LineWidth, height-2*LineWidth)
  DisplayTransparentSprite(#SPRITE_USED_FIELD, x, y+LineWidth, opacity, color)
  DisplayTransparentSprite(#SPRITE_USED_FIELD, x+width-LineWidth, y+LineWidth, opacity, color)
EndProcedure

; ---------------------------------------------------------------------------------
;Custom implementation of primitive rectangle drawing
Procedure MyBox(x.w, y.w, width.w, height.w, color.l, opacity.w = 255)
  ZoomSprite(#SPRITE_USED_FIELD, width, height)
  DisplayTransparentSprite(#SPRITE_USED_FIELD, x, y, opacity, color)
EndProcedure

; ---------------------------------------------------------------------------------
;End screen with a delay
Procedure EndScreenDelay( Delay.l = #PB_Default )
  Static TimeglassFrame.w
  Static TotalDelay.l
  
  ;Default delay?
  If Delay = #PB_Default
    Delay = Options\delay_animation2
  EndIf
  
  ;Draw waiting mouse cursor
  ClipSprite(#SPRITE_MOUSEPOINTER, TimeglassFrame*32, 2*32, 32, 32)
  DisplayTransparentSprite(#SPRITE_MOUSEPOINTER, MouseInput\x, MouseInput\y)
  
  ;Animate the hour glass
  TotalDelay + Max(Options\delay_animation, Delay)
  If TotalDelay > 250
    TotalDelay = 0
    TimeglassFrame + 1
    If TimeglassFrame > 6
      TimeglassFrame = 0
    EndIf
  EndIf
  
  ;Finished this frame
  something_changed = #False
  FlipBuffers()
  LabyDelay(Delay)
  
EndProcedure


; ---------------------------------------------------------------------------------
Procedure end_screen(over_item.b = 0, DragItemID.w = 0, DragSpellID.w = 0, DragSkillID = 0)
  Static LastTic.i = 0
  Static OldTic.i = 0
  
  If LastTic = 0
    LastTic = ElapsedMilliseconds()
  EndIf
  
  ;Draw any tooltips
  ForEach TooltipList()
    With TooltipList()
      Protected Message$ = KeyToString(\KeyCode)
      Protected Width.w = MyTextWidth(Message$)
      ;Box(\Pos\x-2, \Pos\y-2, Width + 4, 24, RGB(60, 60, 60))
      ;Box(\Pos\x, \Pos\y, Width, 20, RGB(20, 20, 20))
      MyBox(\Pos\x-2, \Pos\y-2, Width + 4, 24, RGB(0,0,255))
      MyBox(\Pos\x, \Pos\y, Width, 20, RGB(0,0,0))
      MyDrawText(\Pos\x+2, \Pos\y+2, Message$, RGB(255, 255, 255))
    EndWith
  Next
  ClearList(TooltipList())
  
  ;mouse is actually over the window? (over_item = 3 -> no mouse cursor drawing)
  If (MouseInput\x >= 0) And (MouseInput\y >= 0) And (over_item <> 3)
    ;Draw ingame mouse pointer
    If GameState = #GAMESTATE_PLAYING
      
      If over_item = 1
        ClipSprite(#SPRITE_MOUSEPOINTER, 6*32, 0*32, 32, 32)
        DisplayTransparentSprite(#SPRITE_MOUSEPOINTER, MouseInput\x, MouseInput\y)
      ElseIf over_item = 2 ;end turn for charge mode
        ClipSprite(#SPRITE_MOUSEPOINTER, 6*32, 1*32, 32, 32)
        DisplayTransparentSprite(#SPRITE_MOUSEPOINTER, MouseInput\x-16, MouseInput\y-16)
      Else
        
        ; Dragging something?
        If DragSpellID > 0
          DrawSpellIcon(MouseInput\x-16, MouseInput\y-16, DragSpellID)
        ElseIf DragItemID > 0
          draw_item(DragItemID, 0, 0, MouseInput\x+48, MouseInput\y+48)
        ElseIf DragSkillID > 0
          DrawSkillIcon(MouseInput\x-16, MouseInput\y-16, DragSkillID)
          
          ;Normal mouse  
        Else
          draw_mousepointer(MouseInput\x,MouseInput\y)
        EndIf
      EndIf
      
      ;Default menu mouse pointer
    Else
      ClipSprite(#SPRITE_MOUSEPOINTER, 0, 0, 32, 32)
      DisplayTransparentSprite(#SPRITE_MOUSEPOINTER, MouseInput\x, MouseInput\y)
    EndIf
  EndIf
  
  ;Check for screenshots
  If LabyKeyPressed(#PB_Key_PrintScreen) Or LabyKeyPressed(#PB_Key_Insert)
    Protected ScreenshotID.i
    
    ;Make the shot
    ScreenshotID = GrabSprite( #PB_Any, 0, 0, 640, 480 )
    TransparentSpriteColor(ScreenshotID, RGB(254,252,253))
    
    ;Save image
    If IsSprite(ScreenshotID)
      Protected FileName$ = LABY_ENVIRONMENT_PATH$ + "/screenshot_" + FormatDate("%mm.%dd-%hh%ii%ss", Date()) + ".png"
      
      If SaveSprite(ScreenshotID,  FileName$, #PB_ImagePlugin_PNG )
        LOG_INFO("Screenshot saved to: " + FileName$)
      Else
        LOG_WARNING("Could not save image: " + FileName$)
      EndIf
      
      ;Free resources
      FreeSprite(ScreenshotID)    
      
    Else
      LOG_WARNING("Screenshot failed!")
    EndIf
    
  EndIf
  
  ;check for modules needing restart every 3 seconds
  Protected ActTic.i = ElapsedMilliseconds()
  If Options\MusicVolume And (ActTic - LastTic) > 3000
    LabyPlayMusic(-1)
    LastTic = ActTic
  EndIf
  
  ;articifially slow down frame rate for linux to work around laggy update problem
  CompilerIf #PB_Compiler_OS = #PB_OS_Linux
      If ActTic - OldTic < Options\MinFrameTime
        Delay(OldTic + Options\MinFrameTime - ActTic)
      EndIf
      OldTic = ElapsedMilliseconds()
  CompilerEndIf

  ;Finished this frame
  something_changed = #False
  FlipBuffers()
  
EndProcedure
; ---------------------------------------------------------------------------------------

Procedure LoadingScreen( text$, ExtraInfo$ = #Null$ )
  
  ;Only main thread has access to the loading screen
  If Not TryLockMutex(MasterThreadMutex)
    LOG_DEBUG("In a thread: " + text$)
    ProcedureReturn
  EndIf
  
  ;Do some extra logging
  If ExtraInfo$ = #Null$
    LOG_DEBUG(text$)
  Else
    LOG_DEBUG(text$ + " (" + ExtraInfo$ + ")")
  EndIf
  
  ;Show the loading screen
  ClearScreen(0)
  DisplayTransparentSprite(#SPRITE_INTRO, 0, 0)
  MyDrawText(320, 15, "Please wait!", RGB(255, 255, 255), 0, #ALIGN_CENTER)
  MyDrawText(320, 30, text$, RGB(255, 255, 255), 0, #ALIGN_CENTER)
  If ExtraInfo$ <> #Null$
    MyDrawText(320, 45, ExtraInfo$, RGB(255, 255, 255), 0, #ALIGN_CENTER)
  EndIf
  
  ;Extended version logo
  CompilerIf #EXTENDED_VERSION
    ;DisplayTransparentSprite(#SPRITE_EXTENDED, 160, 320)
    DisplayTransparentSprite(#SPRITE_EXTENDED, 160, 320)
  CompilerEndIf
  
  ;All done
  FlipBuffers()
  LabyDelay(1)      ;This 1 ms delay ensures the flip will be rendered in windowed mode
  
EndProcedure

; Procedure ResizeAlphaImage(Image, Width, Height, Quality = #PB_Image_Smooth)
;    Protected ID, oWidth, oHeight
;    If IsImage(Image)
;       oWidth = ImageWidth(Image)
;       oHeight = ImageHeight(Image)
;       ID = CreateImage(#PB_Any, oWidth, oHeight, 32)
;       StartDrawing(ImageOutput(ID))
;          Box(0, 0, oWidth, oHeight, $FFFFFF)
;          DrawingMode(#PB_2DDrawing_AlphaChannel)
;          Box(0, 0, oWidth, oHeight, 0)
;          DrawingMode(#PB_2DDrawing_Default)
;          DrawAlphaImage(ImageID(Image), 0, 0)
;       StopDrawing()
;       ResizeImage(ID, Width, Height, #PB_Image_Smooth)
;       CopyImage(ID, Image)
;       FreeImage(ID)
;    EndIf
; EndProcedure

; ---------------------------------------------------------------------------------------
;Get a sized sprite of the specified loaded SpriteID with the specified quality level
Global NewMap SizedSprites.i()
Procedure GetSizedSprite( SpriteID.i, Width.w = #PB_Default, Height.w = #PB_Default, QualityLevel.b = #PB_Image_Raw )
  
  Protected imageID.i 
  Protected Key$ = Str(SpriteID) + "/" + Str(Width) + "/" + Str(Height)
  Protected SizedSpriteID.i
  
  ;Already generated?
  If FindMapElement(SizedSprites(), Key$)
    ProcedureReturn SizedSprites(Key$) 
  EndIf
  
  If Width = #PB_Default
    Width = SpriteWidth(SpriteID) / 2
  EndIf
  
  If Height = #PB_Default
    Height = SpriteHeight(SpriteID) / 2
  EndIf
  
  ;Copy sprite to image
  StartDrawing(SpriteOutput(SpriteID))
  ImageID = GrabDrawingImage(#PB_Any, 0, 0, SpriteWidth(SpriteID), SpriteHeight(SpriteID))
  StopDrawing()
  
  ;Resize the image to what we want it to become
  ResizeImage(ImageID, Width, Height, QualityLevel)
  SizedSpriteID = CreateSprite(#PB_Any, ImageWidth(ImageID), ImageHeight(ImageID), #PB_Sprite_AlphaBlending)
  
  ;Now copy from image to sprite
  StartDrawing(SpriteOutput(SizedSpriteID))
  DrawAlphaImage(ImageID(imageID), 0, 0, 255)
  StopDrawing()
  
  ;Free resources
  FreeImage( imageID )
  
  ;Finished
  SizedSprites(Key$) = SizedSpriteID
  ProcedureReturn SizedSpriteID
  
EndProcedure

; ---------------------------------------------------------------------------------------
;This procedure returns the grayscale version of the specified sprite.
;The greyscale version of the sprite is automatically generated if it doesnt exist already.
Procedure.i GetGrayscaleSprite(SpriteID.i)
  Static NewMap GrayscaleSprites.i()
  Protected Key$ = Str(SpriteID)  
  
  Protected lines.i, t.i
  
  ;Already created?
  If FindMapElement(GrayscaleSprites(), Key$)
    ProcedureReturn GrayscaleSprites(Key$)
  EndIf
  
  Protected GraySpriteID.i = CopySprite(SpriteID, #PB_Any)
  
  ;Create a grey version of this sprite
  StartDrawing(SpriteOutput(GraySpriteID))
  
  Protected IW = SpriteWidth(GraySpriteID)
  Protected IH = SpriteHeight(GraySpriteID)
  Protected Buffer = DrawingBuffer()             ; Get the start address of the screen buffer
  Protected Pitch = DrawingBufferPitch()        ; Get the length (in byte) took by one horizontal line
  Protected *pxData1.LONG
  Protected ByteOffset.b
  Protected PixelFormat.b = DrawingBufferPixelFormat()
  
  Select PixelFormat
    Case #PB_PixelFormat_8Bits       ; 1 Byte per Pixel, with Palette ("palettized")
      ByteOffset=1
    Case #PB_PixelFormat_15Bits      ; 2 Byte per Pixel
      ByteOffset=2
    Case #PB_PixelFormat_16Bits      ; 2 Byte per Pixel
      ByteOffset=2
    Case #PB_PixelFormat_24Bits_RGB  ; 3 Byte per Pixel (RRGGBB)
      ByteOffset=3
    Case #PB_PixelFormat_24Bits_BGR  ; 3 Byte per Pixel (BBGGRR)
      ByteOffset=3
    Case #PB_PixelFormat_32Bits_RGB  ; 4 Byte per Pixel (RRGGBB)
      ByteOffset=4
    Case #PB_PixelFormat_32Bits_BGR  ; 4 Byte per Pixel (BBGGRR)
      ByteOffset=4
  EndSelect
  
  For Lines = 0 To IH-1
    *pxData1 = Buffer + (Lines*pitch)
    For t = 0 To IW-1
      Protected m=*pxData1\l
      Protected.i r, g, b, gray, p
      
      Select Pixelformat
        Case #PB_PixelFormat_16Bits
          
        Case #PB_PixelFormat_24Bits_BGR,#PB_PixelFormat_32Bits_BGR  ; 4 Byte pro Pixel (BBGGRR)
          
          p=m >> 24 & $FF ;the additive alpha
          r= m >> 16 & $FF
          g= m >> 8 & $FF
          b= m  & $FF 
          gray=((r*29)+(g*58)+(b*11))/100
          m = gray | gray << 8 | gray << 16 | p << 24
          
        Case #PB_PixelFormat_24Bits_RGB,#PB_PixelFormat_32Bits_RGB
          p = m >> 24 & $FF ;the additive alpha
          b = m >> 16 & $FF
          g = m >> 8 & $FF
          r = m  & $FF 
          gray = ((r*29)+(g*58)+(b*11))/100
          m = gray | gray << 8 | gray << 16 | p << 24
          
      EndSelect
      
      *pxData1\l = m
      *pxData1 + ByteOffset
    Next t
  Next Lines
  
  StopDrawing()
  
  ;Cache the result and return it
  GrayscaleSprites(Key$) = GraySpriteID
  ProcedureReturn GraySpriteID
  
EndProcedure


; ---------------------------------------------------------------------------------------

; Procedure GetGrayscaleSprite( SpriteID.i )
;   Static NewMap GrayscaleSprites.i()
;   Protected Key$ = Str(SpriteID)
;   
;   ;Already generated?
;   If FindMapElement(GrayscaleSprites(), Key$)
;     ProcedureReturn GrayscaleSprites(Key$) 
;   EndIf
;   
;   ;Make a copy of the original
;   ;ClipSprite(SpriteID,  0, 0, #PB_Default,#PB_Default)
;   
;   Protected GraySpriteID.i = CopySprite(SpriteID, #PB_Any)
;   Protected IW.i = SpriteWidth(GraySpriteID)
;   Protected IH.i = SpriteHeight(GraySpriteID)
;   Protected x.i, y.i
;   
;   ;Now convert the image to grayscale!
;   ;StartDrawing(SpriteOutput(GraySpriteID))
;   ;DrawingMode(#PB_2DDrawing_Default)
;   
;   CompilerIf #PB_Compiler_OS = #PB_OS_Linux
;     
;     ;Make every pixel gray! (but dont modify transperancy)
;     For y = 0 To IH - 1
;       For x = 0 To IW - 1
;         Protected Colour.l = Point(x, y)
;         Protected R = Red(Colour)
;         Protected G = Green(Colour)
;         Protected B = Blue(Colour)
;         Protected Average.i = (R + G + B) / 3
;         Plot( x, y, RGB(Average, Average, Average) )    
;       Next x
;     Next y
;     
;   CompilerElse
;     GraySpriteID = SpriteGray(SpriteID)
;     ;     Protected.i SpriteBuffer, Pitch, _PixelFormatImg, SizeOfPixel
;     ;     Protected.i ColorPixel, GrayPixel
;     ;     Protected *Line
;     ; 
;     ;     SpriteBuffer = DrawingBuffer()
;     ;     Pitch        = DrawingBufferPitch()        ; Get the length (in byte) took by one horizontal line
;     ;     SizeOfPixel  = Int(Pitch / IW)
;     ;     
;     ;     For y = 0 To IH - 1
;     ;       *Line = SpriteBuffer + Pitch * y
;     ;       For x = 0 To IW - 1 
;     ;         ColorPixel = *Line
;     ;         GrayPixel     = Red(ColorPixel)   * 0.2989 ;Lumen grayscale more accurate grayscale than Averaging
;     ;         GrayPixel     = GrayPixel + Green(ColorPixel) * 0.5870
;     ;         GrayPixel     = GrayPixel + Blue(ColorPixel)  * 0.1140
;     ;         *Line = RGBA(GrayPixel, GrayPixel, GrayPixel, Alpha(ColorPixel))
;     ;         *Line + SizeOfPixel                       ; Pixel Suivant
;     ;       Next x
;     ;     Next y
;     
;   CompilerEndIf
;   
;   ;  StopDrawing()
;   
;   ;Return our new grayscale sprite!
;   GrayscaleSprites(Key$) = GraySpriteID
;   ProcedureReturn GraySpriteID
;   
; EndProcedure

; ---------------------------------------------------------------------------------------

Global NewMap AlphaSprites.i()
Procedure GetTransculentSprite( SpriteID.i, Alpha.a = 128 )
  Protected Key$ = Str(SpriteID) + ":" + Str(Alpha)
  
  ;Already generated?
  If FindMapElement(AlphaSprites(), Key$)
    ProcedureReturn AlphaSprites(Key$) 
  EndIf
  
  ;Make a copy of the original
  Protected AlphaSpriteID.i = CopySprite(SpriteID, #PB_Any)
  Protected IW.i = SpriteWidth(AlphaSpriteID)
  Protected IH.i = SpriteHeight(AlphaSpriteID)
  
  ;Now blend in some alpha!
  StartDrawing(SpriteOutput(AlphaSpriteID))          
  Protected BufferPitch.i = DrawingBufferPitch() / SizeOf(LONG)
  
  If IW <> BufferPitch 
    IW = BufferPitch
  EndIf
  
  Protected *pxData.LONG = DrawingBuffer()
  Protected i.i, j.i
  
  ;Make every pixel transperant
  For i = 1 To (IW * IH)   
    
    ;Alpha does not work properly in SDL so we simulate transparency by making every 2 pixels transperant
    CompilerIf Subsystem("SDL")
      If i & 1
        *pxData\l = 0
      EndIf
    CompilerElse
      *pxData\l = RGBA(Red(*pxData\l), Green(*pxData\l), Blue(*pxData\l), Min(Alpha, Alpha(*pxData\l)))
    CompilerEndIf
    
    ;Done with these 4 bytes (4 bytes per LONG)
    *pxData + 4
  Next
  
  StopDrawing()
  
  ;Return our new grayscale sprite!
  AlphaSprites(Key$) = AlphaSpriteID
  ProcedureReturn AlphaSpriteID
  
EndProcedure

; ---------------------------------------------------------------------------------------
;Like DrawText but also applies line wrapping if the specified text is more than width
Procedure WrapText(x.w, y.w, text.s, color.l, width.w)
  
  Protected limit.w, cut.w

  Repeat
    limit = 0
    If width <= 0 Or TextWidth(text) < width
      DrawText(x, y, text, color)
      Break
    Else
      Repeat : limit+1 : Until TextWidth(Left(text,limit)) >= width : cut=limit
      Repeat : cut-1 : Until Mid(text,cut,1)=" " Or Mid(text,cut,1)="-" Or cut=0
      If cut<=0 : cut=limit-1 : EndIf
      DrawText(x, y, Left(text, cut), color)
      ;WrapText(x, y+TextHeight(text), Right(text,Len(text)-cut), color, width)
      y+TextHeight(text)
      text = Right(text,Len(text)-cut)
      ;PrintN("^^^"+text+"$$$")
    EndIf
  ForEver
EndProcedure

; ---------------------------------------------------------------------------------------

Procedure TextSprite(text.s, color.l, MaxWidth.w = 0, Align.b = #ALIGN_LEFT)
  Protected spriteID.i, th.w
  Protected width.w, height.w, h_factor.f 
  Protected timg.i = CreateImage(#PB_Any,1,1)
  
  ;Did it fail?
  If Not IsImage(timg)
    ProcedureReturn #Null
  EndIf
  
  ;we need to scale down the text height under windows
  ;else we got humongous empty space between text lines
  CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    h_factor = 1.1/19
  CompilerEndIf
  
  ;Figure out the size of the text    
  StartDrawing(ImageOutput(timg))
  DrawingFont(FontID(MyFont))
  width = Max(1, TextWidth(text))
  th = TextHeight(text)
  th = th - (th * h_factor)
  height = Max(1, th)
  

  Protected limit.w, cut.w, yPos.w
  Structure ttype
    width.w
    yPos.w
    line$
  EndStructure

  Protected NewList linelist.ttype()

  Repeat
    limit = 0
    If Maxwidth <= 0 Or TextWidth(text) < Maxwidth
      AddElement(linelist())
      linelist()\line$ = text
      linelist()\yPos = yPos
      linelist()\width = TextWidth(text)
      If linelist()\width > width
        width = linelist()\width
      EndIf
      height = height + yPos 
      Break
    Else
      Repeat : limit+1 : Until TextWidth(Left(text,limit)) >= Maxwidth : cut=limit
      Repeat : cut-1 : Until Mid(text,cut,1)=" " Or Mid(text,cut,1)="-" Or cut=0
      If cut<=0 : cut=limit-1 : EndIf
      AddElement(linelist())
      linelist()\line$ = Left(text, cut)
      linelist()\yPos = yPos
      linelist()\width = TextWidth(linelist()\line$)
      If linelist()\width > width
        width = linelist()\width
      EndIf
      th = TextHeight(linelist()\line$)
      th = th - (th * h_factor)
      yPos+th
      text = Right(text,Len(text)-cut)
      ;PrintN("^^^"+text+"$$$")
    EndIf
  ForEver
  
  StopDrawing()
  FreeImage(timg)
  
  ;Create sprite
  spriteID = CreateSprite(#PB_Any, width, height, #PB_Sprite_AlphaBlending)
  If Not IsSprite(SpriteID)
    ProcedureReturn #Null
  EndIf
  
  
  ;Now draw it to a sprite
  StartDrawing(SpriteOutput(spriteID))
  Protected invert.b = #False
  If Red(color) + Green(color) + Blue(color) < 128
    invert = #True
    ;dark texts should use bright background
    Box(0,0,width,height,RGB(255,255,255))
    BackColor(RGB(255,255,255))
  Else
    Box(0,0,width,height,RGB(0,0,0))
    BackColor(RGB(0,0,0))
  EndIf
  DrawingFont(FontID(MyFont))
    Protected x.w
    ForEach linelist()
      Select Align
        Case #ALIGN_CENTER
          x = ( width - linelist()\width ) / 2
        Case #ALIGN_RIGHT
          x = width - linelist()\width
        Default ;ALIGN_LEFT
          x = 0
      EndSelect
      DrawText(x, linelist()\yPos, linelist()\line$, color)
    Next
    FreeList(linelist())
  StopDrawing()

  If invert
    TransparentSpriteColor(spriteID,RGB(255,255,255))
  Else
    TransparentSpriteColor(spriteID,RGB(0,0,0))
  EndIf
  
  ProcedureReturn spriteID
  
EndProcedure
; ---------------------------------------------------------------------------------------

Procedure ClearTextCache()
  
  ;Free all texture sprites
  ForEach StringCache()
    FreeSprite(StringCache())        
  Next
  
  ;Clear the map
  ClearMap(StringCache())
  
EndProcedure

; ---------------------------------------------------------------------------------------

Procedure TextCache(text.s, color.l = #PB_Default, MaxWidth.w = 0, Align.b = #ALIGN_LEFT)
  Protected spriteID.i
  Protected keystring.s 
  
  ;Use default color
  If color = #PB_Default
    color = MyColor
  EndIf
  
  ;Figure out if we have already cached it
  keystring = Str(color)+"$"+text+"%"+Str(MaxWidth)+Mid("xLCR",Align,1)+Str(MyFont)
  If Not FindMapElement(StringCache(), keystring)
    SpriteID = TextSprite(text, color, MaxWidth, Align)
    If IsSprite(SpriteID)
      StringCache(keystring) = SpriteID     ;Success!
    Else
      ProcedureReturn #Null               ;Failed!
    EndIf
  EndIf
  
  ProcedureReturn StringCache(keystring)
  
EndProcedure

; ---------------------------------------------------------------------------------------

Procedure MyDrawText(x.w,y.w,text.s,color.l = #PB_Default, MaxWidth.w = 0, Align.b = #ALIGN_LEFT)
  Protected SpriteID.i
  
  ;Nothing to do?
  If text = ""
    ProcedureReturn 0
  EndIf
  
  ;Make sure MaxWidth is valid
  If MaxWidth And MaxWidth < 32
    LOG_WARNING("MyDrawText requires minimum 32 pixel width, but " + Str(MaxWidth) + " was specified.")
    ProcedureReturn 0
  EndIf
  
  ;Use default color?
  If color = #PB_Default
    color = MyColor
  EndIf
  
  ;Get sprite ID (or generate sprite if needed)
  SpriteID = TextCache(text, color, MaxWidth, Align)
  
  ;Failed to generate sprite?
  If Not IsSprite(SpriteID)
    ProcedureReturn
  EndIf
  
  ;Center text at coordinates?
  If Align = #ALIGN_RIGHT
    x = x - SpriteWidth(SpriteID) ;right aligned
  ElseIf Align = #ALIGN_CENTER
    x = x - SpriteWidth(SpriteID)/2 ;centered
  EndIf
  
  ;Now draw it!
  DisplayTransparentSprite(SpriteID, x, y)
  
  ;Return height of sprite
  ProcedureReturn SpriteHeight(SpriteID)
  
EndProcedure

; ---------------------------------------------------------------------------------------

Procedure MyFrontColor(color.l)
  
  MyColor = color
  
EndProcedure

; ---------------------------------------------------------------------------------------
Procedure MyTextWidth(text.s)
  
  Protected spriteID.i
  spriteID = TextCache(text)
  ProcedureReturn SpriteWidth(spriteID)
  
EndProcedure

; ---------------------------------------------------------------------------------------
Procedure MyTextHeight(text.s, MaxWidth.w = 0)
  
  Protected spriteID.i
  spriteID = TextCache(text, MyColor, MaxWidth, #ALIGN_LEFT)
  ProcedureReturn SpriteHeight(spriteID)
  
EndProcedure

; ---------------------------------------------------------------------------------------
CompilerIf #DEBUG_SWITCH_NEW_LIGHTNING_ENGINE
  Global Dim DarknessLayer.b(#MATRIX_SIZE, #MATRIX_SIZE)
  
  Procedure InitializeDarkness()
    Protected i.w, j.w
    Protected x.w, y.w, xd.w, yd.w
    Protected Vision.b = PlayerGetVision() / 32
    
    ;Reset all darkness
    Dim DarknessLayer.b(#MATRIX_SIZE, #MATRIX_SIZE)
    
    ;Spread lightning
    For j = 1 To 8
      For i = 1 To Vision
        xd = neighbour(j)\x * i + #HALF_MATRIX_SIZE
        yd = neighbour(j)\y * i + #HALF_MATRIX_SIZE
        
        x = neighbour(j)\x * i + *CurrentPlayer\character_x
        y = neighbour(j)\y * i + *CurrentPlayer\character_y
        
        ;Set light level on this tile
        DarknessLayer(xd, yd) = 1 + Vision - i
        
        ;Diagonal tiles are 1 darker
        If j > 4
          DarknessLayer(xd, yd) - 1
        EndIf
        
        ;Does this tile block sight?
        If TileBlocksSight(x, y, *CurrentPlayer\InLevel)
          Break
        EndIf
      Next
    Next
    
    ;The player tile is always fully lighted
    DarknessLayer(#HALF_MATRIX_SIZE, #HALF_MATRIX_SIZE) = 10
    
  EndProcedure
CompilerEndIf

; ---------------------------------------------------------------------------------------

Procedure draw_mousepointer(x.w,y.w)
  
  If MouseInput\Enabled
    Protected sprite_x.w = *CurrentPlayer\Mousepointer
    Protected sprite_y.w = 0
    If sprite_x > 6
      sprite_y + 1
      sprite_x - 6
    EndIf
    ClipSprite(#SPRITE_MOUSEPOINTER, sprite_x*32-32, sprite_y*32, 32, 32)
    DisplayTransparentSprite(#SPRITE_MOUSEPOINTER, x, y)
  EndIf
  
EndProcedure

; ---------------------------------------------------------------------------------------

Procedure draw_plain_frame(draw_hline.w = 0)
  
  ; Rahmen zeichnen
  ClipSprite(#SPRITE_RAHMEN_OBEN2, 0, 0, 640, 17)
  DisplayTransparentSprite(#SPRITE_RAHMEN_OBEN2, 0, 0)
  ClipSprite(#SPRITE_RAHMEN_WAAGRECHT, 0, 0, 640, 17)
  If draw_hline > 0
    DisplayTransparentSprite(#SPRITE_RAHMEN_WAAGRECHT, 0, draw_hline)
  ElseIf draw_hline = 0 ; a common default
    DisplayTransparentSprite(#SPRITE_RAHMEN_WAAGRECHT, 0, 46)
  EndIf ;< 0 no extra horizontal line
  ClipSprite(#SPRITE_RAHMEN_UNTEN2, 0, 0, 640, 17)
  DisplayTransparentSprite(#SPRITE_RAHMEN_UNTEN2, 0, 463)
  ClipSprite(#SPRITE_RAHMEN_LINKS, 0, 0, 17, 480)
  DisplayTransparentSprite(#SPRITE_RAHMEN_LINKS, 0, 0)
  ClipSprite(#SPRITE_RAHMEN_RECHTS, 0, 0, 17, 480)
  DisplayTransparentSprite(#SPRITE_RAHMEN_RECHTS, 623, 0)
  
EndProcedure
; --------------------------------------------------------------------------------------

Procedure DrawSpellIcon(x.w, y.w, SpellID.w, SmallIcon.b = #False)
  Protected sprite_x.w = spells(SpellID)\Icon % 16
  Protected sprite_y.w = spells(SpellID)\Icon / 16
  
  If SmallIcon = 1 ;small icon
    ClipSprite(GetSmallSprite(#SPRITE_TILESET_SPELLS), sprite_x*17, sprite_y*17, 16, 16)
    DisplayTransparentSprite(GetSmallSprite(#SPRITE_TILESET_SPELLS), x, y)
  ElseIf SmallIcon = 2 ; gray icon
    ClipSprite(GetGrayscaleSprite(#SPRITE_TILESET_SPELLS), sprite_x*34, sprite_y*34, 32, 32)
    DisplayTransparentSprite(GetGrayscaleSprite(#SPRITE_TILESET_SPELLS), x, y)
  Else ;normal icon
    ClipSprite(#SPRITE_TILESET_SPELLS, sprite_x*34, sprite_y*34, 32, 32)
    DisplayTransparentSprite(#SPRITE_TILESET_SPELLS, x, y)
  EndIf
  
EndProcedure

; --------------------------------------------------------------------------------------
;Draw a single monster at the specified position
Procedure DrawMonster(x, y, offset_x.w, offset_y.w, *Monster.monster_type, SmallSprite.b = #False, DrawInvisible.b = #False)
  Protected SpriteID.i = monster(*Monster\number)\sprite
  Protected Width.w = 32
  Protected Height.w = 32
  Protected cWidth.w = 32
  Protected cHeight.w = 32
  Protected Visible.b
  Protected alpha.c = 255
  
  ;Draw in small format?
  If SmallSprite
    Width = 16
    Height = 16
    offset_x + 64
    offset_y + 64
    CompilerIf #PB_Compiler_OS = #PB_OS_Linux
      SpriteID = GetSizedSprite( SpriteID, 16, 16, #PB_Image_Raw )
      cWidth = 16
      cHeight = 16
    CompilerEndIf  
  EndIf
  
  ;Clip sprite if it is a big monster
  If *Monster\mainmonster
    ClipSprite(SpriteID, iAbs(*Monster\x - *Monster\mainmonster\x)*cWidth, iAbs(*Monster\y - *Monster\mainmonster\y)*cHeight, cWidth, cHeight)
  Else
    ClipSprite(SpriteID, 0, 0, cWidth * monster(*Monster\number)\MonsterSize\x, cHeight * monster(*Monster\number)\MonsterSize\y)
  EndIf
  
  ;Determine if monster is visible to the current player
  Visible = #True
  If Not DrawInvisible And MonsterHasTrait(*Monster\number,#MONSTERABILITY_UNSICHTBAR)
    If PlayerHasEnchantment(*CurrentPlayer, #SPELL_VIEW_INVISIBLE) Or PlayerHasEnchantment(*CurrentPlayer, #SPELL_GHOSTDANCE) Or *CurrentPlayer\SkillsKnown[#SKILL_MONSTER_SPUEREN]
      Visible = 1
      *Monster\flags = *Monster\flags | #MONSTERFLAG_DETECTED
    ElseIf *Monster\flags & #MONSTERFLAG_DETECTED
      alpha = 64
    Else 
      Visible = 0
    EndIf
  EndIf
  
  ; Invisible?
  If Visible
    
    ;Draw the monster
    CompilerIf #PB_Compiler_OS = #PB_OS_Windows
      If SmallSprite
        ZoomSprite(SpriteID, SpriteWidth(SpriteID)/2, SpriteHeight(SpriteID)/2)
      EndIf
    CompilerEndIf
    DisplayTransparentSprite(SpriteID, x*Width-64+offset_x, y*Height-64+offset_y, alpha)
    CompilerIf #PB_Compiler_OS = #PB_OS_Windows
      If SmallSprite
        ZoomSprite(SpriteID, #PB_Default, #PB_Default)
      EndIf
    CompilerEndIf
    
    
    ;Dont draw status in small sprite mode
    If Not SmallSprite
      
      ;Draw any special monster status as an overlay over the monster sprite  
      Select *Monster\status
        Case #MONSTERSTATUS_ALERT
          ClipSprite(#SPRITE_TILESET_MONSTERSTATUS, 0, 0, 8, 9)  ; Alert
          DisplayTransparentSprite(#SPRITE_TILESET_MONSTERSTATUS, x*32-64+offset_x+23, y*32-64+offset_y)
        Case #MONSTERSTATUS_SCHLAEFT
          ClipSprite(#SPRITE_TILESET_MONSTERSTATUS, 8, 0, 8, 9)  ; Sleeping
          DisplayTransparentSprite(#SPRITE_TILESET_MONSTERSTATUS, x*32-64+offset_x+23, y*32-64+offset_y)
        Case #MONSTERSTATUS_FREUND
          ClipSprite(#SPRITE_TILESET_MONSTERSTATUS, 16, 0, 8, 9)  ; Friend
          DisplayTransparentSprite(#SPRITE_TILESET_MONSTERSTATUS, x*32-64+offset_x+23, y*32-64+offset_y)
        Case #MONSTERSTATUS_BLIND
          ClipSprite(#SPRITE_TILESET_MONSTERSTATUS, 32, 0, 8, 9)  ; Blind
          DisplayTransparentSprite(#SPRITE_TILESET_MONSTERSTATUS, x*32-64+offset_x+23, y*32-64+offset_y)
        Case #MONSTERSTATUS_SCHWARM
          ClipSprite(#SPRITE_TILESET_FX, 0, 14*32, 32, 32)  ; Swarmed
          DisplayTransparentSprite(#SPRITE_TILESET_FX, x*32-64+offset_x, y*32-64+offset_y)
      EndSelect
      
      If *Monster\Poison
        ClipSprite(#SPRITE_TILESET_MONSTERSTATUS, 24, 0, 8, 9)  ; Poisoned
        DisplayTransparentSprite(#SPRITE_TILESET_MONSTERSTATUS, x*32-64+offset_x+1, y*32-64+offset_y)
      EndIf    
      
      If *Monster\Fear
        ClipSprite(#SPRITE_TILESET_MONSTERSTATUS, 40, 0, 7, 9)  ;Fear
        DisplayTransparentSprite(#SPRITE_TILESET_MONSTERSTATUS, x*32-64+offset_x+12, y*32-64+offset_y)
      EndIf    
      
      ;With monster lore we can see monster level and health bar
      If *CurrentPlayer\SkillsKnown[#SKILL_MONSTERKUNDE]
        Protected LifeFactor.f
        
        ;Big monster
        If monster(*Monster\number)\MonsterSize\y + monster(*Monster\number)\MonsterSize\x > 2
          Protected BarWidth.w
          
          ;Dont draw lifebar at the head of bigmonsters
          If Not *Monster\mainmonster
            ProcedureReturn
          EndIf
          
          ;Only draw lifebars on the bottom sprites
          If iAbs(*Monster\y - *Monster\mainmonster\y) < monster(*Monster\number)\MonsterSize\y-1
            ProcedureReturn
          EndIf
          
          ;Big lifebar
          BarWidth = 32*monster(*Monster\number)\MonsterSize\x
          SpriteID = GetSizedSprite(#SPRITE_HEALTHBAR, BarWidth, 4)
          
          ;Draw lifebar at bottom left monster
          offset_x - (*Monster\x - *Monster\mainmonster\x) * 32
          
          ;Draw empty healthbar first
          ClipSprite( GetGrayscaleSprite(SpriteID), 0, 0, BarWidth, 4 )
          DisplayTransparentSprite( GetGrayscaleSprite(SpriteID), x*32-64+offset_x, y*32-64+offset_y+28)
          
          ;Figure out how much life we have lost
          LifeFactor = (BarWidth / monster(*Monster\number)\life) * *Monster\mainmonster\hp
          
          ;Remaining Health bar
          If *Monster\mainmonster\hp > 0
            ClipSprite(SpriteID, 0, 0, LifeFactor, 4)
            DisplayTransparentSprite(SpriteID, x*32-64+offset_x, y*32-64+offset_y+28)
          EndIf
          
          ;Monster level
          MyDrawText(x*32-60+offset_x, y*32-64+offset_y+16, Str(monster(*Monster\number)\minlevel), RGB(255, 255, 255), 0, #ALIGN_CENTER)
          
          ;Normal monster
        Else
          ;Default lifebar
          SpriteID = #SPRITE_HEALTHBAR
          LifeFactor = (32 / monster(*Monster\number)\life) * *Monster\hp
          
          ;Draw empty healthbar first
          ClipSprite( GetGrayscaleSprite(SpriteID), 0, 0, 32, 2 )
          DisplayTransparentSprite( GetGrayscaleSprite(SpriteID), x*32-64+offset_x, y*32-64+offset_y+30)
          
          ;Remaining Health bar
          If *Monster\hp > 0
            ClipSprite(SpriteID, 0, 0, LifeFactor, 2)
            DisplayTransparentSprite(SpriteID, x*32-64+offset_x+2, y*32-64+offset_y+30)
          EndIf
          
          ;Monster level
          MyDrawText(x*32-60+offset_x, y*32-64+offset_y+16, Str(monster(*Monster\number)\minlevel), RGB(255, 255, 255), 0, #ALIGN_CENTER)
        EndIf
        
      EndIf
    EndIf
  EndIf
  
EndProcedure

; --------------------------------------------------------------------------------------
; radius is in pixels now not tiles
; will set all tiles in matix to 0 = total black, 3 = fully visible or
; 1 = at least 1 pixel is visible (border of light/darkness circle overlaps tile)
; 2 = half visible (enough inside radius to consider tile "visible" for targeting: archery,lore etc)
Procedure visibility_matrix(x_offset.b, y_offset.b,radius.i)
  Protected x.b, y.b
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  
  ;Reset matrix
  Global Dim matrix.w (#MATRIX_SIZE,#MATRIX_SIZE)
  
  ;Protected px.i = #HALF_MATRIX_SIZE - (x_offset/16)  ;if offset is over 16, then player is actually in
  ;Protected py.i = #HALF_MATRIX_SIZE - (y_offset/16)  ;next tile already
  Protected px.i = #HALF_MATRIX_SIZE - Abs(x_offset)
  Protected py.i = #HALF_MATRIX_SIZE - Abs(y_offset)
  
  Protected ppx.l = #HALF_MATRIX_SIZE*32 - 16 - x_offset ;player center position in pixels
  Protected ppy.l = #HALF_MATRIX_SIZE*32 - 16 - y_offset ;
  
  ;radius = radius + 15 ; because we draw a fade-out 15 pixels width
  
  Protected rsq.l = radius * radius ; for distance checks
  Protected rsq16.l = (radius+16) * (radius+16) ; for distance checks concerning binary visibility (status 2)
  Protected distance.l,delta_x.l,delta_y.l  ; for distance checks
  
  
  ;upper left quadrant, relevant point for radius is lower right corner of tile
  For x = 1 To px-1
    For y = 1 To py-1
      delta_x = ppx - (x-1)*32 ;check far corner
      delta_y = ppy - (y-1)*32
      distance = delta_x * delta_x + delta_y * delta_y
      If rsq > distance ; tile is completely visible
        matrix(x,y) = 3
      ElseIf rsq16 > distance ;tile completly visible if radius were 16 pixels larger?
        matrix(x,y) = 2 ; set as visible enough for targeting
      Else
        delta_x = ppx - x*32 ;check nearest corner
        delta_y = ppy - y*32
        distance = delta_x * delta_x + delta_y * delta_y
        If rsq > distance ; at least 1 pixels is visible
          matrix(x,y) = 1
        EndIf
      EndIf
    Next
  Next
  
  ;upper right quadrant, relevant point for radius is lower left corner of tile
  For x = px+1 To #MATRIX_SIZE
    For y = 1 To py-1
      delta_x = ppx - (x)*32 ;check far corner
      delta_y = ppy - (y-1)*32
      distance = delta_x * delta_x + delta_y * delta_y
      If rsq > distance ; tile is completely visible
        matrix(x,y) = 3
      ElseIf rsq16 > distance ;tile completly visible if radius were 16 pixels larger?
        matrix(x,y) = 2 ; set as visible enough for targeting
      Else
        delta_x = ppx - (x-1)*32 ;check nearest corner
        delta_y = ppy - y*32
        distance = delta_x * delta_x + delta_y * delta_y
        If rsq > distance ; at least 1 pixels is visible
          matrix(x,y) = 1
        EndIf
      EndIf
    Next
  Next
  
  ;lower left quadrant, relevant point for radius is upper right corner of tile
  For x = 1 To px-1
    For y = py+1 To #MATRIX_SIZE
      delta_x = ppx - (x-1)*32 ;check far corner
      delta_y = ppy - (y)*32
      distance = delta_x * delta_x + delta_y * delta_y
      If rsq > distance ; tile is completely visible
        matrix(x,y) = 3
      ElseIf rsq16 > distance ;tile completly visible if radius were 16 pixels larger?
        matrix(x,y) = 2 ; set as visible enough for targeting
      Else
        delta_x = ppx - x*32 ;check nearest corner
        delta_y = ppy - (y-1)*32
        distance = delta_x * delta_x + delta_y * delta_y
        If rsq > distance ; at least 1 pixels is visible
          matrix(x,y) = 1
        EndIf
      EndIf
    Next
  Next
  
  ;lower right quadrant, relevant point for radius is upper left corner of tile
  For x = px+1 To #MATRIX_SIZE
    For y = py+1 To #MATRIX_SIZE
      delta_x = ppx - (x)*32 ;check far corner
      delta_y = ppy - (y)*32
      distance = delta_x * delta_x + delta_y * delta_y
      If rsq > distance ; tile is completely visible
        matrix(x,y) = 3
      ElseIf rsq16 > distance ;tile completly visible if radius were 16 pixels larger?
        matrix(x,y) = 2 ; set as visible enough for targeting
      Else
        delta_x = ppx - (x-1)*32 ;check nearest corner
        delta_y = ppy - (y-1)*32
        distance = delta_x * delta_x + delta_y * delta_y
        If rsq > distance ; at least 1 pixels is visible
          matrix(x,y) = 1
        EndIf
      EndIf
    Next
  Next
  
  ;line left of player
  y = py
  delta_y = ppy - y*32
  delta_y = delta_y * delta_y
  delta_y = ppy - (y-1)*32
  distance = delta_y * delta_y
  delta_y = Max(delta_y,distance) ;check both far corners to see which is further away
  For x = 1 To px-1
    delta_x = ppx - (x-1)*32
    delta_x = delta_x * delta_x
    If rsq > delta_x + delta_y
      matrix(x,y) = 3 ; tile is completely visible
    ElseIf rsq16 > delta_x + delta_y ;tile completly visible if radius were 16 pixels larger?
      matrix(x,y) = 2 ; set as visible enough for targeting
    Else ;check with the edge,not with border
      delta_x = ppx - x*32 ;so only x distance is needed
      If rsq > delta_x * delta_x
        matrix(x,y) = 1 ; at least 1 pixel is visible
      EndIf
    EndIf
  Next
  
  ;line right of player
  ; y and delta_y still the same
  For x = px+1 To #MATRIX_SIZE
    delta_x = ppx - (x)*32
    delta_x = delta_x * delta_x
    If rsq > delta_x + delta_y
      matrix(x,y) = 3 ; tile is completely visible
    ElseIf rsq16 > delta_x + delta_y ;tile completly visible if radius were 16 pixels larger?
      matrix(x,y) = 2 ; set as visible enough for targeting
    Else ;check with the edge,not with border
      delta_x = ppx - (x-1)*32 ;so only x distance is needed
      If rsq > delta_x * delta_x
        matrix(x,y) = 1 ; at least 1 pixels is visible
      EndIf
    EndIf
  Next
  
  ;line above player
  x = px
  delta_x = ppx - x*32
  delta_x = delta_x * delta_x
  delta_x = ppx - (x-1)*32
  distance = delta_x * delta_x
  delta_x = Max(delta_x,distance) ;check both far corners to see which is further away
  For y = 1 To py-1
    delta_y = ppy - (y-1)*32
    delta_y = delta_y * delta_y
    If rsq > delta_x + delta_y
      matrix(x,y) = 3 ; tile is completely visible
    ElseIf rsq16 > delta_x + delta_y ;tile completly visible if radius were 16 pixels larger?
      matrix(x,y) = 2 ; set as visible enough for targeting
    Else ;check with the edge,not with border
      delta_y = ppy - y*32 ;so only y distance is needed
      If rsq > delta_y * delta_y
        matrix(x,y) = 1 ; at least 1 pixels is visible
      EndIf
    EndIf
  Next
  
  ;line below player
  ; x and delta_x still the same
  For y = py+1 To #MATRIX_SIZE
    delta_y = ppy - (y)*32
    delta_y = delta_y * delta_y
    If rsq > delta_x + delta_y
      matrix(x,y) = 3 ; tile is completely visible
    ElseIf rsq16 > delta_x + delta_y ;tile completly visible if radius were 16 pixels larger?
      matrix(x,y) = 2 ; set as visible enough for targeting
    Else ;check with the edge,not with border
      delta_y = ppy - (y-1)*32 ;so only y distance is needed
      If rsq > delta_y * delta_y
        matrix(x,y) = 1 ; at least 1 pixels is visible
      EndIf
    EndIf
  Next
  
  ;finally tile with player on, puh!
  matrix(px,py) = 2 ;always at least partially visible
  If matrix(px-1,py-1) And matrix(px-1,py+1) And matrix(px+1,py-1) And matrix(px+1,py-1)
    matrix(px,py) = 3 ; all corner tiles in radius,thus tile fully visible
  EndIf
  
  ;create los information in matrix2
  los_matrix(*CurrentPlayer\character_x + Abs(x_offset), *CurrentPlayer\character_y + Abs(y_offset))
  
  ;mark outside legal borders and use los info from matrix2
  For x = 1 To #MATRIX_SIZE
    px = *CurrentPlayer\character_x-#HALF_MATRIX_SIZE+x
    
    For y = 1 To #MATRIX_SIZE
      py = *CurrentPlayer\character_y-#HALF_MATRIX_SIZE+y
      
      ;If px+1 >= 0 And py+1 >= 0 And px-1 <= *Level\Size And py-1 <= *Level\Size
      If ValidLevelBounds(px, py, *Level)
        If matrix2(x,y) > 15 ;too many of the 16 checkpoints are blocked?
          matrix(x,y) = 0 ; then mark tile as completely dark
        EndIf
        If *CurrentPlayer\SkillsKnown[#SKILL_ERDE_SPUEREN] And ( fields(GetTile(px, py, *Level)\Background)\block_walk Or GetTile(px, py, *Level)\Foreground = #FIELD_SECRET_DOOR )
          matrix(x,y) = 3 ; completely visible
        EndIf
      Else
        ;outside valid tile area
        If *CurrentPlayer\SkillsKnown[#SKILL_ERDE_SPUEREN]
          matrix(x,y) = 3 ; completely visible
        ElseIf matrix2(x,y) > 15
          matrix(x,y) = 0 ; completely dark
        EndIf
      EndIf
    Next
  Next
  
  
EndProcedure

; ---------------------------------------------------------------------------------------
;Render everything that happens in the dungeon
Procedure RenderScene(OffsetX.b = 0, OffsetY.b = 0)
  Shared frame
  Protected x.w, y.w, posX.w, posY.w
  Protected xDiff.w, yDiff.w
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  Protected *Tile.laby_tile
  Protected AlwaysVisible.b
  Protected vision.w = PlayerGetVision(*CurrentPlayer)
  
  
  ;Is everything visible?
  If *Level\Outdoor And Not *CurrentPlayer\SkillsKnown[#SKILL_KURZSICHTIG]
    AlwaysVisible = #True
  Else
    AlwaysVisible = #False
  EndIf
  If AlwaysVisible
    For x = 0 To #MATRIX_SIZE 
      For y = 0 To #MATRIX_SIZE 
        matrix.w (x,y) = 2
      Next y
    Next x
  Else
    ;Recalculate visibility
    If OffsetX Or OffsetY
      visibility_matrix(0, 0, vision+32)    
    Else
      visibility_matrix(0, 0, vision)    
    EndIf
  EndIf
  
  ;Clear scene area first
  ;ClipSprite(#SPRITE_CLEANER, 0, 0, 330, 330)
  ;DisplaySprite(#SPRITE_CLEANER, 20, 20)
  
  ;TODO: temporary fix that doesnt work... makes edges ugly while moving!
  If OffsetX < 0 Or OffsetY < 0
    xDiff = #MATRIX_SIZE
    yDiff = #MATRIX_SIZE
  Else
    xDiff = #MATRIX_SIZE-1
    yDiff = #MATRIX_SIZE-1
  EndIf
  
  ;Draw everything in sight
  For x = 1 To xDiff
    posX = *CurrentPlayer\character_x - #HALF_MATRIX_SIZE + x
    
    For y = 1 To yDiff
      
      ;Don't draw tiles that are not visible
      If Not AlwaysVisible And Not matrix(x, y)
        Continue
      EndIf
      
      posY = *CurrentPlayer\character_y - #HALF_MATRIX_SIZE + y
      
      ;Draw edges of the level
      If Not ValidLevelBounds(posX, posY, *Level)   
        DrawTile(0, *Level\WallType, x, y, OffsetX, OffsetY)       
        Continue
      EndIf
      
      ;Get pointer to tile
      *Tile = GetTile(posX, posY, *Level)
      
      ;enable visible fields on the automap
      If matrix(x,y) > 1
        SetAutomapTileExplored(posX, posY, *Level, 1)
      EndIf
      
      ;Draw the tile graphic
      DrawLevelTile(*Tile, x, y, OffsetX, OffsetY)
      
      ;Draw any item on this tile
      If *Tile\Item
        draw_item( *Tile\Item\ItemID, x, y, OffsetX, OffsetY, *CurrentPlayer\SkillsKnown[#SKILL_UNAUFMERKSAM])
      EndIf
      
      ;Monster on the tile?
      If *Tile\Monster
        DrawMonster(x, y, OffsetX, OffsetY, *Tile\Monster)
      EndIf
      
    Next y
  Next x
  
  ;Draw name labels on the world map
  If *Level\LevelType = #LEVELTYPE_WORLD_MAP
    For x = 1 To #MATRIX_SIZE
      For y = 1 To #MATRIX_SIZE
        posX = *CurrentPlayer\character_x - #HALF_MATRIX_SIZE + x
        posY = *CurrentPlayer\character_y - #HALF_MATRIX_SIZE + y      
        
        ;Is it a entrance to another level?
        If fields(GetTile(posX, posY, *Level)\Foreground)\LevelLink
          Protected DungeonID.w = *CurrentPlayer\Dungeon
          MyDrawText(176 + (posX-*CurrentPlayer\character_x)*32 + OffsetX, 150 + (posY-*CurrentPlayer\character_y)*32 + OffsetY, Game\DungeonList(DungeonID)\DungeonName, RGB(255, 255, 255), 0, #ALIGN_CENTER)
        EndIf
      Next y
    Next x
  EndIf
  
  ;draw darkness circle 
  RenderDarkness() 
  
  ;Draw everything with special senses/skills
  DrawScreenSpecial(OffsetX, OffsetY)
  
  ; other player's sprite has to be drawn after treasures are drawn
  ; otherwise players won't be able to see each other when standing on a treasure   
  
  If mouse_tile_x And *CurrentPlayer\right_mouse_modus
    ;show tile target cursor for skill targeting with right mouse button
    draw_item(#OBJECT_RAHMEN2, mouse_tile_x+1, mouse_tile_y+1, 0, 0)
  EndIf
  
  ;Draw each other player
  ForEach PlayerList()
    
    ;We draw the current player last
    If *CurrentPlayer = PlayerList()
      Continue
    EndIf
    
    ;Do not draw inactive players
    If *CurrentPlayer\Status <> #PLAYERSTATUS_ALIVE And *CurrentPlayer\Status <> #PLAYERSTATUS_PETRIFIED
      Continue
    EndIf
    
    
    ;Is the player on the screen?
    If PlayersOnSameLevel(PlayerList(), *CurrentPlayer) And IsOnScreen(PlayerList()\character_x, PlayerList()\character_y, *CurrentPlayer)
      x = 5 - *CurrentPlayer\character_x + PlayerList()\character_x
      y = 5 - *CurrentPlayer\character_y + PlayerList()\character_y
      DrawPlayer(PlayerList(), x*32, y*32, PlayerList()\face, OffsetX, OffsetY, 0)
    EndIf
    
  Next
  
  ;Draw the active player last to have that one on top
  DrawPlayer(*CurrentPlayer, 5*32, 5*32, *CurrentPlayer\face, 0, 0, frame)
  
  ;TODO: more of the temproary ugly fix!!!
  If OffsetX < 0 Or OffsetY < 0
    ClipSprite(#SPRITE_CLEANER, 0, 0, 352, 32)
    DisplayTransparentSprite(#SPRITE_CLEANER, 0, 352)
    ClipSprite(#SPRITE_CLEANER, 0, 0, 32, 384)
    DisplayTransparentSprite(#SPRITE_CLEANER, 352, 0)
  EndIf  
  
EndProcedure

; ---------------------------------------------------------------------------------------
Procedure RenderGUI( AllowQuickbar.b, SkipMessages.b, skip_effects.b = 0 )
  
  If Not *CurrentPlayer
    ProcedureReturn
  EndIf
  
  If *CurrentPlayer\show_buttons
    laby_rahmen()    
  Else
    laby_rahmen(2)
    ClipSprite(#SPRITE_CLEANER, 0, 0, 257, 16)
    DisplayTransparentSprite(#SPRITE_CLEANER, 367, 480-16)
  EndIf
  
  ; Display last few messages
  If Not SkipMessages
    DrawOldMessages()
  EndIf
  
  DrawPlayerStatus(skip_effects)
  If *CurrentPlayer\show_buttons
    show_buttons()
    ;Do mini button to hide buttons
    If DoButton(#BUTTON_MINIRIGHT, 640-16, 350, #PB_Key_U)
      *CurrentPlayer\show_buttons = #False
    EndIf
  Else
    keyboard_buttons()
    ;Do mini button to hide buttons
    If DoButton(#BUTTON_MINILEFT, 640-16, 350, #PB_Key_U)
      *CurrentPlayer\show_buttons = #True
    EndIf
  EndIf
  RenderQuickbar(*CurrentPlayer, AllowQuickbar)
EndProcedure 

; --------------------------------------------------------------------------------------------
;Render main screen with optinal buffer flipping
Procedure laby_screen( flipBuffer.b = #True, AllowQuickbar.b = #False )
  
  ;First clear sceen
  ClearScreen(0)
  
  ;Draw labyrinth
  RenderScene()
  
  ;Draw mainscreen GUI
  RenderGUI(AllowQuickbar, #False)
  
  ;Flip buffers if requested
  If flipBuffer
    end_screen()
  EndIf
  
EndProcedure


; --------------------------------------------------------------------------------------------

Procedure DrawLevelTile(*Tile.laby_tile, x.w, y.w, offset_x.w = 0, offset_y.w = 0)
  Protected Foreground.w = *Tile\Foreground
  Protected Background.w = *Tile\Background
  
  ;Hide stuff that is hidden and undetected
  If Foreground = #FIELD_HIDDEN_TREASURE Or (fields(Foreground)\IsTrap And *Tile\stat2 > -1)
    Foreground = 0
  ElseIf Foreground = #FIELD_SECRET_DOOR Or Foreground = #FIELD_ILLU_WALL_UNDETECTED
    Foreground = PlayerGetInLevel(*CurrentPlayer)\WallType
  EndIf
  
  DrawTile(Background, Foreground, x, y, offset_x, offset_y)
EndProcedure

; --------------------------------------------------------------------------------------------

;Render an single labyrinth tile
Procedure DrawTile(Background.a, Foreground.a, x.w, y.w, offset_x.w, offset_y.w, roomeditor.b = #False)
  Protected inhalt_x, inhalt_y
  Protected SpriteX.w, SpriteY.w
  
  ;Hide stuff that is hidden and undetected
  If Not roomeditor And Foreground
    If Foreground = #FIELD_HIDDEN_TREASURE
      Foreground = 0
    EndIf
    If Foreground = #FIELD_SECRET_DOOR Or Foreground = #FIELD_ILLU_WALL_UNDETECTED      
      Foreground = PlayerGetInLevel(*CurrentPlayer)\WallType
    EndIf
  EndIf
  
  ;Background first 
  If Background
    SpriteY = Background / 10
    SpriteX = Background % 10
    
    ClipSprite(#SPRITE_TILESET_LABYRINTH, SpriteX*32, SpriteY*32, 32, 32)
    DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, x*32-64+offset_x, y*32-64+offset_y)
  EndIf

  ;Then any foreground tile
  If Foreground
    SpriteY = Foreground / 10
    SpriteX = Foreground % 10
    
    ClipSprite(#SPRITE_TILESET_LABYRINTH, SpriteX*32, SpriteY*32, 32, 32)
    DisplayTransparentSprite(#SPRITE_TILESET_LABYRINTH, x*32-64+offset_x, y*32-64+offset_y)
  EndIf
  
EndProcedure

; ---------------------------------------------------------------------------------------

;Procedure to draw a single small tile (16x16 pixels)
Procedure DrawSmallTile(Background.a, Foreground.a, x.w, y.w, offset_x.b, offset_y.b, *Level.World)
  
  Protected sprite_x.w, sprite_y.w
  Protected SpriteID.i
  
  ;Hide hidden stuff
  If (Foreground = #FIELD_HIDDEN_TREASURE)
    Foreground = 0
  ElseIf (Foreground = #FIELD_SECRET_DOOR) Or (Foreground = #FIELD_ILLU_WALL_UNDETECTED)
    Foreground = *Level\WallType
  EndIf
  
  CompilerIf #PB_Compiler_OS = #PB_OS_Windows; And #PB_Compiler_Processor = #PB_Processor_x86 
    SpriteID = #SPRITE_TILESET_LABYRINTH
    Protected ff.i = 32
  CompilerElse
    SpriteID = GetSmallSprite(#SPRITE_TILESET_LABYRINTH)
    Protected ff.i = 16
  CompilerEndIf

  
  ;Draw background first
  If Background
    sprite_x = Background
    sprite_y = sprite_x / 10
    sprite_x = sprite_x % 10
    ClipSprite(SpriteID, sprite_x*ff, sprite_y*ff, ff, ff)
    CompilerIf #PB_Compiler_OS = #PB_OS_Windows; And #PB_Compiler_Processor = #PB_Processor_x86
      ZoomSprite(#SPRITE_TILESET_LABYRINTH, SpriteWidth(#SPRITE_TILESET_LABYRINTH)/2, SpriteHeight(#SPRITE_TILESET_LABYRINTH)/2)
    CompilerEndIf
    DisplayTransparentSprite(SpriteID, x*16+offset_x, y*16+offset_y)
  EndIf
  
  ;Draw foreground last
  If Foreground
    sprite_x = Foreground
    sprite_y = sprite_x / 10
    sprite_x = sprite_x % 10
    ClipSprite(SpriteID, sprite_x*ff, sprite_y*ff, ff, ff)
    CompilerIf #PB_Compiler_OS = #PB_OS_Windows; And #PB_Compiler_Processor = #PB_Processor_x86 
      ZoomSprite(#SPRITE_TILESET_LABYRINTH, SpriteWidth(#SPRITE_TILESET_LABYRINTH)/2, SpriteHeight(#SPRITE_TILESET_LABYRINTH)/2)
    CompilerEndIf
    DisplayTransparentSprite(SpriteID, x*16+offset_x, y*16+offset_y)
  EndIf
  
  ZoomSprite(#SPRITE_TILESET_LABYRINTH, #PB_Default, #PB_Default)

EndProcedure

; --------------------------------------------------------------------------------------

;Draw a single item
Procedure draw_item(name.w, x.w, y.w, offset_x.w, offset_y.w, unaware.b = 0, SmallSprite.b = #False)
  Protected sprite_x.w, sprite_y.w
  
  ; Pilze nicht mit Unaufmerksam
  If item(name)\type <> #ITEMTYPE_MUSHROOM Or Not unaware ;hide mushrooms if flaw selected
    ; Item zeichnen
    sprite_x = name - 1
    sprite_y = sprite_x / 16
    sprite_x = sprite_x % 16
    
    
    ClipSprite(#SPRITE_TILESET_ITEMS, sprite_x * 32, sprite_y * 32, 32, 32)
    If SmallSprite
      ZoomSprite(#SPRITE_TILESET_ITEMS, SpriteWidth(#SPRITE_TILESET_ITEMS)/2, SpriteHeight(#SPRITE_TILESET_ITEMS)/2) 
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, x*16+offset_x, y*16+offset_y)
    Else
      DisplayTransparentSprite(#SPRITE_TILESET_ITEMS, x*32-64+offset_x, y*32-64+offset_y)
    EndIf
    
  EndIf
  
EndProcedure

; --------------------------------------------------------------------------------------
Macro PlayerSpriteMacro()
  Protected SpriteID.i
  Protected ClipX.w, ClipY.w
  Protected ysize.w, yoff.w

   ;Is the character under water?
  If *Player\in_water
    ysize = 16
    yoff = 8
  Else
    ysize = 32
    yoff = 0
  EndIf

 ;Polymorphed?
  If PlayerHasCurse(*Player, #CURSE_CHICKEN)
    SpriteID = #SPRITE_TILESET_MONSTERANIM
    ClipX = face*32*2+frame*32
    ClipY = 1*32-32
  ElseIf PlayerHasEnchantment(*Player, #SPELL_BATSHAPE)
    ClipX = face*32*2+frame*32
    ClipY = 5*32-32
    ysize = 32
    yoff = 0
    SpriteID = #SPRITE_TILESET_MONSTERANIM
  ElseIf PlayerHasEnchantment(*Player, #SPELL_WOLFSHAPE)
    ClipX = face*32*2+frame*32
    ClipY = 3*32-32
    SpriteID = #SPRITE_TILESET_MONSTERANIM
  ElseIf PlayerHasEnchantment(*Player, #SPELL_BIRDSHAPE)
    ClipX = face*32*2+frame*32
    ClipY = 4*32-32
    ysize = 32
    yoff = 0
    SpriteID = #SPRITE_TILESET_MONSTERANIM
  ElseIf PlayerHasEnchantment(*Player, #SPELL_CATSHAPE) 
    ClipX = face*32*2+frame*32
    ClipY = 2*32-32
    SpriteID = #SPRITE_TILESET_MONSTERANIM
  ElseIf PlayerHasEnchantment(*Player, #SPELL_DRAGONSHAPE)
    ClipX = face*32*2+frame*32
    ClipY = 6*32-32
    SpriteID = #SPRITE_TILESET_MONSTERANIM
  Else  
    ;Normal
    If (*Player\creature_typ = #CREATURE_DOPPELGANGER) Or (*Player\creature_typ = 0) Or 
       (*Player\creature_typ = #CREATURE_COMPANION)
      ClipX = face*32*2+frame*32
      ClipY = *Player\Apperance*32
      SpriteID = #SPRITE_TILESET_CHARACTER
    Else
      ClipX = face*32*2+frame*32
      ClipY = *Player\Apperance*32
      SpriteID = #SPRITE_TILESET_MONSTERANIM
    EndIf
  EndIf
EndMacro ;PlayerSpriteMacro()
; --------------------------------------------------------------------------------------
Procedure DrawPlayer(*Player.character_data, x.w = 5*32, y.w = 5*32, face.b = -1, OffsetX.w = 0, OffsetY.w = 0, Frame.b = 0, SmallSprite.b = #False)
  Protected ClipWidth.w, ClipHeight.w
  
  ;Dont draw dead and inactive players (but petrified get still drawn)
  If *Player\Status <> #PLAYERSTATUS_ALIVE And *Player\Status <> #PLAYERSTATUS_PETRIFIED
    ProcedureReturn
  EndIf
  
  ;Charging?
  If face > -1
    If *Player\charge > 0 And Not SmallSprite
      draw_item(#OBJECT_CHARGE_UP -1 + *Player\charge, 2, 2, x+OffsetX, y+OffsetY)
    EndIf
  Else
    face = 2
  EndIf
  
  PlayerSpriteMacro()

  ;Small version?
  If SmallSprite
    CompilerIf #PB_Compiler_OS = #PB_OS_Windows; And #PB_Compiler_Processor = #PB_Processor_x86 
      ClipSprite(SpriteID, ClipX, ClipY, 32, ysize)
      ZoomSprite(SpriteID, SpriteWidth(SpriteID)/2, SpriteHeight(SpriteID)/2) 
    CompilerElse
      SpriteID = GetSmallSprite(SpriteID)
      ClipSprite(SpriteID, ClipX/2, ClipY/2, 16, ysize/2)
    CompilerEndIf

  Else
    ;Stoneskin or petrified? Then use the grayscale version of the sprite
    If PlayerHasEnchantment(*Player, #SPELL_STONESKIN) Or *Player\Status = #PLAYERSTATUS_PETRIFIED
      SpriteID = GetGrayscaleSprite(SpriteID)
    EndIf
    ;Now we know for sure which sprite we are going to use, so clip it!
    ClipSprite(SpriteID, ClipX, ClipY, 32, ysize)
  EndIf
  
  
  ;Now draw the player!
  If PlayerHasEnchantment(*Player, #SPELL_ETHERALNESS)
    DisplayTransparentSprite(SpriteID, x + OffsetX, y+yoff + OffsetY, 192, RGB(20,50,200) )
  ElseIf PlayerHasEnchantment(*Player, #SPELL_INVISIBILITY) = 1
    DisplayTransparentSprite(SpriteID, x + OffsetX, y+yoff + OffsetY, 128 )
  Else
    DisplayTransparentSprite(SpriteID, x + OffsetX, y+yoff + OffsetY)
  EndIf
  
  ;Illusionary effect
  If PlayerHasEnchantment(*Player, #SPELL_ILLUSION) And Not SmallSprite
    DisplayTransparentSprite(SpriteID, x-6 + OffsetX, y+yoff+6 + OffsetY, 192)
    DisplayTransparentSprite(SpriteID, x+6 + OffsetX, y+yoff-6 + OffsetY, 192)
    DisplayTransparentSprite(SpriteID, x-6 + OffsetX, y+yoff-6 + OffsetY, 192)
    DisplayTransparentSprite(SpriteID, x+6 + OffsetX, y+yoff+6 + OffsetY, 192)
  EndIf  
  
EndProcedure

; --------------------------------------------------------------------------------------
; This draws everything in the darkness if the player has the appropiate skills (sense monsters, sense earth, etc.)
Procedure DrawScreenSpecial(x_offset.b, y_offset.b)
  Shared frame
  Protected posX.w, posY.w
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  Protected *Item.item_type, *Monster.monster_type
  Protected x.b, y.b
  
  For y = 1 To #MATRIX_SIZE-1
    For x = 1 To #MATRIX_SIZE-1
      posX = *CurrentPlayer\character_x-#HALF_MATRIX_SIZE+x
      posY = *CurrentPlayer\character_y-#HALF_MATRIX_SIZE+y
      
      ;Get tile
      Protected tile.w = GetTileBackground(posX, posY, *Level)
      Protected Foreground.w = GetTileForeground(posX, posY, *Level)
      
      ;Earth sense
      If *CurrentPlayer\SkillsKnown[#SKILL_ERDE_SPUEREN]
        If fields(tile)\block_walk
          DrawTile(0, tile, x, y, x_offset, y_offset)
          Continue
        ElseIf Foreground = #FIELD_SECRET_DOOR
          DrawTile(*Level\walltype , 0, x, y, x_offset, y_offset)
          Continue
        EndIf
      EndIf
      
      
      ;draw specials fully, that are at least partially dark
      Protected monster_show.b = #False ;needed to prevent making monsters invisible on treasure/exit tiles
      
      
      If matrix(x,y) < 3
        *Item = GetTileItem(posX, posY, *Level)
        
        ;Spelunker reveals exit tile
        If *CurrentPlayer\SkillsKnown[#SKILL_SPELUNKER] And fields(Foreground)\LevelLink
          DrawTile(tile, Foreground, x, y, x_offset, y_offset)
          SetAutomapTileExplored(posX, posY, *Level, 1)
          monster_show = #True
        EndIf
        
        ;Akolyth reveals Sanctum and Altars
        If *CurrentPlayer\SkillsKnown[#SKILL_AKOLYTH] And (Foreground = #FIELD_SANKTUM Or Foreground = #FIELD_ALTAR)
          DrawTile(tile, Foreground, x, y, x_offset, y_offset)
          SetAutomapTileExplored(posX, posY, *Level, 1)
          monster_show = #True
        EndIf
        
        ;Treasure sense
        If *CurrentPlayer\SkillsKnown[#SKILL_SCHATZJAEGER] And (TileIsTreasure(posX, posY, *Level) Or *Item)
          ;Treasure hunter automatically find hidden treasure
          If Foreground = #FIELD_HIDDEN_TREASURE
            GetTile(posX, posY, *Level)\Foreground = #FIELD_HIDDEN_TREASURE2
            ScoreEvent(*CurrentPlayer, #SCORE_FOUND_HIDDEN_TREASURE)
            Foreground = #FIELD_HIDDEN_TREASURE2
          EndIf
          
          DrawTile(tile, Foreground, x, y, x_offset, y_offset) ;draw without background
          SetAutomapTileExplored(posX, posY, *Level, 1)
          
          If *Item
            draw_item( *Item\ItemID, x, y, x_offset, y_offset, *CurrentPlayer\SkillsKnown[#SKILL_UNAUFMERKSAM])
          EndIf
          
          monster_show = #True
        EndIf
        
        ;no need to show monsters on total black squares
        If matrix(x,y) = 0
          monster_show = #False        
        EndIf
        
        ;Items
        If *Item
          
          ;if tile is not total dark, we need to redraw any item
          If monster_show
            draw_item( *Item\ItemID, x, y, x_offset, y_offset, *CurrentPlayer\SkillsKnown[#SKILL_UNAUFMERKSAM])
            
            ;Herb lore reveals mushrooms, herbs and crysolites
          ElseIf (item(*Item\ItemID)\type = #ITEMTYPE_MUSHROOM Or *Item\ItemID = #OBJECT_KRAEUTER Or *Item\ItemID = #OBJECT_CRYSOLIT) And *CurrentPlayer\SkillsKnown[#SKILL_KRAEUTERKUNDE]
            draw_item( *Item\ItemID, x, y, x_offset, y_offset)
          EndIf
        EndIf
        
        ;Monster sense
        If *CurrentPlayer\SkillsKnown[#SKILL_MONSTER_SPUEREN] Or monster_show
          *Monster = GetTileMonster(posX, posY, *Level)
          If *Monster
            DrawMonster(x, y, x_offset, y_offset, *Monster)
          EndIf
        EndIf  
      EndIf
    Next
  Next
  
  
  ;Draw pack mule?
  If *CurrentPlayer\SkillsKnown[#SKILL_PACK_MULE]
    Protected xPos.w, yPos.w, direction.b, xWalk.w, yWalk.w
    
    ;Get our last position
    If iAbs(*CurrentPlayer\OldPosition\x - *CurrentPlayer\character_x) + iAbs(*CurrentPlayer\OldPosition\y - *CurrentPlayer\character_y) = 1
      xPos = 5 - *CurrentPlayer\character_x + *CurrentPlayer\OldPosition\x
      yPos = 5 - *CurrentPlayer\character_y + *CurrentPlayer\OldPosition\y
      
      ;Figure facing
      If *CurrentPlayer\character_x < *CurrentPlayer\OldPosition\x
        direction = 3 ; left
      ElseIf *CurrentPlayer\character_x > *CurrentPlayer\OldPosition\x
        direction = 1 ;right
      ElseIf *CurrentPlayer\character_y < *CurrentPlayer\OldPosition\y
        direction = 0 ;up
      Else
        direction = 2 ;down
      EndIf
      
      ;Is player moving? then mule needs to move as well!
      If x_offset <> 0 Or y_offset <> 0
        Select direction
          Case 0
            yWalk = -iAbs(x_offset + y_offset)
            
          Case 1
            xWalk = iAbs(x_offset + y_offset)
            
          Case 2
            yWalk = iAbs(x_offset + y_offset)
            
          Case 3
            xWalk = -iAbs(x_offset + y_offset)
        EndSelect
      EndIf
      
      ClipSprite(#SPRITE_TILESET_MONSTERANIM, direction*64 + 32*frame, 23*32, 32, 32)
      DisplayTransparentSprite(#SPRITE_TILESET_MONSTERANIM, xPos*32 + x_offset + xWalk, yPos*32 + y_offset + yWalk)      
      
      ;Simply "Teleport" us to the player
    Else
      ;ClipSprite(#SPRITE_TILESET_MONSTERANIM, *CurrentPlayer\face*64 + 32*frame, 23*32, 32, 32)
      ;DisplayTransparentSprite(#SPRITE_TILESET_MONSTERANIM, 5*32, 5*32 )      
    EndIf
    
    
  EndIf    
  
EndProcedure

; --------------------------------------------------------------------------------------

Procedure DrawBitmapFont(s.l, x.l, y.l, w.l, h.l, t.s, offset.w = 0)
  
  Protected a=0
  Repeat
    Protected b.c = PeekC(@t+a) 
    ClipSprite(s, (b-32)*w, offset, w, 11)
    DisplayTransparentSprite(s, x+a*w, y)
    a+1
  Until b = 0
  
EndProcedure


Procedure WrapBitmapFont(x.w, y.w, text.s, width.w)
  
  Protected limit.w, cut.w
  
  If width <= 0 Or Len(text)*6 < width
    DrawBitmapFont(#SPRITE_FONTS, x, y, 6, 11, text, 11)
  Else
    Repeat : limit+1 : Until Len(Left(text,limit))*6 >= width : cut=limit
    Repeat : cut-1 : Until Mid(text,cut,1)=" " Or Mid(text,cut,1)="-" Or cut=0
    If cut<=0 : cut=limit-1 : EndIf
    DrawBitmapFont(#SPRITE_FONTS, x, y, 6, 11, Left(text, cut), 11)
    WrapBitmapFont(x, y+11, Right(text,Len(text)-cut), width)
  EndIf
  
EndProcedure

; --------------------------------------------------------------------------------------

Procedure DrawButtonNotPressed(s.l, x.l, y.l, w.l, h.l, t.s)
  
  ClipSprite(#SPRITE_GREY_1, 0,0,Len(t)*w+10, 1)
  DisplayTransparentSprite(#SPRITE_GREY_1, x-6, y-6)
  ClipSprite(#SPRITE_GREY_2, 0,0,Len(t)*w+10, 1)
  DisplayTransparentSprite(#SPRITE_GREY_2, x-6, y-6)
  ClipSprite(#SPRITE_GREY_3, 0,0, 1,h)
  DisplayTransparentSprite(#SPRITE_GREY_3, x-6, y-6)
  ClipSprite(#SPRITE_GREY_2, 0,0,1,h)
  DisplayTransparentSprite(#SPRITE_GREY_2, x-6+Len(t)*w+10, y-6)
  ClipSprite(#SPRITE_GREY_3, 0,0,0,h)
  DisplayTransparentSprite(#SPRITE_GREY_3, x-6+Len(t)*w+10, y-6)
  DrawBitmapFont(s.l, x.l, y.l, w.l, h.l, t.s)
  
EndProcedure

; --------------------------------------------------------------------------------------

Procedure DrawButtonPressed(s.l, x.l, y.l, w.l, h.l, t.s)
  
  ClipSprite(#SPRITE_GREY_1, 0,0,Len(t)*w+10, h)
  DisplayTransparentSprite(#SPRITE_GREY_1, x-6, y-6)
  DrawBitmapFont(s.l, x.l, y.l, w.l, h.l, t.s)
  
EndProcedure

; --------------------------------------------------------------------------------------
;This makes the surroundings around the current active player dark depending on any
;light sources he or she may have
Procedure RenderDarkness() 
  Static lastVision.w = -1
  Static DarknessSprite.i
  Protected i.w
  
  ;Calculate how far wee can see
  Protected vision.w = PlayerGetVision(*CurrentPlayer)
  
  ;Infinite vision?
  Protected maxdist.l = (#HALF_MATRIX_SIZE-1) * 32 - 16 ;max distance ,both x and y, for furthest corner
  If vision*vision >= maxdist*maxdist*2 ;same as: vision >  sqrt(maxdist_x^2 + maxdist_y^2)   Pythagoras..
    ProcedureReturn
  EndIf
  
  
  ;Do we need to update the darkness sprite?
  If vision <> lastVision
    lastVision = vision
    If Not DarknessSprite : DarknessSprite = CreateSprite( #PB_Any, 352, 352, #PB_Sprite_AlphaBlending ) : EndIf    
    StartDrawing( SpriteOutput(darknessSprite) )
    DrawingMode(#PB_2DDrawing_AllChannels )
    Box(0, 0, 352, 352, RGBA(0, 0, 0, 255))
    For i = 0 To 14 Step 1
      Circle( 175, 175, vision-i, RGBA(0,0,0, (15-i)*16) )
    Next i
    Circle( 175, 175, vision - 15, RGBA(0, 0, 0, 0) )
    StopDrawing()
  EndIf
  
  ;Nightvision only gives a color hue
  ;   If skills(#SKILL_NACHTSICHT, *CurrentPlayer)\gewaehlt And *CurrentPlayer\light <= 1 And spell_active(#SPELL_LICHT) <= 1
  ;     DisplayRGBFilter(16, 15, 335, 335, 0, 0, 50)
  ;   EndIf
  
  ;Render the darkness
  DisplayTransparentSprite(darknessSprite, 0, 0)
  
  ProcedureReturn
  
EndProcedure


; --------------------------------------------------------------------------------------
Procedure DisplayDamage( offset_x.w, offset_y.w, amount.w, type.w )
  
  Protected color_x.b = 0 ,color_y.b = 7
  
  ;Figure out what color the damage type uses
  MyFrontColor(RGB(255,255,255))
  Select type
    Case #DAMAGE_TYPE_NORMAL ;gray
      color_x = 4
      color_y = 5
    Case #DAMAGE_TYPE_FIRE  ;red
      color_x = 0
    Case #DAMAGE_TYPE_ICE  ;dark blue
      color_x = 4
    Case #DAMAGE_TYPE_TRUE ;cyan
      MyFrontColor(RGB(0,0,0))
      color_x = 2
    Case #DAMAGE_TYPE_POISON,#DAMAGE_TYPE_INNER_POISON ;green
      color_x = 1
    Case #DAMAGE_TYPE_CRITICAL ;skull
      color_x = 3
    Case #DAMAGE_TYPE_LIGHTNING ;yellow
      MyFrontColor(RGB(0,0,0))
      color_x = 4
      color_y = 4
    Case #DAMAGE_TYPE_MAGIC,#DAMAGE_TYPE_BANISH  ;violet
      color_x = 4
      color_y = 6
  EndSelect
  
  ;Draw the coloured blood dot
  ClipSprite(#SPRITE_TILESET_PROJEKTILE, color_x*32, color_y*32, 32, 32)
  DisplayTransparentSprite(#SPRITE_TILESET_PROJEKTILE, 160+offset_x*32, 160+offset_y*32)
  
  ;write the damage in big letters (but not on critical hits)
  If type <> #DAMAGE_TYPE_CRITICAL
    Protected xx = 175 + offset_x*32
    Protected yy = 168 + offset_y*32
    MyDrawText(xx, yy, Str(amount), #PB_Default, 0, #ALIGN_CENTER)
  EndIf
  
  ;Now show it
  EndScreenDelay(Options\delay_animation)
  
EndProcedure

; -------------------------------------------------------------------------

Procedure Sternchen(x.w,y.w,stern.w)
  
  Shared frame
  Protected i.w, j.w
  Dim xsprites.w(20)
  Dim ysprites.w(20)
  Dim fsprites.w(20)
  Dim rsprites.w(20)
  
  For i=1 To 20
    xsprites(i)=0:ysprites(i)=0:fsprites(i)=-i-1:rsprites(i)=1
  Next
  For j=1 To 30
    RenderScene()
    For i=1 To 20
      fsprites(i)=fsprites(i)+rsprites(i)
      If fsprites(i)>=4
        rsprites(i)=-1
      EndIf
      If fsprites(i)=-1
        xsprites(i)=Random(32):ysprites(i)=Random(32):rsprites(i)=1
      EndIf
      If fsprites(i)>=0
        ClipSprite(#SPRITE_TILESET_STARS, fsprites(i)+stern*5, stern*9-9, 9, 9)
        DisplayTransparentSprite(#SPRITE_TILESET_STARS,x+xsprites(i)-5,y+ysprites(i)-5)
      EndIf
    Next
    EndScreenDelay(Options\delay_animation2/2)
  Next
  
EndProcedure


; --------------------------------------------------------------------------
Procedure DrawSkillIcon( x.w, y.w, SkillID.w, grey.b = 0 )
  
  Protected SpriteID.i = #SPRITE_TILESET_SKILLS
  Protected ClipX.i,ClipY.i
  
  Select SkillID
    Case #SKILL_KLETTERN
      ClipX = 34*0
      ClipY = 0
      
    Case #SKILL_PICK_POCKETS
      ClipX = 34*1
      ClipY = 0
      
    Case #SKILL_ALCHEMIE
      ClipX = 34*2
      ClipY = 0
      
    Case #SKILL_GIFTKENNTNIS
      ClipX = 34*3
      ClipY = 0
      
    Case #SKILL_SCHMIEDEKUNST
      ClipX = 34*4
      ClipY = 0
      
    Case #SKILL_PFEILMACHER
      ClipX = 34*5
      ClipY = 0
      
    Case #SKILL_ARCANE_SHOT
      ClipX = 34*5
      ClipY = 34*1
      
    Case #SKILL_THAUMATURGIE
      ClipX = 34*6
      ClipY = 0
      
    Case #SKILL_MYSTISCHE_ATTACKE
      ClipX = 34*7
      ClipY = 0
      
    Case #SKILL_KAMPFTECHNIKEN
      ClipX = 34*8
      ClipY = 0
      
    Case #SKILL_DISMISS
      ClipX = 34*9
      ClipY = 0
      
    Case #SKILL_ZAUBERWEBEN
      ClipX = 34*0
      ClipY = 34*1
      
    Case #SKILL_ZAUBERWEBEN_PLUS
      ClipX = 34*4
      ClipY = 34*1
      
    Case #SKILL_ZAUBERWEBEN_MINUS
      ClipX = 34*3
      ClipY = 34*1
      
    Case #SKILL_DIPLOMACY
      ClipX = 34*1
      ClipY = 34*1
      
    Case #SKILL_ARCANE_WRITINGS
      ClipX = 34*2
      ClipY = 34*1
      
    Case #SKILL_LEYKONTAKT
      ClipX = 34*6
      ClipY = 34*1
      
    Case #SKILL_HEILKUNDE
      ClipX = 34*7
      ClipY = 34*1
      
    Case #SKILL_SCHLEICHEN
      ClipX = 34*8
      ClipY = 34*1
      
    Case #SKILL_STURMANGRIFF
      ClipX = 34*9
      ClipY = 34*1
      
    Case #SKILL_BOGENSCHIESSEN
      ClipX = 34*1
      ClipY = 34*2
      
    Case #SKILL_MONSTERKUNDE
      ClipX = 34*0
      ClipY = 34*2
      
    Case #SKILL_FIGHTSTYLE_NORMAL To #SKILL_FIGHTSTYLE_RECKLESS_ATTACK
      SpriteID = #SPRITE_TILESET_NEGATIVE_EFFECTS
      Protected iconplace.i = 43 + SkillID - #SKILL_FIGHTSTYLE_NORMAL
      ClipX = (iconplace%10)*34
      ClipY = (iconplace/10)*34
      
    Case #SKILL_DRUNKEN_MASTER
      ClipX = 34*2
      ClipY = 34*2
      
    Case #SKILL_STERNENMAGIE
      ClipX = 34*0
      ClipY = 34*9
      SpriteID = #SPRITE_TILESET_SPELLS

    Case #SKILL_ILLUSIONSMAGIE
      ClipX = 34*0
      ClipY = 34*8
      SpriteID = #SPRITE_TILESET_SPELLS

    Case #SKILL_WARLOCK
      ClipX = 34*0
      ClipY = 34*10
      SpriteID = #SPRITE_TILESET_SPELLS

    Case #SKILL_WEISSE_MAGIE
      ClipX = 34*0
      ClipY = 34*14
      SpriteID = #SPRITE_TILESET_SPELLS

    Case #SKILL_SCHWARZE_MAGIE
      ClipX = 34*0
      ClipY = 34*3
      SpriteID = #SPRITE_TILESET_SPELLS

    Case #SKILL_FEUERMAGIE
      ClipX = 34*0
      ClipY = 34*6
      SpriteID = #SPRITE_TILESET_SPELLS

    Case #SKILL_WASSERMAGIE
      ClipX = 34*0
      ClipY = 34*15
      SpriteID = #SPRITE_TILESET_SPELLS

    Case #SKILL_ERDMAGIE
      ClipX = 34*0
      ClipY = 34*5
      SpriteID = #SPRITE_TILESET_SPELLS

    Case #SKILL_LUFTMAGIE
      ClipX = 34*0
      ClipY = 34*0
      SpriteID = #SPRITE_TILESET_SPELLS

    Case #SKILL_DRUIDENMAGIE
      ClipX = 34*0
      ClipY = 34*4
      SpriteID = #SPRITE_TILESET_SPELLS

    Case #SKILL_HEXEREI
      ClipX = 34*0
      ClipY = 34*13
      SpriteID = #SPRITE_TILESET_SPELLS

    Case #SKILL_HOHE_MAGIE
      ClipX = 34*0
      ClipY = 34*7
      SpriteID = #SPRITE_TILESET_SPELLS

    Case #SKILL_ZAUBERLIEDER
      ClipX = 34*0
      ClipY = 34*1
      SpriteID = #SPRITE_TILESET_SPELLS

;    Case #SKILL_ELEMENTARMAGIE
;    Case #SKILL_SCROLLORE
;    Case #SKILL_FREIE_MAGIE

    Case #SKILL_BESCHWOERER
      ClipX = 34*0
      ClipY = 34*12
      SpriteID = #SPRITE_TILESET_SPELLS

    Case #SKILL_TIME_MAGIC
      ClipX = 34*0
      ClipY = 34*11
      SpriteID = #SPRITE_TILESET_SPELLS
      
    Case #SKILL_VAMPIRISM
      ClipX = 34*15
      ClipY = 34*16
      SpriteID = #SPRITE_TILESET_SPELLS

    Default
      ProcedureReturn ;Don't draw
      
  EndSelect
  
  If grey
    SpriteID = GetGrayscaleSprite(SpriteID)
  EndIf
  ClipSprite(SpriteID, ClipX, ClipY, 32, 32)
  DisplayTransparentSprite(SpriteID, x, y)

EndProcedure

; --------------------------------------------------------------------------

Procedure DisplayFightingStyles()
  Protected xxx.w = 375
  Protected yyy.w = 400
  MyDrawText(xxx,yyy-20,GetString(skills(#SKILL_KAMPFTECHNIKEN)\hash + "_name" ),RGB(255,255,22)) 
  MyDrawText(xxx+40,yyy+8,GetString(skills(#SKILL_FIGHTSTYLE_NORMAL+*CurrentPlayer\style)\hash + "_name" ),RGB(255,255,22)) 
  
  Protected style_diff.w = 0
  Protected wait_release4.b
  
  ;wait release
  If (KeyboardPushed(#PB_Key_F) Or MouseInput\LeftButton) = 0
    wait_release4 = 1
  EndIf
  
  ;key control
  If KeyboardPushed(#PB_Key_F)  And wait_release4 = 1
    wait_release4 = 0
    style_diff = 1
  EndIf
  
  ; Links Button
  If MouseInput\x > xxx And MouseInput\x < xxx+32 And MouseInput\y > yyy And MouseInput\y < yyy+32
    ClipSprite(#SPRITE_TILESET_BUTTONS5, 3*32, 0, 31, 31)
    If MouseInput\LeftButton = 1 And Not MouseInput\LeftButton_wait_release
      MouseInput\LeftButton_wait_release = #True
      style_diff = -1
    EndIf 
  Else
    ClipSprite(#SPRITE_TILESET_BUTTONS5, 1*32, 0, 31, 31)
  EndIf 
  DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, xxx, yyy)
  
  ; Abstand
  xxx = xxx + 200
  
  ; Rechts Button
  If MouseInput\x > xxx And MouseInput\x < xxx+32 And MouseInput\y > yyy And MouseInput\y < yyy+32
    ClipSprite(#SPRITE_TILESET_BUTTONS5, 63, 0, 31, 31)
    If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
      MouseInput\LeftButton_wait_release = #True
      style_diff = 1
    EndIf
  Else
    ClipSprite(#SPRITE_TILESET_BUTTONS5, 0*32, 0, 31, 31)
  EndIf
  DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS5, xxx, yyy)
  
  ;Now change style
  ChangeFightingStyle( style_diff )
EndProcedure

Procedure BlackScreen()
  ;CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    ClearScreen(RGB(0,0,0))
  ;CompilerElse 
    MyBox(0,0,640,480,RGB(0,0,0))
  ;CompilerEndIf
EndProcedure
; IDE Options = PureBasic 6.30 (Linux - x64)
; CursorPosition = 286
; FirstLine = 262
; Folding = -----------
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
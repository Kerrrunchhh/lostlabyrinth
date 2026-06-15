;
; ------------------------------------------------------------
;
;   book.pbi
;   This file handles the reading of all books of the game
;
; ------------------------------------------------------------
;

Procedure AddChapter(Content$, Header$, ImageID.i = #Null)
  With library()
    Protected Index.w = ArraySize(\Pages()) + 1
    ReDim \Pages(Index)
    \Pages(Index)\header$ = Header$
    \Pages(Index)\content$ = Content$
    \Pages(Index)\Picture = ImageID
  EndWith
EndProcedure


; -------------------------------------------------------------------------------
Procedure LoadBook(File$)
  Protected FileID.i = 1
  Protected Text$, Header$, ImageID.i
  Static NewMap BookGraphics.i()
  
  ;Make sure file was loaded
  ReadFile(FileID, File$)
  If Not IsFile(FileID)
    LOG_WARNING("Could not open book file (" + File$ + ")")
    ProcedureReturn
  EndIf
  
  ;Add new book
  AddElement( library() )
  
  While( Not Eof(FileID))
    Protected FieldName$
    Protected Value$
    Protected Line$ = ReadString(FileID, #PB_UTF8)
    
    ;Comment?
    If Left(Line$, 1) = "#"
      Continue
    EndIf

    ;Split the string?
    If Left(Line$, 1) = "["
      FieldName$ = StringField(Line$, 1, " ")
      Value$ = Right( Line$, Len(Line$) - Len(FieldName$) - 1 )    
    Else
      FieldName$ = Line$
    EndIf
      
    ;Parse line
    Select UCase(FieldName$)
        
      ;Book name
      Case "[TITLE]:":
        library()\Name = Value$
        
      ;Book value
      Case "[VALUE]:"
        ;TODO book gold value
        
      ;Book graphic
      Case "[ICON]:"
        ;TODO book graphic
        
      ;New chapter
      Case "[CHAPTER_BEGIN]:"
        Header$ = Value$
        Text$ = ""
        ImageID = #Null
        
      ;Add image
      Case "[INSERT_IMAGE]:"
        If Not FindMapElement(BookGraphics(), Value$)
          ImageID = LoadImage(#PB_Any, "books/graphics/" + Value$)
          If IsImage(ImageID)
            BookGraphics(Value$) = ImageID
          Else
            LOG_WARNING("Could not load book image (" + "books/graphics/" + Value$ + ")")
          EndIf
        EndIf
        ImageID = BookGraphics(Value$)
        
      ;Commit chapter
      Case "{END}"
        AddChapter(Text$, Header$, ImageID)
        
      ;Next page
      Case "{NEXT_PAGE}"
        AddChapter(Text$, Header$, ImageID)
        Header$ = ""
        Text$ = ""
        ImageID = 0
        
      ;Everything else is text
      Default
        Text$ + Line$
        
    EndSelect
    
  Wend
  
  ;Make sure book always has even number of pages (insert empty page if needed)
  If ArraySize(library()\Pages()) & 1
    AddChapter("", "", #Null)
  EndIf
  
  ;Finished!
  CloseFile(FileID)
  
EndProcedure

; -------------------------------------------------------------------------------
Procedure init_library()
  ClearList(library())  

  LoadBook("languages/"+Translations(language)\ID$+"/labyrinth.txt") ; 0
  LoadBook("languages/"+Translations(language)\ID$+"/monsters.txt") ; 1

EndProcedure

; -------------------------------------------------------------------------------

Procedure render_book_content(actual_page.w)
  
  Protected SpriteID.i = CreateSprite( #PB_Any, 640, 480, #PB_Sprite_AlphaBlending )
  Protected page_1_startingline.w, page_2_startingline.w

  page_1_startingline = 50
  page_2_startingline = 50

  With library()
    StartDrawing( SpriteOutput(SpriteID) )
    DrawingMode(#PB_2DDrawing_AllChannels)

    Box(0,0,640,480,RGBA(0,0,0,0))    ; transparent background (TransparentSpriteColor does not work with AlphaBlending sprites on PB 6.30 Linux)

    ;Draw chapter name
    DrawingFont(FontID(LargeFont))
    FrontColor(RGBA(0,0,0,255))
    BackColor(RGBA(0,0,0,0))
    If \Pages(actual_page)\header$
      DrawText(75, page_1_startingline, \Pages(actual_page)\header$)
      page_1_startingline + 25
    EndIf
    If \Pages(actual_page+1)\header$
      DrawText(330, page_2_startingline, \Pages(actual_page+1)\header$)
      page_2_startingline + 25
    EndIf

    ;Draw chapter content
    DrawingFont(FontID(SmallFont))
    WrapText(75,page_1_startingline, \Pages(actual_page)\content$, RGBA(0,0,10,255), 220)
    WrapText(330,page_2_startingline, \Pages(actual_page+1)\content$, RGBA(0,0,10,255),220)
    
    ;Draw images on page (if any)
    Protected ImageID.i
    
    If IsImage(\Pages(actual_page)\Picture)
      ImageID = \Pages(actual_page)\Picture
      DrawAlphaImage(ImageID(ImageID), 75, 450-ImageHeight(ImageID))
    EndIf
    If IsImage(\Pages(actual_page+1)\Picture)
      ImageID = \Pages(actual_page+1)\Picture
      DrawAlphaImage(ImageID(ImageID), 330, 450-ImageHeight(ImageID))
    EndIf
    
    ;Page numbers
    DrawText(75, 430, Str(actual_page))
    DrawText(530, 430, Str(actual_page+1))
    
    StopDrawing()
  EndWith
  
  
  ProcedureReturn SpriteID
  
EndProcedure

; -------------------------------------------------------------------------------

Procedure display_page(frame_nr.i, LeftPage.i, RightPage.i)
  
  ClearScreen(0)
  
  ;display book
  ClipSprite(#SPRITE_BOOK_BACK, 0, 0, 640, 480)
  DisplayTransparentSprite(#SPRITE_BOOK_BACK, 0, 0)
  
  ;render left side
  ClipSprite(LeftPage, 0, 0, 320, 480)
  DisplayTransparentSprite(LeftPage, 0, 0)
  
  ;render right side
  ClipSprite(RightPage, 320, 0, 320, 480)
  DisplayTransparentSprite(RightPage, 320, 0)
  
  ;animate the page flip
  Select(frame_nr)
    Case 1
      ClipSprite(#SPRITE_BOOK_01, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_01, 0, 0)
    Case 2:
      ClipSprite(#SPRITE_BOOK_02, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_02, 0, 0)
    Case 3:
      ClipSprite(#SPRITE_BOOK_03, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_03, 0, 0)
    Case 4:
      ClipSprite(#SPRITE_BOOK_04, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_04, 0, 0)
    Case 5:
      ClipSprite(#SPRITE_BOOK_05, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_05, 0, 0)
    Case 6:
      ClipSprite(#SPRITE_BOOK_06, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_06, 0, 0)
    Case 7:
      ClipSprite(#SPRITE_BOOK_07, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_07, 0, 0)
    Case 8:
      ClipSprite(#SPRITE_BOOK_08, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_08, 0, 0)
    Case 9:
      ClipSprite(#SPRITE_BOOK_09, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_09, 0, 0)
    Case 10:
      ClipSprite(#SPRITE_BOOK_10, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_10, 0, 0)
    Case 11:
      ClipSprite(#SPRITE_BOOK_11, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_11, 0, 0)
    Case 12:
      ClipSprite(#SPRITE_BOOK_12, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_12, 0, 0)
    Case 13:
      ClipSprite(#SPRITE_BOOK_13, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_13, 0, 0)
    Case 14:
      ClipSprite(#SPRITE_BOOK_14, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_14, 0, 0)
    Case 15:
      ClipSprite(#SPRITE_BOOK_15, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_15, 0, 0)
    Case 16:
      ClipSprite(#SPRITE_BOOK_16, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_16, 0, 0)
    Case 17:
      ClipSprite(#SPRITE_BOOK_17, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_17, 0, 0)
    Case 18:
      ClipSprite(#SPRITE_BOOK_18, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_18, 0, 0)
    Case 19:
      ClipSprite(#SPRITE_BOOK_19, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_19, 0, 0)
    Case 20:
      ClipSprite(#SPRITE_BOOK_20, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_20, 0, 0)
    Case 21:
      ClipSprite(#SPRITE_BOOK_21, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_21, 0, 0)
    Case 22:
      ClipSprite(#SPRITE_BOOK_22, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_22, 0, 0)
    Case 23:
      ClipSprite(#SPRITE_BOOK_23, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_23, 0, 0)
    Case 24:
      ClipSprite(#SPRITE_BOOK_24, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_24, 0, 0)
    Case 25:
      ClipSprite(#SPRITE_BOOK_25, 0, 0, 640, 480)
      DisplayTransparentSprite(#SPRITE_BOOK_25, 0, 0)
  EndSelect
  
  ;Finished with this frame
  EndScreenDelay(15)
  
EndProcedure

; -------------------------------------------------------------------------------

Procedure read_book(actual_book.w)
  
  Protected done_reading.b = #False, actual_page.w = 1
  Protected i.w, FlipLeft.b, FlipRight.b
  Protected MinFrameTime.w = Options\MinFrameTime
  If IsWindow(MainWindowID)
    MinFrameTime = 0 ;only required for full screen mode
  EndIf
  LOG_DEBUG("MinFrameTime:"+Str(MinFrameTime))

  ;Get pointer to the book we are reading
  SelectElement(library(), actual_book)
  
  ;Play book music
  LabyPlayMusic(#MUSIC_HALLSOFTHEUNDEAD)
  
  ;Precache all book pages
  Protected Dim PageCache.i(0)  
  For i = 1 To ArraySize( library()\Pages() ) Step 2
    ;Increase array size by 1
    ReDim PageCache(ArraySize(PageCache()) + 1)
    
    ;Render that page and save it in the cache
    PageCache(ArraySize(PageCache())) = render_book_content(i)
  Next
  
  MouseInput\LeftButton_wait_release = #True

  Repeat
    If Not ReadInput() : Continue : EndIf
    
    If something_changed
      Protected endtime.i = ElapsedMilliseconds() + MinFrameTime
      ClearScreen(0)
      
      ;display book
      DisplayTransparentSprite(#SPRITE_BOOK_BACK, 0, 0)
      
      ;display booktext
      ClipSprite(PageCache(actual_page), 0, 0, 640, 480)
      DisplayTransparentSprite(PageCache(actual_page), 0, 0)
      
      ; #PB_Key_Right, #PB_Key_Space, #PB_Key_Return
      If LabyKeyPressed(#PB_Key_Space) Or LabyKeyPressed(#PB_Key_Right) Or LabyKeyPressed(#PB_Key_Return)
        If actual_page+1 <= ArraySize(PageCache())
          FlipRight = #True
        EndIf
      EndIf
      
      ; #PB_Key_Left
      If LabyKeyPressed(#PB_Key_Left)
        If actual_page > 1
          FlipLeft = #True
        EndIf
      EndIf
      
      ; #PB_Key_Down, #PB_Key_Up, #PB_Key_Escape
      If LabyKeyPressed(#PB_Key_Down) Or LabyKeyPressed(#PB_Key_Up) Or LabyKeyPressed(#PB_Key_Escape)
        done_reading = #True
      EndIf
      
      
      If MouseInput\x >= 0 And MouseInput\y >= 0 ;mouse is actually over the window?
      ; left?
      If MouseInput\x < #BORDERSIZE And MouseInput\y > #BORDERSIZE And MouseInput\y < 480-#BORDERSIZE
        If actual_page > 1
          ClipSprite(#SPRITE_POINTER, 1*80, 0, 80, 80)
          DisplayTransparentSprite(#SPRITE_POINTER, MouseInput\x, MouseInput\y)
          If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
            MouseInput\LeftButton_wait_release = #True
            FlipLeft = #True
          EndIf
        Else
          ClipSprite(#SPRITE_MOUSEPOINTER, 0, 0, 32, 32)
          DisplayTransparentSprite(#SPRITE_MOUSEPOINTER, MouseInput\x, MouseInput\y)
        EndIf
        
        ; right ?
      ElseIf MouseInput\x > 640-#BORDERSIZE And MouseInput\y > #BORDERSIZE And MouseInput\y < 480-#BORDERSIZE
        If actual_page+1 <= ArraySize(PageCache())
          ClipSprite(#SPRITE_POINTER, 3*80, 0, 80, 80)
          DisplayTransparentSprite(#SPRITE_POINTER, MouseInput\x, MouseInput\y)
          If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
            MouseInput\LeftButton_wait_release = #True
            FlipRight = #True
          EndIf
        Else
          ClipSprite(#SPRITE_MOUSEPOINTER, 0, 0, 32, 32)
          DisplayTransparentSprite(#SPRITE_MOUSEPOINTER, MouseInput\x, MouseInput\y)
        EndIf
        
        ; up ?
      ElseIf MouseInput\x > #BORDERSIZE And MouseInput\x < 640-#BORDERSIZE And MouseInput\y <= #BORDERSIZE
        ClipSprite(#SPRITE_POINTER, 2*80, 0, 80, 80)
        DisplayTransparentSprite(#SPRITE_POINTER, MouseInput\x, MouseInput\y)
        If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
          MouseInput\LeftButton_wait_release = #True
          done_reading = #True
        EndIf
        
        ; down ?
      ElseIf MouseInput\x > 40 And MouseInput\x < 640-#BORDERSIZE And MouseInput\y > 480-#BORDERSIZE
        ClipSprite(#SPRITE_POINTER, 0, 0, 80, 80)
        DisplayTransparentSprite(#SPRITE_POINTER, MouseInput\x, MouseInput\y)
        If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
          MouseInput\LeftButton_wait_release = #True
          done_reading = #True
        EndIf
      Else
        ClipSprite(#SPRITE_MOUSEPOINTER, 0, 0, 32, 32)
        DisplayTransparentSprite(#SPRITE_MOUSEPOINTER, MouseInput\x, MouseInput\y)
      EndIf
      EndIf ;mouse IS over the window
      
      ;Flip page to the left?
      If FlipLeft
        LabyPlaySound(#SOUND_PAGEFLIP2)
        
        For i = 25 To 1 Step -1
          display_page(i, PageCache(actual_page-1), PageCache(actual_page))
        Next
        
        actual_page - 1
        FlipLeft = #False
      EndIf
      
      ;Flip page to the right?
      If FlipRight
        LabyPlaySound(#SOUND_PAGEFLIP)
        
        For i = 1 To 25 Step 1
          display_page(i, PageCache(actual_page), PageCache(actual_page+1))
        Next
        
        actual_page + 1
        FlipRight = #False
      EndIf
      
      CompilerIf #PB_Compiler_OS = #PB_OS_Linux 
        Protected acttime.i = ElapsedMilliseconds()
        If endtime - acttime > 0
          Delay(endtime - acttime)
        EndIf
      CompilerEndIf
      end_screen(3)
    EndIf
    
  Until done_reading
  
  
  ;Free book cache
  For i = 1 To ArraySize(PageCache())
    FreeSprite( PageCache(i) )
  Next
  FreeArray(PageCache())
  
EndProcedure
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 429
; FirstLine = 391
; Folding = --
; EnableXP
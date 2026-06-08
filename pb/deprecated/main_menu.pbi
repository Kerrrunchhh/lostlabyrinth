Procedure CreateBuffer(show_languages.b, show_select_gamemode.b)

  Protected bufferID.i = CreateSprite( #PB_Any, 640, 480 )
  Protected Architecture$
  
  CompilerIf #PB_Compiler_Processor = #PB_Processor_x86
    Architecture$ = " (32-bit) "
  CompilerElse
    Architecture$ = " (64-bit) "
  CompilerEndIf

   StartDrawing( SpriteOutput(bufferID) )
      DrawingMode(#PB_2DDrawing_Transparent)
      DrawingFont(FontID(0))


      Protected t.s = "Version: " + #PROGRAMVERSION + Architecture$ + "- " + #LASTCHANGE
      FrontColor(RGB(50,50,50))
      DrawText(#POS_START+280-TextWidth(t)/2+1, 220+1, t)
      DrawText(#POS_START+280-TextWidth(t)/2-1, 220-1, t)
      DrawText(#POS_START+280-TextWidth(t)/2+1, 220-1, t)
      DrawText(#POS_START+280-TextWidth(t)/2-1, 220+1, t)
      FrontColor(RGB(255,255,255))
      DrawText(#POS_START+280-TextWidth(t)/2, 220, t)

      t = "http://www.lostlabyrinth.com"
      FrontColor(RGB(50,50,50))
      DrawText(#POS_START+280-TextWidth(t)/2+1, 240+1, t)
      DrawText(#POS_START+280-TextWidth(t)/2-1, 240-1, t)
      DrawText(#POS_START+280-TextWidth(t)/2+1, 240-1, t)
      DrawText(#POS_START+280-TextWidth(t)/2-1, 240+1, t)
      FrontColor(RGB(255,255,255))
      DrawText(#POS_START+280-TextWidth(t)/2, 240, t)

      t = "Authors:"
      FrontColor(RGB(50,50,50))
      DrawText(#POS_START+280-TextWidth(t)/2+1, 270+1, t)
      DrawText(#POS_START+280-TextWidth(t)/2-1, 270-1, t)
      DrawText(#POS_START+280-TextWidth(t)/2+1, 270-1, t)
      DrawText(#POS_START+280-TextWidth(t)/2-1, 270+1, t)
      FrontColor(RGB(255,255,255))
      DrawText(#POS_START+280-TextWidth(t)/2, 270, t)

      t = "Markus Döbele (Lead Programmer)"
      FrontColor(RGB(50,50,50))
      DrawText(#POS_START+280-TextWidth(t)/2+1, 290+1, t)
      DrawText(#POS_START+280-TextWidth(t)/2-1, 290-1, t)
      DrawText(#POS_START+280-TextWidth(t)/2+1, 290-1, t)
      DrawText(#POS_START+280-TextWidth(t)/2-1, 290+1, t)
      FrontColor(RGB(255,255,255))
      DrawText(#POS_START+280-TextWidth(t)/2, 290, t)

      t = "Bernd Edler (Programming)"
      FrontColor(RGB(50,50,50))
      DrawText(#POS_START+280-TextWidth(t)/2+1, 310+1, t)
      DrawText(#POS_START+280-TextWidth(t)/2-1, 310-1, t)
      DrawText(#POS_START+280-TextWidth(t)/2+1, 310-1, t)
      DrawText(#POS_START+280-TextWidth(t)/2-1, 310+2, t)
      FrontColor(RGB(255,255,255))
      DrawText(#POS_START+280-TextWidth(t)/2, 310, t)

      t = "Johan Jansen (Programming)"
      FrontColor(RGB(50,50,50))
      DrawText(#POS_START+280-TextWidth(t)/2+1, 330+1, t)
      DrawText(#POS_START+280-TextWidth(t)/2-1, 330-1, t)
      DrawText(#POS_START+280-TextWidth(t)/2+1, 330-1, t)
      DrawText(#POS_START+280-TextWidth(t)/2-1, 330+2, t)
      FrontColor(RGB(255,255,255))
      DrawText(#POS_START+280-TextWidth(t)/2, 330, t)

      t = "Richard Braakman (Programming - Compiler)"
      FrontColor(RGB(50,50,50))
      DrawText(#POS_START+280-TextWidth(t)/2+1, 350+1, t)
      DrawText(#POS_START+280-TextWidth(t)/2-1, 350-1, t)
      DrawText(#POS_START+280-TextWidth(t)/2+1, 350-1, t)
      DrawText(#POS_START+280-TextWidth(t)/2-1, 350+1, t)
      FrontColor(RGB(255,255,255))
      DrawText(#POS_START+280-TextWidth(t)/2, 350, t)

      FrontColor(RGB(50,50,50))
      DrawText(#POS_START+20-TextWidth(message_text(106, language))/2+1, #POS_Y+50+1, message_text(106, language))
      DrawText(#POS_START+20-TextWidth(message_text(106, language))/2-1, #POS_Y+50-1, message_text(106, language))
      DrawText(#POS_START+20-TextWidth(message_text(106, language))/2+1, #POS_Y+50-1, message_text(106, language))
      DrawText(#POS_START+20-TextWidth(message_text(106, language))/2-1, #POS_Y+50+1, message_text(106, language))
      FrontColor(RGB(255,255,255))
      DrawText(#POS_START+20-TextWidth(message_text(106, language))/2, #POS_Y+50, message_text(106, language))
      
      FrontColor(RGB(50,50,50))
      DrawText(#POS_START+16-TextWidth("(S)")/2+1,#POS_Y+65+1,"(S)")
      DrawText(#POS_START+16-TextWidth("(S)")/2-1,#POS_Y+65-1,"(S)")
      DrawText(#POS_START+16-TextWidth("(S)")/2+1,#POS_Y+65-1,"(S)")
      DrawText(#POS_START+16-TextWidth("(S)")/2-1,#POS_Y+65+1,"(S)")
      FrontColor(RGB(255,255,255))
      DrawText(#POS_START+16-TextWidth("(S)")/2,#POS_Y+65,"(S)")
      
      CompilerIf #EXTENDED_VERSION And #DEBUG_SWITCH_NETWORK_ENABLED
        If show_select_gamemode = 0
           DrawText(#POS_Start+14, #POS_Y-10, "^")
        Else
           DrawText(#POS_Start+20-TextWidth(message_text(1033,language))/2, #POS_Y-20, message_text(1033,language))
           DrawText(#POS_Start+20-TextWidth(message_text(1034,language))/2, #POS_Y-20-60, message_text(1034,language))
           DrawText(#POS_Start+20-TextWidth(message_text(1035,language))/2, #POS_Y-20-120, message_text(1035,language))
        EndIf
      CompilerEndIf
      
      FrontColor(RGB(50,50,50))
      DrawText(#POS_languages+20-TextWidth(message_text(#nachrichten_languages+language, language))/2+1, #POS_Y+50+1, message_text(#nachrichten_languages+language, language))
      DrawText(#POS_languages+20-TextWidth(message_text(#nachrichten_languages+language, language))/2-1, #POS_Y+50-1, message_text(#nachrichten_languages+language, language))
      DrawText(#POS_languages+20-TextWidth(message_text(#nachrichten_languages+language, language))/2+1, #POS_Y+50-1, message_text(#nachrichten_languages+language, language))
      DrawText(#POS_languages+20-TextWidth(message_text(#nachrichten_languages+language, language))/2-1, #POS_Y+50+1, message_text(#nachrichten_languages+language, language))
      FrontColor(RGB(255,255,255))
      DrawText(#POS_languages+20-TextWidth(message_text(#nachrichten_languages+language, language))/2, #POS_Y+50, message_text(#nachrichten_languages+language, language))
      
      FrontColor(RGB(50,50,50))
      DrawText(#POS_languages+16-TextWidth("(L)")/2+1,#POS_Y+65+1,"(L)")
      DrawText(#POS_languages+16-TextWidth("(L)")/2-1,#POS_Y+65-1,"(L)")
      DrawText(#POS_languages+16-TextWidth("(L)")/2+1,#POS_Y+65-1,"(L)")
      DrawText(#POS_languages+16-TextWidth("(L)")/2-1,#POS_Y+65+1,"(L)")
      FrontColor(RGB(255,255,255))
      DrawText(#POS_languages+16-TextWidth("(L)")/2,#POS_Y+65,"(L)")
      If show_languages = 0
         DrawText(#POS_languages+14, #POS_Y-10, "^")
      Else
         Protected ytemp.w = 0, a.w
         For a = 0 To #NR_OF_LANGUAGES-1
            If a <> language
               DrawText(#POS_languages+20-TextWidth(message_text(#nachrichten_languages+a,language))/2, #POS_Y-20-60*ytemp, message_text(#nachrichten_languages+a,language))
               ytemp + 1
            EndIf
         Next
      EndIf

      FrontColor(RGB(50,50,50))
      DrawText(#POS_HIGHSCORE+20-TextWidth(message_text(109, language))/2+1, #POS_Y+50+1, message_text(109, language))
      DrawText(#POS_HIGHSCORE+20-TextWidth(message_text(109, language))/2-1, #POS_Y+50-1, message_text(109, language))
      DrawText(#POS_HIGHSCORE+20-TextWidth(message_text(109, language))/2+1, #POS_Y+50-1, message_text(109, language))
      DrawText(#POS_HIGHSCORE+20-TextWidth(message_text(109, language))/2-1, #POS_Y+50+1, message_text(109, language))
      FrontColor(RGB(255,255,255))
      DrawText(#POS_HIGHSCORE+20-TextWidth(message_text(109, language))/2, #POS_Y+50, message_text(109, language))
      
      FrontColor(RGB(50,50,50))
      DrawText(#POS_HIGHSCORE+16-TextWidth("(H)")/2+1,#POS_Y+65+1,"(H)")
      DrawText(#POS_HIGHSCORE+16-TextWidth("(H)")/2-1,#POS_Y+65-1,"(H)")
      DrawText(#POS_HIGHSCORE+16-TextWidth("(H)")/2+1,#POS_Y+65-1,"(H)")
      DrawText(#POS_HIGHSCORE+16-TextWidth("(H)")/2-1,#POS_Y+65+1,"(H)")
      FrontColor(RGB(255,255,255))
      DrawText(#POS_HIGHSCORE+16-TextWidth("(H)")/2,#POS_Y+65,"(H)")
      
      FrontColor(RGB(50,50,50))
      DrawText(#POS_CREDITS+20-TextWidth(message_text(110, language))/2+1, #POS_Y+50+1, message_text(110, language))
      DrawText(#POS_CREDITS+20-TextWidth(message_text(110, language))/2-1, #POS_Y+50-1, message_text(110, language))
      DrawText(#POS_CREDITS+20-TextWidth(message_text(110, language))/2+1, #POS_Y+50-1, message_text(110, language))
      DrawText(#POS_CREDITS+20-TextWidth(message_text(110, language))/2-1, #POS_Y+50+1, message_text(110, language))
      FrontColor(RGB(255,255,255))
      DrawText(#POS_CREDITS+20-TextWidth(message_text(110, language))/2, #POS_Y+50, message_text(110, language))
      
      FrontColor(RGB(50,50,50))
      DrawText(#POS_CREDITS+16-TextWidth("(C)")/2+1,#POS_Y+65+1,"(C)")
      DrawText(#POS_CREDITS+16-TextWidth("(C)")/2-1,#POS_Y+65-1,"(C)")
      DrawText(#POS_CREDITS+16-TextWidth("(C)")/2+1,#POS_Y+65-1,"(C)")
      DrawText(#POS_CREDITS+16-TextWidth("(C)")/2-1,#POS_Y+65+1,"(C)")
      FrontColor(RGB(255,255,255))
      DrawText(#POS_CREDITS+16-TextWidth("(C)")/2,#POS_Y+65,"(C)")
      
      FrontColor(RGB(50,50,50))
      DrawText(#POS_HILFE+16-TextWidth(message_text(67, language))/2+1, #POS_Y+50+1, message_text(67, language))
      DrawText(#POS_HILFE+16-TextWidth(message_text(67, language))/2-1, #POS_Y+50-1, message_text(67, language))
      DrawText(#POS_HILFE+16-TextWidth(message_text(67, language))/2+1, #POS_Y+50-1, message_text(67, language))
      DrawText(#POS_HILFE+16-TextWidth(message_text(67, language))/2-1, #POS_Y+50+1, message_text(67, language))
      FrontColor(RGB(255,255,255))
      DrawText(#POS_HILFE+16-TextWidth(message_text(67, language))/2, #POS_Y+50, message_text(67, language))
      
      FrontColor(RGB(50,50,50))
      DrawText(#POS_HILFE+16-TextWidth("(F1)")/2+1,#POS_Y+65+1,"(F1)")
      DrawText(#POS_HILFE+16-TextWidth("(F1)")/2-1,#POS_Y+65-1,"(F1)")
      DrawText(#POS_HILFE+16-TextWidth("(F1)")/2+1,#POS_Y+65-1,"(F1)")
      DrawText(#POS_HILFE+16-TextWidth("(F1)")/2-1,#POS_Y+65+1,"(F1)")
      FrontColor(RGB(255,255,255))
      DrawText(#POS_HILFE+16-TextWidth("(F1)")/2,#POS_Y+65,"(F1)")
      
      FrontColor(RGB(50,50,50))
      DrawText(#POS_LOAD+16-TextWidth(message_text(76, language))/2+1, #POS_Y+50+1, message_text(76, language))
      DrawText(#POS_LOAD+16-TextWidth(message_text(76, language))/2-1, #POS_Y+50-1, message_text(76, language))
      DrawText(#POS_LOAD+16-TextWidth(message_text(76, language))/2+1, #POS_Y+50-1, message_text(76, language))
      DrawText(#POS_LOAD+16-TextWidth(message_text(76, language))/2-1, #POS_Y+50+1, message_text(76, language))
      FrontColor(RGB(255,255,255))
      DrawText(#POS_LOAD+16-TextWidth(message_text(76, language))/2, #POS_Y+50, message_text(76, language))
      
      FrontColor(RGB(50,50,50))
      DrawText(#POS_LOAD+16-TextWidth("(F9)")/2+1,#POS_Y+65+1,"(F9)")
      DrawText(#POS_LOAD+16-TextWidth("(F9)")/2-1,#POS_Y+65-1,"(F9)")
      DrawText(#POS_LOAD+16-TextWidth("(F9)")/2+1,#POS_Y+65-1,"(F9)")
      DrawText(#POS_LOAD+16-TextWidth("(F9)")/2-1,#POS_Y+65+1,"(F9)")
      FrontColor(RGB(255,255,255))
      DrawText(#POS_LOAD+16-TextWidth("(F9)")/2,#POS_Y+65,"(F9)")
      
      FrontColor(RGB(50,50,50))
      DrawText(#POS_ENDE+20-TextWidth(message_text(111, language))/2+1, #POS_Y+50+1, message_text(111, language))
      DrawText(#POS_ENDE+20-TextWidth(message_text(111, language))/2-1, #POS_Y+50-1, message_text(111, language))
      DrawText(#POS_ENDE+20-TextWidth(message_text(111, language))/2+1, #POS_Y+50-1, message_text(111, language))
      DrawText(#POS_ENDE+20-TextWidth(message_text(111, language))/2-1, #POS_Y+50+1, message_text(111, language))
      FrontColor(RGB(255,255,255))
      DrawText(#POS_ENDE+20-TextWidth(message_text(111, language))/2, #POS_Y+50, message_text(111, language))
      
      FrontColor(RGB(50,50,50))
      DrawText(#POS_ENDE+16-TextWidth("(Q)")/2+1,#POS_Y+65+1,"(Q)")
      DrawText(#POS_ENDE+16-TextWidth("(Q)")/2-1,#POS_Y+65-1,"(Q)")
      DrawText(#POS_ENDE+16-TextWidth("(Q)")/2+1,#POS_Y+65-1,"(Q)")
      DrawText(#POS_ENDE+16-TextWidth("(Q)")/2-1,#POS_Y+65+1,"(Q)")
      FrontColor(RGB(255,255,255))
      DrawText(#POS_ENDE+16-TextWidth("(Q)")/2,#POS_Y+65,"(Q)")
  StopDrawing()
  
  ProcedureReturn bufferID
  
EndProcedure
; IDE Options = PureBasic 5.00 Beta 8 (Windows - x64)
; CursorPosition = 13
; FirstLine = 11
; Folding = -
; EnableXP
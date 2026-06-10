; Credits anzeigen
Declare credit( nummer.w, text.s, Abstand = 150, color.l = -1 )
 
Procedure show_credits()

  Protected a.w, mod.w, fade.w, i.w, j.w, xx.w, sin.w, yyy.w
  Protected fadein.q, fadeout.q, farbe.l, theight.i
  Structure credit
    text.s
    max.l
    div.l
    sinstart.f
    fade.l
    y.l
    color.l
  EndStructure
  
  StartDrawing(ScreenOutput())
  theight = TextHeight("JTgq")
  StopDrawing()

  Global Dim credits.credit (93)
  Protected counter.w = 1
  credit( counter,"Thanks to the most important people for the project:", 300, RGB(255, 0, 0) )
  counter+1
  credit( counter,"Martine 'Seedydeedee' Davies - most of the artwork")
  counter+1
  credit( counter,"J. 'Kythera' Contreras - dragon artwork")
  counter+1
  credit( counter,"Cyril van der Haegen - end screen artwork")
  counter+1
  credit( counter,"Camille Kuo - dark elf and Lich artwork")
  counter+1
  credit( counter,"Jimmy Gustafsson - dark wizard artwork")
  counter+1
  credit( counter,"Caitlin Brenna Johnston - staff of the last covenant")
  counter+1
  credit( counter,"Stacie Harris - lava world artwork")
  counter+1
  credit( counter,"Ellinor Sutt - shadow artwork")
  counter+1
  credit( counter,"Joshua R. Pinkas - hydra artwork")
  counter+1
  credit( counter,"Lukasz Matuszek - spider artwork")
  counter+1
  credit( counter,"Zii Genek - goblin artwork")
  counter+1
  credit( counter,"Kath Powell - help screen artwork")
  counter+1
  credit( counter,"Shaun Yow KenJie - trap cave artwork")
  counter+1
  credit( counter,"Alex Pass - goblin shaman artwork")
  counter+1
  credit( counter,"Terry A Ernest - thief artwork")
  counter+1
  credit( counter,"Manuela Brigitte-Maria Hoflehner - trainer artwork")
  counter+1
  credit( counter,"Johan Aronson - forge artwork")
  counter+1
  credit( counter,"Nicola Andrea Nagl - king artwork")
  counter+1
  credit( counter,"Edward Zig Arnold - wizard artwork")
  counter+1
  credit( counter,"Santiago Iborra - elf king artwork")
  counter+1
  credit( counter,"Kevin MacLeod - for all the nice music")
  counter+1
  credit( counter,"Frank Malota - for the original version of this game")
  counter+1
  credit( counter,"Gabriel Szilagyi - for hosting the game")
  counter+1
  credit( counter,"Roger Roesch - for additional programming")
  counter+1
  credit( counter,"Rasmus Klette - for improving the skill selection menu")
  counter+1
  credit( counter,"David Gervais - for all the nice item graphics")
  counter+1
  credit( counter,"Patrik Broberg - for all the nice item graphics")
  counter+1
  credit( counter,"Scrittl - for the nice weapon icons")
  counter+1
  credit( counter,"Lorc - for the great icons on game-icons.net")
  counter+1
  credit( counter,"Massimiliano De Ruvo - border artwork")
  counter+1
  credit( counter,"Michael Wieland - for inventing the labyrinth algorithm")
  counter+1
  credit( counter,"Peter Eismann - for conversion to new compiler")
  counter+1
  credit( counter,"Xtd - for the laby ingame song")
  counter+1
  credit( counter,"Archangel - for the laby title song")
  counter+1
  credit( counter,"Asbjoern Andersen - for the creature of the woods module")
  counter+1
  credit( counter,"Dominik Doebele - For helping me with the creatures")
  counter+1
  credit( counter,"Marc Vinals - for the Spanish Translation")
  counter+1
  credit( counter,"Szabo Erno - for the Hungarian Translation")
  counter+1
  credit( counter,"Kamil Tajs - for the Polish Translation")
  counter+1
  credit( counter,"Lus Gou - for the French Translation")
  counter+1
  credit( counter," Alexandre Mangin - additional French Translation",20)
  counter+1
  credit( counter,"Red Wolf - for the Chinese Translation")
  counter+1
  credit( counter," Coldicee - additional Chinese Translation",20)
  counter+1
  credit( counter,"Igor Deryabin - for the Russian Translation")
  counter+1
  credit( counter,"Kuideth - for the Japanese Translation")
  counter+1
  credit( counter,"Sound artists from www.freesound.org:",100, RGB(0, 255, 0))
  counter+1
  credit( counter,"smidoid - cracking.wav",100)
  counter+1
  credit( counter,"mad-monkey - power06.wav",100)
  counter+1
  credit( counter,"reinsamba - crystal_glass.wav,moan.wav",100)
  counter+1
  credit( counter,"Erdie - bow.wav,lightning.wav",100)
  counter+1
  credit( counter,"Percy Duke - open.wav",100)
  counter+1
  credit( counter,"Syna Max - fall.wav,woman_screaming.wav,blow4.wav-blow13.wav",100)
  counter+1
  credit( counter,"Benboncan - buy.wav,metal.wav,wolf.wav,earth.wav",100)
  counter+1
  credit( counter,"engreitz - gold.wav,gold1.wav",100)
  counter+1
  credit( counter,"Ekokubza123 - blow1.wav",100)
  counter+1
  credit( counter,"nextmaking - blow2.wav,blow3.wav",100)
  counter+1
  credit( counter,"dobroide - insect.wav",100)
  counter+1
  credit( counter,"Sea Fury - roar.wav",100)
  counter+1
  credit( counter,"plagasul - jawa.wav",100)
  counter+1
  credit( counter,"grunz - huh.wav,deathcry.wav,ow.ogg, ..",100)
  counter+1
  credit( counter,".. success.wav,chaos.wav,darkness.wav,harp.wav",20)
  counter+1
  credit( counter,".. oops.wav,weaponfall.wav",20)
  counter+1
  credit( counter,"ERH - howl.wav",100)
  counter+1
  credit( counter,"axiyee - horse.wav",100)
  counter+1
  credit( counter,"Miselaineous - blackcat.wav",100)
  counter+1
  credit( counter,"inferno.wav - cannon.wav,cannon2.wav",100)
  counter+1
  credit( counter,"Dynamicell - flame2.wav",100)
  counter+1
  credit( counter,"homejrande - flame.wav",100)
  counter+1
  credit( counter,"wildweasel - fireball.wav",100)
  counter+1
  credit( counter,"daveincamas - frog.wav",100)
  counter+1
  credit( counter,"timtube - hohoho.wav",100)
  counter+1
  credit( counter,"Robinhood76 - chicken.wav,boar.wav,splish.wav",100)
  counter+1
  credit( counter,"Timbre - glass.wav",100)
  counter+1
  credit( counter,"jaimedaniel - wind.wav",100)
  counter+1
  credit( counter,"duckboy80 - splash.wav",100)
  counter+1
  credit( counter,"Heigh hoo - fillup.wav",100)
  counter+1
  credit( counter,"Pogotron - evasion.wav",100)
  counter+1
  credit( counter,"luffy - gulp.wav",100)
  counter+1
  credit( counter,"ggctuk - bite.wav",100)
  counter+1
  credit( counter,"joedeshon - missed.wav,rain.ogg",100)
  counter+1
  credit( counter,"junggle - select.wav",100)
  counter+1
  credit( counter,"FreqMan - open_door.wav",100)
  counter+1
  credit( counter,"pagancow - open_chest.wav",100)
  counter+1
  credit( counter,"acclivity - ding.wav",100)
  counter+1
  credit( counter,"king samas - mechanic.ogg",100)
  counter+1
  credit( counter,"jorickhoofd - chains.ogg",100)
  counter+1
  credit( counter,"scottemoil - pop.ogg",100)
  counter+1
  credit( counter,"Luke Sharples - jawaf.wav",100)
  counter+1
  credit( counter,"Sound artists from opengameart.org:", 200, RGB(50, 255, 128) )
  counter+1
  credit( counter,"DoKashiteru - holy.wav",100)
  counter+1
  credit( counter,"artisticdude - laaa.wav",100)
  counter+1
  credit( counter,"the lost labyrinth community that helps us improving the game!", 300, RGB(50, 128, 255) )

  ; Initialisieren
  For a=1 To counter
   If Random(1)
      credits(a)\max=(Random(40)+80)
    Else
      credits(a)\max=-1*(Random(40)+80)
    EndIf
    credits(a)\div = Random(20)+60
    credits(a)\sinstart.f= 60 / (Random(200)+1)
  Next
  
  ;Reset some values
  mod = 1
  fade = 0
  fadeout = #SPRITE_CREDITS_BACKGROUND_01
  fadein = #SPRITE_CREDITS_BACKGROUND_01 + 1 + Random(14)
  
  ;Cool music
  CompilerIf #EXTENDED_VERSION
    ;LabyPlayMusic(#MUSIC_DARKSTAR)
    LabyPlayMusic( #MUSIC_CREDITS )
  CompilerEndIf
  
  Repeat
    ReadInput()
        
    i+1
    
    ClearScreen(0)
    ;BlackScreen()
    DisplayTransparentSprite(fadeout, 80, 15+fade )
    DisplayTransparentSprite(fadein, 80, 15+fade-480 )
      
    ;Do background fading
      
      ;Next image
      If fade > 480
         fade = 0
         fadeout = fadein
         Repeat
            fadein = #SPRITE_CREDITS_BACKGROUND_01 + Random(15)  
         Until fadein <> fadeout
      EndIf
      fade + 1
      
  
    ;Close screen with keyboard
    If LabyKeyPressed(#PB_Key_Escape) Or LabyKeyPressed(#PB_Key_Space) Or LabyKeyPressed(#PB_Key_Return)
      Break
    EndIf
        
    If MouseInput\LeftButton And MouseInput\LeftButton_wait_release = 0
      MouseInput\LeftButton_wait_release = 1
      Break
    EndIf

    For j = 1 To counter
      
      MyColor = credits(j)\color
      Protected SpriteID.i = TextCache(credits(j)\text, MyColor, 0, #ALIGN_LEFT)
      Protected twidth.i = MyTextWidth(credits(j)\text)
      
      If credits(j)\y < 400 And credits(j)\y > 50
        If credits(j)\y > 300
          credits(j)\fade = (400-credits(j)\y) * 2.55
        ElseIf credits(j)\y<150
          credits(j)\fade=(credits(j)\y-50) * 2.55
        Else
          credits(j)\fade=255
        EndIf

        ; Edelsteinchen bei den Credits
        xx = 320-twidth/2
        sin=Sin(i/credits(j)\div+credits(j)\sinstart)*credits(j)\max
        CompilerIf #PB_Compiler_OS = #PB_OS_Linux
          yyy=credits(j)\y + 2
        CompilerElse
          yyy=credits(j)\y+(theight+1)/2 - 4
        CompilerEndIf
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, 2+(j%4)*19,302, 11, 11) ;blue
        DisplayTransparentSprite(#SPRITE_TILESET_PROJEKTILE,xx-55+sin,yyy, credits(j)\fade)
        DisplayTransparentSprite(#SPRITE_TILESET_PROJEKTILE,twidth+50+xx+sin,yyy, credits(j)\fade)
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, 2+((j+1)%4)*19,302, 11, 11) ;yellow
        DisplayTransparentSprite(#SPRITE_TILESET_PROJEKTILE,xx-35+sin,yyy, credits(j)\fade)
        DisplayTransparentSprite(#SPRITE_TILESET_PROJEKTILE,twidth+30+xx+sin,yyy, credits(j)\fade)
        ClipSprite(#SPRITE_TILESET_PROJEKTILE, 2+((j+2)%4)*19,302, 11, 11) ;green
        DisplayTransparentSprite(#SPRITE_TILESET_PROJEKTILE,-15+xx+sin,yyy, credits(j)\fade)
        DisplayTransparentSprite(#SPRITE_TILESET_PROJEKTILE,twidth+10+xx+sin,yyy, credits(j)\fade)
        
        DisplayTransparentSprite(SpriteID,xx+sin, credits(j)\y, credits(j)\fade)
 
      EndIf
      credits(j)\y = credits(j)\y - 1
    Next j
    
    ;LOG_DEBUG("max credits index: "+Str(j))
    
    ;MyDrawText(30,30,"pat: "+Str(GetMusicPosition(#MUSIC_CREDITS)))
    If credits(counter)\y < -1000 ;start credits text anew
      Protected adder.l = 1000 - credits(1)\y
      For j = 1 To counter
        credits(j)\y = credits(j)\y + adder
      Next j
    EndIf

    ; Rahmen zeichnen
    draw_plain_frame(-1)
    
    end_screen()

  ForEver
  
  ;Restore menu music
  CompilerIf #EXTENDED_VERSION
    LabyPlayMusic( #MUSIC_ARCHONS )
  CompilerEndIf
  
  ;Release resources
  FreeArray( credits() )
EndProcedure

Procedure credit( nummer.w, text.s, Abstand = 150, color.l = -1 )
   credits(nummer)\text = text
   credits(nummer)\y = credits(nummer-1)\y+Abstand   
   If color = -1
     color = RGB(255, 255, 255)
   EndIf
   credits(nummer)\color = color
EndProcedure
 
; IDE Options = PureBasic 5.22 LTS (Linux - x64)
; CursorPosition = 21
; Folding = -
; EnableXP
; EnableOnError
; UseMainFile = laby.pb
; Executable = laby.exe
; DisableDebugger
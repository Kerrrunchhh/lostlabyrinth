Procedure highscore_upload(mk_csv.b, last_words.s)

  Protected server.s
  Protected p.s
  Protected name.s
  Protected verifikation.s
  Protected gold.q
  Protected  i.w, csv_file.w
  Protected ebene.l
  Protected runden.l
  Protected charactereigenschaften.s
  Protected todesart.w
  Protected todesart_monster.w
  Protected gef_stabteile.w
  Protected icon.w
  Protected endezeit.s
  Protected mks.l
  Protected score.l
  Protected chosen.b
  
  ;Don't upload if the CRC32 file integrity is broken!
  If ( Not file_integrity Or Not Game\AllowHighscoreUpload ) And Not #DEBUG_SWITCH_DEVELOPER_MODE
    LOG_INFO("Did not upload any highscore! (either checksum failed or uploading is disabled by user)")
    ProcedureReturn #False
  EndIf
  
  If mk_csv = #True
    CreateFile(0, "skills.csv")
    chosen = #False
  Else
    server = "www.lostlabyrinth.com"
    ;server = "localhost"
    p = ""
    charactereigenschaften = ""
    name = *CurrentPlayer\Name
    gold = GetPlayerGold(*CurrentPlayer)
    verifikation = *CurrentPlayer\verifikation
    ebene = *CurrentPlayer\Statistics\LevelsExplored
    runden = *CurrentPlayer\Statistics\Turns
    todesart = *CurrentPlayer\cause_of_death
    todesart_monster = *CurrentPlayer\cause_of_death_monster
    gef_stabteile = count_bits(Game\StaffPiecesFound)
    icon = *CurrentPlayer\Apperance
    endezeit = FormatDate("%yyyy%mm%dd%hh%ii%ss", Date())
    mks = *CurrentPlayer\Statistics\MonstersKilled
    score = PlayerGetHighScore(*CurrentPlayer)
    If todesart = #ROD_SURVIVED
      score + 1000 - (gef_stabteile * 100)
    EndIf
    
  EndIf

  
  For i = 1 To #NR_OF_SKILLS
    Protected akt_skill.w = 0
    If mk_csv = #False
      chosen = *CurrentPlayer\SkillsKnown[i]
    EndIf
    If chosen Or mk_csv
      If charactereigenschaften <> ""
        charactereigenschaften = charactereigenschaften + ":"
      EndIf
      akt_skill = skills(i)\highscoreID
      If akt_skill > 0
        If mk_csv
          WriteStringN(0, Str(akt_skill)+",'" + GetString(skills(i)\hash + "_name" ) + "'," + Str(skills(i)\gruppe) + "," + Str(skills(i)\kosten))
        Else
          charactereigenschaften = charactereigenschaften + Right(Str(akt_skill),3)
        EndIf
      EndIf
    EndIf
  Next i

  If mk_csv
    ; do nothing more, we are only creating the csv for the database 
    CloseFile(0)
    ProcedureReturn 0
  EndIf

  ; connect to server
  Protected con = OpenNetworkConnection(server, 80)
  If con = 0
    LOG_WARNING("Could open network connection.")
  EndIf

  ; create string for http GET request
  p = "name=" + ReplaceString(name," ","%20") ; name entered in highscore table
  p = p + "&tod=" + ReplaceString(Translations(English)\hashmap(monster(todesart_monster)\hash)," ","%20") ; character was killed by 
  p = p + "&last_words=" + ReplaceString(last_words," ","%20")
  Protected hs$ = ""
  hs$ = hs$ + "&verifikation=" + verifikation
  hs$ = hs$ + "&anfangszeit=" + Game\StartTime
  hs$ = hs$ + "&endezeit=" + endezeit
  hs$ = hs$ + "&playtime=" + Str(Game\AccummulatedSeconds)
  hs$ = hs$ + "&ebene=" + Str(ebene) ; last game level (integer)
  hs$ = hs$ + "&mks=" + Str(mks) ; monsters killed (integer)
  hs$ = hs$ + "&punkte=" + Str(score) ; number of points scored (integer)
  hs$ = hs$ + "&version=" + #HIGHSCORE_VERSION ; version number of highscore (string)
  hs$ = hs$ + "&version_real=" + #PROGRAMVERSION ; version number of program (string)
  hs$ = hs$ + "&gold=" + Str(gold) ; gold coins collected (integer)
  hs$ = hs$ + "&cause_of_death=" + Str(todesart) ; character was killed by 
  hs$ = hs$ + "&icon=" + Str(icon) ; ID of character graphics (integer)
  hs$ = hs$ + "&st=" + Str(gef_stabteile)
  hs$ = hs$ + "&runden=" + Str(runden)
  hs$ = hs$ + "&ce=" + charactereigenschaften ; list of character abilities
  hs$ = hs$ + "&saves=" + Str(Game\NrOfSaves)
  hs$ = hs$ + "&nr_of_players=" + Str(Game\NrOfPlayers)
  hs$ = hs$ + "&max_lp=" + Str(*CurrentPlayer\MaxLifepoints)
  hs$ = hs$ + "&max_mp=" + Str(*CurrentPlayer\MaxMana)
  hs$ = hs$ + "&attack=" + Str(*CurrentPlayer\Attack)
  hs$ = hs$ + "&dexterity=" + Str(*CurrentPlayer\Dexterity)
  hs$ = hs$ + "&strength=" + Str(*CurrentPlayer\Strength)
  hs$ = hs$ + "&max_speed=" + Str(*CurrentPlayer\MaxSpeed)
  hs$ = hs$ + "&perception=" + Str(*CurrentPlayer\Perception)
  hs$ = hs$ + "&luck=" + Str(*CurrentPlayer\Luck_score)
  hs$ = hs$ + "&power=" + Str(*CurrentPlayer\Power_score)
  hs$ = hs$ + "&circle=" + Str(*CurrentPlayer\Circle)
  CompilerIf #EXTENDED_VERSION
   hs$ = hs$ + "&supporter=1"
  CompilerElse
   hs$ = hs$ + "&supporter=0"
  CompilerEndIf
  If Game\permadeath
   hs$ = hs$ + "&permadeath=1"
  Else
   hs$ = hs$ + "&permadeath=0"
  EndIf
  
  CompilerIf #PB_Compiler_OS = #PB_OS_Windows
   hs$ = hs$ + "&os=windows"
  CompilerElse
   hs$ = hs$ + "&os=linux"
  CompilerEndIf
  
  CompilerIf #PB_Compiler_Processor = #PB_Processor_x86 
   hs$ = hs$ + "&architecture=x86"
  CompilerElse
   hs$ = hs$ + "&architecture=x64"
  CompilerEndIf
  
  hs$ = hs$ + "&os_version=" + Str(OSVersion())
  
  p = p + hs$

  hs$ = ReplaceString(hs$,"&","|")
  hs$ = ReplaceString(hs$,"=",":")
  hs$ = "V5kbSD5Qj8FI6" + Str(#SG_PRIME) + hs$ + Str(#RNG_A1)
  
  p = p + "&hs=" + AsciiSHA1(hs$)

  ;PRintN(p)  

  ;newhighscore.php?name=Markus&verifikation=767584637587917675845365768465&anfangszeit=20060115151154&endezeit=20060115161154&ebene=3&mks=23&punkte=54&version=3.0&gold=123&tod=Killed%20by%20Fireball&icon=1&st=0&runden=556&ce=001:002:003&saves=1
  
  SendNetworkString(con, "GET /newhighscore.php?" + p + " HTTP/1.1" + Chr(10))
  SendNetworkString(con, "Host: " + server + Chr(10))
  SendNetworkString(con, "User-agent: PureBasicAgent" + Chr(10))
  SendNetworkString(con, "Accept: */*" + Chr(10))
  SendNetworkString(con, Chr(10))

  ; close connection
  CloseNetworkConnection(con)
  
  ;Success!
  message("MESSAGE_0330",#COLOR_YELLOW)
  
EndProcedure

; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 9
; Folding = -
; EnableUnicode
; EnableXP
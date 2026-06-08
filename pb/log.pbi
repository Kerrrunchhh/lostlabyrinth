;
; ------------------------------------------------------------
;
;   log.pbi
;   This handles a proper logging system for Lost Labyrinth
;
; ------------------------------------------------------------
;

Enumeration
  #LOGGING_DISABLED         ;Disable all logging!
  #LOGGING_LEVEL_ERROR      ;Only display critical errors (ignore warnings)
  #LOGGING_LEVEL_WARNING    ;Only show warnings or errors
  #LOGGING_LEVEL_INFO       ;Show default information
  #LOGGING_LEVEL_DEBUG      ;Also include developer debug info
  #LOGGING_LEVEL_VERBOSE    ;Verbose logging (maximum)
EndEnumeration

Structure LoggerSettingsStructure
  LoggerInitialized.b
  LogLevel.b
  ConsoleEnabled.b
  LogFileID.i
EndStructure

Global LoggerSettings.LoggerSettingsStructure

CompilerIf #PB_Compiler_OS = #PB_OS_Linux
 Global Dim ColorEscapeSeqence.b(5) ;text color
  ColorEscapeSeqence(0) = $1b ;Esc
  ColorEscapeSeqence(1) = Asc("[")
  ColorEscapeSeqence(2) = Asc("9"); 9=bright; 3=dark
  ColorEscapeSeqence(3) = Asc("7"); 0=gray,1=Red,2=Green,3=Yellow,4=Blue,5=Magenta,6=Cyan,7=White
  ColorEscapeSeqence(4) = Asc("m")
CompilerEndIf

; --------------------------------------------------------------------------------------
;Macros to make logging easier

Macro LOG_WARNING(__STRING__)  
  PrintLogMessage(__STRING__, #LOGGING_LEVEL_WARNING)
EndMacro

Macro LOG_INFO(__STRING__)  
  PrintLogMessage(__STRING__, #LOGGING_LEVEL_INFO)
EndMacro

Macro LOG_ERROR(__STRING__)  
  PrintLogMessage(__STRING__, #LOGGING_LEVEL_ERROR)
EndMacro

Macro LOG_DEBUG(__STRING__)  
  PrintLogMessage(__STRING__, #LOGGING_LEVEL_DEBUG)
EndMacro

Macro LOG_DEBUG_SWITCH(__STRING__, __COMPILER_SWITCH__)  
  CompilerIf __COMPILER_SWITCH__
    PrintLogMessage(__STRING__, #LOGGING_LEVEL_DEBUG)
  CompilerEndIf
EndMacro

Macro LOG_VERBOSE(__STRING__)  
  PrintLogMessage(__STRING__, #LOGGING_LEVEL_VERBOSE)
EndMacro


; --------------------------------------------------------------------------------------
;This procedure logs a single message if the LogLevel is equal or less than the current Logger system level
Procedure PrintLogMessage(Message$, LogLevel.b)
  
  ;Do not log this?
  If LogLevel > LoggerSettings\LogLevel
    ProcedureReturn
  EndIf
  
  Protected TotalMessage$
  
  ;Time stamp
  TotalMessage$ = FormatDate("%hh:%ii:%ss", Date())
  
  ;Log message prefix
  Select LogLevel
    Case #LOGGING_LEVEL_ERROR
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
        ConsoleColor(12, 0) ;bright red
      CompilerElse
        ColorEscapeSeqence(2) = $39; 9=bright; 3=dark
        ColorEscapeSeqence(3) = $31; 0=gray,1=Red,2=Green,3=Yellow,4=Blue,5=Magenta,6=Cyan,7=White
        WriteConsoleData(@ColorEscapeSeqence(0),5)
      CompilerEndIf
      TotalMessage$ + " ERROR: "
      
    Case #LOGGING_LEVEL_INFO
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
        ConsoleColor(15, 0) ;white
      CompilerElse
        ColorEscapeSeqence(2) = $39; 9=bright; 3=dark
        ColorEscapeSeqence(3) = $37; 0=gray,1=Red,2=Green,3=Yellow,4=Blue,5=Magenta,6=Cyan,7=White
        WriteConsoleData(@ColorEscapeSeqence(0),5)
      CompilerEndIf
      TotalMessage$ + " INFO: "
      
    Case #LOGGING_LEVEL_WARNING
      TotalMessage$ + " WARNING: "
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
        ConsoleColor(14, 0) ;yellow
      CompilerElse
        ColorEscapeSeqence(2) = $39; 9=bright; 3=dark
        ColorEscapeSeqence(3) = $33; 0=gray,1=Red,2=Green,3=Yellow,4=Blue,5=Magenta,6=Cyan,7=White
        WriteConsoleData(@ColorEscapeSeqence(0),5)
      CompilerEndIf
      
    Case #LOGGING_LEVEL_DEBUG
      TotalMessage$ + " DEBUG: "
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
        ConsoleColor(7, 0) ;default
      CompilerElse
        ColorEscapeSeqence(2) = $33; 9=bright; 3=dark
        ColorEscapeSeqence(3) = $37; 0=gray,1=Red,2=Green,3=Yellow,4=Blue,5=Magenta,6=Cyan,7=White
        WriteConsoleData(@ColorEscapeSeqence(0),5)
      CompilerEndIf
      
    Case #LOGGING_LEVEL_VERBOSE
      TotalMessage$ + " VERBOSE: "
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
        ConsoleColor(6, 0) ;brown
      CompilerElse
        ColorEscapeSeqence(2) = $33; 9=bright; 3=dark
        ColorEscapeSeqence(3) = $33; 0=gray,1=Red,2=Green,3=Yellow,4=Blue,5=Magenta,6=Cyan,7=White
        WriteConsoleData(@ColorEscapeSeqence(0),5)
      CompilerEndIf

  EndSelect
  
  ;Finally append the actual message
  TotalMessage$ + Message$
  
  ;Print to console?
  If LoggerSettings\ConsoleEnabled
    
    ;Is it a critical error?
    If LogLevel = #LOGGING_LEVEL_ERROR
      ConsoleError(TotalMessage$);
    Else
      PrintN(TotalMessage$)
    EndIf
    
  EndIf
  
  ;Print to file?
  If LoggerSettings\LogFileID And IsFile(LoggerSettings\LogFileID)
    WriteStringN(LoggerSettings\LogFileID, TotalMessage$)
    FlushFileBuffers(LoggerSettings\LogFileID)
  EndIf
  
  
EndProcedure


; --------------------------------------------------------------------------------------
;This procedure initializes the Logging system at the indicated level
Procedure InitializeLoggingSystem()
  
  ;Don't do this more than once
  If LoggerSettings\LoggerInitialized
    ProcedureReturn
  EndIf
  
  ;Initialize the logging system now
  LoggerSettings\LoggerInitialized = #True
  LoggerSettings\LogLevel = #LOGGING_LEVEL_VERBOSE
  LoggerSettings\ConsoleEnabled = OpenConsole()
  
  ;create a logging file
  LoggerSettings\LogFileID = CreateFile(#PB_Any, LABY_ENVIRONMENT_PATH$ + "/laby.log")
  
  LOG_INFO("Logging system initialized (" + FormatDate("%yyyy-%mm-%dd", Date()) + ")...")
EndProcedure

; IDE Options = PureBasic 5.20 LTS (Windows - x64)
; CursorPosition = 109
; FirstLine = 58
; Folding = ---
; EnableXP
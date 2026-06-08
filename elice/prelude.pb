#PB_Compiler_OS = "Linux"
#PB_OS_Windows = "Windows"
#PB_OS_Linux = "Linux"

; The PB_Key values are chosen to match the SDL ones, which were
; mostly chosen to match ASCII values.
#PB_Key_1 = 49
#PB_Key_2 = 50
#PB_Key_3 = 51
#PB_Key_4 = 52
#PB_Key_5 = 53
#PB_Key_6 = 54
#PB_Key_7 = 55
#PB_Key_8 = 56
#PB_Key_9 = 57
#PB_Key_0 = 48

#PB_Key_A = 97
#PB_Key_B = 98
#PB_Key_C = 99
#PB_Key_D = 100
#PB_Key_E = 101
#PB_Key_F = 102
#PB_Key_G = 103
#PB_Key_H = 104
#PB_Key_I = 105
#PB_Key_J = 106
#PB_Key_K = 107
#PB_Key_L = 108
#PB_Key_M = 109
#PB_Key_N = 110
#PB_Key_O = 111
#PB_Key_P = 112
#PB_Key_Q = 113
#PB_Key_R = 114
#PB_Key_S = 115
#PB_Key_T = 116
#PB_Key_U = 117
#PB_Key_V = 118
#PB_Key_W = 119
#PB_Key_X = 120
#PB_Key_Y = 121
#PB_Key_Z = 122

#PB_Key_Escape = 27
#PB_Key_Minus = 45
#PB_Key_Back = 8
#PB_Key_Return = 13
#PB_Key_LeftShift = 304
#PB_Key_RightShift = 303
#PB_Key_LeftControl = 306
#PB_Key_RightControl = 305
#PB_Key_Space = 32
#PB_Key_Capital = 301
#PB_Key_F1 = 282
#PB_Key_F2 = 283
#PB_Key_F3 = 284
#PB_Key_F4 = 285
#PB_Key_F5 = 286
#PB_Key_F6 = 287
#PB_Key_F7 = 288
#PB_Key_F8 = 289
#PB_Key_F9 = 290
#PB_Key_F10 = 291
#PB_Key_F11 = 292
#PB_Key_F12 = 293
#PB_Key_Up = 273
#PB_Key_Down = 274
#PB_Key_Left = 276
#PB_Key_Right = 275
#PB_Key_Delete = 127
#PB_Key_PageUp = 280
#PB_Key_PageDown = 281
#PB_Key_Pad0 = 256
#PB_Key_Pad1 = 257
#PB_Key_Pad2 = 258
#PB_Key_Pad3 = 259
#PB_Key_Pad4 = 260
#PB_Key_Pad5 = 261
#PB_Key_Pad6 = 262
#PB_Key_Pad7 = 263
#PB_Key_Pad8 = 264
#PB_Key_Pad9 = 265
#PB_Key_Add = 270
#PB_Key_Subtract = 269
#PB_Key_PadEnter = 271

#PB_Event_CloseWindow = 1

#PB_2DDrawing_Transparent = 1

#True = 1
#False = 0

; Used for Round()
#PB_Round_Down = 0
#PB_Round_Up = 1
#PB_Round_Nearest = 2

; Used for Sort functions
Enumeration
  #PB_Sort_Byte
  #PB_Sort_Word
  #PB_Sort_Long
  #PB_Sort_String
  #PB_Sort_Float
  #PB_Sort_Double
  #PB_Sort_Quad
  #PB_Sort_Character
  #PB_Sort_Integer
  #PB_Sort_Ascii
  #PB_Sort_Unicode
EndEnumeration

; Used for Define() compiler builtin
Enumeration
  #PB_Constant
  #PB_Variable
  #PB_Array
  #PB_LinkedList
  #PB_Map
  #PB_Structure
  #PB_Interface
  #PB_Procedure
  #PB_Function
  #PB_OSFunction
EndEnumeration

; Structures that wrap the primitive types, for ease of pointer access
Structure Byte
  b.b
EndStructure

Structure Word
  w.w
EndStructure

Structure Long
  l.l
EndStructure

Structure Integer
  i.i
EndStructure

Structure Quad
  q.q
EndStructure

Structure Ascii
  a.a
EndStructure

Structure Character
  c.c
EndStructure

Structure Unicode
  u.u
EndStructure

Structure Float
  f.f
EndStructure

Structure Double
  d.d
EndStructure

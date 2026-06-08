;
; ------------------------------------------------------------
;
;   quicksort.pbi
;   This file contains some highly efficient sorting and
;   searching algorithms specially tailored for LostLaby. (but can be used in any context)
;   Author: Johan Jansen
;
; ------------------------------------------------------------
;

; ---------------------------------------------------------------------------------------
;Default quicksorting algorithm. Quickly sort an array (faster to use native purebasic sort though)
; Procedure QuickSort( Array a(1), left.l = 0, right.l = -1 )
; 
;    ;Default right = array size
;    If right = -1
;     right = ArraySize( a() )
;    EndIf
; 
;    ;The sorting algorithm
;    If left < right
;      pivot = a(right)
;      i = left-1
;      j = right
; 
;      Repeat
;        Repeat
;           i + 1
;        Until a(i) >= pivot
; 
;        Repeat
;           j - 1
;        Until j <= 0 Or a(j) <= pivot
;        
;        Swap a(i), a(j) 
;      Until j <= i
; 
;      Swap a(j), a(i)
;      Swap a(i), a(right)
; 
;      QuickSort( a(), left, i-1 )
;      QuickSort( a(), i+1, right )
;   EndIf
;   
; EndProcedure

; ---------------------------------------------------------------------------------------
Procedure ArrayStructureGetValue( address, type.w )
  Select type
    Case #PB_Sort_Word
      ProcedureReturn PeekW( address )
    Case #PB_Sort_Byte
      ProcedureReturn PeekB( address )
    Case #PB_Sort_Character
      ProcedureReturn PeekC( address )
    Case #PB_Sort_Long
      ProcedureReturn PeekL( address )
    Case #PB_Sort_Float
      ProcedureReturn PeekF( address )
    Case #PB_Sort_Quad
      ProcedureReturn PeekQ( address )
    Case #PB_Sort_Integer
      ProcedureReturn PeekI( address )
  EndSelect
EndProcedure

; ---------------------------------------------------------------------------------------
;Macro to calculate address and get the value in the structure
Macro getValue(INDEX)
  ArrayStructureGetValue( *pointer + (size*a(INDEX)) + offset, type )
EndMacro

; ---------------------------------------------------------------------------------------
;Okay, this function takes an array (A) and a memory address to an array of structures. It will then
;sort array A according to the specified structure that A points to. Which field is used when comparing
;is determined by the offset and datatype parameter.
;Example QuickSortArrayStructure( array(), @myStructArray(), SizeOf(myStructure), OffsetOf(myStructure/field), 0, ArraySize(a()) )
Procedure QuickSortArrayStructure( Array a.w(1), *pointer, type.w, size.w, offset.w, left.l, right.l )
  Protected pivot.i, i.w, j.w
  
   ;The sorting algorithm
   If left < right
     pivot = getValue(right)
     i = left-1
     j = right

     Repeat
       Repeat
          i + 1
       Until getValue(i) >= pivot

       Repeat
          j - 1
       Until j <= 0 Or getValue(j) <= pivot
       
       Swap a(i), a(j) 
     Until j <= i

        
     Swap a(j), a(i)
     Swap a(i), a(right)

     QuickSortArrayStructure( a(), *pointer, type, size, offset, left, i-1 )
     QuickSortArrayStructure( a(), *pointer, type, size, offset, i+1, right )
  EndIf
  
EndProcedure


;---------------------------------------------------------------------------------------
;Works similar To QuickSortArrayStructure() only that it will search the last instance of the specified value 
;And then Return it's index instead of sorting. Very fast.
Procedure BinarySearchArrayStructure( Array a.w(1), *pointer, type.w, size.w, offset.w, value.w, length.w )

  Protected low.l = 0
  Protected high.l = length
  Protected current.l = (low + high) / 2
  
  While high <> low
    Protected old_current.l = current
    
    If getValue(current) <= value
      low = (1 + high + low) / 2
    Else
      high = (high + low) / 2
    EndIf
        
    current = (low + high) / 2
    
    If old_current = current
      Break
    EndIf
  Wend
  
  ;Fix a small offset that might sometimes happen
  If getValue(current) > value
    current - 1
  EndIf
  If current < 1
    current = 1
  EndIf
  
  ProcedureReturn Min( current, length-1 )
  
 EndProcedure



; IDE Options = PureBasic 4.60 Beta 1 (Windows - x64)
; CursorPosition = 52
; FirstLine = 43
; Folding = -
; EnableXP
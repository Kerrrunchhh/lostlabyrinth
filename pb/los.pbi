Procedure is_over_line(ox.f,oy.f,dx.f,dy.f,px.f,py.f)
  ;does check for point px,py if it is above or below
  ; the line from ox,oy to dx,dy
  ; returns 1 if above  ; vertical lines not allowed
  Protected v.f,vs.f
  v = dx-ox
  vs = dy-oy
  vs = vs/v ; now we have the slope of the line normalised to 1
  ;calculate y position for line for o to d at px
  v = oy + vs * (px-ox) ;origin + slope * delta x 
  If py > v
    ProcedureReturn -1
  ElseIf py < v
    ProcedureReturn 1
  Else
    ProcedureReturn 0 ;just ON the line as within precision
  EndIf
EndProcedure

Procedure InitializeLOS()
  ; provide a list of 16 check-points around the border of each tile
  ; the lostable(x,y,a,b) will tell us which points of tile a,b 
  ; are blocked if tile x,y has blocksview = true
  ; the patterns of all blocking tiles can be combined with bitwise OR
  ; tiles are blocked if all check-points are blocked from view
  ;
  ;  0  1  2  3  4
  ;  5           6
  ;  7           8
  ;  9          10
  ; 11 12 13 14 15
  ;
  ;
  Protected i,j,k,x,y
  
  ;clear all first
  Dim lostable.u (#MATRIX_SIZE, #MATRIX_SIZE, #MATRIX_SIZE, #MATRIX_SIZE)
  
  ;checkpoint 0 at relative coord -1,-1   15 at 1,1
  For i = 0 To 4 ;upper and lower row
    loscheckpoints(i)\x = -1.0 + i*0.5
    loscheckpoints(i)\y = -1.0
    loscheckpoints(i+11)\x = -1.0 + i*0.5
    loscheckpoints(i+11)\y = 1.0
  Next
  For i = 5 To 9 Step 2
    loscheckpoints(i)\x = -1.0 ;5 7 9
    loscheckpoints(i)\y = (i-7) * 0.25
    loscheckpoints(i+1)\x = 1.0 ; 6 8 10
    loscheckpoints(i+1)\y = (i-7) * 0.25
  Next
  
  loscheckpoints(0)\flag = 1  
  For i = 1 To 15
    loscheckpoints(i)\flag = loscheckpoints(i-1)\flag * 2
  Next
  
  Protected o.f = #HALF_MATRIX_SIZE+0.5 ;set origin at middle of center tile
  Protected dx1.f,dy1.f,dx2.f,dy2.f,px.f,py.f
  Protected cp_scalar.f = 0.49
  
  ;upper left quadrant
  For i = 1 To #HALF_MATRIX_SIZE-1
    For j = 1 To #HALF_MATRIX_SIZE
      For x = 1 To #HALF_MATRIX_SIZE
        For y = 1 To #HALF_MATRIX_SIZE
          ;determine relevant corners of blocking tile :SW,NE
          dx1 = i +#TILE_SHRINK
          dy1 = j+1 -#TILE_SHRINK  
          dx2 = i+1 -#TILE_SHRINK
          dy2 = j +#TILE_SHRINK
          
          If x > i Or y > j ;skip obvious unaffected tiles
            Continue
          EndIf
          
          If x = i And y = j ;skip wall tile or it would make itself invisible
            Continue
          EndIf
          
          For k = 0 To 15
            px = x+0.5 + loscheckpoints(k)\x * cp_scalar
            py = y+0.5 + loscheckpoints(k)\y * cp_scalar
            If is_over_line(o,o,dx1,dy1,px,py) > 0 And is_over_line(o,o,dx2,dy2,px,py) < 0
              lostable(i,j,x,y) = lostable(i,j,x,y) | loscheckpoints(k)\flag ;mark checkpoint as dark
            EndIf
          Next
          
        Next
      Next
    Next
  Next
  
  ;lower left quadrant
  For i = 1 To #HALF_MATRIX_SIZE-1
    For j = #HALF_MATRIX_SIZE To #MATRIX_SIZE
      For x = 1 To #HALF_MATRIX_SIZE
        For y = #HALF_MATRIX_SIZE To #MATRIX_SIZE
          ;determine relevant corners of blocking tile :SE,NW
          dx1 = i+1 -#TILE_SHRINK
          dy1 = j+1 -#TILE_SHRINK 
          dx2 = i +#TILE_SHRINK
          dy2 = j +#TILE_SHRINK
          
          If x > i Or y < j ;skip obvious unaffected tiles
            Continue
          EndIf
          
          If x = i And y = j ;skip wall tile or it would make itself invisible
            Continue
          EndIf
          
          For k = 0 To 15
            px = x+0.5 + loscheckpoints(k)\x * cp_scalar
            py = y+0.5 + loscheckpoints(k)\y * cp_scalar
            If is_over_line(o,o,dx1,dy1,px,py) > 0 And is_over_line(o,o,dx2,dy2,px,py) < 0
              lostable(i,j,x,y) = lostable(i,j,x,y) | loscheckpoints(k)\flag ;mark checkpoint as dark
            EndIf
          Next
        Next
      Next
    Next
  Next
  
  ;upper right quadrant
  For i = #HALF_MATRIX_SIZE+1 To #MATRIX_SIZE
    For j = 1 To #HALF_MATRIX_SIZE
      For x = #HALF_MATRIX_SIZE To #MATRIX_SIZE
        For y = 1 To #HALF_MATRIX_SIZE
          ;determine relevant corners of blocking tile :SE,NW
          dx1 = i+1 -#TILE_SHRINK
          dy1 = j+1 -#TILE_SHRINK
          dx2 = i +#TILE_SHRINK
          dy2 = j +#TILE_SHRINK
          
          If x < i Or y > j ;skip obvious unaffected tiles
            Continue
          EndIf
          
          If x = i And y = j ;skip wall tile or it would make itself invisible
            Continue
          EndIf
          
          For k = 0 To 15
            px = x+0.5 + loscheckpoints(k)\x * cp_scalar
            py = y+0.5 + loscheckpoints(k)\y * cp_scalar
            If is_over_line(o,o,dx1,dy1,px,py) > 0 And is_over_line(o,o,dx2,dy2,px,py) < 0
              lostable(i,j,x,y) = lostable(i,j,x,y) | loscheckpoints(k)\flag ;mark checkpoint as dark
            EndIf
          Next
          
        Next
      Next
    Next
  Next
  
  ;lower right quadrant
  For i = #HALF_MATRIX_SIZE+1 To #MATRIX_SIZE
    For j = #HALF_MATRIX_SIZE To #MATRIX_SIZE
      For x = #HALF_MATRIX_SIZE To #MATRIX_SIZE
        For y = #HALF_MATRIX_SIZE To #MATRIX_SIZE
          ;determine relevant corners of blocking tile :SW,NE
          dx1 = i +#TILE_SHRINK
          dy1 = j+1 -#TILE_SHRINK
          dx2 = i+1 -#TILE_SHRINK
          dy2 = j +#TILE_SHRINK
          
          If x < i Or y < j ;skip obvious unaffected tiles
            Continue
          EndIf
          
          If x = i And y = j ;skip wall tile or it would make itself invisible
            Continue
          EndIf
          
          For k = 0 To 15
            px = x+0.5 + loscheckpoints(k)\x * cp_scalar
            py = y+0.5 + loscheckpoints(k)\y * cp_scalar
            If is_over_line(o,o,dx1,dy1,px,py) > 0 And is_over_line(o,o,dx2,dy2,px,py) < 0
              lostable(i,j,x,y) = lostable(i,j,x,y) | loscheckpoints(k)\flag ;mark checkpoint as dark
            EndIf
          Next
          
        Next
      Next
    Next
  Next
  
  ;line below player
  i = #HALF_MATRIX_SIZE
  For j = #HALF_MATRIX_SIZE+1 To #MATRIX_SIZE
    For x = 1 To #MATRIX_SIZE
      For y = j To #MATRIX_SIZE
        ;determine relevant corners of blocking tile :NW,NE
        dx1 = i +#TILE_SHRINK
        dy1 = j +#TILE_SHRINK
        dx2 = i+1 -#TILE_SHRINK
        dy2 = j +#TILE_SHRINK
        
        If x = i And y = j ;skip wall tile or it would make itself invisible
          Continue
        EndIf
        
        For k = 0 To 15
          px = x+0.5 + loscheckpoints(k)\x * cp_scalar
          py = y+0.5 + loscheckpoints(k)\y * cp_scalar
          If is_over_line(o,o,dx1,dy1,px,py) < 0 And is_over_line(o,o,dx2,dy2,px,py) < 0
            lostable(i,j,x,y) = lostable(i,j,x,y) | loscheckpoints(k)\flag ;mark checkpoint as dark
          EndIf
        Next
        
      Next
    Next
  Next
  
  ;line above player
  i = #HALF_MATRIX_SIZE
  For j = 1 To #HALF_MATRIX_SIZE-1 
    For x = 1 To #MATRIX_SIZE
      For y = 1 To j
        ;determine relevant corners of blocking tile :SW,SE
        dx1 = i +#TILE_SHRINK
        dy1 = j+1 -#TILE_SHRINK
        dx2 = i+1 -#TILE_SHRINK
        dy2 = j+1 -#TILE_SHRINK
        
        If x = i And y = j ;skip wall tile or it would make itself invisible
          Continue
        EndIf
        
        For k = 0 To 15
          px = x+0.5 + loscheckpoints(k)\x * cp_scalar
          py = y+0.5 + loscheckpoints(k)\y * cp_scalar
          If is_over_line(o,o,dx1,dy1,px,py) > 0 And is_over_line(o,o,dx2,dy2,px,py) > 0
            lostable(i,j,x,y) = lostable(i,j,x,y) | loscheckpoints(k)\flag ;mark checkpoint as dark
          EndIf
        Next
        
      Next
    Next
  Next
  
  
  ;below is matrix test dump code
  CompilerIf #DEBUG_SWITCH_LOS_TABLE
    Protected ii.w, s.w
    For ii = 1 To 13 Step 2
      j = 6
      i = ii
      LOG_DEBUG("los:"+Str(i)+","+Str(j))
      For y = 1 To #MATRIX_SIZE
        For x = 1 To #MATRIX_SIZE
          s = 0
          For k = 0 To 15
            If lostable(i,j,x,y) & loscheckpoints(k)\flag
              s+1
            EndIf
          Next
          If x = i And y = j
            Print(" #,")
          ElseIf x = #HALF_MATRIX_SIZE And y = #HALF_MATRIX_SIZE
            Print(" @,")
          Else
            Print(Right(" "+Str(s)+",",3))
          EndIf
        Next
        PrintN("")
      Next
    Next
  CompilerEndIf
  
EndProcedure

Procedure los_matrix(pl_x.w,pl_y.w)
  ;does use matrix2 global variable
  Protected i,j,x,y,px,py,tile,true_light.b
  Static old_px.w = -1
  Static old_py.w = -1
  Static old_light.w = 0
  
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  
  If Not *Level
    ProcedureReturn
  EndIf
  
  If PlayerHasEnchantment(*CurrentPlayer, #SPELL_TRUE_LIGHT) Or PlayerHasEnchantment(*CurrentPlayer, #SPELL_AURORA)
    true_light = #True
  Else
    true_light = #False
  EndIf
  
  ;Nothing has changed since last update
  If old_px = pl_x And old_py = pl_y And (old_light = true_light)
    ProcedureReturn
  EndIf
  
  old_px = pl_x
  old_py = pl_y
  old_light = true_light
  
  ;mark all tiles as invisible first
  Dim matrix2.l (#MATRIX_SIZE, #MATRIX_SIZE)
  
  If true_light
    ProcedureReturn
  EndIf
    
  For i = 1 To #MATRIX_SIZE
    px = pl_x-#HALF_MATRIX_SIZE+i
    For j = 1 To #MATRIX_SIZE
      py = pl_y-#HALF_MATRIX_SIZE+j
      
      ;If px < 0 Or py < 0 Or px > *Level\Size Or py > *Level\Size
      ;  Continue
      ;EndIf    
      
      If TileBlocksSight(px, py, *Level) ;tile at i,j has blocksview?
        ;matrix2(i,j) = 88 ;test
        For x = 1 To #MATRIX_SIZE
          For y = 1 To #MATRIX_SIZE  ;mark all checkpoints that are hidden from view
            matrix2(x, y) = matrix2(x,y) | lostable(i, j, x, y)
          Next
        Next
      EndIf
    Next
  Next
  
  ;now count the number of blocked checkpoints for each tile in matrix2
  ;we can decide elsewhere how many are required to consider a tile blocked from view
  For y = 1 To #MATRIX_SIZE
    For x = 1 To #MATRIX_SIZE
      j = 0
      For i = 0 To 15
        If matrix2(x, y) & loscheckpoints(i)\flag
          j + 1
        EndIf
      Next
      matrix2(x, y) = j 
    Next x
  Next y
EndProcedure

; IDE Options = PureBasic 5.00 (Windows - x64)
; CursorPosition = 286
; FirstLine = 281
; Folding = -
; EnableXP
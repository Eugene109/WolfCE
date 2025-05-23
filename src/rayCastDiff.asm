
assume adl=1

    section .data

    public _raycast_q2_xy
    divs := 17
    gaps := 16
    
; public _neg_nop_x_1
; public _nop_neg_y_1
; public _inc_bc_nop
; public _inc_dec_ix_iy_1
; public _inc_dec_ix_iy_2
; public _inc_dec_ix_iy_3
; public _neg_nop_y_1
; public _neg_nop_x_2
    public _set_q1
    public _set_q2
    public _set_q3
    public _set_q4
_px_bytes:
.neg: ; 2 bytes
    neg
.inc_bc: ; 1 byte
    inc bc
.inc_ix_iy: ; 4 bytes
    inc ix
    inc iy
; repeats in order to not reload de
    inc ix ; 2
    inc iy ; 2
    inc ix ; 2
    inc iy ; 2
; same here
    neg ; 2
_nx_bytes:
    nop
    scf

    nop

    dec ix
    dec iy

    dec ix
    dec iy
    dec ix
    dec iy

    nop
    scf

_set_bytes_x:
    ld de,_raycast_q2_xy.neg_nop_x_1
    ld bc,2
    ldir
    ld de,_raycast_q2_xy.inc_bc_nop
    inc c
    ldir
    ld de,_raycast_q2_xy.inc_dec_ix_iy_1
    ld c,4
    ldir
    ld de,_raycast_q2_xy.inc_dec_ix_iy_2
    ld c,4
    ldir
    ld de,_raycast_q2_xy.inc_dec_ix_iy_3
    ld c,4
    ldir
    ld de,_raycast_q2_xy.neg_nop_x_2
    ld c,2
    ldir
    ret


_set_bytes_y:
    ; _raycast_q2_xy.inc_d_nop
    ld de,_raycast_q2_xy.inc_d_nop
    ld bc,1
    ldir
    ; _raycast_q2_xy.gaps_divs_sign_p_n
    ld de,_raycast_q2_xy.gaps_divs_sign_p_n
    ld bc,4*2
    ldir
    ; _raycast_q2_xy.nop_neg_y_1
    ld de,_raycast_q2_xy.nop_neg_y_1
    ld bc,2
    ldir
    ; _raycast_q2_xy.neg_nop_y_1
    ld de,_raycast_q2_xy.neg_nop_y_1
    ld bc,2
    ldir
    ret

_py_bytes:
;inc_d_nop
    inc d
;gaps_divs_sign_p_n
    ld  bc,gaps         ;  x_walls increment
    ld  de,divs         ;  y increment
;nop_neg_y_1
    scf
    nop
;neg_nop_y_1
    neg  ; scf, nop
_ny_bytes:
;inc_d_nop
    nop
;gaps_divs_sign_p_n
    ld  bc,-1*gaps         ;  x_walls increment
    ld  de,-1*divs         ;  y increment
;nop_neg_y_1
    neg
;neg_nop_y_1
    scf
    nop


_set_q1:
    ld hl,_px_bytes
    call _set_bytes_x
    ld hl,_py_bytes
    call _set_bytes_y
    ret
_set_q2:
    ld hl,_nx_bytes
    call _set_bytes_x
    ld hl,_py_bytes
    call _set_bytes_y
    ret

_set_q4:
    ld hl,_px_bytes
    call _set_bytes_x
    ld hl,_ny_bytes
    call _set_bytes_y
    ret
_set_q3:
    ld hl,_nx_bytes
    call _set_bytes_x
    ld hl,_ny_bytes
    call _set_bytes_y
    ret







_xy_save:
    dl $000000
_dx_save:
    dl $000000
_dy_save:
    dl $000000
_D_save:
    dl $000000
_iy_save:
    dl $000000
_ix_save:
    dl $000000


_raycast_q2_xy:
; raycasts a line in a grid
; Arguments:
;    // technically arg0: return address
;    arg1: position x coordinate
;    arg2: position y coordinate
;    arg3: ray x component (dx)
;    arg4: ray y component (dy)
;    arg5: pointer to distX
;    arg6: pointer to distY
; Returns:
;  None
    di                  ;  disables interrupts, these use alternate register set, which this needs

    ld  iy,0
    add iy,sp

    push ix             ;  needs to be preserved

    ld  hl,0

    ; hl += dy*x
    ld  a,(iy+3)        ;  fractional part of x, no need to take 2's complement, flipped across y axis from q1
.neg_nop_x_1:
    scf
    nop
    ccf

    ld  de,(iy+12)      ;  dy
    jp  c,.x_is_one
    bit 0,d
    jp  nz,.dy_is_one
    ld  d,a
    mlt de              ;  dy*x << SHIFT
    ld  e,d
    ld  d,0
.x_is_one:
    add hl,de           ;  hl += dy*x
    ; hl += dx*y
    ld  a,(iy+6)       ;  fractional part of y,
.nop_neg_y_1:
    scf
    nop
    ccf


    ld  de,(iy+9)       ;  dx

    jp  c,.y_is_one
    bit 0,d
    jp  nz,.dx_is_one
    ld  d,a
    mlt de              ;  dx*y
    ld  e,d
    ld  d,0
.y_is_one:
    add hl,de           ;  hl += dx*y

.init_D_done:           ;  hl is D
    ld  bc,(iy+9)       ;  bc is dx
    ld  de,(iy+12)      ;  de is dy

    exx
    ld  bc,(iy+3)       ;  x pos
    ld  de,(iy+6)       ;  y pos
    ld  ix,(iy+27)
    lea iy,ix+72
    lea iy,iy+100       ;  iy = ix + 272 // 16*17
    lea iy,iy+100
    ld  c,b             ;  shifting right by 8 bits
    ld  b,0
    add ix,bc           ;  add offset to x_walls (gaps)
.inc_bc_nop:
    nop ; inc bc for some reason
    add iy,bc           ;  add offset +1 to y_walls (dividers) (because if checking y, then it is directly in back)

    ld  c,divs          ;  y_walls, dividers
    ld  b,d
    mlt bc              ;  dividers*(y offset), no increment
    add iy,bc
    ld  e,gaps          ;  x_walls, gaps
.inc_d_nop:
    inc d
    mlt de              ;  gaps*(x offset + 1), directly above, so increment by one
    add ix,de
.gaps_divs_sign_p_n:
    ld  bc,gaps         ;  x_walls increment
    ld  de,divs         ;  y increment

    ld  hl,0            ;  h:x  l:y
    exx

    and a,a             ;  reset carry flag
    sbc hl,bc           ;  hl = -dx + dy*x + dx*y

    jp  p,.inc_y_start  ;  must check top and side above
    ; check side (y lines)
    exx
    ld  a,(iy)          ;  retrieve side byte
    cp  a,' '           ;  letter/space?
    jp  nz,.hit_y
.inc_dec_ix_iy_1:
    dec iy              ;  move left 1
    dec ix              ;  move left 1
    inc h               ;  just counting total displacement
    exx
    jp  .loop

.inc_y_start:
    and a,a
    sbc hl,bc           ;  if D > 0:  D -= dx
    exx
    ld  a,(ix)          ;  check x walls(above)
    cp  a,' '           ;  letter/space?
    jp  nz,.hit_x
    add ix,bc           ;  + gaps (go up one row)
    inc l               ;  go up
    
    add iy,de           ;  + divs (go up one row)
    ld  a,(iy)          ;  check y-aligned walls
    cp  a,' '           ;  letter/space?
    jp  nz,.hit_y
.main_loop_continue:

.inc_dec_ix_iy_2:
    dec ix
    dec iy
    inc h               ;  increment x, go sideways
    exx
    ; jp  _loop
;  let control fall through

.loop:
    and a,a
    adc hl,de           ;  D += dy
    jp  p,.inc_y_start
    ; check side (y lines)
    exx
    ld  a,(iy)          ;  check side
    cp  a,' '           ;  letter/space?
    jp  nz,.hit_y

.inc_dec_ix_iy_3:
    dec iy
    dec ix
    inc h               ;  increment x
    exx
    jp  .loop


.hit_x:                 ;  hit at horizontal wall
    ;  h is x increase
    ;  l is y increase
    cp  a,'a'           ;  lowercase means door
    jp  p,.dark_matter_x_wall

    ld  iy,3
    add iy,sp
    ld  ix,(iy+24)
    ld  (ix),a          ;  texture type

    ld  bc,(iy+6)       ;  fractional part of y, must be inverted +1 (2's complement)
    ld  a,c
.neg_nop_y_1:
    neg  ; scf, nop
    ccf
.hit_x_jumpInLate:
    ld  bc,0
    adc hl,bc           ;  might be sbc? unclear
    ld  h,l             ;  total increase in y grid lines
    ld  l,a
    ld  ix,(iy+18)
    ld  (ix),hl         ;  total change in y

    ld  bc,(iy+9)       ;  dx
    call __imulu        ;  hl = total change in y << SHIFT
    ld  bc,(iy+12)      ;  dy
    call __idivu        ;  hl = (total change in y << SHIFT)/(dy),   <- scale factor

    ; hl now contains total change in x
    ld  ix,(iy+15)
    ld  (ix),hl         ;  total change in x
    ld  bc,(iy+3)       ;  x position
    ld  a,l
    add a,c
    
    bit 0,(iy+30)
    jp  z, .hit_keepTexCoord
    neg
.hit_keepTexCoord:

    ld  ix,(iy+21)      ;  texcoord
    ld  (ix),a

    ei
    pop ix
    ret
.hit_y:                 ;  hit at vertical wall
    ; h is total accumulated x increase
    cp  a,'a'           ;  lowercase means door
    jp  p,.dark_matter_y_wall

    ld  iy,3
    add iy,sp
    ld  ix,(iy+24)
    ld  (ix),a          ;  texture type

    ld  bc,(iy+3)       ;  fractional part of x, must be kept
    ld  a,c
.neg_nop_x_2:
    nop ; neg
    scf
    ccf
.hit_y_jumpInLate:
    ld  l,h
    ld  bc,0
    adc hl,bc           ;  might work
    ld  h,l
    ld  l,a
    ld  ix,(iy+15)
    ld  (ix),hl         ;  total change in x

    ld  bc,(iy+12)      ;  dy
    call __imulu        ;  hl = total change in y << SHIFT
    ld  bc,(iy+9)       ;  dx
    call __idivu        ;  hl = (total change in x << SHIFT)/(dx),   <- scale factor

    ; de now contains total change in y
    ld  ix,(iy+18)
    ld  (ix),hl         ;  total change in y
    ld  bc,(iy+6)       ;  y position
    ld  a,l
    add a,c

    bit 0,(iy+30)
    jp  z, .hit_keepTexCoord
    neg

    ld  ix,(iy+21)      ;  texCoord
    ld  (ix),a

    ei
    pop ix
    ret

.dark_matter_x_wall:
    ;  this is a hit on a x-wall, so letters b and d are possible
    ;  check bit 2 for y-door or x-door
    exx
    sra b
    rr  c
    and a,a
    adc hl,bc           ;  D += 1/2 dy            // WRONG MATH IDIOT add half of bc and test if positive, 
    exx
    jp  p,.door_hit

.jump_to_hit_y:
    ; inc iy
    add iy,de
    ld  a,(iy)
    jp  .hit_y

.door_hit:
    ld  (_xy_save),hl
    ld  (_iy_save),iy

    ld  iy,3
    add iy,sp
    ld  ix,(iy+24)
    ld  (ix),'E'        ;  texture type

    ld  bc,(iy+6)       ;  fractional part of y, must be inverted +1 (2's complement)
    ld  a,c
    cpl
    add a,129

    ld  bc,0
    adc hl,bc           ;  add carry to l
    ld  h,l             ;  total increase in y grid lines
    ld  l,a
    ld  ix,(iy+18)
    ld  (ix),hl         ;  total change in y

    ld  bc,(iy+9)       ;  dx
    call __imulu        ;  hl = total change in y << SHIFT
    ld  bc,(iy+12)      ;  dy
    call __idivu        ;  hl = (total change in y << SHIFT)/(dy),   <- scale factor


    ; hl now contains total change in x
    ld  ix,(iy+15)
    ld  (ix),hl         ;  total change in x
    ld  bc,(iy+3)       ;  x position
    ld  a,l
    sub a,c
    
    bit 0,(iy+30)
    jp  z, .dark_matter_keepTexCoord_x_door
    neg
.dark_matter_keepTexCoord_x_door:
    ld  ix,(iy+21)      ;  texCoord
    ld  hl,_door_states
    add a, (hl)
    ld  (ix),a
    jp  nc,.return_to_hit_y

    ei
    pop ix
    ret

.return_to_hit_y:
    ld  iy,(_iy_save)
    ld  hl,(_xy_save)
    ld  de,divs
    add iy,de
    ld  a,(iy)
    jp  .hit_y

.dark_matter_y_wall:
    ;  this is a hit on a y-wall, so letters a and e are possible
    ;  check bit 2 for y-door or x-door
.dark_matter_a:
    ld  (_xy_save),hl
    exx
    ld  (_D_save),hl
    ld  (_dx_save),bc   ;  can move to back for better performance, not really
    ld  (_dy_save),de
    and a,a
    rr d
    rr e
    and a,a
    adc hl,de           ;  D += 1/2 dy
    exx
    jp  p,.jump_to_hit_x

    ld  (_iy_save),iy
    ld  (_ix_save),ix

    ld  iy,3
    add iy,sp
    ld  ix,(iy+24)
    ld  (ix),'E'        ;  texture type

    ld  bc,(iy+3)       ;  fractional part of x, must be inverted +1 (2's complement)
    ld  a,c
    ; dec a
    dec h
    add a,128

    ld  l,h
    ld  bc,0
    adc hl,bc           ;  add carry to h
    ld  h,l
    ld  l,a

    ld  ix,(iy+15)
    ld  (ix),hl         ;  total change in x

    ld  bc,(iy+12)      ;  dy
    call __imulu        ;  hl = total change in y << SHIFT
    ld  bc,(iy+9)       ;  dx
    call __idivu        ;  hl = (total change in x << SHIFT)/(dx),   <- scale factor

    ; hl now contains total change in y
    ld  ix,(iy+18)
    ld  (ix),hl         ;  total change in y
    ld  bc,(iy+6)       ;  y position
    ld  a,l
    add a,c

    bit 0,(iy+30)
    jp  z, .dark_matter_keepTexCoord_y_wall
    neg
.dark_matter_keepTexCoord_y_wall:
    ld  ix,(iy+21)      ;  texCoord
    ld  hl,_door_states
    add a, (hl)
    ld  (ix),a
    jp  nc,.return_to_main_loop

    ei
    pop ix
    ret

.return_to_main_loop:
    ld  hl,(_xy_save)
    ld  bc,gaps         ;  x_walls increment
    ld  de,divs         ;  y increment
    exx
    ld  hl,(_D_save)
    ld  bc,(iy+9)   ;  arg 3, dx
    ld  de,(iy+12)  ;  arg 4, dy
    exx
    ld  iy,(_iy_save)
    ld  ix,(_ix_save)
    jp  .main_loop_continue

.jump_to_hit_x:
    inc ix
    ld  a,(ix)
    jp  .hit_x

.notDoneYet:
    ld  iy,3
    add iy,sp

    ld  ix,(iy+24)
    ld  (ix),'E'        ;  texture type
    ld  ix,(iy+21)
    ld  (ix),0          ;  texcoord
    ld  ix,(iy+15)      ;  x pos
    ld  (ix),255
    ld  ix,(iy+18)      ;  y pos
    ld  (ix),255

    ei
    pop ix
    ret


.dx_is_one:
    ld  de,0
    ld  e,a
    add hl,de           ;  hl += y
    jp  .init_D_done

.dy_is_one:             ;  means that dy is 0, can skip
    ld  de,0
    ld  e,a             ;  a stores x
    add hl,de           ;  hl += x
    jp  .init_D_done




    extern __idivs
    extern __imuls
    extern __idivu
    extern __imulu
    extern _x_walls_q1
    extern _y_walls_q1
    extern _x_walls_transposed_q1
    extern _y_walls_transposed_q1
    extern _x_walls_transposed_q2
    extern _y_walls_transposed_q2
    extern _x_walls_transposed_q3
    extern _y_walls_transposed_q3
    extern _x_walls_transposed_q4
    extern _y_walls_transposed_q4
    extern _door_states

    assume adl=1
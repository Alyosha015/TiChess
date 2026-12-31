_Util_EqualDEHL_DE: dl 0
_Util_EqualDEHL_HL: dl 0

;****************************************************************
; Util_EqualDEHL - Check if 3-byte values in DE and HL are equal.
;
; INPUT: 
;   DE  = value
;   HL  = value
; 
; OUTPUT:
;   Set Z flag if equal, reset if not equal.
;
; DESTROYS: A
;****************************************************************
Util_EqualDEHL:
    push ix
    push iy

    ld (_Util_EqualDEHL_DE), de
    ld (_Util_EqualDEHL_HL), hl

    ld ix, _Util_EqualDEHL_DE
    ld iy, _Util_EqualDEHL_HL

    ld a, (ix)
    cp (iy)
    jr nz, .exit

    ld a, (ix+1)
    cp (iy+1)
    jr nz, .exit

    ld a, (ix+2)
    cp (iy+2)

.exit:
    pop iy
    pop ix

    ret

;****************************************************************
; Math_Div24_8 - Divide HL (24 bit) by C (8 bit). Store remainder
;   (HL % C) in A.
;
; INPUT: 
;   HL  = dividend
;   C   = divisor
;
; OUTPUT:
;   HL  = quotient  HL / C
;   A   = remainder HL % C
;
; DESTROYS: A, HL, BC
;****************************************************************
Math_Div24_8:
    xor a
    ld b, 24
.loop:
    add hl, hl
    rl a
    cp c
    jr c, .noSub
    sub c
    inc l
.noSub:
    djnz .loop
    ret

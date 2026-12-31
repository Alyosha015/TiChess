;****************************************************************
;
; Handles drawing and logic for the chess game sidebar.
;
;****************************************************************

SUI_LastDrawTime: dl 0

;****************************************************************
; SUI_Init - Call once on program start.
;****************************************************************
SUI_Init:
    ; Timer_Read hl             ;timer is initialized by SUI_DrawTick
    ; ld (SUI_LastDrawTime), hl

    call SUI_DrawTick

    ret

;****************************************************************
; SUI_Free - Call once on program exit.
;****************************************************************
;SUI_Free:
;
;    ret

;****************************************************************
; SUI_Reset - Call to reset UI state.
;****************************************************************
; SUI_Reset:
;
;     ret

;****************************************************************
; SUI_GameTick - Run sidebar game logic.
;****************************************************************
SUI_GameTick:
    ld hl, (SUI_LastDrawTime)
    ld de, 4                   ;draw timer only every 1/32 th of a second (4/128 th)
    add hl, de

    Timer_Read de
    sbc hl, de                  ;carry flag cleared by ADD HL, DE above
    call c, SUI_DrawTick

    ret

;****************************************************************
; SUI_DrawTick - Draw sidebar.
;****************************************************************
SUI_DrawTick:
    Timer_Read hl
    ld (SUI_LastDrawTime), hl

    ;draw timers
    xor a
    call SUI_DrawTimer
    ld a, 1
    call SUI_DrawTimer

    ret

;format: mm:ss or m:ss.d (minutes/seconds/deciseconds)
;        6 bytes for output plus null character
;also used as temporary 4-byte variable by SUI_DrawTimer
_sui_str_timer_out: rb 7
_sui_timer_y: dl 0

;****************************************************************
; SUI_DrawTimer - (internal) Draws timer for given side.
;
; INPUT:
;   A   = Color timer to draw
;
; DESTROYS: All
;****************************************************************
SUI_DrawTimer:
    push af                     ;preserve color to draw

    ;* * * * * * * * Create Timer String * * * * * * * *
    ;load timer value
    ld ix, Game_WhiteTimeLeft
    or a
    jr nz, .whiteTimer
;( .blackTimer: )
    lea ix, ix + 3
.whiteTimer:
    ld hl, (ix)

    ;calculate minute/second/decisecond values:
    ;
    ; minute = timer / 128 / 60
    ; second = (timer / 128) % 60
    ; decisecond = (timer * 10 / 128) % 10

    ld de, 0

    ;deciseconds
    push hl                     ;preserve timer value
    ld a, l
    add a                       ;multiply timer value by 2
    ld l, a
    ld h, 10                    ;multiply timer value by 10
    mlt hl
    ld e, h                     ;using the upper byte is equivalent to
                                ;dividing HL by 256, and X*20/256 = X*10/128
    pop hl                      ;restore timer value

    push de                     ;push decisecond parameter

    ;seconds
    add hl, hl                  ;HL = HL * 2
    ld (_sui_str_timer_out), hl

    sbc a                       ;get carry flag bit into upper byte of result
    and 1                       ;technically the range is not needed
    ld (_sui_str_timer_out+3), a;but id have to 0 the 4th byte anyway

    ld hl, (_sui_str_timer_out+1)   ;HL = HL / 256

    ld c, 60
    call Math_Div24_8

    ld e, a                     ;A is the remainder, so HL % 60 which gives seconds
    push de

    ;minutes
    ld e, l
    push de

    ld de, STR_FORMAT_TIMER_SHORT
    push de
    ld de, _sui_str_timer_out
    push de
    call ti.sprintf
    pop de
    pop de
    pop de
    pop de
    pop de

    ;* * * * * * * * Draw Timer String * * * * * * * *

    ;load y coordinate to draw timer
    ;
    ;by default the white timer is draw on the bottom, but
    ;if the persepective is fliped this would be as well.
    pop af                      ;restore color to draw
    ld b, a                     ;B = color timer to draw
    ld a, (BUI_Perspective)
    xor 1                       ;now 1 = PERSPECTIVE_BLACK, 0 = PERSPECTIVE_WHITE
    xor b                       ;now 1 = draw on bottom, 0 = draw on top

    ld hl, 3                    ;leave 3 pixels above text
    jr z, .drawOnTop
;( .drawOnBottom: )
    ld hl, 239-16-3             ;leave 3 pixels below text
.drawOnTop:
    ld (_sui_timer_y), hl

    ld iy, _sui_str_timer_out
    ld bc, 243
    ld de, (_sui_timer_y)
    ld hl, COLOR_WHITE * 256 + COLOR_BLACK
    call GFX_DrawTextLarge

    ret

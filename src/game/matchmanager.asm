;****************************************************************
;
; Central place from which the match is controlled. This includes
; timers, detecting when the game has ended, and managing either
; the computer or human input.
;
;****************************************************************

_Match_LastTickTime: dl 0       ;stores last time read by Match_GameTick to update a clock 

;****************************************************************
; Match_Start - Initialize chess engine and timers for match.
;
; INPUT:
;   IX  = FEN position string pointer
;
;   Expects Game_XXXXPlayerType,
;           Game_XXXXTimeLeft,
;           Game_XXXXIncrement
;       variables to be set.
;
; Destroys: All
;****************************************************************
Match_Start:
    push ix                     ;preserve fen string pointer
    call Engine_Init
    pop ix                      ;restore fen string pointer
    call Engine_Load

    call BUI_Reset

    ret

;****************************************************************
; Match_MakeMove - Called when Human/Computer makes a move, adds
;   increment onto the sides timer. Make sure to call before
;   Board_MakeMove so the correct C_WhiteToMove value is used.
;
; Destroys: All
;****************************************************************
Match_MakeMove:
    ld ix, Game_WhiteTimeLeft
    ld a, (C_WhiteToMove)
    or a
    jr nz, .whiteToMove
;( .blackToMove: )
    lea ix, ix + 3
.whiteToMove:
    ld hl, (ix)
    ld bc, (ix + Game_WhiteIncrement - Game_WhiteTimeLeft)

    add hl, bc
    ld (ix), hl

    Timer_Read hl
    ld (_Match_LastTickTime), hl

    ret

;****************************************************************
; Match_GameTick - Handles updaing the time remaining of the
;   current side to move.
;
; Destroys: All
;****************************************************************
Match_GameTick:
    ;calculate time since this subroutine last ran, this
    ;is then subtracted from the current sides time left.
    Timer_Read hl
    ld de, (_Match_LastTickTime)
    ld (_Match_LastTickTime), hl
    or a                        ;clear carry flag
    sbc hl, de

    ;update timers
    ld ix, Game_WhiteTimeLeft
    ld a, (C_WhiteToMove)
    or a
    jr nz, .whiteToMove
;( .blackToMove: )
    lea ix, ix + 3
.whiteToMove:

    ex de, hl                   ;swap time to subtract in DE    
    ld hl, (ix)                 ;load current time left
    sbc hl, de                  ;carry flag cleared by condition's OR A
    jr nc, .hasTimeRemaining
;( .noTimeRemaining: )
    ld hl, 0                    ;stop from wrapping around

    ;set arbiter result. Note A is still loaded with C_WhiteToMove
    add a                       ;1 ->  2, 0 -> 0
    neg                         ;1 -> -2, 0 -> 0
    add ARBITER_WHITE_NO_TIME+2 ;1 -> ARBITER_WHITE_NO_TIME, 0 -> ARBITER_BLACK_NO_TIME
    ld (Arbiter_Result), a

.hasTimeRemaining:
    ld (ix), hl

    ret

;****************************************************************
;   All interations between the chess engine and other parts
; of the program all happen through here.
;****************************************************************

;****************************************************************
; Engine_Init - Should only be called once. Not the reset subroutine.
;
; DESTROYS: All
;****************************************************************
Engine_Init:
    call PL_Init

    call Arbiter_Init

    call Engine_Reset

    ret

;****************************************************************
; Engine_Free - Should be called at the end of the program.
;
; DESTROYS: All
;****************************************************************
Engine_Free:
    call Arbiter_Free

    ret

;****************************************************************
; Engine_Reset - Used to reset all chess engine variables.
;
; DESTROYS: All
;****************************************************************
Engine_Reset:
    ld hl, C_Board      ;clear board representation array / piecelists
    ld (hl), 0
    ld de, C_Board + 1
    ld bc, 63
    ldir

    call PL_ResetAll

    ;reset board state stack pointer
    ld hl, C_BoardStateStack
    ld (_B_StateStackPtr), hl

    ret

;****************************************************************
; Engine_Load - Load board position from FEN string.
;
; INPUT:
;   IX  = FEN string.
;
; DESTROYS: All
;****************************************************************
Engine_Load:
    call FEN_Load
    call Engine_SetIndexVariables
    call Engine_SetPieceListVariables

    ret

;****************************************************************
; Engine_MakeMove - Play move on chessboard. Note that this assumes
;   that the variables set by Engine_SetIndexVariables are
;   already set.
;
; INPUT:
;   BC  = move
;
; DESTROYS: All
;****************************************************************
Engine_MakeMove := Board_MakeMove

;****************************************************************
; Engine_UnmakeMove - Undo just played move on chessboard.
;
; INPUT:
;   BC  = move
;
; DESTROYS: All
;****************************************************************
Engine_UnmakeMove := Board_UnmakeMove

;****************************************************************
; Engine_SetIndexVariables - Sets current/enemy index and color
; variables based on value of C_WhiteToMove.
;
; DESTROYS: AF
;****************************************************************
Engine_SetIndexVariables:
    ld a, (C_WhiteToMove)

    ld (C_CurrentIndex), a
    xor 1
    ld (C_EnemyIndex), a

    add a                   ; ~A *= 8
    add a
    add a

    ld (C_EnemyColor), a
    xor 8                   ;~A * 8 -> A * 8
    ld (C_CurrentColor), a

    ret

;****************************************************************
; Engine_SetPieceListVariables - (internal) sets C_CurrentPlPtr
;   and C_EnemyPlPtr based on value of C_WhiteToMove.
;
; DESTROYS: HL, AF
;****************************************************************
Engine_SetPieceListVariables:
    ld hl, PL_White
    ld de, PL_Black

    ld a, (C_WhiteToMove)
    or a
    jr nz, .whiteToMove
;( .whiteToMove: )
    ex hl, de                   ;swap
.whiteToMove:
    ld (C_CurrentPlPtr), hl
    ld (C_EnemyPlPtr), de

    ret

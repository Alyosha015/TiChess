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
    ld hl, _B_StateStackPtr
    ld de, C_BoardStateStack
    ld (hl), de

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
    or a
    jr z, .blackToMove
.whiteToMove:
    ld (C_CurrentIndex), a  ;since A = (C_WhiteToMove) = 1 here
    ld a, 8
    ld (C_CurrentColor), a

    xor a
    ld (C_EnemyIndex), a
    ld (C_EnemyColor), a

    ret
.blackToMove:
    ld (C_CurrentIndex), a  ;since A = (C_WhiteToMove) = 0 here
    ld (C_CurrentColor), a

    ld a, 1
    ld (C_EnemyIndex), a
    ld a, 8
    ld (C_EnemyColor), a

    ret

;****************************************************************
; Engine_SetPieceListVariables - (internal) sets C_CurrentPlPtr
;   and C_EnemyPlPtr based on value of C_WhiteToMove.
;
; DESTROYS: DE, AF
;****************************************************************
Engine_SetPieceListVariables:
    ld a, (C_WhiteToMove)
    or a
    jr z, .blackToMove
.whiteToMove:
    ld de, PL_White
    ld (C_CurrentPlPtr), de

    ld de, PL_Black
    ld (C_EnemyPlPtr), de

    ret
.blackToMove:
    ld de, PL_Black
    ld (C_CurrentPlPtr), de

    ld de, PL_White
    ld (C_EnemyPlPtr), de

    ret

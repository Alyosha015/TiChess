;****************************************************************
;
; Determines when and why a match ended. See chess/definitions.asm
; for possible result conditions.
;
; Because this is only called after every move it can't be used
; to find when a side's timer hits 0, game/matchmanager.asm
; handles that and sets the Arbiter_Result data.
;
;****************************************************************

Arbiter_Result: db 0

_Arbiter_MoveListPtr: dl 0

;****************************************************************
; BUI_Init - Call once on program start.
;****************************************************************
Arbiter_Init:
    call AllocMoves
    ld (_Arbiter_MoveListPtr), ix

    ret

;****************************************************************
; BUI_Free - Call once on program exit.
;****************************************************************
Arbiter_Free:
    ld ix, (_Arbiter_MoveListPtr)
    call FreeMoves

    ret

;****************************************************************
; Arbiter_JudgeMatch - Judges state of current chess match and
;   sets Arbiter_Result variables. Note that the timer based
;   match results are instead set by game/matchmanager.asm
;
; OUTPUT:
;   A   = Arbiter_Result
;
; DESTROYS: All
;****************************************************************
Arbiter_JudgeMatch:
    ld ix, (_Arbiter_MoveListPtr)
    call MoveGen_Generate

    ;test for checkmate and stalemate conditions
    ld a, (C_MoveCount)
    or a
    jr nz, .hasLegalMoves
;( .noLegalMoves: )

    ld a, (C_InCheck)
    or a
    jr z, .notInCheck
;( .inCheck: )              ;checkmate detected
    ld a, (C_WhiteToMove)
    or a
    ld a, ARBITER_WHITE_MATED
    jr nz, .checkmateWhiteToMove
;( .checkmateBlackToMove: )
    add ARBITER_BLACK_MATED - ARBITER_WHITE_MATED
.checkmateWhiteToMove:
    ld (Arbiter_Result), a
    ret

.notInCheck:                ;stalemate detected
    ld a, ARBITER_STALEMATE
    ld (Arbiter_Result), a
    ret
.hasLegalMoves:

;check for dead position cases
;   - king vs king
;   - bishop or knight vs nothing
;   - bishop vs bishop if they are on the same color square

    ;skip the check if there are any queens/rooks/pawns on the board
    ;this section also adds the total number of knights/bishops
    ;on the board, and the number of bishops per side on the board.

    ;REGISTERS:
    ;   C - total number of bishops/knights
    ;   IYL - moving side bishops
    ;   IYH - non-moving side bishops

    ;enemy pieces
    ld a, (_MG_EnemyBishopCount) ;internal move generator variables
    ld iyh, a
    ld c, a

    ld a, (_MG_EnemyQueenCount)
    or a
    jp nz, .skipMaterialCheck

    ld a, (_MG_EnemyRookCount)
    or a
    jp nz, .skipMaterialCheck

    ld hl, (C_EnemyPlPtr)
    ld de, PIECE_KNIGHT * 3                     ;knights
    add hl, de
    ld ix, (hl)
    ld a, (ix + PL_DATA_SIZE)
    add c
    ld c, a

    ld de, PIECE_PAWN * 3 - PIECE_KNIGHT * 3    ;pawns
    add hl, de
    ld ix, (hl)
    ld a, (ix + PL_DATA_SIZE)
    or a
    jr nz, .skipMaterialCheck

    ;friendly pieces
    ld hl, (C_CurrentPlPtr)
    ld de, PIECE_QUEEN * 3
    add hl, de
    ld ix, (hl)
    ld a, (ix + PL_DATA_SIZE)
    or a
    jr nz, .skipMaterialCheck

    ld de, PIECE_ROOK * 3 - PIECE_QUEEN * 3     ;rooks
    add hl, de
    ld ix, (hl)
    ld a, (ix + PL_DATA_SIZE)
    or a
    jr nz, .skipMaterialCheck

    ld de, PIECE_BISHOP * 3 - PIECE_ROOK * 3    ;bishops
    add hl, de
    ld ix, (hl)
    ld a, (ix + PL_DATA_SIZE)
    ld iyl, a
    add c
    ld c, a

    ld de, PIECE_KNIGHT * 3 - PIECE_BISHOP * 3  ;knights
    add hl, de
    ld ix, (hl)
    ld a, (ix + PL_DATA_SIZE)
    add c
    ld c, a

    ld de, PIECE_PAWN * 3 - PIECE_KNIGHT * 3    ;pawns
    add hl, de
    ld ix, (hl)
    ld a, (ix + PL_DATA_SIZE)
    or a
    jr nz, .skipMaterialCheck

    ;draw by material if there the number of bishops/knights is <= 1
    ld a, c
    cp 2
    jr c, .drawNoMaterial

    ;two same square color bishops case
    ; cp 2                  ;check there are 2 bishops/knights total
                            ;note that CP 2 was already computed above
    jr nz, .skipMaterialCheck
    dec iyl                 ;one friendly bishop
    jr nz, .skipMaterialCheck
    dec iyh                 ;one enemy bishop
    jr nz, .skipMaterialCheck

    ;get positions of both bishops
    ld hl, (C_CurrentPlPtr)
    ld de, PIECE_BISHOP * 3
    add hl, de
    ld hl, (hl)
    ld a, (hl)

    ld hl, (C_EnemyPlPtr)
    add hl, de
    ld hl, (hl)
    xor (hl)
    ld b, a
    rrca
    rrca
    rrca
    xor b
    rrca
    jr c, .skipMaterialCheck

.drawNoMaterial:
    ld a, ARBITER_DRAW_NO_MATERIAL
    ld (Arbiter_Result), a
    ret

.skipMaterialCheck:

    ;no conditions were found
    xor a                   ;ARBITER_IN_PROGRESS = 0
    ld (Arbiter_Result), a

    ret

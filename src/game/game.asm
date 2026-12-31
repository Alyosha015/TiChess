;****************************************************************
; GameInit - Intilizing timers, ui, engine, etc.
;****************************************************************
GameInit:
    call Timer_Disable
    call Timer_Reset
    call Timer_Enable

;Ui
    call GFX_InitColorPalette
    call GFX_LoadLargeFont

;Game Logic
    call BUI_Init
    call SUI_Init

    ld a, PLAYER_TYPE_HUMAN
    ld (Game_WhitePlayerType), a
    ld (Game_BlackPlayerType), a

    ld hl, 120 * 128            ; 120 second timer
    ld (Game_WhiteTimeLeft), hl
    ld (Game_BlackTimeLeft), hl

    ld hl, 5 * 128              ; 5 second increment
    ld (Game_WhiteIncrement), hl
    ld (Game_BlackIncrement), hl

    ; ld ix, STR_FEN_START_POSITION
    ld ix, TEST_FEN
    call Match_Start

    ret

;****************************************************************
; GameExit - Call to properly exit program.
;****************************************************************
GameExit:
    call Engine_Free

    call BUI_Free

    call Exit

    ret

;****************************************************************
; GameTick - All game logic and rendering.
;****************************************************************
GameTick:
    
    call Keyboard_Poll
    ld a, (ti.kbdG6)
    bit ti.kbitClear, a
    call nz, GameExit

    call Match_GameTick

    call BUI_GameTick
    call SUI_GameTick

    ret
TEST_FEN: 
    db "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - ", 0

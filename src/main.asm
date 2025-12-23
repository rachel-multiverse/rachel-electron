; =============================================================================
; RACHEL - ACORN ELECTRON MAIN MODULE
; 6502 Assembly (BeebAsm syntax) - Entry point and main loop
; =============================================================================

ORG $1900
GUARD $7C00

.start
    SEI
    JSR init_system
    JSR display_init
    JSR display_title

    ; Get server address
    JSR input_ip_address

    ; Connect to server
    JSR do_connect
    BCC conn_ok
    JMP conn_failed
.conn_ok

    ; Initialize RUBP
    JSR rubp_init

    ; Send HELLO with player name and platform ID
    JSR send_hello

    ; Wait for game to start
    JSR wait_for_game

    ; Main game loop
.main_loop
    JSR net_recv
    BCS ml_no_msg

    JSR rubp_validate
    BCS ml_no_msg

    LDA rx_buffer+6         ; Message type
    CMP #MSG_GAME_STATE
    BNE ml_check_end

    JSR process_game_state
    JSR render_game
    JMP ml_input

.ml_check_end
    CMP #MSG_GAME_END
    BNE ml_no_msg
    JMP game_over

.ml_no_msg
.ml_input
    ; Check if it's our turn
    LDA CURRENT_TURN
    CMP MY_INDEX
    BNE main_loop

    ; Handle input
    JSR get_input
    CMP #KEY_QUIT
    BEQ quit_game
    CMP #KEY_LEFT
    BEQ ml_left
    CMP #KEY_RIGHT
    BEQ ml_right
    CMP #KEY_SELECT
    BEQ ml_select
    CMP #KEY_PLAY
    BNE ml_chk_draw
    JMP ml_play
.ml_chk_draw
    CMP #KEY_DRAW
    BNE ml_to_loop
    JMP ml_draw
.ml_to_loop
    JMP main_loop

.ml_left
    JSR cursor_left
    JSR render_hand
    JMP main_loop

.ml_right
    JSR cursor_right
    JSR render_hand
    JMP main_loop

.ml_select
    JSR toggle_select
    JSR render_hand
    JMP main_loop

.ml_play
    JSR count_selected
    BNE ml_play_cont
    JMP main_loop           ; Nothing selected
.ml_play_cont
    JSR build_play_msg
    JSR net_send
    JMP main_loop

.ml_draw
    JSR send_draw
    JMP main_loop

.conn_failed
    JSR display_clear
    LDA #LO(msg_conn_fail)
    LDY #HI(msg_conn_fail)
    JSR print_string
    JMP wait_key

.game_over
    JSR display_clear
    LDA #LO(msg_game_over)
    LDY #HI(msg_game_over)
    JSR print_string
    JSR wait_key

.quit_game
    JSR net_close
    CLI
    RTS

; -----------------------------------------------------------------------------
; Helper routines
; -----------------------------------------------------------------------------
.init_system
    JSR net_init
    RTS

.input_ip_address
    JSR display_clear
    LDA #LO(msg_enter_ip)
    LDY #HI(msg_enter_ip)
    JSR print_string
    JSR input_line
    RTS

.do_connect
    JSR display_clear
    LDA #LO(msg_connecting)
    LDY #HI(msg_connecting)
    JSR print_string
    JSR net_connect
    RTS

.wait_for_game
    JSR display_clear
    LDA #LO(msg_waiting)
    LDY #HI(msg_waiting)
    JSR print_string
.wfg_loop
    JSR net_recv
    BCS wfg_loop
    JSR rubp_validate
    BCS wfg_loop
    LDA rx_buffer+6
    CMP #MSG_GAME_STATE
    BNE wfg_loop
    JSR process_game_state
    RTS

.rubp_validate
    LDA rx_buffer
    CMP #'R'
    BNE rv_fail
    LDA rx_buffer+1
    CMP #'A'
    BNE rv_fail
    LDA rx_buffer+2
    CMP #'C'
    BNE rv_fail
    LDA rx_buffer+3
    CMP #'H'
    BNE rv_fail
    CLC
    RTS
.rv_fail
    SEC
    RTS

.count_selected
    LDX #0
    LDY #0
.cs_loop
    LDA selected_flags,X
    BEQ cs_next
    INY
.cs_next
    INX
    CPX HAND_COUNT
    BNE cs_loop
    TYA
    RTS

.build_play_msg
    LDA #MSG_PLAY_CARDS
    JSR build_header
    JSR count_selected
    STA tx_buffer+16
    LDA nominated_suit
    STA tx_buffer+17
    LDX #0
    LDY #0
.bpm_loop
    LDA selected_flags,X
    BEQ bpm_next
    LDA MY_HAND,X
    STA tx_buffer+18,Y
    INY
.bpm_next
    INX
    CPX HAND_COUNT
    BNE bpm_loop
    ; Clear selection
    LDX #0
    LDA #0
.bpm_clr
    STA selected_flags,X
    INX
    CPX #16
    BNE bpm_clr
    RTS

; wait_key is defined in input.asm

; -----------------------------------------------------------------------------
; Data
; -----------------------------------------------------------------------------
.msg_enter_ip
    EQUS "ENTER SERVER IP:"
    EQUB 13, 0
.msg_connecting
    EQUS "CONNECTING..."
    EQUB 13, 0
.msg_waiting
    EQUS "WAITING FOR GAME..."
    EQUB 13, 0
.msg_conn_fail
    EQUS "CONNECTION FAILED"
    EQUB 13, 0
.msg_game_over
    EQUS "GAME OVER!"
    EQUB 13, 0

.selected_flags
    SKIP 16

; -----------------------------------------------------------------------------
; Includes
; -----------------------------------------------------------------------------
INCLUDE "equates.asm"
INCLUDE "display.asm"
INCLUDE "input.asm"
INCLUDE "game.asm"
INCLUDE "connect.asm"
INCLUDE "rubp.asm"
INCLUDE "net/wifi.asm"

.end

SAVE "RACHEL", start, end, start

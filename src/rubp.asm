; =============================================================================
; ACORN ELECTRON RUBP PROTOCOL MODULE
; Message types defined in equates.asm
; =============================================================================

.rubp_init
    LDA #0
    STA rubp_seq
    STA last_recv_seq
    RTS

.rubp_seq       EQUB 0
.last_recv_seq  EQUB 0

.build_header
    STA msg_type_temp
    LDA #'R'
    STA tx_buffer
    LDA #'A'
    STA tx_buffer+1
    LDA #'C'
    STA tx_buffer+2
    LDA #'H'
    STA tx_buffer+3
    LDA #$01
    STA tx_buffer+4
    LDA #$00
    STA tx_buffer+5
    LDA msg_type_temp
    STA tx_buffer+6
    LDA #$00
    STA tx_buffer+7
    STA tx_buffer+8
    LDA rubp_seq
    STA tx_buffer+9
    INC rubp_seq
    LDA player_id
    STA tx_buffer+10
    LDA player_id+1
    STA tx_buffer+11
    LDA game_id
    STA tx_buffer+12
    LDA game_id+1
    STA tx_buffer+13
    LDA #$00
    STA tx_buffer+14
    STA tx_buffer+15
    RTS

.msg_type_temp  EQUB 0
.player_id      EQUW 0
.game_id        EQUW 0

.send_hello
    LDA #MSG_HELLO
    JSR build_header
    ; Clear payload first
    LDX #16
    LDA #0
.sh_clear
    STA tx_buffer,X
    INX
    CPX #64
    BNE sh_clear
    ; Copy player name to payload bytes 0-15
    LDX #0
.sh_name
    LDA player_name,X
    BEQ sh_name_done
    STA tx_buffer+16,X
    INX
    CPX #16
    BNE sh_name
.sh_name_done
    ; Platform ID at payload bytes 16-17 (big-endian)
    ; Electron = 0x00A6
    LDA #PLATFORM_ID_HI
    STA tx_buffer+32       ; payload+16
    LDA #PLATFORM_ID_LO
    STA tx_buffer+33       ; payload+17
    JSR net_send
    RTS

.player_name    EQUS "ELECTRON"
                EQUB 0
                SKIP 7             ; Pad to 16 bytes

.send_ready
    LDA #MSG_READY
    JSR build_header
    LDX #16
    LDA #0
.sr_clear
    STA tx_buffer,X
    INX
    CPX #64
    BNE sr_clear
    JSR net_send
    RTS

.send_play_cards
    STX card_count_temp
    LDA #MSG_PLAY_CARDS
    JSR build_header
    LDA card_count_temp
    STA tx_buffer+16
    LDA nominated_suit
    STA tx_buffer+17
    LDX #0
.spc_copy
    CPX card_count_temp
    BCS spc_pad
    LDA card_play_buf,X
    STA tx_buffer+18,X
    INX
    BNE spc_copy
.spc_pad
    CPX #8
    BCS spc_done
    LDA #0
    STA tx_buffer+18,X
    INX
    BNE spc_pad
.spc_done
    LDX #26
.spc_clear
    LDA #0
    STA tx_buffer,X
    INX
    CPX #64
    BNE spc_clear
    JSR net_send
    RTS

.card_count_temp    EQUB 0
.nominated_suit     EQUB $FF
.card_play_buf      EQUB 0,0,0,0,0,0,0,0

.send_draw
    LDA #MSG_DRAW_CARD
    JSR build_header
    LDX #16
    LDA #0
.sd_clear
    STA tx_buffer,X
    INX
    CPX #64
    BNE sd_clear
    JSR net_send
    RTS

.receive_message
    JSR net_recv
    BCS rm_none
    LDA rx_buffer
    CMP #'R'
    BNE rm_invalid
    LDA rx_buffer+1
    CMP #'A'
    BNE rm_invalid
    LDA rx_buffer+2
    CMP #'C'
    BNE rm_invalid
    LDA rx_buffer+3
    CMP #'H'
    BNE rm_invalid
    LDA rx_buffer+9
    STA last_recv_seq
    LDA rx_buffer+6
    CLC
    RTS
.rm_invalid
.rm_none
    LDA #0
    SEC
    RTS

.process_game_state
    LDA rx_buffer+16
    STA CURRENT_TURN
    LDA rx_buffer+17
    STA DIRECTION
    LDA rx_buffer+18
    STA DISCARD_TOP
    LDA rx_buffer+19
    STA NOMINATED_SUIT
    LDA rx_buffer+20
    STA PENDING_DRAWS
    LDA rx_buffer+21
    STA PENDING_SKIPS
    LDX #0
.pgs_counts
    LDA rx_buffer+22,X
    STA PLAYER_COUNTS,X
    INX
    CPX #8
    BNE pgs_counts
    LDA rx_buffer+30
    STA MY_INDEX
    LDA rx_buffer+31
    STA HAND_COUNT
    LDX #0
.pgs_hand
    LDA rx_buffer+32,X
    STA MY_HAND,X
    INX
    CPX #16
    BNE pgs_hand
    RTS

.tx_buffer  SKIP 64
.rx_buffer  SKIP 64

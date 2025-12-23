; =============================================================================
; ACORN ELECTRON WIFI NETWORK DRIVER
; Plus 1 Serial Port
; =============================================================================

.net_state  EQUB 0

.net_init
    ; Initialize Plus 1 serial (if present)
    CLC
    RTS

.net_connect
    LDA #1
    STA net_state
    LDY #0
.nc_send
    LDA at_connect,Y
    BEQ nc_wait
    JSR send_byte
    INY
    BNE nc_send
.nc_wait
    JSR wait_response
    BCS nc_fail
    LDA #2
    STA net_state
    CLC
    RTS
.nc_fail
    LDA #0
    STA net_state
    SEC
    RTS

.at_connect
    EQUS "AT+CIPSTART"
    EQUB 13, 0

.net_close
    LDY #0
.ncl_send
    LDA at_close,Y
    BEQ ncl_done
    JSR send_byte
    INY
    BNE ncl_send
.ncl_done
    LDA #0
    STA net_state
    RTS

.at_close
    EQUS "AT+CIPCLOSE"
    EQUB 13, 0

.net_send
    LDA net_state
    CMP #2
    BNE ns_fail
    LDX #0
.ns_loop
    LDA tx_buffer,X
    JSR send_byte
    INX
    CPX #64
    BNE ns_loop
    CLC
    RTS
.ns_fail
    SEC
    RTS

.net_recv
    LDA net_state
    CMP #2
    BNE nr_fail
    LDX #0
.nr_loop
    JSR recv_byte_timeout
    BCS nr_partial
    STA rx_buffer,X
    INX
    CPX #64
    BNE nr_loop
    CLC
    RTS
.nr_partial
    LDA #0
.nr_fill
    STA rx_buffer,X
    INX
    CPX #64
    BNE nr_fill
.nr_fail
    SEC
    RTS

.send_byte
    PHA
.sb_wait
    LDA PLUS1_STATUS
    AND #SERIAL_TDRE
    BEQ sb_wait
    PLA
    STA PLUS1_DATA
    RTS

.recv_byte_timeout
    LDX #0
    LDY #0
.rbt_loop
    LDA PLUS1_STATUS
    AND #SERIAL_RDRF
    BNE rbt_got
    DEX
    BNE rbt_loop
    DEY
    BNE rbt_loop
    SEC
    RTS
.rbt_got
    LDA PLUS1_DATA
    CLC
    RTS

.wait_response
    LDX #0
.wr_loop
    JSR recv_byte_timeout
    BCS wr_timeout
    CMP #'O'
    BNE wr_loop
    JSR recv_byte_timeout
    BCS wr_timeout
    CMP #'K'
    BNE wr_loop
    CLC
    RTS
.wr_timeout
    SEC
    RTS

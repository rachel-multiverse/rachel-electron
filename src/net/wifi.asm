; =============================================================================
; ACORN ELECTRON WIFI NETWORK DRIVER
; Roland Leurs Electron WiFi cartridge (ESP8266 + 16C2552 UART)
; =============================================================================

.net_state  EQUB 0

.net_init
    ; Divisor 1 at 1.8432 MHz gives 115200 baud, 8N1.
    LDA WIFI_UART_LCR
    ORA #$80
    STA WIFI_UART_LCR
    LDA #1
    STA WIFI_UART_DLL
    LDA #0
    STA WIFI_UART_DLM
    LDA #3
    STA WIFI_UART_LCR
    LDA #1
    STA WIFI_UART_FCR
    ; DTR low enables the ESP8266 on this cartridge.
    LDA WIFI_UART_MCR
    AND #$7E
    STA WIFI_UART_MCR
    LDA #0
    STA net_state
    JSR send_at
    BCS ni_fail
    CLC
    RTS
.ni_fail
    SEC
    RTS

.net_connect
    LDA #1
    STA net_state
    LDA #<at_connect
    STA zp_ptr
    LDA #>at_connect
    STA zp_ptr+1
    JSR send_string
    LDX #0
.nc_ip
    LDA server_ip,X
    JSR send_decimal
    CPX #3
    BCS nc_port
    LDA #'.'
    JSR send_byte
    INX
    BNE nc_ip
.nc_port
    LDA #34
    JSR send_byte
    LDA #<at_port
    STA zp_ptr
    LDA #>at_port
    STA zp_ptr+1
    JSR send_string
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
    EQUS "AT+CIPSTART="
    EQUB 34
    EQUS "TCP"
    EQUB 34, ',', 34, 0
.at_port
    EQUS ",6502"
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
    LDA #<at_send
    STA zp_ptr
    LDA #>at_send
    STA zp_ptr+1
    JSR send_string
    LDA #13
    JSR send_byte
    JSR wait_prompt
    BCS ns_fail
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
.at_send
    EQUS "AT+CIPSEND=64", 0

.net_recv
    LDA net_state
    CMP #2
    BNE nr_fail
    ; Discard ESP-AT +IPD/status text and synchronise on RUBP magic.
.nr_find_r
    JSR recv_byte_timeout
    BCS nr_fail
    CMP #'R'
    BNE nr_find_r
    STA rx_buffer
    LDX #1
.nr_magic
    JSR recv_byte_timeout
    BCS nr_fail
    CMP rubp_magic,X
    BNE nr_find_r
    STA rx_buffer,X
    INX
    CPX #4
    BNE nr_magic
.nr_loop
    JSR recv_byte_timeout
    BCS nr_fail
    STA rx_buffer,X
    INX
    CPX #64
    BNE nr_loop
    CLC
    RTS
.nr_fail
    SEC
    RTS
.rubp_magic
    EQUS "RACH"

.send_byte
    PHA
.sb_wait
    LDA WIFI_UART_LSR
    AND #SERIAL_TDRE
    BEQ sb_wait
    PLA
    STA WIFI_UART_THR
    RTS

.recv_byte_timeout
    LDX #0
    LDY #0
.rbt_loop
    LDA WIFI_UART_LSR
    AND #SERIAL_RDRF
    BNE rbt_got
    DEX
    BNE rbt_loop
    DEY
    BNE rbt_loop
    SEC
    RTS
.rbt_got
    LDA WIFI_UART_RHR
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

.wait_prompt
    JSR recv_byte_timeout
    BCS wp_timeout
    CMP #'>'
    BNE wait_prompt
    CLC
    RTS
.wp_timeout
    SEC
    RTS

.send_at
    LDA #'A'
    JSR send_byte
    LDA #'T'
    JSR send_byte
    LDA #13
    JSR send_byte
    JMP wait_response

.send_string
    LDY #0
.ss_loop
    LDA (zp_ptr),Y
    BEQ ss_done
    JSR send_byte
    INY
    BNE ss_loop
.ss_done
    RTS

; Send unsigned A as decimal, preserving X (the IP-octet index).
.send_decimal
    STA zp_temp3
    TXA
    PHA
    LDX #0
.sd_hundreds
    LDA zp_temp3
    CMP #100
    BCC sd_tens_start
    SEC
    SBC #100
    STA zp_temp3
    INX
    BNE sd_hundreds
.sd_tens_start
    TXA
    BEQ sd_no_hundreds
    ORA #'0'
    JSR send_byte
.sd_no_hundreds
    LDY #0
.sd_tens
    LDA zp_temp3
    CMP #10
    BCC sd_units
    SEC
    SBC #10
    STA zp_temp3
    INY
    BNE sd_tens
.sd_units
    TYA
    BNE sd_emit_tens
    CPX #0
    BEQ sd_emit_units
.sd_emit_tens
    ORA #'0'
    JSR send_byte
.sd_emit_units
    LDA zp_temp3
    ORA #'0'
    JSR send_byte
    PLA
    TAX
    RTS

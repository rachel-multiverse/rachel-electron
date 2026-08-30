; =============================================================================
; ACORN ELECTRON CONNECTION MODULE
; =============================================================================

.connect_server
    JSR net_init
    BCS conn_fail
    JSR net_connect
    BCS conn_fail
    LDA #1
    STA connected
    CLC
    RTS
.conn_fail
    LDA #0
    STA connected
    SEC
    RTS

.conn_port   EQUW 0
.connected   EQUB 0
.server_ip   EQUB 0, 0, 0, 0

.disconnect
    LDA connected
    BEQ disc_done
    JSR net_close
    LDA #0
    STA connected
.disc_done
    RTS

.show_connect_screen
    JSR display_init
    LDX #10
    LDY #8
    JSR set_cursor
    LDA #<cs_title
    STA zp_ptr
    LDA #>cs_title
    STA zp_ptr+1
    JSR print_string
    LDX #8
    LDY #10
    JSR set_cursor
    LDA #<cs_prompt
    STA zp_ptr
    LDA #>cs_prompt
    STA zp_ptr+1
    JSR print_string
    LDX #8
    LDY #12
    JSR set_cursor
    RTS

.cs_title   EQUS "CONNECT TO RACHEL", 0
.cs_prompt  EQUS "SERVER IP (PORT 8765): ", 0

.get_server_address
    JSR show_connect_screen
    LDA #<input_buffer
    STA zp_ptr
    LDA #>input_buffer
    STA zp_ptr+1
    LDX #15
    JSR input_line
    CMP #0
    BEQ gsa_cancel
    JSR parse_ip
    BCS gsa_cancel
    CLC
    RTS
.gsa_cancel
    SEC
    RTS

.parse_ip
    LDY #0
    LDX #0
.pi_byte
    LDA #0
    STA zp_temp1
.pi_digit
    LDA (zp_ptr),Y
    BEQ pi_end_byte
    CMP #'.'
    BEQ pi_next
    CMP #'0'
    BCC pi_error
    CMP #':'
    BCS pi_end_byte
    SEC
    SBC #'0'
    STA zp_temp2
    LDA zp_temp1
    ASL A
    ASL A
    ADC zp_temp1
    ASL A
    ADC zp_temp2
    STA zp_temp1
    INY
    BNE pi_digit
.pi_next
    LDA zp_temp1
    STA server_ip,X
    INX
    INY
    CPX #4
    BCC pi_byte
.pi_error
    SEC
    RTS
.pi_end_byte
    LDA zp_temp1
    STA server_ip,X
    CLC
    RTS

.input_buffer   SKIP 16

.show_connecting
    LDX #12
    LDY #14
    JSR set_cursor
    LDA #<sc_msg
    STA zp_ptr
    LDA #>sc_msg
    STA zp_ptr+1
    JSR print_string
    RTS
.sc_msg EQUS "CONNECTING...", 0

.show_connect_error
    LDX #10
    LDY #14
    JSR set_cursor
    LDA #<sce_msg
    STA zp_ptr
    LDA #>sce_msg
    STA zp_ptr+1
    JSR print_string
    JSR wait_key
    RTS
.sce_msg    EQUS "CONNECTION FAILED!", 0

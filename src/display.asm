; =============================================================================
; ACORN ELECTRON DISPLAY MODULE
; Same API as BBC Micro, uses Mode 6
; =============================================================================

; -----------------------------------------------------------------------------
; Initialize display
; -----------------------------------------------------------------------------
.display_init
    ; Select Mode 6 (40x25, 2 colors)
    LDA #22
    JSR OSWRCH
    LDA #6
    JSR OSWRCH

    ; Hide cursor
    LDA #23
    JSR OSWRCH
    LDA #1
    JSR OSWRCH
    LDA #0
    LDX #7
.di_loop
    JSR OSWRCH
    DEX
    BNE di_loop

    RTS

; -----------------------------------------------------------------------------
; Set cursor position
; Input: X = column (0-39), Y = row (0-24)
; -----------------------------------------------------------------------------
.set_cursor
    STX zp_cursor_x
    STY zp_cursor_y

    ; VDU 31,x,y
    LDA #31
    JSR OSWRCH
    TXA
    JSR OSWRCH
    TYA
    JSR OSWRCH
    RTS

; -----------------------------------------------------------------------------
; Print character at cursor (advances cursor)
; Input: A = character
; -----------------------------------------------------------------------------
.print_char
    JSR OSWRCH
    INC zp_cursor_x
    RTS

; -----------------------------------------------------------------------------
; Print null-terminated string
; Input: zp_ptr = string address
; -----------------------------------------------------------------------------
.print_string
    LDY #0
.ps_loop
    LDA (zp_ptr),Y
    BEQ ps_done
    JSR OSWRCH
    INY
    BNE ps_loop
.ps_done
    RTS

; -----------------------------------------------------------------------------
; Clear a row
; Input: Y = row number
; -----------------------------------------------------------------------------
.clear_row
    LDX #0
    JSR set_cursor

    LDX #SCREEN_WIDTH
    LDA #32
.clr_loop
    JSR OSWRCH
    DEX
    BNE clr_loop
    RTS

; -----------------------------------------------------------------------------
; Draw horizontal border
; Input: Y = row number
; -----------------------------------------------------------------------------
.draw_border
    LDX #0
    JSR set_cursor

    LDX #SCREEN_WIDTH
    LDA #'-'
.db_loop
    JSR OSWRCH
    DEX
    BNE db_loop
    RTS

; -----------------------------------------------------------------------------
; Print a card
; Input: A = card byte (rank in low nibble, suit in bits 4-5)
; -----------------------------------------------------------------------------
.print_card
    PHA

    AND #$0F            ; Get rank
    TAX
    LDA rank_chars,X
    JSR OSWRCH

    PLA
    LSR A
    LSR A
    LSR A
    LSR A
    AND #$03            ; Get suit
    TAX
    LDA suit_chars,X
    JSR OSWRCH

    RTS

.rank_chars EQUS "?A23456789TJQK"
.suit_chars EQUS "HDCS"

; -----------------------------------------------------------------------------
; Clear display
; -----------------------------------------------------------------------------
.display_clear
    LDA #12
    JSR OSWRCH
    RTS

; -----------------------------------------------------------------------------
; Display title screen
; -----------------------------------------------------------------------------
.display_title
    JSR display_clear
    LDY #5
    LDX #10
    JSR set_cursor
    LDA #LO(title_str)
    STA zp_ptr
    LDA #HI(title_str)
    STA zp_ptr+1
    JSR print_string
    RTS

.title_str
    EQUS "===== RACHEL ====="
    EQUB 0

; -----------------------------------------------------------------------------
; Print 2-digit number
; Input: A = number (0-99)
; -----------------------------------------------------------------------------
.print_number_2d
    STA zp_temp3
    LDX #0
.pn2d_tens
    CMP #10
    BCC pn2d_print
    SEC
    SBC #10
    INX
    BNE pn2d_tens
.pn2d_print
    STA zp_temp3
    TXA
    ORA #'0'
    JSR OSWRCH
    LDA zp_temp3
    ORA #'0'
    JSR OSWRCH
    RTS

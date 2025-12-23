; =============================================================================
; ACORN ELECTRON INPUT MODULE
; Same API as BBC Micro
; =============================================================================

; -----------------------------------------------------------------------------
; Get input for game (blocking)
; Returns: A = key code
; -----------------------------------------------------------------------------
.get_input
    JSR wait_key
    RTS

; -----------------------------------------------------------------------------
; Wait for key (blocking)
; Returns: A = key code
; -----------------------------------------------------------------------------
.wait_key
    JSR OSRDCH
    RTS

; -----------------------------------------------------------------------------
; Check for key (non-blocking)
; Returns: A = key if pressed, 0 if no key
; -----------------------------------------------------------------------------
.check_key
    LDA #$81            ; OSBYTE $81 - read key with timeout
    LDX #0              ; Timeout low
    LDY #0              ; Timeout high (immediate)
    JSR OSBYTE
    CPY #$FF            ; No key?
    BEQ ck_none
    TXA                 ; Key code in X
    RTS
.ck_none
    LDA #0
    RTS

; -----------------------------------------------------------------------------
; Input line
; Input: zp_ptr = buffer, X = max length
; Returns: A = length entered
; -----------------------------------------------------------------------------
.input_line
    STX zp_temp1        ; Max length
    LDY #0              ; Current position

.il_loop
    JSR wait_key

    CMP #KEY_RETURN
    BEQ il_done

    CMP #KEY_DELETE
    BEQ il_delete

    CPY zp_temp1
    BCS il_loop         ; At max

    CMP #32
    BCC il_loop         ; Non-printable
    CMP #127
    BCS il_loop

    STA (zp_ptr),Y
    INY
    JSR OSWRCH
    JMP il_loop

.il_delete
    CPY #0
    BEQ il_loop

    DEY
    LDA #KEY_DELETE
    JSR OSWRCH
    LDA #' '
    JSR OSWRCH
    LDA #KEY_DELETE
    JSR OSWRCH
    JMP il_loop

.il_done
    LDA #0
    STA (zp_ptr),Y
    TYA
    RTS

; -----------------------------------------------------------------------------
; Cursor movement and selection
; -----------------------------------------------------------------------------
.cursor_left
    LDA CURSOR_POS
    BEQ cl_done
    DEC CURSOR_POS
.cl_done
    RTS

.cursor_right
    LDA CURSOR_POS
    CLC
    ADC #1
    CMP HAND_COUNT
    BCS cr_done
    INC CURSOR_POS
.cr_done
    RTS

.toggle_select
    LDA CURSOR_POS
    CMP #8
    BCS ts_high
    ; Low byte
    TAX
    LDA #1
.ts_shift
    CPX #0
    BEQ ts_toggle_lo
    ASL A
    DEX
    BNE ts_shift
.ts_toggle_lo
    EOR SELECTED_LO
    STA SELECTED_LO
    RTS
.ts_high
    SEC
    SBC #8
    TAX
    LDA #1
.ts_shift2
    CPX #0
    BEQ ts_toggle_hi
    ASL A
    DEX
    BNE ts_shift2
.ts_toggle_hi
    EOR SELECTED_HI
    STA SELECTED_HI
    RTS

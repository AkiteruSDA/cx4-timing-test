; Subtract two 32-bit numbers
; X:Y = X:Y - ($05, s):($03, s)
;
; Params
; X - High word of first operand
; Y - Low word of first operand
; Stack offset $05 - High word of second operand
; Stack offset $03 - Low word of second operand
; Results
; X - High word of result
; Y - Low word of result
Sub32:
    rep #$20 ; Set A to 16-bit for this calculation
    tya
    sec ; Set carry tells sbc there's no borrow coming in
    sbc $03, s ; Low word of first - low word of second
    tay
    txa
    sbc $05, s ; High word of first - high word of second - borrow from last sbc
    tax
    sep #$20 ; Set A back to 8-bit
    rts

; Compare two 32-bit numbers
;
; Params
; X - High word of first operand
; Y - Low word of first operand
; Stack offset $05 - High word of second operand
; Stack offset $03 - Low word of second operand
; Results
; Carry - Set if first >= second
; Zero - Set if first == second
Cmp32:
    rep #$20 ; Set A to 16-bit for this calculation
    txa
    cmp $05, s ; High word of first - high word of second
    bne @done ; High words are different, so done
    tya
    cmp $03, s ; Compare low words if high words are equal
@done
    sep #$20 ; Set A back to 8-bit
    rts

; Add two 32-bit numbers
; X:Y = X:Y + ($05, s):($03, s)
;
; Params
; X - High word of first operand
; Y - Low word of first operand
; Stack offset $05 - High word of second operand
; Stack offset $03 - Low word of second operand
; Results
; X - High word of result
; Y - Low word of result
Add32:
    rep #$20 ; Set A to 16-bit for this calculation
    tya
    clc ; Clear carry for adc
    adc $03, s ; Low word of first + low word of second
    tay
    txa
    adc $05, s ; High word of first + high word of second + carry from last adc
    tax
    sep #$20 ; Set A back to 8-bit
    rts

; Divide a 32-bit number by 2 (right shift)
;
; Params
; X - High word of number
; Y - Low word of number
; Results
; X - High word of result
; Y - Low word of result
Half32:
    rep #$20 ; Set A to 16-bit for this calculation
    txa
    lsr a ; Bit 0 goes into carry
    tax
    tya
    ror a ; Carry goes into bit 15
    tay
    sep #$20 ; Set A back to 8-bit
    rts

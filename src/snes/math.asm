; Subtract two 32-bit numbers
; X:Y = X:Y - RegW:RegV
;
; Params
; X - High word of first operand
; Y - Low word of first operand
; RegW - High word of second operand
; RegV - Low word of second operand
; Results
; X - High word of result
; Y - Low word of result
Sub32:
    rep #$20 ; Set A to 16-bit for this calculation
    tya
    sec ; Set carry tells sbc there's no borrow coming in
    sbc RegV ; Low word of first - low word of second
    tay
    txa
    sbc RegW ; High word of first - high word of second - borrow from last sbc
    tax
    sep #$20 ; Set A back to 8-bit
    rts

; Add two 32-bit numbers
; X:Y = X:Y + RegW:RegV
;
; Params
; X - High word of first operand
; Y - Low word of first operand
; RegW - High word of second operand
; RegV - Low word of second operand
; Results
; X - High word of result
; Y - Low word of result
Add32:
    rep #$20 ; Set A to 16-bit for this calculation
    tya
    clc ; Clear carry for adc
    adc RegV ; Low word of first + low word of second
    tay
    txa
    adc RegW ; High word of first + high word of second + carry from last adc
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

; Multiply a 32-bit number by 2 (left shift)
;
; Params
; X - High word of number
; Y - Low word of number
; Results
; X - High word of result
; Y - Low word of result
Double32:
    rep #$20 ; Set A to 16-bit for this calculation
    tya
    asl a ; Bit 15 goes into carry
    tay
    txa
    rol a ; Carry goes into bit 0
    tax
    sep #$20 ; Set A back to 8-bit
    rts

; Multiply two 32-bit numbers using shift and add algorithm
; X:Y = X:Y * RegW:RegV
;
; Params
; X - High word of first operand
; Y - Low word of first operand
; RegW - High word of second operand
; RegV - Low word of second operand
; Results
; X - High word of result
; Y - Low word of result
Mult32:
    rep #$20 ; Make A 16-bit
    phx
    phy
    lda #32 ; One loop per bit
    pha
    ldx #0
    ldy #0 ; X:Y is running product

    ; Stack offset $01 is loop counter
    ; Stack offset $03 is multiplier low
    ; Stack offset $05 is multiplier high

@loop
    jsr Double32
    rep #$20
    lda $03, s
    asl a
    sta $03, s
    lda $05, s
    rol a
    sta $05, s
    bcc @next
    jsr Add32
    rep #$20
@next
    lda $01, s
    dec a
    sta $01, s
    bne @loop

    pla
    pla
    pla
    sep #$20
    rts

; Divide two 32-bit numbers using shift and subtract algorithm
; X:Y = X:Y / RegW:RegV
;
; Params
; X - High word of dividend
; Y - Low word of dividend
; RegW - High word of divisor
; RegV - Low word of divisor
; Results
; X - High word of quotient
; Y - Low word of quotient
Div32:
    rep #$20 ; Make A 16-bit
    phx ; Running dividend/quotient high
    phy ; Running dividend/quotient low
    lda #0 ; Remainder initially 0
    pha ; Remainder high
    pha ; Remainder low
    ldx #32 ; One loop per bit

    ; Stack offset $01 is remainder low
    ; Stack offset $03 is remainder high
    ; Stack offset $05 is dividend/quotient low
    ; Stack offset $07 is dividend/quotient high

@loop
    ; Shift remainder and dividend left 1, top dividend bit goes into the remainder
    lda $05, s
    asl a
    sta $05, s
    lda $07, s
    rol a
    sta $07, s
    lda $01, s
    rol a
    sta $01, s
    lda $03, s
    rol a
    sta $03, s

    lda $01, s
    sec
    sbc RegV
    tay ; Low word of remainder - divisor, kept in case carry is set
    lda $03, s
    sbc RegW
    bcc @next ; If carry clear, remainder < divisor, so quotient bit stays 0
    ; remainder >= divisor, so subtract it from remainder and set quotient bit
    sta $03, s
    tya
    sta $01, s
    lda $05, s
    ora #$0001
    sta $05, s
@next
    dex
    bne @loop

    pla
    pla ; No need for remainder
    ply ; Load quotient low word as result
    plx ; Load quotient high word as result
    sep #$20
    rts

; Multiply a 32-bit number by 1000
; X:Y = X:Y * 1024 - X:Y * 16 - X:Y * 8
;
; Params
; X - High word of operand
; Y - Low word of operand
; Results
; X - High word of result
; Y - Low word of result
Mult1000:
    phx
    phy ; Push initial X:Y
    ; Calculate and push values to subtract
    jsr Double32
    jsr Double32
    jsr Double32 ; X:Y * 8
    phx
    phy
    jsr Double32 ; X:Y * 16
    phx
    phy
    rep #$20 ; Loading 16-bit words for initial value from stack
    lda $09, s
    tay
    lda $0B, s
    tax ; Load initial X:Y
    jsr Double32
    jsr Double32
    jsr Double32
    jsr Double32
    jsr Double32
    jsr Double32
    jsr Double32
    jsr Double32
    jsr Double32
    jsr Double32 ; X:Y * 1024
    rep #$20
    pla ; Pull low word of X:Y * 16
    sta RegV
    pla ; Pull high word of X:Y * 16
    sta RegW
    sep #$20
    jsr Sub32
    rep #$20
    pla ; Pull low word of X:Y * 8
    sta RegV
    pla ; Pull high word of X:Y * 8
    sta RegW
    sep #$20
    jsr Sub32
    rep #$20
    pla
    pla
    sep #$20
    rts

; Scale master clocks by 50 for a latency test.
; (MC * 50 + (LatencyTestRuns / 2)) / LatencyTestRuns
;
; Params
; X - High word of master clocks
; Y - Low word of master clocks
; Results
; X - High word of result
; Y - Low word of result
ScaleLatencyMCs:
    jsr Double32 ; * 2
    phx ; High word of * 2
    phy ; Low word of * 2
    jsr Double32 ; * 4
    jsr Double32 ; * 8
    jsr Double32 ; * 16
    phx ; High word of * 16
    phy ; Low word of * 16
    jsr Double32
    rep #$20
    pla ; Pull low word of * 16
    sta RegV
    pla ; Pull high word of * 16
    sta RegW
    sep #$20
    jsr Add32
    rep #$20
    pla ; Pull low word of * 2
    sta RegV
    pla ; Pull high word of * 2
    sta RegW
    sep #$20
    jsr Add32
    rep #$20
    lda #$0000
    sta RegW
    lda #LatencyTestRuns >> 1
    sta RegV
    sep #$20
    jsr Add32 ; Round to nearest
    rep #$20
    stz RegW
    lda #LatencyTestRuns
    sta RegV
    sep #$20
    jsr Div32
    rts

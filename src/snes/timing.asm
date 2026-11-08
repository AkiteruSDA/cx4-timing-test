; Convert H/V dot counts to master clocks
; MC = V * 1364 + H * 4
; +2 if H >= 324 and another +2 if H >= 328
;
; Params
; X - H dot count (16-bit)
; Y - V dot count (16-bit)
; Result (32-bit)
; X - High word of master clocks
; Y - Low word of master clocks
HVToMasterClocks:
    rep #$20 ; Make A 16-bit for this calculation

    ; Mask H and V to 9 bits since valid values are < 512
    tya
    and #$01FF
    tay
    txa
    and #$01FF
    tax

    ; 1364 = 0b10101010100
    ; V * 1364 = (V << 10) + (V << 8) + (V << 6) + (V << 4) + (V << 2)
    ; H * 4 = H << 2
    ; Result = (V << 10) + (V << 8) + (V << 6) + (V << 4) + (V << 2) + (H << 2) + adjustment
    ;
    ; Handling of high words is required because of V << 10 and V << 8

    phx ; Push H dots here since it's needed for adjustment once shifted V and H are added

    ; V << 10
    ;
    ; Example
    ; V = 261 = 0000 0001 0000 0101
    ; 261 << 10
    ; 1  - 0000 0000 0000 0000 0000 0010 0000 1010
    ; 2  - 0000 0000 0000 0000 0000 0100 0001 0100
    ; 3  - 0000 0000 0000 0000 0000 1000 0010 1000
    ; 4  - 0000 0000 0000 0000 0001 0000 0101 0000
    ; 5  - 0000 0000 0000 0000 0010 0000 1010 0000
    ; 6  - 0000 0000 0000 0000 0100 0001 0100 0000
    ; 7  - 0000 0000 0000 0000 1000 0010 1000 0000
    ; 8  - 0000 0000 0000 0001 0000 0101 0000 0000
    ; 9  - 0000 0000 0000 0010 0000 1010 0000 0000
    ; 10 - 0000 0000 0000 0100 0001 0100 0000 0000
    ;
    ; shifted, high word = 0000 0000 0000 0100
    ; shifted, low word  = 0001 0100 0000 0000
    ;
    ; Trick: Shift by 2, then swap bytes in A.
    ; Swapping the low byte into the high byte is essentially a shift by 8,
    ; and the bottom byte contains the top word of V << 10.
    tya
    asl a
    asl a
    xba
    pha ; Push A in swapped form for V << 10 and V << 8

    ; V << 8
    ; Can do the same trick as V << 10, but no need for the first two shifts
    tya
    xba
    pha

    ; V << 6
    tya
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    pha

    ; V << 4
    tya
    asl a
    asl a
    asl a
    asl a
    pha

    ; V << 2
    tya
    asl a
    asl a
    pha

    ; H << 2
    txa
    asl a
    asl a
    ;pha

    ; Clear X and Y to start calculating result
    ldx.w #0
    ldy.w #0
    clc ; Clear carry since we'll need it near the end for high word calcs

    ; Add H << 2 (already in A)
    ;pla
    ;tay

    ; Add V << 2
    adc $01, s ; Add V << 2 from top of stack to total without popping
    ply ; Pop V << 2 off stack

    ; Add V << 4
    adc $01, s
    ply

    ; Add V << 6
    adc $01, s
    ply

    ; Add V << 8
    ; Possible for carry to be set on this addition and the next
    ; Need to handle high word as well
    tay ; Need to start storing the running total here
    lda $01, s ; Load top of stack to A without popping
    and #$FF00 ; Mask out low byte (which is high word) to get just the low word
    pha
    tya
    adc $01, s ; Add low word of V << 8 to total, carry possibly set
    tay
    bcc + ; Skip incrementing high word if carry not set
    txa
    adc #0 ; Adds carry + #0, so just carry
    tax
+   pla
    lda $01, s ; Get V << 8 again without popping
    and #$00FF ; Mask out high byte to get high word
    pha
    txa
    adc $01, s ; Add high word of V << 8 to total
    tax
    pla
    pla

    ; Add V << 10
    lda $01, s ; Load top of stack to A without popping
    and #$FF00 ; Mask out low byte (which is high word) to get just the low word
    pha
    tya
    adc $01, s ; Add low word of V << 10 to total, carry possibly set
    tay
    bcc + ; Skip incrementing high word if carry not set
    txa
    adc #0 ; Adds carry + #0, so just carry
    tax
+   pla
    lda $01, s ; Get V << 10 again without popping
    and #$00FF ; Mask out high byte to get high word
    pha
    txa
    adc $01, s ; Add high word of V << 10 to total
    tax
    pla
    pla

    ; X now contains the high word of the result and Y contains the low word
    ; not including the adjustment, which we will do now
    tya
    ply ; Pull H off the stack, we pushed it at the beginning
    cpy #324
    bcc @done ; No need to adjust anything if H < 324
    clc
    adc #2
    bcc +
    inx ; Carry may be set after incrementing low word, so increment high word if so
+   cpy #328
    bcc @done ; No need for second adjustment if H < 328
    clc
    adc #2
    bcc @done
    inx ; Carry may be set after incrementing low word, so increment high word if so

@done
    tay
    sep #$20 ; A back to 8-bit
    rts

; Calculate the number of master clocks between two points in time,
; taking into account adjustment for the end being on the next frame.
;
; Params (Stack offset $01 is return addr)
; Stack offset $03 - Low word of start
; Stack offset $05 - High word of start
; X - High word of end
; Y - Low word of end
; Result (32-bit)
; X - High word of delta
; Y - Low word of delta
MasterClocksDelta:
    rep #$20 ; Set A to 16-bit for this calculation
    tya
    sec ; Set carry tells sbc there's no borrow coming in
    sbc $03, s ; Low word of end - low word of start
    tay
    txa
    sbc $05, s ; High word of end - high word of start - borrow from last sbc
    tax
    bcs @done ; If carry is set, then there's no borrow, so end and start are on the same frame
    ; If there's a borrow, the end is on the next frame, so we need to add one frame worth of master clocks
    ; One frame has 357368 ($573F8) master clocks (1364 master clocks per line * 262 lines)
    tya
    clc
    adc #$73F8 ; Add low word of one frame to result
    tay
    txa
    adc #$0005 ; Add high word of one frame to result, including any carry from prev adc
    tax
@done
    sep #$20 ; Set A back to 8-bit
    rts

; Latch and read current H/V
;
; Result
; X - H dot count (16-bit)
; Y - V dot count (16-bit)
ReadHV:
    lda $2137 ; Latch H/V into $213C (H) and $213D (V)
    jmp WRAMReadLatchedHV ; jmp so that rts returns to ReadHV's caller
TimingWRAMCode:
ReadLatchedHV:
    lda $213F ; Reset H/V read order
    lda $213C ; First read of $213C gives low byte of H
    xba
    lda $213C ; Second read of $213C gives bit 8
    xba
    tax ; Transfers whole A even if A is 8-bit
    lda $213D ; First read of $213D gives low byte of V
    xba
    lda $213D ; Second read of $213D gives bit 8
    xba
    tay ; Transfers whole A even if A is 8-bit
    rts
TimingWRAMCodeEnd:

; Get master clocks at current H/V
;
; Result (32-bit)
; X - High word of master clocks
; Y - Low word of master clocks
GetCurrMasterClocks:
    jsr ReadHV
    jsr HVToMasterClocks
    rts

; Get master clocks with H/V already latched
; Result (32-bit)
; X - High word of master clocks
; Y - Low word of master clocks
GetLatchedMasterClocks:
    jsr ReadLatchedHV
    jsr HVToMasterClocks
    rts

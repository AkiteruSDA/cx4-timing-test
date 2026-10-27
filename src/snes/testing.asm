; Get master clocks for a given CX4 test, including overhead
;
; Params
; X - address of test to time
; Results (32-bit)
; X - High word of master clocks
; Y - Low word of master clocks
TimeTest:
    rep #$20 ; Make A 16-bit for this calculation
    txa
    and #$01FF
    lsr a ; Mask and divide by 2 for CX4 PC (2 bytes per instruction)
    pha ; Will use later
    txa
    and #$FE00 ; Get full page address (2 programs per page)
    tax
    sep #$20 ; A back to 8-bit

    jsr DoPreload
    jsr GetCurrMasterClocks
    phx
    phy
    lda $05, s ; Get CX4 PC back from stack
    jsr RunCX4
    jsr GetCurrMasterClocks
    jsr MasterClocksDelta

    rep #$20 ; Make A 16-bit for these 16-bit pulls
    pla
    pla
    pla
    sep #$20
    rts

; Time a CX4 test 20 times and take the lowest MC
;
; Params
; X - address of test to time
; Results (32-bit)
; X - High word of master clocks
; Y - Low word of master clocks
TimeTestMin:
    rep #$20 ; Make A 16-bit for this calculation
    lda #$FFFF
    pha ; Min high word, start at max
    pha ; Min low word, start at max
    sep #$20
    phx
    lda #20 ; Remaining runs
    pha

    ; Stack offset $01 is remaining runs
    ; Stack offset $02 is test addr
    ; Stack offset $04 is min low word
    ; Stack offset $06 is min high word

@loop
    rep #$20
    lda $02, s
    tax
    sep #$20
    jsr TimeTest

    rep #$20
    ; Compare high word first
    txa
    cmp $06, s
    bcc @newMin
    bne @notMin
    ; Check low word if high word is equal
    tya
    cmp $04, s
    bcs @notMin
@newMin:    
    txa
    sta $06, s
    tya
    sta $04, s
@notMin:
    sep #$20
    lda $01, s
    dec a
    sta $01, s
    bne @loop

; Done timing
    pla ; Pop runs left
    rep #$20 ; 16-bit pops
    pla ; Pop test addr
    pla ; Pop min low word
    tay
    pla ; Pop min high word
    tax
    sep #$20 ; A back to 8-bit
    rts

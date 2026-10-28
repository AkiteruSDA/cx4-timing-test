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

; Count CX4 cycles in a test result
;
; Params
; X - High word of test MC
; Y - Low word of test MC
; Results
; A - Cycle count
CountCycles:
    lda #0
    pha ; Running cycle count
@loop
    pei (ThresholdMC + 2)
    pei (ThresholdMC)
    jsr Cmp32 ; Check if running MC from test >= threshold
    rep #$20
    pla
    pla
    sep #$20
    bcc @done ; Below threshold, cycle count found
    pei (NopMC + 2)
    pei (NopMC)
    jsr Sub32 ; Remove NopMC master clocks from test
    rep #$20
    pla
    pla
    sep #$20
    lda $01, s
    inc a
    sta $01, s ; Increment cycle count
    bra @loop
@done
    pla ; Pop final cycle count
    rts

; Run the tests for the one-cycle opcodes and print the result
RunOneCycleTests:
    ldx #OneCycleText
    ldy #$01C2 ; Load destination offset into Y for WriteText sub
    jsr WriteText
    phy ; Push next tile offset for writing result later

    ; Store addr of first test and start running them
    rep #$20
    lda #CX4OneCycleTests
    pha
@testLoop
    ; Run the test
    tax
    jsr TimeTest
    jsr CountCycles
    cmp.b #1 ; Should be one cycle
    bne @fail

    ; Check if we're done with the tests in this set
    rep #$20
    pla
    clc
    adc #256
    pha
    cmp #CX4OneCycleTestsEnd
    bcc @testLoop

    ; Print the result
@pass
    ply
    ply
    ldx #PassText
    jsr WriteText
    sep #$20
    rts
@fail
    plx ; failing test address
    ply ; tile offset
    pha ; Save cycle count
    lda $0B, x
    pha ; Save opcode
    ldx #FailText
    jsr WriteText
    pha
    pha
    pha ; Reserve 3 bytes on stack for hex strings
    lda $04, s ; Load failing opcode from stack
    jsr ByteToHexStr ; Convert failing opcode to hex string
    tsx
    inx ; Transfer byte string address in stack to X to write text
    jsr WriteText
    ldx #SpaceText
    jsr WriteText
    lda $05, s ; Load failing cycle count from stack
    jsr ByteToHexStr
    tsx
    inx
    jsr WriteText
    pla
    plx
    plx
    sep #$20
    rts

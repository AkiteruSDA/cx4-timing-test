; Test group structs
.STRUCT TestGroup
    text   dw
    tile   dw
    start  dw
    end    dw
    cycles db
    extra  db
    size   dw
    instOffset dw
    threshold dw
.ENDST
.DSTRUCT OneCycleGroup INSTANCEOF TestGroup VALUES
    text:   .dw OneCycleText
    tile:   .dw $01C2
    start:  .dw CX4OneCycleTests
    end:    .dw CX4OneCycleTestsEnd
    cycles: .db 1
    extra:  .db 0
    size:   .dw 256
    instOffset: .dw 0
    threshold: .dw ThresholdMC
.ENDST
.DSTRUCT BusReadGroup INSTANCEOF TestGroup VALUES
    text:   .dw BusReadText
    tile:   .dw $0202
    start:  .dw CX4BusReadTests
    end:    .dw CX4BusReadTestsEnd
    cycles: .db 5
    extra:  .db 0
    size:   .dw 512
    instOffset: .dw 0
    threshold: .dw ThresholdMC
.ENDST
.DSTRUCT TakenSkipGroup INSTANCEOF TestGroup VALUES
    text:   .dw TakenSkipText
    tile:   .dw $0402
    start:  .dw CX4TakenSkipTests
    end:    .dw CX4TakenSkipTestsEnd
    cycles: .db 2
    extra:  .db 0
    size:   .dw 512
    instOffset: .dw 0
    threshold: .dw ThresholdMC
.ENDST
.DSTRUCT NotTakenSkipGroup INSTANCEOF TestGroup VALUES
    text:   .dw NotTakenSkipText
    tile:   .dw $0542
    start:  .dw CX4NotTakenSkipTests
    end:    .dw CX4NotTakenSkipTestsEnd
    cycles: .db 1
    extra:  .db 0
    size:   .dw 256
    instOffset: .dw 0
    threshold: .dw ThresholdMC
.ENDST
.DSTRUCT TakenJSRRTSGroup INSTANCEOF TestGroup VALUES
    text:   .dw TakenJSRRTSText
    tile:   .dw $0482
    start:  .dw CX4TakenJSRRTSTests
    end:    .dw CX4TakenJSRRTSTestsEnd
    cycles: .db 6
    extra:  .db 0
    size:   .dw 256
    instOffset: .dw 0
    threshold: .dw ThresholdMC
.ENDST
.DSTRUCT NotTakenJSRGroup INSTANCEOF TestGroup VALUES
    text:   .dw NotTakenJSRText
    tile:   .dw $05C2
    start:  .dw CX4NotTakenJSRTests
    end:    .dw CX4NotTakenJSRTestsEnd
    cycles: .db 1
    extra:  .db 0
    size:   .dw 256
    instOffset: .dw 0
    threshold: .dw ThresholdMC
.ENDST
.DSTRUCT TakenJumpGroup INSTANCEOF TestGroup VALUES
    text:   .dw TakenJumpText
    tile:   .dw $0442
    start:  .dw CX4TakenJumpTests
    end:    .dw CX4TakenJumpTestsEnd
    cycles: .db 3
    extra:  .db 0
    size:   .dw 256
    instOffset: .dw 0
    threshold: .dw ThresholdMC
.ENDST
.DSTRUCT NotTakenJumpGroup INSTANCEOF TestGroup VALUES
    text:   .dw NotTakenJumpText
    tile:   .dw $0582
    start:  .dw CX4NotTakenJumpTests
    end:    .dw CX4NotTakenJumpTestsEnd
    cycles: .db 1
    extra:  .db 0
    size:   .dw 256
    instOffset: .dw 0
    threshold: .dw ThresholdMC
.ENDST
.DSTRUCT FarJumpGroup INSTANCEOF TestGroup VALUES
    text:   .dw FarJumpText
    tile:   .dw $0242
    start:  .dw CX4FarJumpTests
    end:    .dw CX4FarJumpTestsEnd
    cycles: .db 3
    extra:  .db 1 ; Using alternating ld p instructions in the tests to swap pages, so we subtract those out
    size:   .dw 1024
    instOffset: .dw 2 ; Offset for printing the correct opcode on fail
    threshold: .dw ThresholdMC
.ENDST
.DSTRUCT FarJSRRTSGroup INSTANCEOF TestGroup VALUES
    text:   .dw FarJSRRTSText
    tile:   .dw $0282
    start:  .dw CX4FarJSRRTSTests
    end:    .dw CX4FarJSRRTSTestsEnd
    cycles: .db 6
    extra:  .db 0
    size:   .dw 1024
    instOffset: .dw 0
    threshold: .dw ThresholdMC
.ENDST
.DSTRUCT CacheMissGroup INSTANCEOF TestGroup VALUES
    text:   .dw CacheMissText
    tile:   .dw $02C2
    start:  .dw CX4CacheMissTest
    end:    .dw CX4CacheMissTestEnd
    cycles: .db 5
    extra:  .db 0
    size:   .dw 1024
    instOffset: .dw 0
    threshold: .dw ThresholdCacheMC
.ENDST

; Transfer test group structs
; Long transfer MC - short transfer MC = MC for 25600 bytes transferred
.STRUCT TransferTest
    text     dw
    tile     dw
    shortReg dw
    shortLen dw
    longReg  dw
    longLen  dw
.ENDST
.DSTRUCT DMATest INSTANCEOF TransferTest VALUES
    text:     .dw DMAText
    tile:     .dw $0302
    shortReg: .dw $7F47
    shortLen: .dw 256
    longReg:  .dw $7F47
    longLen:  .dw 2816
.ENDST
.DSTRUCT PreloadTest INSTANCEOF TransferTest VALUES
    text:     .dw PreloadText
    tile:     .dw $0342
    shortReg: .dw $7F48
    shortLen: .dw 0 ; Preload is always 512 bytes
    longReg:  .dw $7F47
    longLen:  .dw 3072
.ENDST

; Get master clocks for a given CX4 test, including overhead
;
; Params
; X - address of test to time
; Y - Test size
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
    ; Get program page num from test addr
    sec
    sbc #CX4ProgramsBase
    xba ; 8 right shifts
    lsr a ; One more shift (512 bytes per page)
    and #$007F ; Clear high byte from xba
    tax
    sep #$20 ; A back to 8-bit

    jsr DoPreload
    jsr GetCurrMasterClocks
    phx
    phy
    lda $05, s ; Get CX4 PC back from stack
    jsl WRAMRun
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
; Y - Test size
; Results (32-bit)
; X - High word of master clocks
; Y - Low word of master clocks
TimeTestMin:
    phy ; Push test size to pass into TimeTest each loop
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
    ; Stack offset $08 is test size

@loop
    rep #$20
    lda $02, s
    tax
    lda $08, s ; Load test size
    tay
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
    pla ; Pop test size
    sep #$20 ; A back to 8-bit
    rts

; Count CX4 cycles in a test result
;
; Params
; Stack offset $05 - high word of threshold MC
; Stack offset $03 - low word of threshold MC
; X - High word of test MC
; Y - Low word of test MC
; Results
; A - 16th subcycle count
CountCycles:
    lda #0
    pha ; Running cycle count
@loop
    rep #$20
    lda $06, s ; Stack offset $05 on call is now $06 due to prev push
    pha
    lda $06, s ; Stack offset $03 on call is now $06 due to prev pushes
    pha
    sep #$20
    jsr Cmp32 ; Check if running MC from test >= threshold
    rep #$20
    pla
    pla
    sep #$20
    bcc @done ; Below threshold, subcycle count found
    pei (SubcycleMC + 2)
    pei (SubcycleMC)
    jsr Sub32 ; Remove SubcycleMC master clocks from test
    rep #$20
    pla
    pla
    sep #$20
    lda $01, s
    inc a
    beq @done ; Stop if count more than 255, should not reach this point
    sta $01, s ; Increment cycle count
    bcc @done
    bra @loop
@done
    pla ; Pop final subcycle count
    rts

; Run a group of tests
;
; Params
; X - Test table pointer
RunTestGroup:
    rep #$20
    lda.w TestGroup.threshold, x
    pha
    sep #$20
    phx ; Save the table pointer
    ldy.w TestGroup.tile, x
    rep #$20
    lda.w TestGroup.text, x
    tax
    sep #$20
    jsr WriteText
    plx ; Get table pointer back to push rest of data
    rep #$20
    lda.w TestGroup.instOffset, x
    pha
    sep #$20
    lda.w TestGroup.extra, x
    asl a
    asl a
    asl a
    asl a ; Convert to subcycles
    pha
    rep #$20
    lda.w TestGroup.size, x
    pha
    lda.w TestGroup.end, x
    pha
    sep #$20
    lda.w TestGroup.cycles, x
    asl a
    asl a
    asl a
    asl a ; Convert to subcycles
    pha
    phy ; Push tile offset after WriteText to print result
    ldy.w TestGroup.start, x
    phy ; Running test addr

    rep #$20
    tya
@testLoop
    ; Run the test
    tay
    lda $0D, s ; Address of calculated threshold MC
    tax
    lda.w $0002, x
    pha ; Push high word of threshold MC for CountCycles
    lda.w $0000, x
    pha ; Push low word of threshold MC for CountCycles
    tyx
    lda $0C, s ; Load test size
    tay
    jsr TimeTest
    jsr CountCycles
    plx
    plx ; Pop threshold MC
    sec
    sbc $0A, s ; Remove extra cycles from helper insts
    bcs @nonZero
    lda.b #0 ; Count is below the cycles of the helper insts themselves, clamp to 0
@nonZero
    cmp.b $05, s ; Expected cycle count on stack
    bne @fail

    ; Check if we're done with the tests in this set
    rep #$20
    pla
    clc
    adc $06, s ; The size of each test program
    pha
    cmp $06, s ; Addr of last test
    bcc @testLoop

    ; Print the result
@pass
    ply
    ply
    ldx #PassText
    jsr WriteText
    sep #$20
    pla
    pla
    plx
    plx
    plx
    plx
    rts
@fail
    plx ; failing test address
    ply ; tile offset
    pha ; Save cycle count
    rep #$20
    txa
    clc
    adc $08, s ; Get offset for failing opcode
    tax
    sep #$20
    lda.w CX4TestInst - CX4Overhead + 1, x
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
    jsr WriteSubcycles
    pla
    plx
    plx
    sep #$20
    pla
    pla
    plx
    plx
    plx
    plx
    rts

; Get master clocks for 10 CX4 DMAs or preloads
;
; Params
; Y - Register to write ($7F47 for DMA, $7F48 for preload)
; Results (32-bit)
; X - High word of master clocks
; Y - Low word of master clocks
TimeTransfer:
    phy ; Save register, GetCurrMasterClocks overwrites Y
    jsr GetCurrMasterClocks
    phx
    phy
    rep #$20
    lda $05, s ; Get register
    tay
    sep #$20
    ldx #0
@loop
    jsl WRAMTransfer
    inx
    inx ; 2 increments since X is also offset into dither table in WRAMTransfer
    cpx #20
    bne @loop
    jsr GetCurrMasterClocks
    jsr MasterClocksDelta
    rep #$20
    pla
    pla
    pla
    sep #$20
    rts

; Run a transfer (DMA/preload) test
;
; Params
; X - Test table pointer
; Carry - Clear to skip test
; Results
; Carry - Set if test passed
RunTransferTest:
    phx ; Save the table pointer
    ldy.w TransferTest.tile, x
    rep #$20
    lda.w TransferTest.text, x
    tax
    sep #$20
    jsr WriteText
    plx
    bcc @skip
    phy ; Push tile offset after WriteText to print result
    phx

    ldy.w TransferTest.shortLen, x
    sty $7F43 ; Length of transfer in bytes
    ldy.w TransferTest.shortReg, x
    jsr TimeTransfer
    phx
    phy
    rep #$20
    lda $05, s ; Get table pointer
    tax
    sep #$20
    ldy.w TransferTest.longLen, x
    sty $7F43
    ldy.w TransferTest.longReg, x
    jsr TimeTransfer
    jsr Sub32
    rep #$20
    pla
    pla
    pla
    sep #$20

    pei (ThresholdTransferMC + 2)
    pei (ThresholdTransferMC)
    jsr CountCycles
    plx
    plx
    ply ; Tile offset
    cmp.b #5 * 16 ; Transfers are 5 cycles per byte, so check for 5 * 16 subcycles
    bne @fail
    ldx #PassText
    jsr WriteText
    sec
    rts
@fail
    pha
    ldx #FailText
    jsr WriteText
    pla
    jsr WriteSubcycles
    clc
    rts
@skip
    ldx #SkippedText
    jsr WriteText
    clc
    rts

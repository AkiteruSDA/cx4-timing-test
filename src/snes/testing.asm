; Test group structs
.STRUCT TestGroup
    text   dw
    tile   dw
    start  dw
    end    dw
    cycles dw
    extra  dw ; Extra CX4 cycles per run, subtracted from the result
    size   dw
    instOffset dw
    overhead dw
.ENDST
.DSTRUCT OneCycleGroup INSTANCEOF TestGroup VALUES
    text:   .dw OneCycleText
    tile:   .dw $01C2
    start:  .dw CX4OneCycleTests
    end:    .dw CX4OneCycleTestsEnd
    cycles: .dw 1000
    extra:  .dw 0
    size:   .dw 256
    instOffset: .dw 0
    overhead: .dw OverheadMC
.ENDST
.DSTRUCT BusReadGroup INSTANCEOF TestGroup VALUES
    text:   .dw BusReadText
    tile:   .dw $0202
    start:  .dw CX4BusReadTests
    end:    .dw CX4BusReadTestsEnd
    cycles: .dw 5000
    extra:  .dw 0
    size:   .dw 512
    instOffset: .dw 0
    overhead: .dw OverheadMC
.ENDST
.DSTRUCT TakenSkipGroup INSTANCEOF TestGroup VALUES
    text:   .dw TakenSkipText
    tile:   .dw $0442
    start:  .dw CX4TakenSkipTests
    end:    .dw CX4TakenSkipTestsEnd
    cycles: .dw 2000
    extra:  .dw 0
    size:   .dw 512
    instOffset: .dw 0
    overhead: .dw OverheadMC
.ENDST
.DSTRUCT NotTakenSkipGroup INSTANCEOF TestGroup VALUES
    text:   .dw NotTakenSkipText
    tile:   .dw $0582
    start:  .dw CX4NotTakenSkipTests
    end:    .dw CX4NotTakenSkipTestsEnd
    cycles: .dw 1000
    extra:  .dw 0
    size:   .dw 256
    instOffset: .dw 0
    overhead: .dw OverheadMC
.ENDST
.DSTRUCT TakenJSRRTSGroup INSTANCEOF TestGroup VALUES
    text:   .dw TakenJSRRTSText
    tile:   .dw $04C2
    start:  .dw CX4TakenJSRRTSTests
    end:    .dw CX4TakenJSRRTSTestsEnd
    cycles: .dw 6000
    extra:  .dw 0
    size:   .dw 256
    instOffset: .dw 0
    overhead: .dw OverheadMC
.ENDST
.DSTRUCT NotTakenJSRGroup INSTANCEOF TestGroup VALUES
    text:   .dw NotTakenJSRText
    tile:   .dw $0602
    start:  .dw CX4NotTakenJSRTests
    end:    .dw CX4NotTakenJSRTestsEnd
    cycles: .dw 1000
    extra:  .dw 0
    size:   .dw 256
    instOffset: .dw 0
    overhead: .dw OverheadMC
.ENDST
.DSTRUCT TakenJumpGroup INSTANCEOF TestGroup VALUES
    text:   .dw TakenJumpText
    tile:   .dw $0482
    start:  .dw CX4TakenJumpTests
    end:    .dw CX4TakenJumpTestsEnd
    cycles: .dw 3000
    extra:  .dw 0
    size:   .dw 256
    instOffset: .dw 0
    overhead: .dw OverheadMC
.ENDST
.DSTRUCT NotTakenJumpGroup INSTANCEOF TestGroup VALUES
    text:   .dw NotTakenJumpText
    tile:   .dw $05C2
    start:  .dw CX4NotTakenJumpTests
    end:    .dw CX4NotTakenJumpTestsEnd
    cycles: .dw 1000
    extra:  .dw 0
    size:   .dw 256
    instOffset: .dw 0
    overhead: .dw OverheadMC
.ENDST
.DSTRUCT FarJumpGroup INSTANCEOF TestGroup VALUES
    text:   .dw FarJumpText
    tile:   .dw $0242
    start:  .dw CX4FarJumpTests
    end:    .dw CX4FarJumpTestsEnd
    cycles: .dw 3000
    extra:  .dw UnitsPerRun ; Using alternating ld p instructions in the tests to swap pages, so we subtract those out
    size:   .dw 1024
    instOffset: .dw 2 ; Offset for printing the correct opcode on fail
    overhead: .dw OverheadMC
.ENDST
.DSTRUCT FarJSRRTSGroup INSTANCEOF TestGroup VALUES
    text:   .dw FarJSRRTSText
    tile:   .dw $0282
    start:  .dw CX4FarJSRRTSTests
    end:    .dw CX4FarJSRRTSTestsEnd
    cycles: .dw 6000
    extra:  .dw 0
    size:   .dw 1024
    instOffset: .dw 0
    overhead: .dw OverheadMC
.ENDST
.DSTRUCT CacheMissGroup INSTANCEOF TestGroup VALUES
    text:   .dw CacheMissText
    tile:   .dw $02C2
    start:  .dw CX4CacheMissTest
    end:    .dw CX4CacheMissTestEnd
    cycles: .dw 5000
    extra:  .dw CacheMissOverhead * CacheMissesPerRun
    size:   .dw 1024
    instOffset: .dw 0
    overhead: .dw OverheadCacheMC
.ENDST

; Transfer test group structs
; Long transfer MC - short transfer MC = MC for 25600 bytes transferred
.STRUCT TransferTest
    text     dw
    tile     dw
    runs     dw
    lenSteps dw
    shortReg dw
    shortLen dw
    longReg  dw
    longLen  dw
    progPC   dw
.ENDST
.DSTRUCT DMATest INSTANCEOF TransferTest VALUES
    text:     .dw DMAText
    tile:     .dw $0302
    runs:     .dw TransferTestRuns
    lenSteps: .dw 3
    shortReg: .dw $7F47
    shortLen: .dw 256
    longReg:  .dw $7F47
    longLen:  .dw 2816
    progPC:   .dw 0
.ENDST
.DSTRUCT DMAProgTest INSTANCEOF TransferTest VALUES
    text:     .dw DMAProgText
    tile:     .dw $0342
    runs:     .dw LatencyTestRuns
    lenSteps: .dw 4
    shortReg: .dw $7F4F
    shortLen: .dw 0 ; Not a real transfer, just starting a program
    longReg:  .dw $7F47
    longLen:  .dw 512
    progPC:   .dw TransferComparePC - DMAOverheadVsProg
.ENDST
.DSTRUCT PreloadTest INSTANCEOF TransferTest VALUES
    text:     .dw PreloadText
    tile:     .dw $0382
    runs:     .dw LatencyTestRuns
    lenSteps: .dw 1
    shortReg: .dw $7F4F
    shortLen: .dw 0
    longReg:  .dw $7F48
    longLen:  .dw 0 ; Preload is always 512 bytes
    progPC:   .dw TransferComparePC - PreloadOverheadVsProg
.ENDST

; Get master clocks for a given CX4 test, including overhead
;
; Params
; A - Dither offset * 2 for CX4RunDither (8-bit)
; X - address of test to time
; Y - Test size
; RegV - Dither offset * 2 for CX4ScanSync
; Results (32-bit)
; X - High word of master clocks
; Y - Low word of master clocks
TimeTest:
    pha ; Save dither offset until we call WRAMRunDither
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

    ; Wait for a stepped point in the scanline to start timing
    ldx RegV
    jsl CX4ScanSync

    lda $03, s ; Get dither offset back from stack
    rep #$20
    and #$00FF
    tax
    sep #$20
    lda $01, s ; Get CX4 PC back from stack
    jsl WRAMRunDither
    jsr HVToMasterClocks
    phx ; Save high word of start
    phy ; Save low word of start
    jsr GetLatchedMasterClocks
    rep #$20
    pla ; Pull low word of start
    sta RegV
    pla ; Pull high word of start
    sta RegW
    sep #$20
    jsr MasterClocksDelta

    rep #$20 ; Make A 16-bit for these 16-bit pulls
    pla
    sep #$20
    pla ; An 8-bit pull for dither offset
    rts

; Time a CX4 test twice for each dither offset and take the mean MC
;
; Params
; X - address of test to time
; Y - Test size
; Results (32-bit)
; X - High word of master clocks
; Y - Low word of master clocks
TimeTestMean:
    rep #$20 ; Make A 16-bit for this calculation
    lda #0
    pha ; Save scanline dither index
    lda #PollOffsets
    pha
    phy ; Push test size to pass into TimeTest each loop
    lda #$0000
    pha ; Sum high word, start at 0
    pha ; Sum low word, start at 0
    sep #$20
    phx
    lda #TestRuns ; Remaining runs, 2 sets of PollOffsets runs
    pha

    ; Stack offset $01 is remaining runs
    ; Stack offset $02 is test addr
    ; Stack offset $04 is sum low word, get the mean at the end
    ; Stack offset $06 is sum high word, get the mean at the end
    ; Stack offset $08 is test size
    ; Stack offset $0A is poll dither index
    ; Stack offset $0C is scanline dither index

@loop
    rep #$20
    lda $0C, s ; Load scanline dither index
    asl a ; Multiply by 2 for dither table offset
    sta RegV
    lda $0C, s ; Load scanline dither index
    inc a
    cmp #ScanOffsets
    bcc +
    lda #0
+
    sta $0C, s ; Store scanline dither index
    lda $02, s
    tax
    lda $08, s ; Load test size
    tay
    sep #$20
    lda $0A, s ; Load poll dither index
    dec a
    cmp #PollOffsets
    bcc +
    lda #PollOffsets - 1
+
    sta $0A, s ; Store poll dither index
    asl a ; Multiply by 2 for dither table offset
    jsr TimeTest

    rep #$20
    lda $06, s
    sta RegW
    lda $04, s
    sta RegV
    sep #$20
    jsr Add32
    rep #$20
    txa
    sta $06, s
    tya
    sta $04, s ; Replace running sum with new sum
    sep #$20
    lda $01, s
    dec a
    sta $01, s
    bne @loop

; Done timing
    pla ; Pop runs left
    rep #$20 ; 16-bit pops
    pla ; Pop test addr
    pla ; Pop mean low word
    tay
    pla ; Pop mean high word
    tax
    rep #$20
    lda #$0000
    sta RegW
    lda #TestRuns / 2
    sta RegV
    sep #$20
    jsr Add32 ; Add TestRuns / 2 to round for Div32
    rep #$20
    stz RegW
    lda #TestRuns
    sta RegV
    sep #$20
    jsr Div32 ; Divide by number of runs to get mean
    rep #$20
    pla ; Pop test size
    pla ; Pop poll dither index
    pla ; Pop scanline dither index
    sep #$20 ; A back to 8-bit
    rts

; Count CX4 cycles for a test result in thousandths
;
; Params
; RegW - high word of CX4 overhead MC
; RegV - low word of CX4 overhead MC
; X - High word of test MC
; Y - Low word of test MC
; Results
; Y - Result in thousandths of cycles
CountCycles:
    ; CX4 OverheadMC is already in RegW:RegV
    jsr Sub32 ; Subtract CX4 overhead from test MC
    rep #$20
    cpx #$8000
    bcc @positive
    ldy #0 ; Clamp negative result to 0 and finish
    bra @done
@positive
    jsr Mult1000
    phx
    phy
    ldx NopMC + 2
    ldy NopMC
    jsr Half32
    stx RegW
    sty RegV
    ply
    plx
    jsr Add32 ; Add half NopMC to round to nearest thousandth since Div32 drops remainder
    rep #$20
    lda NopMC + 2
    sta RegW
    lda NopMC
    sta RegV
    sep #$20
    jsr Div32 ; ((measured MCs * 1000) + half NopMC) / NopMC = thousandths of cycles rounded up
    cpx #0
    beq @done
    ldy #$FFFF ; Too large to display if high word is non-zero
@done
    sep #$20
    rts

; Run a group of tests
;
; Params
; X - Test table pointer
RunTestGroup:
    rep #$20
    lda #$0000
    pha ; Initialize cycle count with worst deviation
    pha ; Initialize worst deviation for current group
    phx ; Save the table pointer

    ; Calculate overhead for CountCycles = overhead MC + extra cycles in MC
    ; extra MC = (extra * NopMC + UnitsPerRun / 2) / UnitsPerRun
    lda NopMC
    sta RegV
    lda NopMC + 2
    sta RegW
    ldy.w TestGroup.extra, x
    ldx #0
    sep #$20
    jsr Mult32
    rep #$20
    stz RegW
    lda #UnitsPerRun / 2
    sta RegV
    sep #$20
    jsr Add32
    rep #$20
    lda #UnitsPerRun
    sta RegV
    sep #$20
    jsr Div32
    rep #$20
    phx ; High word of extra MC
    phy ; Low word of extra MC
    lda $05, s ; Get table pointer
    tax
    lda.w TestGroup.overhead, x
    tax ; Address of overhead MC minus extra
    lda.w $0000, x
    sta RegV
    lda.w $0002, x
    sta RegW
    ply ; Low word of extra MC
    plx ; High word of extra MC
    sep #$20
    jsr Add32
    rep #$20
    pla ; Pull the table pointer
    phx ; Push high word of overhead + extra MC
    phy ; Push low word of overhead + extra MC
    tax
    sep #$20
    phx ; Save the table pointer
    ldy.w TestGroup.tile, x
    rep #$20
    lda.w TestGroup.text, x
    tax
    sep #$20
    jsr WriteText
    jsr DrawScreen
    plx ; Get table pointer back to push rest of data
    rep #$20
    lda.w TestGroup.instOffset, x
    pha
    lda.w TestGroup.size, x
    pha
    lda.w TestGroup.end, x
    pha
    lda.w TestGroup.cycles, x
    pha
    phy ; Push tile offset after WriteText to print result
    ldy.w TestGroup.start, x
    phy ; Running test addr

    tya
@testLoop
    ; Run the test
    tax
    lda $09, s ; Load test size
    tay
    jsr TimeTestMean
    rep #$20
    lda $0D, s ; Low word of overhead + extra MC
    sta RegV
    lda $0F, s ; High word of overhead + extra MC
    sta RegW
    sep #$20
    jsr CountCycles
    rep #$20
    tya
    sec
    sbc $05, s ; Subtract expected thousandths
    clc
    adc #Tolerance
    cmp #Tolerance * 2 + 1
    bcc @inRange
    tya
    bra @fail
@inRange
    ; Track the current worst deviation and measured cycle count
    tya ; Set A to measured cycle count
    sec
    sbc $05, s ; Subtract expected cycle count from measured cycle count to get deviation
    bpl +
    eor #$FFFF
    inc a
+
    cmp $11, s ; Compare to current worst deviation
    bcc +
    sta $11, s ; If this is a new worst deviation, store it
    tya
    sta $13, s ; And store the measured cycle count
+

    ; Check if we're done with the tests in this set
    pla
    clc
    adc $07, s ; The size of each test program
    pha
    cmp $07, s ; Addr of last test
    bcc @testLoop

    ; Print the result
@pass
    ply
    ply
    ldx #PassText
    jsr WriteText
    rep #$20
    plx
    plx
    plx
    plx
    plx
    plx
    plx
    pla ; Pull worst cycle count for the current group
    jsr WriteThousandths
    jsr DrawScreen
    rts
@fail
    plx ; failing test address
    ply ; tile offset
    pha ; Save cycle count
    rep #$20
    txa
    clc
    adc $09, s ; Get offset for failing opcode
    tax
    sep #$20
    lda.w CX4LoopBody - CX4Overhead + 1, x
    pha ; Save opcode
    ldx #FailText
    jsr WriteText
    pha
    pha
    pha ; Reserve 3 bytes on stack for hex strings
    lda $04, s ; Load failing opcode from stack
    tsx
    inx ; Address of reserved space for ByteToHexStr
    jsr ByteToHexStr ; Convert failing opcode to hex string
    jsr WriteText
    ldx #SpaceText
    jsr WriteText
    rep #$20
    pla
    pla
    pla ; Load cycle count from stack
    jsr WriteThousandths
    jsr DrawScreen
    sep #$20
    plx
    plx
    plx
    plx
    plx
    plx
    plx
    plx
    rts

; Get master clocks for a CX4 DMA or preload, including setup
;
; Params
; A - Value to write to start register
; X - Dither offset * 2 for CX4RunDither
; Y - Register to write ($7F4F for program, $7F47 for DMA, $7F48 for preload)
; RegV - Dither offset * 2 for CX4ScanSync
; Results (32-bit)
; X - High word of master clocks
; Y - Low word of master clocks
TimeTransfer:
    pha ; Save value to write to start register
    phx ; Save dither offset, GetCurrMasterClocks overwrites X
    phy ; Save register, GetCurrMasterClocks overwrites Y

    ; Wait for a stepped point in the scanline to start timing
    ldx RegV
    jsl CX4ScanSync

    rep #$20
    lda $01, s ; Get register
    tay
    lda $03, s ; Get dither offset
    tax
    sep #$20
    lda $05, s ; Value to write to the start register
    jsl WRAMTransfer
    cli
    jsr HVToMasterClocks
    phx ; Save high word of start
    phy ; Save low word of start
    jsr GetLatchedMasterClocks
    rep #$20
    pla ; Pull low word of start
    sta RegV
    pla ; Pull high word of start
    sta RegW
    sep #$20
    jsr MasterClocksDelta
    rep #$20
    pla
    pla
    sep #$20
    pla
    rts

; Run transfers with dither and sum the master clocks
; Number of transfers to run comes from the test struct
;
; Params
; X - Transfer test table pointer
; Carry - Clear for short transfer, set for long transfer
; Results (32-bit)
; X - High word of summed master clocks
; Y - Low word of summed master clocks
SumTransfers:
    rep #$20 ; Make A 16-bit for this calculation
    lda.w TransferTest.progPC, x
    pha ; Push program start PC (used if the short side starts a program)
    lda.w TransferTest.lenSteps, x
    pha ; Push length dither steps
    bcs @long
    lda.w TransferTest.shortLen, x
    pha ; Base length
    lda.w TransferTest.shortReg, x
    tay
    bra +
@long
    lda.w TransferTest.longLen, x
    pha ; Base length
    lda.w TransferTest.longReg, x
    tay
+
    lda #0
    pha ; Scanline dither index
    pha ; Transfer length dither index
    lda #PollOffsets
    pha ; Poll dither index
    phy ; CX4 register to start transfer
    lda #0
    pha ; Sum high word
    pha ; Sum low word
    lda.w TransferTest.runs, x
    pha ; Remaining runs

@loop
    rep #$20
    lda $0D, s ; Load scanline dither index
    asl a
    sta RegV
    lda $0D, s ; Load scanline dither index
    inc a
    cmp #ScanOffsets
    bcc +
    lda #0
+
    sta $0D, s ; Store scanline dither index
    lda $07, s ; Load register to write to start transfer
    tay
    lda $09, s ; Load poll dither index
    dec a
    cmp #PollOffsets
    bcc +
    lda #PollOffsets - 1
+
    sta $09, s ; Store poll dither index
    ; Advance the length dither here, (transfer length dither index + 1) % transfer length steps
    pha
    cmp #0
    bne ++
    lda $0D, s ; Load transfer length dither index
    inc a
    cmp $13, s ; Compare with transfer length steps
    bcc +
    lda #$0000
+
    sta $0D, s ; Store transfer length dither index
++
    lda $0D, s ; Load transfer length dither index
    clc
    adc $11, s ; Transfer base length
    sta $7F43

    pla
    asl a ; Multiply by 2 for dither table offset
    tax
    lda $07, s ; Load start transfer register
    cmp #$7F4F
    bne +
    lda $0B, s ; Transfer length dither index
    asl a
    asl a
    clc
    adc $0B, s ; Length dither index * 5
    ; Base PC - A
    eor #$FFFF
    sec
    adc $13, s ; Program start PC - length dither index * 5
    bra ++
+
    lda #0
++
    sep #$20
    jsr TimeTransfer

    rep #$20
    lda $05, s ; High word of running sum
    sta RegW
    lda $03, s ; Low word of running sum
    sta RegV
    sep #$20
    jsr Add32
    rep #$20
    txa
    sta $05, s
    tya
    sta $03, s ; Replace running sum with new sum
    lda $01, s
    dec a
    sta $01, s
    beq +
    jmp @loop
+

; Done timing
    rep #$20 ; 16-bit pops
    pla ; Pop runs left
    ply ; Pop sum low word
    plx ; Pop sum high word
    pla ; Pop target register
    pla ; Pop poll dither index
    pla ; Pop transfer length dither index
    pla ; Pop scanline dither index
    pla ; Pop base length
    pla ; Pop transfer dither steps
    pla ; Pop program start PC
    sep #$20 ; A back to 8-bit
    rts

; Run a test that gets the per-byte rate of a transfer.
; The two lengths should be different.
;
; Params
; X - Test table pointer
; Carry - Clear to skip test
; Results
; Carry - Set if test passed
RunTransferRateTest:
    phx ; Save the table pointer
    ldy.w TransferTest.tile, x
    rep #$20
    lda.w TransferTest.text, x
    tax
    sep #$20
    jsr WriteText
    jsr DrawScreen
    plx
    bcs +
    jmp @skip
+
    phy ; Push tile offset after WriteText to print result
    phx

    clc ; Clear carry for short side
    jsr SumTransfers
    phx ; High word of sum
    phy ; Low word of sum
    rep #$20
    lda $05, s ; Get table pointer
    tax
    sep #$20
    sec ; Set carry for long side
    jsr SumTransfers
    rep #$20
    pla ; Pull low word of sum
    sta RegV
    pla ; Pull high word of sum
    sta RegW
    sep #$20
    jsr Sub32
    rep #$20
    pla
    sep #$20

    ; Scale the difference to 25600 bytes (10 / TransferTestRuns) as expected by CountCycles
    ; (difference * 10 + TransferTestRuns / 2) / TransferTestRuns
    jsr Double32 ; * 2
    phx ; High word of * 2
    phy ; Low word of * 2
    jsr Double32 ; * 4
    jsr Double32 ; * 8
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
    lda #TransferTestRuns >> 1
    sta RegV
    jsr Add32
    rep #$20
    stz RegW
    lda #TransferTestRuns
    sta RegV
    sep #$20
    jsr Div32

    rep #$20
    stz RegW
    stz RegV ; No overhead because no CX4 code run
    sep #$20
    jsr CountCycles
    rep #$20
    tya
    ply ; Tile offset
    pha ; Save count for printing
    sec
    sbc #5000
    clc
    adc #Tolerance
    cmp #Tolerance * 2 + 1
    bcs @fail
    ldx #PassText
    jsr WriteText
    rep #$20
    pla ; Get cycle count
    jsr WriteThousandths
    jsr DrawScreen
    sec
    rts
@fail
    ldx #FailText
    jsr WriteText
    rep #$20
    pla ; Get cycle count
    jsr WriteThousandths
    jsr DrawScreen
    clc
    rts
@skip
    ldx #SkippedText
    jsr WriteText
    jsr DrawScreen
    clc
    rts

; Run a test that compares difference in latency between two transfers.
; The two transfer lengths should be the same.
;
; Params
; X - Test table pointer
; RegW - High word of base MC
; RegV - Low word of base MC
; Carry - Clear to skip test
; Results
; Carry - Set if test passed
RunTransferLatencyTest:
    rep #$20
    lda RegW
    pha ; Save high word of base MC
    lda RegV
    pha ; Save low word of base MC
    phx ; Save the table pointer
    ldy.w TransferTest.tile, x
    lda.w TransferTest.text, x
    tax
    sep #$20
    jsr WriteText
    jsr DrawScreen
    plx
    bcs +
    jmp @skip
+
    phy ; Push tile offset after WriteText to print result
    phx

    clc ; Clear carry for short side
    jsr SumTransfers
    jsr ScaleLatencyMCs
    phx ; Push high word of scaled MCs
    phy ; Push low word of scaled MCs
    rep #$20
    lda $05, s ; Get table pointer
    tax
    sep #$20
    sec ; Set carry for long side
    jsr SumTransfers
    jsr ScaleLatencyMCs

    ; Test MC = base MC + (long MC - short MC)
    rep #$20
    pla ; Low word of scaled MCs
    sta RegV
    pla ; High word of scaled MCs
    sta RegW
    sep #$20
    jsr Sub32
    rep #$20
    lda $05, s ; Load low word of base MC
    sta RegV
    lda $07, s ; Load high word of base MC
    sta RegW
    sep #$20
    jsr Add32
    rep #$20
    pla ; Discard table pointer

    stz RegW
    stz RegV ; No overhead subtracted because the program runs the extra cycles
    sep #$20
    jsr CountCycles
    rep #$20
    tya
    ply ; Tile offset
    plx
    plx ; Discard base MC
    pha ; Save count for printing
    sec
    sbc #5000
    clc
    adc #Tolerance
    cmp #Tolerance * 2 + 1
    bcs @fail
    ldx #PassText
    jsr WriteText
    rep #$20
    pla ; Get cycle count
    jsr WriteThousandths
    jsr DrawScreen
    sec
    rts
@fail
    ldx #FailText
    jsr WriteText
    rep #$20
    pla ; Get cycle count
    jsr WriteThousandths
    jsr DrawScreen
    clc
    rts
@skip
    plx
    plx
    ldx #SkippedText
    jsr WriteText
    jsr DrawScreen
    clc
    rts

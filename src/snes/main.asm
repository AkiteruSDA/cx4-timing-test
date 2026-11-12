.INDEX 16

.include "defines.inc"
.include "header.inc"
.include "snesheader.inc"
.include "strings.inc"
.include "init.asm"
.include "math.asm"
.include "timing.asm"
.include "cx4.asm"
.include "testing.asm"
.include "gfx.asm"

VBlank: ; Needed to satisfy interrupt definition in "header.inc"
    rti

; Persisting data
.enum $0000
    ; Registers for subroutine params/results
    RegW             dw
    RegV             dw

    ; Calibration values
    OverheadMC       dd
    OverheadCacheMC  dd
    NopMC            dd ; (Measured NOP - long overhead MC) / 4

    ; To remove
    ScanIdx          dw ; Offset into the NOPs used to dither start of timing
    ScanPtr          dw ; Address of NOP used to dither start of timing
    StartH           dw ; Latched H position at start of timing
    StartV           dw ; Latched V position at start of timing
    TransferBaseLen  dw
    TransferLenSteps dw
    TransferRuns     dw
.ende

.bank 0
.section "MainCode"

Start:
    Snes_Init

    jsr SetupVRAM

    ; Load title text into WRAM buffer
    ldx #TitleText ; Load title text addr into X for WriteText sub
    ldy #$82 ; Load destination offset into Y for WriteText sub
    jsr WriteText
    ldy #$C2 ; Move to next line for credit text
    jsr WriteText

    ; Load WS text into WRAM buffer
    ldx #WaitStatesText ; Load WS text addr into X for WriteText sub
    ldy #$142 ; Load destination offset into Y for WriteText sub
    jsr WriteText

    jsr DrawScreen

    ; Init CX4 registers
    ldx #CX4ProgramsBase
    stx $7F49
    stz $7F4B
    lda #1
    sta $7F51 ; Disable IRQ
    stz $7F4C ; Unlock both cache pages
    stz $7F52 ; LoROM
    lda #$44
    sta $7F50 ; Set CX4 waitstates to 4, matching MMX2/3

    jsr SetupWRAM

    ; Check that CX4 sync is not delayed
    ; Preload a halt and run+poll 1000 times, a poll count above 3 is a fail
    ldx #(CX4Halt - CX4ProgramsBase) >> 9 ; CX4 halt page number
    ldy #256
    jsr DoPreload
    lda #0
    jsl WRAMRun ; Run once first so broken preload logic causing cache miss isn't detected as delayed sync
    ldx #1000
-
    jsl WRAMRunCount
    cpy #4
    bcs @syncFail
    dex
    bne -

    ; Check that preload loads the selected page
    ; A poll count above 3 means the page was only loaded at runtime
    ldx #(CX4PreloadHalt - CX4ProgramsBase) >> 9
    ldy #256
    jsr DoPreload
    lda #0
    jsl WRAMRunCount
    cpy #4
    bcc @preloaded
    ldx #PreloadFailText
    bra @startupFail
@syncFail
    ldx #DelayedSyncText
@startupFail
    phx
    ldx #FailText
    ldy #$01C2
    jsr WriteText
    plx
    ldy #$0202
    jsr WriteText
    jmp TestsDone
@preloaded

    ; Get test overhead/comparison timings for tests

    ; Get master clocks for loop overhead
    ldx #CX4Overhead
    ldy #256
    jsr TimeTestMean
    sty OverheadMC
    stx OverheadMC + 2

    ; Get master clocks for cache miss overhead
    ldx #CX4CacheMissOverhead
    ldy #1024
    jsr TimeTestMean
    sty OverheadCacheMC
    stx OverheadCacheMC + 2

    ; Get master clocks for NOP loop overhead
    ldx #CX4OverheadLong
    ldy #256
    jsr TimeTestMean
    phx ; High word of NOP loop overhead
    phy ; Low word of NOP loop overhead

    ; Get master clocks for NOP test minus overhead
    ; This is used to represent a single cycle but in master clocks
    ldx #CX4NopLong
    ldy #256
    jsr TimeTestMean
    rep #$20
    pla ; Pull low word of NOP loop overhead
    sta RegV
    pla ; Pull high word of NOP loop overhead
    sta RegW
    sep #$20
    jsr Sub32
    jsr Half32
    jsr Half32 ; NOP is run four times more than tests to reduce error
    sty NopMC
    stx NopMC + 2

    ; Check if NOP is 1 cycle before running tests
    ; Tests timings are relative to NOP
    rep #$20
    lda NopMC + 2
    bne @fail ; Negative NopMC, NOP is 0 cycles
    lda NopMC
    cmp #MinValidNopMC
    bcc @fail ; NOP under 1 cycle or clock too fast
    cmp #MaxValidNopMC + 1
    bcs @fail ; NOP over 1 cycle or clock too slow
    sep #$20
    bra @checked
@fail
    sep #$20
    ldx #FailText
    ldy #$01C2
    jsr WriteText
    ldx #NOPFailText
    ldy #$0202
    jsr WriteText
    ldy #$0242
    jsr WriteText
    jmp TestsDone
@checked

    ldx #OneCycleGroup
    jsr RunTestGroup
    ldx #BusReadGroup
    jsr RunTestGroup
    ldx #FarJumpGroup
    jsr RunTestGroup
    ldx #FarJSRRTSGroup
    jsr RunTestGroup
    ldx #CacheMissGroup
    jsr RunTestGroup

    ldx #CX4ProgramsBase
    stx $7F40
    stz $7F42 ; Set DMA source
    ldx #$6000
    stx $7F45 ; Set DMA dest
    ldx #0
    stx $7F4D ; Set cache page for preload
    lda #$03
    sta $7F4C ; Lock both cache pages, preload should still happen
    sec ; Set carry to run DMA test
    ldx #DMATest
    jsr RunTransferRateTest

    ; Base for DMA v prog is NopMC*5 (same as 512 bytes transferred)
    ldx NopMC + 2
    ldy NopMC
    jsr Double32
    jsr Double32
    rep #$20
    lda NopMC + 2
    sta RegW
    lda NopMC
    sta RegV
    sep #$20
    jsr Add32
    phx ; Save high word of base MC
    phy ; Save low word of base MC

    ldx #(CX4DMACompare - CX4ProgramsBase) >> 9
    ldy #512
    jsr DoPreload
    sec
    rep #$20
    lda $01, s ; Load low word of base MC
    sta RegV
    lda $03, s ; Load high word of base MC
    sta RegW
    sep #$20
    ldx #DMAProgTest
    jsr RunTransferLatencyTest

    sec
    ply ; Pull low word of base MC
    sty RegV
    plx ; Pull high word of base MC
    stx RegW
    ldx #PreloadTest
    jsr RunTransferLatencyTest
    stz $7F4C ; Unlock both cache pages

    ldx #TakenText
    ldy #$0402
    jsr WriteText
    ldx #TakenSkipGroup
    jsr RunTestGroup
    ldx #TakenJumpGroup
    jsr RunTestGroup
    ldx #TakenJSRRTSGroup
    jsr RunTestGroup

    ldx #NotTakenText
    ldy #$0542
    jsr WriteText
    ldx #NotTakenSkipGroup
    jsr RunTestGroup
    ldx #NotTakenJumpGroup
    jsr RunTestGroup
    ldx #NotTakenJSRGroup
    jsr RunTestGroup

TestsDone:
    ; Load done text into WRAM buffer
    ldx #DoneText ; Load WS text addr into X for WriteText sub
    ldy #$0682 ; Load destination offset into Y for WriteText sub
    jsr WriteText

    jsr DrawScreen

End:
    jmp End

.ends

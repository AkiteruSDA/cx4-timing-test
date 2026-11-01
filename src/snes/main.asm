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
    OverheadLongMC      dd ; Overheads are master clocks for CX4 loop code
    OverheadMC          dd
    OverheadCacheMC     dd
    NopMC               dd ; (Measured NOP - OverheadLongMC) / 4
    SubcycleMC          dd ; NopMC / 16
    ThresholdMC         dd ; OverheadMC + (SubcycleMC / 2)
    ThresholdCacheMC    dd ; OverheadCacheMC + (SubcycleMC / 2)
    ThresholdTransferMC dd ; SubcycleMC / 2, no CX4 code is run for transfer tests so no loop overhead to add
.ende

.bank 0
.section "MainCode"

Start:
    Snes_Init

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
    jsr TimeTestMin
    sty OverheadMC
    stx OverheadMC + 2

    ; Get master clocks for cache miss overhead
    ldx #CX4CacheMissOverhead
    ldy #1024
    jsr TimeTestMin
    sty OverheadCacheMC
    stx OverheadCacheMC + 2

    ; Get master clocks for NOP loop overhead
    ldx #CX4OverheadLong
    ldy #256
    jsr TimeTestMin
    sty OverheadLongMC
    stx OverheadLongMC + 2
    phx
    phy

    ; Get master clocks for NOP test minus overhead
    ; This is used to represent a single cycle but in master clocks
    ldx #CX4NopLong
    ldy #256
    jsr TimeTestMin
    jsr Sub32
    jsr Half32
    jsr Half32 ; NOP is run four times more than tests to reduce error
    sty NopMC
    stx NopMC + 2
    plx
    plx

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

    ; Calculate a threshold for counting cycles in other tests
    ; ThresholdMC = OverheadMC + (SubcycleMC / 2)
    ; We run a test, get the total MCs for it including overhead, and subtract SubcycleMC
    ; until our running MC is < ThresholdMC
    ; The number of subtractions until that condition is the 16th subcycle count for the test
    ldy NopMC
    ldx NopMC + 2
    jsr Half32
    jsr Half32
    jsr Half32
    jsr Half32 ; NopMC / 16
    sty SubcycleMC
    stx SubcycleMC + 2
    jsr Half32 ; 1/32 for rounding
    sty ThresholdTransferMC
    stx ThresholdTransferMC + 2
    pei (OverheadMC + 2) ; pei pushes the 16-bit value located at the operand in parentheses
    pei (OverheadMC)
    jsr Add32
    sty ThresholdMC
    stx ThresholdMC + 2
    plx
    plx

    ; Calculate threshold for cache load test
    ldy SubcycleMC
    ldx SubcycleMC + 2 ; Use the same subcycle count from NopMC since 25600 NOPs maps to 25600 bytes written to cache
    jsr Half32 ; 1/32 for rounding
    pei (OverheadCacheMC + 2) ; pei pushes the 16-bit value located at the operand in parentheses
    pei (OverheadCacheMC)
    jsr Add32
    sty ThresholdCacheMC
    stx ThresholdCacheMC + 2
    plx
    plx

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
    jsr RunTransferTest
    ldx #PreloadTest
    jsr RunTransferTest ; Preload test skipped if DMA test failed since it's timed against DMA
    stz $7F4C ; Unlock both cache pages

    ldx #TakenText
    ldy #$03C2
    jsr WriteText
    ldx #TakenSkipGroup
    jsr RunTestGroup
    ldx #TakenJumpGroup
    jsr RunTestGroup
    ldx #TakenJSRRTSGroup
    jsr RunTestGroup

    ldx #NotTakenText
    ldy #$0502
    jsr WriteText
    ldx #NotTakenSkipGroup
    jsr RunTestGroup
    ldx #NotTakenJumpGroup
    jsr RunTestGroup
    ldx #NotTakenJSRGroup
    jsr RunTestGroup

TestsDone:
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

End:
    jmp End

.ends

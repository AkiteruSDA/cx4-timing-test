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
    CX4Timed    db
    OverheadMC  dd
    NopMC       dd ; Nop test MC - overhead
    SubcycleMC  dd ; NopMC / 16
    ThresholdMC dd ; OverheadMC + (SubcycleMC / 2)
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

    ; Get test overhead/comparison timings for tests

    ; Get master clocks for loop overhead
    ldx #CX4Overhead
    ldy #256
    jsr TimeTestMin
    sty OverheadMC
    stx OverheadMC + 2
    phx
    phy

    ; Get master clocks for NOP test minus overhead
    ; This is used to represent a single cycle but in master clocks
    ldx #CX4Nop
    ldy #256
    jsr TimeTestMin
    jsr Sub32
    sty NopMC
    stx NopMC + 2
    plx
    plx

    ; Check if platform implements CX4 timing at all
    rep #$20
    lda NopMC + 2
    bmi @zero ; Negative MCs, essentially means NOP is 0 cycles
    bne @hasTiming
    lda NopMC
    cmp #MinNopMC ; Below very small threshold, essentially means NOP is 0 cycles
    bcs @hasTiming
@zero
    sep #$20
    stz CX4Timed ; Every test should show 0 cycles
    bra @checked
@hasTiming
    sep #$20
    lda #1
    sta CX4Timed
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
    pei (OverheadMC + 2) ; pei pushes the 16-bit value located at the operand in parentheses
    pei (OverheadMC)
    jsr Add32
    sty ThresholdMC
    stx ThresholdMC + 2
    plx
    plx

    ldx #OneCycleGroup
    jsr RunTestGroup

    ldx #BusReadGroup
    jsr RunTestGroup

    ldx #FarJumpGroup
    jsr RunTestGroup

    ldx #TakenText
    ldy #$0302
    jsr WriteText
    ldx #TakenSkipGroup
    jsr RunTestGroup
    ldx #TakenShortJumpGroup
    jsr RunTestGroup

    ldx #NotTakenText
    ldy #$0402
    jsr WriteText
    ldx #NotTakenSkipGroup
    jsr RunTestGroup
    ldx #NotTakenShortJumpGroup
    jsr RunTestGroup

    jsr SetupVRAM

    ; Load title text into WRAM buffer
    ldx #TitleText ; Load title text addr into X for WriteText sub
    ldy #$82 ; Load destination offset into Y for WriteText sub
    jsr WriteText
    ldy #$C2 ; Move to next line for credit text
    jsr WriteText

    ; Load assumption text into WRAM buffer
    ldx #AssumeText ; Load assumption text addr into X for WriteText sub
    ldy #$142 ; Load destination offset into Y for WriteText sub
    jsr WriteText
    ldy #$182 ; Move to next line for wait states text
    jsr WriteText

    jsr DrawScreen

End:
    jmp End

.ends

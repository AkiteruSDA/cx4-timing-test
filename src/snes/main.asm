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
    OverheadMC  dd
    NopMC       dd ; Nop test MC - overhead
    ThresholdMC dd ; OverheadMC + (NopMC / 2)
.ende

.bank 0
.section "MainCode"

Start:
    Snes_Init

    lda #$44
    sta $7F50 ; Set CX4 waitstates to 4, matching MMX2/3

    jsr SetupPreload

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

    ; Calculate a threshold for counting cycles in other tests
    ; ThresholdMC = OverheadMC + (NopMC / 2)
    ; We run a test, get the total MCs for it including overhead, and subtract NopMC
    ; until our running MC is < ThresholdMC
    ; The number of subtractions until that condition is the cycle count for the test
    ldy NopMC
    ldx NopMC + 2
    jsr Half32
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

    ldx #SkipText
    ldy #$02C2
    jsr WriteText
    ldx #TakenSkipGroup
    jsr RunTestGroup
    ldx #NotTakenSkipGroup
    jsr RunTestGroup

    ldx #ShortJumpText
    ldy #$03C2
    jsr WriteText
    ldx #TakenShortJumpGroup
    jsr RunTestGroup
    ldx #NotTakenShortJumpGroup
    jsr RunTestGroup

    ldx #FarJumpSameText
    ldy #$04C2
    jsr WriteText
    ldx #TakenFarJumpGroup
    jsr RunTestGroup
    ldx #NotTakenFarJumpGroup
    jsr RunTestGroup

    ldx #FarJumpDiffText
    ldy #$05C2
    jsr WriteText
    ldx #TakenFarJumpDiffGroup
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

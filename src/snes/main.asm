.include "defines.inc"
.include "header.inc"
.include "snesheader.inc"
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

TitleText:
    .db "CX4 Timing Test v", MajorVersion, ".", MinorVersion, 0 ; 0 is the terminator character here
    .db "https://github.com/AkiteruSDA", 0

SpaceText:
    .db " ", 0

PassText:
    .db "Pass", 0
FailText:
    .db "Fail ", 0

AssumeText:
    .db "Assumes NOP is 1 cycle", 0

OneCycleText:
    .db "1-cycle opcodes - ", 0

ShortJumpText:
    .db "Short jumps", 0

FarJumpText:
    .db "Far jumps, same page", 0

TakenJumpText:
    .db "Taken       (3) - ", 0

NotTakenJumpText:
    .db "Not taken   (1) - ", 0

Start:
    Snes_Init

    jsr SetupPreload

    ; Get test overhead/comparison timings for tests

    ; Get master clocks for loop overhead
    ldx #CX4Overhead
    jsr TimeTestMin
    sty OverheadMC
    stx OverheadMC + 2
    phx
    phy

    ; Get master clocks for NOP test minus overhead
    ; This is used to represent a single cycle but in master clocks
    ldx #CX4Nop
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

    ldx #ShortJumpText
    ldy #$0242
    jsr WriteText
    ldx #TakenShortJumpGroup
    jsr RunTestGroup
    ldx #NotTakenShortJumpGroup
    jsr RunTestGroup

    ldx #FarJumpText
    ldy #$0342
    jsr WriteText
    ldx #TakenFarJumpGroup
    jsr RunTestGroup
    ldx #NotTakenFarJumpGroup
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

    jsr DrawScreen

End:
    jmp End

.ends

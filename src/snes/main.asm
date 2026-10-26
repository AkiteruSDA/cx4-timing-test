.include "defines.inc"
.include "header.inc"
.include "snesheader.inc"
.include "init.asm"
.include "timing.asm"
.include "cx4.asm"
.include "gfx.asm"

VBlank: ; Needed to satisfy interrupt definition in "header.inc"
    rti

.bank 0
.section "MainCode"

TitleText:
    .db "CX4 Timing Test v", MajorVersion, ".", MinorVersion, 0 ; 0 is the terminator character here
    .db "https://github.com/AkiteruSDA", 0

Start:
    Snes_Init

    jsr GetCurrMasterClocks
    phx
    phy

    jsr SetupPreload
    jsr DoPreload
    jsr RunCX4

    jsr GetCurrMasterClocks
    jsr MasterClocksDelta
    sty $00
    stx $02
    plx
    plx

    jsr SetupVRAM

    ; Load title text into WRAM buffer
    ldx #TitleText ; Load title text addr into X for WriteText sub
    ldy #$82 ; Load destination offset into Y for WriteText sub
    jsr WriteText
    ldy #$C2 ; Move to next line for credit text
    jsr WriteText

    ; Tests will go here eventually

    jsr DrawScreen

End:
    jmp End

.ends

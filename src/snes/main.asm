.include "defines.inc"
.include "header.inc"
.include "snesheader.inc"
.include "init.asm"
.include "timing.asm"
.include "cx4.asm"
.include "testing.asm"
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

    jsr SetupPreload

    ldx #CX4Nop
    jsr TimeTestMin
    sty $00
    stx $02

    ldx #CX4Nop + 256
    jsr TimeTestMin
    sty $04
    stx $06

    ldx #CX4Nop + 512
    jsr TimeTestMin
    sty $08
    stx $0A

    ldx #CX4Nop + 768
    jsr TimeTestMin
    sty $0C
    stx $0E

    ldx #CX4Nop + 1024
    jsr TimeTestMin
    sty $10
    stx $12

    ldx #CX4Nop
    jsr TimeTestMin
    sty $14
    stx $16

    ldx #CX4Nop
    jsr TimeTestMin
    sty $18
    stx $1A

    ldx #CX4Nop
    jsr TimeTestMin
    sty $1C
    stx $1E

    ldx #CX4Nop
    jsr TimeTestMin
    sty $20
    stx $22

    ldx #CX4Nop + 768
    jsr TimeTestMin
    sty $24
    stx $26

    ldx #CX4Nop + 1024
    jsr TimeTestMin
    sty $28
    stx $2A

    ldx #CX4Nop + 768
    jsr TimeTestMin
    sty $2C
    stx $2E

    ldx #CX4Nop + 1024
    jsr TimeTestMin
    sty $30
    stx $32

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

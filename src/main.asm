.include "header.inc"
.include "init.asm"

VBlank: ; Needed to satisfy interrupt definition in "header.inc"
    rti

.bank 0
.section "MainCode"

Font:
    .incbin "pearl.chr2"
AfterFont:

Start:
    Snes_Init

    jsr SetupVRAM
    jsr DrawText
    jmp End

SetupVRAM:
    ; Load font into VRAM using DMA
    rep #$10 ; Set X and Y to 16-bit
    .INDEX 16
    lda #$18
    sta $4301 ; Set DMA destination to VRAM data write addresses ($2118/$2119)
    ldx #AfterFont - Font ; Number of bytes to transfer
    stx $4305 ; DMA length register
    ldx #$1000 ; Base VRAM address to load font into
    stx $2116 ; Set PPU address for transfer
    lda #BANKBYTE(Font) ; Load the bank byte of the font
    sta $4304 ; Set the DMA source bank from A
    ldx #LOWORD(Font) ; Load lower 16 bits of Font address into X
    stx $4302 ; Set the DMA source address from X
    lda #$01  ; Set DMA transfer mode: auto address increment
    sta $4300 ; Using write mode 1 (meaning write a word to $2118/$2119)
    lda #01
    sta $420B ; Start the DMA transfer

    ; Set palette colors
    sep #$20 ; Set the A register to 8-bit.
    lda #%10000000 ; Force VBlank by turning off the screen
    sta $2100
    ; Color 0: Set the background color to black
    lda #%00000000 ; Load the low byte of the black color
    sta $2122
    lda #%00000000 ; Load the high byte of the black color
    sta $2122
    ; Color 3: Set the text color to white
    lda #3
    sta $2121 ; Set the CGRAM address to color 3 since that's what the font uses
    lda #%11111111 ; Load the low byte of the white color
    sta $2122
    lda #%11111111 ; Load the high byte of the white color
    sta $2122
    lda #%00001111 ; End VBlank, setting brightness to 15 (100%).
    sta $2100
    rts

DrawText:
    ; Draw example text on the screen using the loaded font
    rts

End:
    jmp End

.ends

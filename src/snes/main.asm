.include "defines.inc"
.include "header.inc"
.include "snesheader.inc"
.include "init.asm"
.include "utils.asm"

; Constants
.define MajorVersion "0"
.define MinorVersion "01"
.define TextBuffer $1000 ; WRAM buffer for text before copying to BG3 tilemap
.define WRAMPreload $0800 ; WRAM location for CX4 preload code

VBlank: ; Needed to satisfy interrupt definition in "header.inc"
    rti

.bank 0
.section "MainCode"

Font:
    .incbin "pearl.chr2"
AfterFont:

TitleText:
    .db "CX4 Timing Test v", MajorVersion, ".", MinorVersion, 0 ; 0 is the terminator character here
    .db "https://github.com/AkiteruSDA", 0

Start:
    Snes_Init

    jsr ReadHV
    jsr HVToMasterClocks
    phx
    phy

    jsr SetupPreload
    jsr DoPreload
    jsr RunCX4

    jsr ReadHV
    jsr HVToMasterClocks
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
    jmp End

SetupPreload:
    ; Copy the CX4 preload trigger code into WRAM
    ldx #CX4PreloadEnd-CX4Preload-1 ; Number of bytes to copy
@loop
    lda.w CX4Preload, x
    sta WRAMPreload, x
    dex
    bpl @loop
    rts

DoPreload:
    ; CX4 program ROM addr = base ($7F49-$7F4B) + page ($7F4D-$7F4E) * 512
    ; Preloads my fixed program for now, make it more dynamic later
    ldx #LOWORD(CX4Page1)
    stx $7F49 ; CX4 program ROM base address, 16-bit X writes $7F4A as well
    lda #BANKBYTE(CX4Page1)
    sta $7F4B ; CX4 program ROM base bank
    ldx #$0000
    stx $7F4D ; Set page number (0 for now), 16-bit X writes $7F4E as well
    lda #$00 ; A used by WRAMPreload for cache page to load into
    jsl WRAMPreload
    rts

RunCX4:
    lda #$01
    sta $7F51 ; Disable CX4 halt IRQ for now, but we'll want to use it eventually
    stz $7F4F ; Set CX4 PC to 0 and start execution
-   lda $7F5E ; Read CX4 status register
    and #$40 ; Check if still running
    bne - ; Loop until not running
    rts

SetupVRAM:
    ; Load font into VRAM using DMA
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
    lda #%00000000 ; Load the low byte of black
    sta $2122
    lda #%00000000 ; Load the high byte of black
    sta $2122
    ; Color 3: Set the text color to white
    lda #$43 ; BG3 uses the CGRAM block starting at $40, and the font uses color 3 in that block
    sta $2121 ; Set the CGRAM address to BG3 block color 3
    lda #%11111111 ; Load the low byte of white
    sta $2122
    lda #%11111111 ; Load the high byte of white
    sta $2122
    lda #%00001111 ; End VBlank, setting brightness to 15 (100%).
    sta $2100
    rts

; Write text to the WRAM buffer using X as the source address in ROM and Y as the destination offset from #TextBuffer in WRAM
; X - Text source addr
; Y - Text destination offset in WRAM
WriteText:
    rep #$20 ; 16-bit A since tiles are 16 bits each
@loop:
    lda $00, x
    and #$00FF ; Clear high byte of tile, contains flip/priority/palette info that can all be 0
    beq EndChar ; Jump to end if character is terminator
    sta TextBuffer, y ; Store character in WRAM at #TextBuffer + Y
    inx ; Move to next character in ROM
    iny ; Move to next tile in WRAM buffer (2 bytes)
    iny
    jmp @loop
EndChar:
    sep #$20 ; Set A back to 8-bit
    inx ; Increment X again to chain strings next to each other in ROM
    rts

DrawScreen:
    ; Draw buffered text on the screen from WRAM using DMA
    ; Wait for vblank
    lda $4210
    bpl DrawScreen

    ; Set BG3 character graphics base to $1000, since that's where the font is in VRAM
    ; 1 = $1000 because of $1000 word steps
    lda	#$01
	sta	$210C

    lda #$40 ; Set BG3 tilemap base to $4000 (base word 64)
    sta $2109

    stz $2105 ; Set BG mode to 0
    lda #%00000100 ; Enable BG3 only
    sta $212C ; Set enabled layers

    ; Load text into BG3 tilemap using DMA
    lda #$18
    sta $4301 ; Set DMA destination to VRAM data write addresses ($2118/$2119)
    ldx #$0800 ; Number of bytes to transfer
    stx $4305 ; DMA length register
    ldx #$4000 ; Base VRAM address to load text buffer into
    stx $2116 ; Set PPU address for transfer
    lda #BANKBYTE(TextBuffer) ; Load the bank byte of the text buffer
    sta $4304 ; Set the DMA source bank from A
    ldx #LOWORD(TextBuffer) ; Load lower 16 bits of text buffer address into X
    stx $4302 ; Set the DMA source address from X
    lda #$01  ; Set DMA transfer mode: auto address increment
    sta $4300 ; Using write mode 1 (meaning write a word to $2118/$2119)
    lda #01
    sta $420B ; Start the DMA transfer

    ; Enable the display
    lda	#$0F
    sta	$2100
    rts

End:
    jmp End

; This code is copied to WRAM and run from there to preload CX4 code
; since the CX4 claims the bus when accessing ROM
;
; A - The cache page to preload into
CX4Preload:
    sei ; Disable interrupts when preloading since CX4 claims the bus (won't be able to run interrupt handlers)
    sta $7F48 ; Trigger preload
-   lda $7F5E ; Read CX4 status register
    and #$40 ; Check if still running
    bne - ; Loop until not running/preload complete
    cli ; Re-enable interrupts
    rtl
CX4PreloadEnd:

.ends

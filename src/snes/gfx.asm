Font:
    .incbin "pearl.chr2"
AfterFont:

HexDigits:
    .db "0123456789ABCDEF"

; Convert a byte to a 3 byte hex string (including terminator) using each nibble as a lookup into HexDigits table
;
; Params
; A - Byte to convert
; Stack offsets $03-05 - Reserved space for hex string
; Results
; Stack offset $03 - Char for high nibble
; Stack offset $04 - Char for low nibble
; Stack offset $05 - Terminator
ByteToHexStr:
    pha ; Push A to use for both nibbles
    phx ; Push X to avoid clobbering it, these pushes move reserved stack space to $06-08
    rep #$20
    and #$000F ; Get low nibble
    tax
    sep #$20
    lda.w HexDigits, x ; Lookup low nibble character
    sta $07, s
    lda $03, s ; Get original byte to convert
    lsr a
    lsr a
    lsr a
    lsr a
    rep #$20
    and #$000F ; Get high nibble (shifted right four times)
    tax
    sep #$20
    lda.w HexDigits, x ; Lookup high nibble character
    sta $06, s
    lda #0
    sta $08, s ; Set terminator
    plx
    pla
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
    rts

; Write one decimal digit for a place value
; Subtract the place value from the initial value until the digit is found
; Number of subtractions = digit to print
;
; Params
; \1 - Place value to extract the digit for
; A - Initial thousandths value (16-bit)
; Y - Text destination offset in WRAM
; Results
; A - Remaining value (16-bit), reduced by the digit * place value
; Y - Offset of tile after last tile written
.MACRO WriteDigit
    ldx #DigitText
-
    cmp #\1
    bcc +
    sbc #\1 ; Carry is already set from cmp
    inx
    inx ; Next digit string in digit table
    bra -
+
    pha ; Save remainder for next WriteDigit
    jsr WriteText
    rep #$20 ; WriteText leaves A 8-bit, set back to 16
    pla
.ENDM

; Write a thousandths cycle count (x.xxx)
;
; Params
; A - Cycle count in thousandths (16-bit)
; Y - Text destination offset in WRAM
; Results
; Y - Offset of tile after last tile written
WriteThousandths:
    rep #$20
    cmp #10000
    bcc +
    lda #9999 ; Clamp to 9.999, otherwise too wide
+
    WriteDigit 1000
    pha ; Save remainder for next WriteDigit
    ldx #PeriodText
    jsr WriteText
    rep #$20 ; WriteText leaves A 8-bit, set back to 16
    pla
    WriteDigit 100
    WriteDigit 10
    asl a ; Get offset into digit table
    clc
    adc #DigitText
    tax
    jsr WriteText
    rts

; Write text to the WRAM buffer using X as the source address in ROM and Y as the destination offset from #TextBuffer in WRAM
;
; Params
; X - Text source addr
; Y - Text destination offset in WRAM
; Results
; X - Address after the terminator char
; Y - Offset of tile after last tile written
WriteText:
    rep #$20 ; 16-bit A since tiles are 16 bits each
@loop:
    lda $00, x
    and #$00FF ; Clear high byte of tile, contains flip/priority/palette info that can all be 0
    beq @endChar ; Jump to end if character is terminator
    sta TextBuffer, y ; Store character in WRAM at #TextBuffer + Y
    inx ; Move to next character in ROM
    iny ; Move to next tile in WRAM buffer (2 bytes)
    iny
    jmp @loop
@endChar:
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

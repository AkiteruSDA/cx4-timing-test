SetupWRAM:
    ; Copy the CX4 preload/run code into WRAM
    ldx #CX4WRAMCodeEnd-CX4WRAMCode-1 ; Number of bytes to copy
@loop
    lda.w CX4WRAMCode, x
    sta WRAMCode, x
    dex
    bpl @loop
    rts

; Preload a CX4 program page
; 
; Params
; X - Page number to preload
; Y - Test size
DoPreload:
    cpy #1024 ; Check if this test has two pages
    bne @onePage
    ; Test requires two pages to be preloaded
    inx
    stx $7F4D ; Load next page first
    lda #$01 ; A used by WRAMPreload for cache page to load into
    jsl WRAMPreload
    dex ; Next page loaded, load first page
@onePage
    stx $7F4D ; Set page number, 16-bit X writes $7F4E as well
    lda #$00 ; A used by WRAMPreload for cache page to load into
    jsl WRAMPreload
    rts

; This code to preload/run the CX4 is copied to WRAM and run from there
; since the CX4 claims the bus when accessing ROM
CX4WRAMCode:
; Preload a page of CX4 code
;
; Params
; A - The cache page to preload into
CX4Preload:
    sei ; Disable interrupts when preloading since CX4 claims the bus (won't be able to run interrupt handlers)
    sta $7F48 ; Trigger preload
-   bit $7F5E ; Read CX4 status register, check if still running
    bvs - ; Loop until not running/preload complete
    cli ; Re-enable interrupts
    rtl

; Run the CX4.
;
; Params
; A - CX4 PC to start execution from
CX4Run:
    sta $7F4F ; Set CX4 PC from A and start execution
-   bit $7F5E ; Read CX4 status register, check if still running
    bvs - ; Loop until not running/preload complete
    rtl

; Run the CX4 with dither.
;
; Params
; X - Offset * 2 to select delay for dither (0-26)
; A - CX4 PC to start execution from
CX4RunDither:
    sta $7F4F ; Set CX4 PC from A and start execution
    jmp (WRAMRunDitherTable, x)
CX4RunDitherNops:
    .REPT 26
    nop
    .ENDR
CX4RunDitherNopsEnd:
-   bit $7F5E ; Read CX4 status register, check if still running
    bvs - ; Loop until not running/preload complete
    rtl
CX4RunDitherTable:
    .dw WRAMRunDitherNopsEnd - 0
    .dw WRAMRunDitherNopsEnd - 1
    .dw WRAMRunDitherNopsEnd - 2
    .dw WRAMRunDitherNopsEnd - 3
    .dw WRAMRunDitherNopsEnd - 4
    .dw WRAMRunDitherNopsEnd - 5
    .dw WRAMRunDitherNopsEnd - 6
    .dw WRAMRunDitherNopsEnd - 7
    .dw WRAMRunDitherNopsEnd - 8
    .dw WRAMRunDitherNopsEnd - 9
    .dw WRAMRunDitherNopsEnd - 10
    .dw WRAMRunDitherNopsEnd - 11
    .dw WRAMRunDitherNopsEnd - 12
    .dw WRAMRunDitherNopsEnd - 13
    .dw WRAMRunDitherNopsEnd - 14
    .dw WRAMRunDitherNopsEnd - 15
    .dw WRAMRunDitherNopsEnd - 16
    .dw WRAMRunDitherNopsEnd - 17
    .dw WRAMRunDitherNopsEnd - 18
    .dw WRAMRunDitherNopsEnd - 19
    .dw WRAMRunDitherNopsEnd - 20
    .dw WRAMRunDitherNopsEnd - 21
    .dw WRAMRunDitherNopsEnd - 22
    .dw WRAMRunDitherNopsEnd - 23
    .dw WRAMRunDitherNopsEnd - 24
    .dw WRAMRunDitherNopsEnd - 25
    .dw WRAMRunDitherNopsEnd - 26

; Run the CX4 and count status reads until it stops
;
; Params
; A - CX4 PC to start execution from
; Results
; Y - Number of status reads
CX4RunCount:
    ldy #0
    sta $7F4F
-   iny
    bit $7F5E
    bvs -
    rtl

; Start a DMA or cache preload to the CX4
;
; Params
; X - Table index * 2 to select delay for dither
; Y - Register to write ($7F47 for DMA, $7F48 for preload)
CX4Transfer:
    sei
    lda.b #0 ; DMA dest bank or preload cache page, always 0
    sta.w $0000, y ; Start DMA/preload
    jmp (WRAMDitherTable, x) ; Jump into NOPs based on X, removes bias on busy flag polling end
CX4DitherNops:
    .REPT 26
    nop
    .ENDR
CX4DitherNopsEnd:
-   bit $7F5E
    bvs -
    cli
    rtl
; Addresses to different points in the NOP sequence for dithering
CX4DitherTable:
    .dw WRAMDitherNopsEnd - 0, WRAMDitherNopsEnd - 12, WRAMDitherNopsEnd - 20, WRAMDitherNopsEnd - 5, WRAMDitherNopsEnd - 17
    .dw WRAMDitherNopsEnd - 25, WRAMDitherNopsEnd - 10, WRAMDitherNopsEnd - 22, WRAMDitherNopsEnd - 3, WRAMDitherNopsEnd - 15
CX4WRAMCodeEnd:

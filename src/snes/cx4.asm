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
; A - The cache page to preload into
CX4Preload:
    sei ; Disable interrupts when preloading since CX4 claims the bus (won't be able to run interrupt handlers)
    sta $7F48 ; Trigger preload
-   lda $7F5E ; Read CX4 status register
    and #$40 ; Check if still running
    bne - ; Loop until not running/preload complete
    cli ; Re-enable interrupts
    rtl

; Run the CX4.
;
; A - CX4 PC to start execution from
CX4Run:
    sta $7F4F ; Set CX4 PC from A and start execution
-   lda $7F5E ; Read CX4 status register
    and #$40 ; Check if still running
    bne - ; Loop until not running/preload complete
    rtl
CX4WRAMCodeEnd:

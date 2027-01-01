SetupWRAM:
    ; Copy the CX4 preload/run code into WRAM
    ldx #CX4WRAMCodeEnd-CX4WRAMCode-1 ; Number of bytes to copy
@loop
    lda.w CX4WRAMCode, x
    sta WRAMCode, x
    dex
    bpl @loop
    ; Copy the timing code into WRAM
    ldx #TimingWRAMCodeEnd-TimingWRAMCode-1 ; Number of bytes to copy
@loop2
    lda.w TimingWRAMCode, x
    sta.w WRAMTimingCode, x
    dex
    bpl @loop2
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
; Results
; X - Latched H value at start
; Y - Latched V value at start
CX4RunDither:
    bit $2137 ; Latch H/V to avoid measuring unnecessary cycles
    sta $7F4F ; Set CX4 PC from A and start execution
    jmp (WRAMRunDitherTable, x)
CX4RunDitherNops:
    .REPT (PollOffsets - 1)
    nop
    .ENDR
CX4RunDitherNopsEnd:
    jsr WRAMReadLatchedHV
-   bit $7F5E ; Read CX4 status register, check if still running
    bvs - ; Loop until not running/preload complete
    lda $2137 ; Latch H/V to avoid measuring unnecessary cycles
    rtl
CX4RunDitherTable:
    .REPT PollOffsets INDEX k
    .dw WRAMRunDitherNopsEnd - k
    .ENDR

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

; Start a comparison program, DMA, or cache preload to the CX4
;
; Params
; A - Value to write to start register
; X - Table index * 2 to select delay for dither
; Y - Register to write ($7F4F for comparison program, $7F47 for DMA, $7F48 for preload)
; Results
; X - Latched H value at start
; Y - Latched V value at start
CX4Transfer:
    sei
    bit $2137 ; Latch H/V to avoid measuring unnecessary cycles
    sta.w $0000, y ; Start program/DMA/preload
    jmp (WRAMRunDitherTable, x) ; Busy flag polling and jsr happens after the dither shared with CX4RunDither
CX4WRAMCodeEnd:

; Wait until hblank and then jump to a known position in the scan NOPs
; Used to dither start of timing instead of previous tests affecting later measurements
;
; Params
; X - Table index * 2 to select delay for dither
CX4ScanSync:
-   bit $4212
    bvs -
-   bit $4212
    bvc - ; Wait until hblank
    jmp (CX4ScanTable, x) ; Jump into nops
CX4ScanNops:
    .REPT ScanOffsets - 1
    nop
    .ENDR
CX4ScanNopsEnd:
    rtl
CX4ScanTable:
    .REPT ScanOffsets INDEX k
    .dw CX4ScanNopsEnd - k
    .ENDR

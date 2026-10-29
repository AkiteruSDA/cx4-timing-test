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
; X - Page address to preload
; Y - Test size
DoPreload:
    ; CX4 program ROM addr = base ($7F49-$7F4B) + page ($7F4D-$7F4E) * 512
    stx $7F49 ; CX4 program ROM base address, 16-bit X writes $7F4A as well
    lda #0 ; Assume programs are in bank 0 for now
    sta $7F4B ; CX4 program ROM base bank
    cpy #1024 ; Check if this test has two pages
    bne @onePage
    ; Test requires two pages to be preloaded
    ldx #$0001
    stx $7F4D ; Load page 1 first
    lda #$01 ; A used by WRAMPreload for cache page to load into
    jsl WRAMPreload
@onePage
    ldx #$0000
    stx $7F4D ; Set page number, 16-bit X writes $7F4E as well
    lda #$00 ; A used by WRAMPreload for cache page to load into
    jsl WRAMPreload
    rts

; Run a cached CX4 program
;
; Params
; A - CX4 PC to start execution from
RunCX4:
    stz $7F51 ; Enable CX4 halt IRQ
    sei ; Prevent jumping to IRQ handler when CPU wakes up
    jsl WRAMRun ; Wait until CX4 program halts/raises IRQ
    lda #1
    sta $7F51 ; Acknowledge halt IRQ
    cli ; Re-enable interrupts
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

; Run the CX4. Currently waits for HALT to raise IRQ
;
; A - CX4 PC to start execution from
CX4Run:
    sta $7F4F ; Set CX4 PC from A and start execution
    wai
    rtl
CX4WRAMCodeEnd:

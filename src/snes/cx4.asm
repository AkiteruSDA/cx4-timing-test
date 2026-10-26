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
    ldx #LOWORD(CX4Baseline)
    stx $7F49 ; CX4 program ROM base address, 16-bit X writes $7F4A as well
    lda #BANKBYTE(CX4Baseline)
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

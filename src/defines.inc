; Constants
.define MajorVersion "0"
.define MinorVersion "01"
; Arbitrary threshold for checking if NOP actually takes time
; 1/8 of hypothetical NopMC based on master clock and CX4 clock
.define MinNopMC 256 * 100 * 21477 / 20000 / 8

; Addresses
.define TextBuffer $1000 ; WRAM buffer for text before copying to BG3 tilemap
.define WRAMCode $0800 ; WRAM location for CX4 preload/run code
.define WRAMPreload WRAMCode
.define WRAMRun WRAMCode + (CX4Run - CX4WRAMCode)
.define CX4ProgramsPage $10
.define CX4ProgramsBase $8000 + CX4ProgramsPage*512

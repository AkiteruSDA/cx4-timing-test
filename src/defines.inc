; Constants
.define MajorVersion "0"
.define MinorVersion "01"
; Hypothetical master clocks for NopMC based on CX4 and SNES nominal clocks
.define NominalNopMC 256 * 100 * 21477 / 20000
; For checking if measured NopMC is within 1% of expected master clocks
; Not tighter due to ceramic resonator error and other noise
.define MinValidNopMC NominalNopMC * 99 / 100
.define MaxValidNopMC NominalNopMC * 101 / 100

; Addresses
.define TextBuffer $1000 ; WRAM buffer for text before copying to BG3 tilemap
.define WRAMCode $0800 ; WRAM location for CX4 preload/run code
.define WRAMPreload WRAMCode
.define WRAMRun WRAMCode + (CX4Run - CX4WRAMCode)
.define CX4ProgramsPage $10
.define CX4ProgramsBase $8000 + CX4ProgramsPage*512

; Constants
.define MajorVersion "0"
.define MinorVersion "01"
; Hypothetical master clocks for NopMC based on CX4 and SNES nominal clocks
.define NominalNopMC 256 * 100 * 21477 / 20000
; For checking if measured NopMC is within 0.5% of expected master clocks
.define MinValidNopMC NominalNopMC * 995 / 1000
.define MaxValidNopMC NominalNopMC * 1005 / 1000
.define Tolerance 9 ; Pass/fail tolerance in thousandths of a cycle, inclusive
.define DitherOffsets 27
.define TestRuns DitherOffsets * 2

; Addresses
.define TextBuffer $1000 ; WRAM buffer for text before copying to BG3 tilemap
.define WRAMCode $0800 ; WRAM location for CX4 preload/run code
.define WRAMPreload WRAMCode
.define WRAMRun WRAMCode + (CX4Run - CX4WRAMCode)
.define WRAMRunDither WRAMCode + (CX4RunDither - CX4WRAMCode)
.define WRAMRunDitherTable WRAMCode + (CX4RunDitherTable - CX4WRAMCode)
.define WRAMRunDitherNopsEnd WRAMCode + (CX4RunDitherNopsEnd - CX4WRAMCode)
.define WRAMRunCount WRAMCode + (CX4RunCount - CX4WRAMCode)
.define WRAMTransfer WRAMCode + (CX4Transfer - CX4WRAMCode)
.define WRAMDitherTable WRAMCode + (CX4DitherTable - CX4WRAMCode)
.define WRAMDitherNopsEnd WRAMCode + (CX4DitherNopsEnd - CX4WRAMCode)
.define CX4ProgramsPage $10
.define CX4ProgramsBase $8000 + CX4ProgramsPage*512

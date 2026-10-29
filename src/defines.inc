; Constants
.define MajorVersion "0"
.define MinorVersion "01"

; Addresses
.define TextBuffer $1000 ; WRAM buffer for text before copying to BG3 tilemap
.define WRAMCode $0800 ; WRAM location for CX4 preload/run code
.define WRAMPreload WRAMCode
.define WRAMRun WRAMCode + (CX4Run - CX4WRAMCode)
.define CX4ProgramsPage $10
.define CX4ProgramsBase $8000 + CX4ProgramsPage*512

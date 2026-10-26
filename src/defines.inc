; Constants
.define MajorVersion "0"
.define MinorVersion "01"

; Addresses
.define TextBuffer $1000 ; WRAM buffer for text before copying to BG3 tilemap
.define WRAMPreload $0800 ; WRAM location for CX4 preload code
.define CX4ProgramsPage $10

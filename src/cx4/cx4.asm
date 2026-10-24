.include "defines.inc"
.include "header.inc"

.bank 0

; CX4 programs start at $2000 in ROM ($10*512), or $A000 at runtime (ROM starts at $8000 at runtime)
.org CX4ProgramsPage*512
    halt

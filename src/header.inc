; Shared header defining memory map of the ROM for both SNES and CX4 source files

.MEMORYMAP                        ; Begin describing the system architecture.
    SLOTSIZE $8000                ; The slot is $8000 bytes in size.
    DEFAULTSLOT 0
    SLOT 0 $8000                  ; Defines Slot 0's starting address.
.ENDME          ; End MemoryMap definition

.ROMBANKSIZE $8000                ; Every ROM bank is 32 KBytes in size
.ROMBANKS 64                      ; 16 Mbits - Tell WLA we want to use 64 ROM Banks

; Get the CX4 PC within a page from a label
; Labels are byte positions, and CX4 instructions are 2 bytes each
.FUNCTION CX4PC(label) (((label) & $1FF) / 2)

.include "defines.inc"
.include "header.inc"

; Taken skip tests need an instruction to skip, so add a halt
.define CX4HasUnitFiller 0
.define CX4UnitFiller "halt"

.MACRO Repeat
.REPT \1
    \2
.IF CX4HasUnitFiller == 1
    CX4UnitFiller
.ENDIF
.IF CX4HasUnitFiller == 2
    jmp.f ((CADDR + 2) & $1FF) / 2 ; Far jump hack, jump to the next PC, on page P
.ENDIF
.ENDR
.ENDM

.define CX4ProgramAddr CX4ProgramsPage*512
.define CX4ProgramSize 256
.define CX4LoopShift 0

.MACRO Test
.IF CX4ProgramSize >= 512
    .redefine CX4ProgramAddr, (CX4ProgramAddr + 511) & $FFFE00
.ENDIF
.org CX4ProgramAddr
    ; Optional label for starting groups of tests
    ; Need to be after .org
.IF NARGS > 3
\4:
.ENDIF

    ; Basic loop for testing cycle counts
    ld a, $FF
.IF CX4LoopShift > 0
    shl a, CX4LoopShift
    or a, (1 << CX4LoopShift) - 1
.ENDIF
    .dw $F060 ; swap a, r0 ; Store counter in R0 so that instruction can use A
    ; NOTE: WLA-DX apparently has no way to use $58 register in ld reg? It becomes an immediate
    .dw $6058 ; ld a, $58 ; $58 is a fixed register always containing #$008000
    .dw $E013 ; st a, mar ; Set memory access register to #$8000 aka ROM
    ld a, 1
-
.IF NARGS > 2
    ; An optional setup instruction at the start of each loop
    ; Used for preparing flags for jumps, otherwise nop
    ; Included in the overhead, so it cancels out
    \3
.ELSE
    nop
.ENDIF
.IF CX4ProgramAddr == CX4ProgramsPage*512
CX4LoopBody: ; Set label for the loop body so the opcode can be printed on fail
.ENDIF
    Repeat \1, \2
    .dw $F060 ; swap a, r0
    sub a, 1
    .dw $F060 ; swap a, r0 ; Decrement loop counter
    jmp ge, CX4PC(-) ; Loop again if carry is set (A was greater than or equal/GE to 0)
    halt ; All CX4 programs must end with halt
+
    rts ; rts used for the jsr+rts test
    .redefine CX4ProgramAddr, CX4ProgramAddr + CX4ProgramSize
.ENDM

.MACRO CacheTest
.IF CX4ProgramSize >= 512
    .redefine CX4ProgramAddr, (CX4ProgramAddr + 511) & $FFFE00
.ENDIF
.org CX4ProgramAddr
    ; Optional label for starting groups of tests
    ; Need to be after .org
.IF NARGS > 1
\2:
.ENDIF
    ; Padding to ensure overhead for the cache test isn't shorter than the longest dither
    ld a, $FF
-
    sub a, 1
    jmp ge, CX4PC(-)
    Repeat 50, \1
    halt
    .redefine CX4ProgramAddr, CX4ProgramAddr + CX4ProgramSize
.ENDM

.bank 0

; CX4 programs start at $2000 in ROM ($10*512), or $A000 at runtime (ROM starts at $8000 at runtime)

    Test 0, "nop", "nop", CX4Overhead ; baseline loop overhead for all tests
.redefine CX4LoopShift, 2
    Test 0, "nop", "nop", CX4OverheadLong ; baseline loop overhead for NOP
    Test 100, "nop", "nop", CX4NopLong
.redefine CX4LoopShift, 0

    Test 100, "ld a, $12", "nop", CX4OneCycleTests
    Test 100, "ld a, r1"
    Test 100, "ld p, $00"
    Test 100, "mov pl, $00"
    Test 100, "add a, $01"
    Test 100, "add a, r1"
    Test 100, "subr a, $01"
    Test 100, "subr a, r1"
    Test 100, "sub a, $01"
    Test 100, "sub a, r1"
    Test 100, "cmp a, $01"
    Test 100, "cmp a, r1"
    Test 100, "cmpr a, $01"
    Test 100, "mul $03"
    Test 100, "mul r1"
    Test 100, "xor a, r1"
    Test 100, "and a, $01"
    Test 100, "and a, r1"
    Test 100, "or a, $01"
    Test 100, "or a, r1"
    Test 100, "shr a, $01"
    Test 100, "shr a, r1"
    Test 100, "asr a, $01"
    Test 100, "ror a, $01"
    Test 100, "shl a, $01"
    Test 100, "shl a, r1"
    Test 100, "sxb a"
    Test 100, ".dw $E061" ; st r1, a: this breaks in a macro
    Test 100, ".dw $F061" ; swap a, r1
    Test 100, "inc mar"
    Test 100, "rdram 0, $00"
    Test 100, ".dw $6800" ; rdram 0, a: this breaks in a macro
    Test 100, "wrram 0, $00"
    Test 100, ".dw $E800" ; wrram 0, a: this breaks in a macro
    Test 100, "rdrom a"
    Test 100, "wait"
CX4OneCycleTestsEnd:

; ((CADDR + 2) & $1FF) / 2 is the CX4 PC for the next jump
; Each jump just jumps to the next one
    Test 100, "jmp ((CADDR + 2) & $1FF) / 2", "nop", CX4TakenJumpTests
    Test 100, "jmp eq, ((CADDR + 2) & $1FF) / 2", "cmp a, $01"
    Test 100, "jmp ge, ((CADDR + 2) & $1FF) / 2", "cmp a, $00"
    Test 100, "jmp mi, ((CADDR + 2) & $1FF) / 2", "cmp a, $02"
CX4TakenJumpTestsEnd:

    Test 100, "jmp eq, ((CADDR + 2) & $1FF) / 2", "cmp a, $00", CX4NotTakenJumpTests
    Test 100, "jmp ge, ((CADDR + 2) & $1FF) / 2", "cmp a, $02"
    Test 100, "jmp mi, ((CADDR + 2) & $1FF) / 2", "cmp a, $00"
CX4NotTakenJumpTestsEnd:

    Test 100, "skipeq", "cmp a, $00", CX4NotTakenSkipTests
    Test 100, "skipge", "cmp a, $02"
    Test 100, "skipmi", "cmp a, $00"
    Test 100, "skippl", "cmp a, $02"
CX4NotTakenSkipTestsEnd:

.redefine CX4HasUnitFiller, 1
.redefine CX4ProgramSize, 512
    Test 100, "skipeq", "cmp a, $01", CX4TakenSkipTests
    Test 100, "skipge", "cmp a, $00"
    Test 100, "skipmi", "cmp a, $02"
    Test 100, "skippl", "cmp a, $00"
CX4TakenSkipTestsEnd:

.redefine CX4UnitFiller, "wait"
    Test 100, ".dw $612E", "nop", CX4BusReadTests ; ld mdr, $2E: WLA-DX currently assembles this to an immediate
CX4BusReadTestsEnd:

.redefine CX4ProgramAddr, (CX4ProgramAddr + 1023) & $FFFC00 ; Tests with 2 pages need to be aligned to 1024 for the ld p formula
.redefine CX4HasUnitFiller, 2 ; Writes back and forth long jumps across pages
    Test 100, "ld p, ((CADDR - CX4ProgramsBase) >> 9) ~ 1", "nop", CX4FarJumpTests
    Test 100, "ld p, ((CADDR - CX4ProgramsBase) >> 9) ~ 1" ; Two pages for one test, since they jump back and forth
CX4FarJumpTestsEnd:

.redefine CX4HasUnitFiller, 0
    Test 100, "jsr.f CX4PC(+)", "ld p, ((CADDR - CX4ProgramsBase) >> 9) ~ 1", CX4FarJSRRTSTests
    Test 100, "jsr.f CX4PC(+)", "ld p, ((CADDR - CX4ProgramsBase) >> 9) ~ 1" ; + here is the rts after the halt
CX4FarJSRRTSTestsEnd:

.redefine CX4ProgramSize, 256
    Test 100, "jsr CX4PC(+)", "nop", CX4TakenJSRRTSTests
    Test 100, "jsr ge, CX4PC(+)", "cmp a, $00"
    Test 100, "jsr mi, CX4PC(+)", "cmp a, $02"
CX4TakenJSRRTSTestsEnd:

    Test 100, "jsr ge, CX4PC(+)", "cmp a, $02", CX4NotTakenJSRTests
    Test 100, "jsr mi, CX4PC(+)", "cmp a, $00"
CX4NotTakenJSRTestsEnd:

.redefine CX4HasUnitFiller, 2
.redefine CX4ProgramSize, 512
    CacheTest "ld p, ((CADDR - CX4ProgramsBase) >> 9) + 2", CX4CacheMissTest
    CacheTest "ld p, ((CADDR - CX4ProgramsBase) >> 9) - 1"
CX4CacheMissTestEnd:
    CacheTest "ld p, ((CADDR - CX4ProgramsBase) >> 9) - 1" ; This program is only cached on miss at runtime, so it can pass the end label

.redefine CX4ProgramAddr, (CX4ProgramAddr + 1023) & $FFFC00 ; Tests with 2 pages need to be aligned to 1024 for the ld p formula
    CacheTest "ld p, ((CADDR - CX4ProgramsBase) >> 9) ~ 1", CX4CacheMissOverhead
    CacheTest "ld p, ((CADDR - CX4ProgramsBase) >> 9) - 1"
CX4CacheMissOverheadEnd:

.org CX4ProgramAddr
CX4Halt:
    halt

.org CX4ProgramAddr + 512
; This program takes 2560 cycles to run
; This matches the cycle count of a 512-byte DMA or preload
CX4TransferCompare:
    ld a, $FF
-
    nop
    nop
    nop
    nop
    nop
    nop
    sub a, 1
    jmp ge, CX4PC(-)
    halt

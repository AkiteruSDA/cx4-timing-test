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
    ld a, $FF ; Run each set of instructions 256 times
    swap a, r0 ; Store counter in R0 so that instruction can use A
    ; NOTE: WLA-DX apparently has no way to use $58 register in ld mar? It becomes an immediate
    .dw $6258 ; ld mar,$58 ; Memory access register is #$8000 aka ROM. $58 is a fixed register always containing #$008000
    ld a, 1
    ld p, $00 ; Far jumps go to page P, always 0 for now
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
CX4TestInst: ; Set label for the inst so we can print it on fail
.ENDIF
    Repeat \1, \2
    swap a, r0
    sub a, 1
    swap a, r0 ; Decrement loop counter
    jmp ge, CX4PC(-) ; Loop again if carry is set (A was greater than or equal/GE to 0)
    halt ; Trigger IRQ since test is finished
    .redefine CX4ProgramAddr, CX4ProgramAddr + CX4ProgramSize
.ENDM

.bank 0

; CX4 programs start at $2000 in ROM ($10*512), or $A000 at runtime (ROM starts at $8000 at runtime)

    Test 0, "nop", "nop", CX4Overhead ; baseline loop overhead for all tests
    Test 100, "nop", "nop", CX4Nop ; assuming nop is 1 cycle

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
    Test 100, "cmpr a, r1"
    Test 100, "mul $03"
    Test 100, "mul r1"
    Test 100, "xnor a, $01"
    Test 100, "xnor a, r1"
    Test 100, "xor a, $01"
    Test 100, "xor a, r1"
    Test 100, "and a, $01"
    Test 100, "and a, r1"
    Test 100, "or a, $01"
    Test 100, "or a, r1"
    Test 100, "shr a, $01"
    Test 100, "shr a, r1"
    Test 100, "asr a, $01"
    Test 100, "asr a, r1"
    Test 100, "ror a, $01"
    Test 100, "ror a, r1"
    Test 100, "shl a, $01"
    Test 100, "shl a, r1"
    Test 100, "sxb a"
    Test 100, ".dw $E061" ; st r1, a: this breaks in a macro
    Test 100, "swap a, r1"
    Test 100, "inc mar"
    Test 100, "clear"
    Test 100, "rdram 0, $00"
    Test 100, ".dw $6800" ; rdram 0, a: this breaks in a macro
    Test 100, "wrram 0, $00"
    Test 100, ".dw $E800" ; wrram 0, a: this breaks in a macro
    Test 100, "rdrom $000"
    Test 100, "rdrom a"
    Test 100, "wait"
CX4OneCycleTestsEnd:

; ((CADDR + 2) & $1FF) / 2 is the CX4 PC for the next jump
; Each jump just jumps to the next one
    Test 100, "jmp ((CADDR + 2) & $1FF) / 2", "nop", CX4TakenShortJumpTests
    Test 100, "jmp eq, ((CADDR + 2) & $1FF) / 2", "cmp a, $01"
    Test 100, "jmp ge, ((CADDR + 2) & $1FF) / 2", "cmp a, $00"
    Test 100, "jmp mi, ((CADDR + 2) & $1FF) / 2", "cmp a, $02"
    ; Test 100, "jmp vs, ((CADDR + 2) & $1FF) / 2", "cmp a, $02" ; bsnes, Mesen, and MiSter don't agree on V flag behaviour, so skip for now
CX4TakenShortJumpTestsEnd:

    Test 100, "jmp eq, ((CADDR + 2) & $1FF) / 2", "cmp a, $00", CX4NotTakenShortJumpTests
    Test 100, "jmp ge, ((CADDR + 2) & $1FF) / 2", "cmp a, $02"
    Test 100, "jmp mi, ((CADDR + 2) & $1FF) / 2", "cmp a, $00"
    Test 100, "jmp vs, ((CADDR + 2) & $1FF) / 2", "cmp a, $00"
CX4NotTakenShortJumpTestsEnd:

    Test 100, "jmp.f ((CADDR + 2) & $1FF) / 2", "nop", CX4TakenFarJumpTests
    Test 100, "jmp eq.f, ((CADDR + 2) & $1FF) / 2", "cmp a, $01"
    Test 100, "jmp ge.f, ((CADDR + 2) & $1FF) / 2", "cmp a, $00"
    Test 100, "jmp mi.f, ((CADDR + 2) & $1FF) / 2", "cmp a, $02"
    ; Test 100, "jmp vs.f, ((CADDR + 2) & $1FF) / 2", "cmp a, $02" ; bsnes, Mesen, and MiSter don't agree on V flag behaviour, so skip for now
CX4TakenFarJumpTestsEnd:

    Test 100, "jmp eq.f, ((CADDR + 2) & $1FF) / 2", "cmp a, $00", CX4NotTakenFarJumpTests
    Test 100, "jmp ge.f, ((CADDR + 2) & $1FF) / 2", "cmp a, $02"
    Test 100, "jmp mi.f, ((CADDR + 2) & $1FF) / 2", "cmp a, $00"
    Test 100, "jmp vs.f, ((CADDR + 2) & $1FF) / 2", "cmp a, $00"
CX4NotTakenFarJumpTestsEnd:

    Test 100, "skipeq", "cmp a, $00", CX4NotTakenSkipTests
    Test 100, "skipne", "cmp a, $01"
    Test 100, "skipge", "cmp a, $02"
    Test 100, "skiplt", "cmp a, $00"
    Test 100, "skipmi", "cmp a, $00"
    Test 100, "skippl", "cmp a, $02"
    Test 100, "skipvs", "cmp a, $00"
    ; Test 100, "skipvc", "cmp a, $02" ; bsnes, Mesen, and MiSter don't agree on V flag behaviour, so skip for now
CX4NotTakenSkipTestsEnd:

.redefine CX4HasUnitFiller, 1
.redefine CX4ProgramSize, 512
    Test 100, "skipeq", "cmp a, $01", CX4TakenSkipTests
    Test 100, "skipne", "cmp a, $00"
    Test 100, "skipge", "cmp a, $00"
    Test 100, "skiplt", "cmp a, $02"
    Test 100, "skipmi", "cmp a, $02"
    Test 100, "skippl", "cmp a, $00"
    Test 100, "skipvc", "cmp a, $00"
    ; Test 100, "skipvs", "cmp a, $02" ; bsnes, Mesen, and MiSter don't agree on V flag behaviour, so skip for now
CX4TakenSkipTestsEnd:

.redefine CX4UnitFiller, "wait"
    Test 100, ".dw $612E", "nop", CX4BusReadTests ; ld mdr, $2E: WLA-DX currently assembles this to an immediate
CX4BusReadTestsEnd:

.redefine CX4HasUnitFiller, 2 ; Writes back and forth long jumps across pages
    Test 100, "ld p, (CADDR >> 2) & 1", "nop", CX4TakenFarJumpDiffTests
    Test 100, "ld p, (CADDR >> 2) & 1" ; Two pages for one test, since they jump back and forth
CX4TakenFarJumpDiffTestsEnd:

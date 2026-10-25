.include "defines.inc"
.include "header.inc"

.bank 0

; CX4 programs start at $2000 in ROM ($10*512), or $A000 at runtime (ROM starts at $8000 at runtime)
.org CX4ProgramsPage*512
CX4Page1:
Page1Program1:
    ; Basic loop for testing cycle counts
    ld a, $FF ; Run each set of instructions 256 times
    swap a, r0 ; Store counter in R0 so that instruction can use A
    ; NOTE: WLA-DX apparently has no way to use $58 register in ld mar? It becomes an immediate
    .dw $6258 ; ld mar,$58 ; Memory access register is #$8000 aka ROM. $58 is a fixed register always containing #$008000
    ld a, 1
    cmp a, $0 ; Initialize flags
@loop:
    ; Instructions will go here in other loops
    swap a, r0
    sub a, 1
    swap a, r0 ; Decrement loop counter
    ; Gonna need to figure out how to do this jump in a macro without the label
    jmp ge, @loop - CX4Page1 ; Loop again if carry is set (A was greater than or equal/GE to 0)
    halt ; Trigger IRQ since test is finished

.org CX4ProgramsPage*512 + 256
Page1Program2:
    ; Basic loop for testing cycle counts
    ld a, $FF ; Run each set of instructions 256 times
    swap a, r0 ; Store counter in R0 so that instruction can use A
    ; NOTE: WLA-DX apparently has no way to use $58 register in ld mar? It becomes an immediate
    .dw $6258 ; ld mar,$58 ; Memory access register is #$8000 aka ROM. $58 is a fixed register always containing #$008000
    ld a, 1
    cmp a, $0 ; Initialize flags
@loop:
    ; Instructions will go here in other loops
    swap a, r0
    sub a, 1
    swap a, r0 ; Decrement loop counter
    ; Gonna need to figure out how to do this jump in a macro without the label
    jmp ge, @loop - CX4Page1 ; Loop again if carry is set (A was greater than or equal/GE to 0)
    halt ; Trigger IRQ since test is finished

.org (CX4ProgramsPage + 1)*512
CX4Page2:
Page2Program1:
    ; Basic loop for testing cycle counts
    ld a, $FF ; Run each set of instructions 256 times
    swap a, r0 ; Store counter in R0 so that instruction can use A
    ; NOTE: WLA-DX apparently has no way to use $58 register in ld mar? It becomes an immediate
    .dw $6258 ; ld mar,$58 ; Memory access register is #$8000 aka ROM. $58 is a fixed register always containing #$008000
    ld a, 1
    cmp a, $0 ; Initialize flags
@loop:
    ; Instructions will go here in other loops
    swap a, r0
    sub a, 1
    swap a, r0 ; Decrement loop counter
    ; Gonna need to figure out how to do this jump in a macro without the label
    jmp ge, @loop - CX4Page2 ; Loop again if carry is set (A was greater than or equal/GE to 0)
    halt ; Trigger IRQ since test is finished

.org (CX4ProgramsPage + 1)*512 + 256
Page2Program2:
    ; Basic loop for testing cycle counts
    ld a, $FF ; Run each set of instructions 256 times
    swap a, r0 ; Store counter in R0 so that instruction can use A
    ; NOTE: WLA-DX apparently has no way to use $58 register in ld mar? It becomes an immediate
    .dw $6258 ; ld mar,$58 ; Memory access register is #$8000 aka ROM. $58 is a fixed register always containing #$008000
    ld a, 1
    cmp a, $0 ; Initialize flags
@loop:
    ; Instructions will go here in other loops
    swap a, r0
    sub a, 1
    swap a, r0 ; Decrement loop counter
    ; Gonna need to figure out how to do this jump in a macro without the label
    jmp ge, @loop - CX4Page2 ; Loop again if carry is set (A was greater than or equal/GE to 0)
    halt ; Trigger IRQ since test is finished

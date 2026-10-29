.bank 0
.section "Strings"
TitleText:
    .db "CX4 Timing Test v", MajorVersion, ".", MinorVersion, 0 ; 0 is the terminator character here
    .db "https://github.com/AkiteruSDA", 0
SpaceText:
    .db " ", 0
PassText:
    .db "Pass", 0
FailText:
    .db "Fail ", 0
AssumeText:
    .db "Assumes NOP is 1 cycle", 0
    .db "Sets wait states to 4", 0
OneCycleText:
    .db "1-cycle opcodes  - ", 0
BusReadText:
    .db "Bus LD+WAIT  (5) - ", 0
TakenText:
    .db "Taken", 0
TakenSkipText:
    .db "SKIP         (2) - ", 0
TakenShortJumpText:
    .db "Short JMP    (3) - ", 0
TakenFarJumpText:
    .db "Far JMP      (3) - ", 0
TakenFarJumpDiffText:
    .db "Far JMP page (3) - ", 0
NotTakenText:
    .db "Not taken", 0
NotTakenSkipText:
    .db "SKIP         (1) - ", 0
NotTakenShortJumpText:
    .db "Short JMP    (1) - ", 0
NotTakenFarJumpText:
    .db "Far JMP      (1) - ", 0
.ends

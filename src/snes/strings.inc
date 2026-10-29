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
    .db "1-cycle opcodes - ", 0
BusReadText:
    .db "Bus LD+WAIT (5) - ", 0
ShortJumpText:
    .db "Short JMP", 0
FarJumpSameText:
    .db "Far JMP, same page", 0
FarJumpDiffText:
    .db "Far JMP, diff page", 0
SkipText:
    .db "SKIP", 0
TakenJumpText:
    .db "Taken       (3) - ", 0
TakenSkipText:
    .db "Taken       (2) - ", 0
NotTakenText:
    .db "Not taken   (1) - ", 0
.ends

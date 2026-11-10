.bank 0
.section "Strings"
TitleText:
    .db "CX4 Timing Test v", MajorVersion, ".", MinorVersion, 0 ; 0 is the terminator character here
    .db "https://github.com/AkiteruSDA", 0
SpaceText:
    .db " ", 0
DigitText:
    .db "0", 0, "1", 0, "2", 0, "3", 0, "4", 0
    .db "5", 0, "6", 0, "7", 0, "8", 0, "9", 0
PeriodText:
    .db ".", 0
PassText:
    .db "Pass ", 0
FailText:
    .db "Fail ", 0
DelayedSyncText:
    .db "Delayed sync", 0
PreloadFailText:
    .db "Preload doesn't load page", 0
NOPFailText:
    .db "NOP not 1 cycle", 0
    .db "or CX4 clock not ~20 MHz", 0
WaitStatesText:
    .db "Sets wait states to 4", 0
OneCycleText:
    .db "1-cycle opcodes: ", 0
BusReadText:
    .db "Bus LD+WAIT (5): ", 0
TakenText:
    .db "Taken", 0
TakenSkipText:
    .db "SKIP        (2): ", 0
TakenJumpText:
    .db "JMP         (3): ", 0
TakenJSRRTSText:
    .db "JSR+RTS     (6): ", 0
FarJumpText:
    .db "Far JMP     (3): ", 0
FarJSRRTSText:
    .db "Far JSR+RTS (6): ", 0
NotTakenText:
    .db "Not taken", 0
NotTakenSkipText:
    .db "SKIP        (1): ", 0
NotTakenJumpText:
    .db "JMP         (1): ", 0
NotTakenJSRText:
    .db "JSR         (1): ", 0
CacheMissText:
    .db "Cache miss  (5): ", 0
DMAText:
    .db "DMA rate    (5): ", 0
DMAProgText:
    .db "DMA v prog  (5): ", 0
PreloadText:
    .db "Pre v prog  (5): ", 0
SkippedText:
    .db "Skipped", 0
DoneText:
    .db "Done", 0
.ends

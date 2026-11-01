.bank 0
.section "Strings"
DigitText:
    .db "0", 0, 0, 0, "1", 0, 0, 0, "2", 0, 0, 0, "3", 0, 0, 0
    .db "4", 0, 0, 0, "5", 0, 0, 0, "6", 0, 0, 0, "7", 0, 0, 0
    .db "8", 0, 0, 0, "9", 0, 0, 0, "10", 0, 0, "11", 0, 0
    .db "12", 0, 0, "13", 0, 0, "14", 0, 0, "15", 0, 0
SixteenthsText:
    .db ".00", 0, ".06", 0, ".13", 0, ".19", 0
    .db ".25", 0, ".31", 0, ".38", 0, ".44", 0
    .db ".50", 0, ".56", 0, ".63", 0, ".69", 0
    .db ".75", 0, ".81", 0, ".88", 0, ".94", 0
TitleText:
    .db "CX4 Timing Test v", MajorVersion, ".", MinorVersion, 0 ; 0 is the terminator character here
    .db "https://github.com/AkiteruSDA", 0
SpaceText:
    .db " ", 0
PassText:
    .db "Pass", 0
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
    .db "1-cycle opcodes - ", 0
BusReadText:
    .db "Bus LD+WAIT (5) - ", 0
TakenText:
    .db "Taken", 0
TakenSkipText:
    .db "SKIP        (2) - ", 0
TakenJumpText:
    .db "JMP         (3) - ", 0
TakenJSRRTSText:
    .db "JSR+RTS     (6) - ", 0
FarJumpText:
    .db "Far JMP     (3) - ", 0
FarJSRRTSText:
    .db "Far JSR+RTS (6) - ", 0
NotTakenText:
    .db "Not taken", 0
NotTakenSkipText:
    .db "SKIP        (1) - ", 0
NotTakenJumpText:
    .db "JMP         (1) - ", 0
NotTakenJSRText:
    .db "JSR         (1) - ", 0
CacheMissText:
    .db "Cache miss  (5) - ", 0
DMAText:
    .db "DMA         (5) - ", 0
PreloadText:
    .db "Preload     (5) - ", 0
SkippedText:
    .db "Skipped", 0
.ends

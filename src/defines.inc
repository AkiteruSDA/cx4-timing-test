; Constants
.define MajorVersion "0"
.define MinorVersion "01"
; Hypothetical master clocks for NopMC based on CX4 and SNES nominal clocks
.define NominalNopMC 256 * 100 * 21477 / 20000
; For checking if measured NopMC is within 0.5% of expected master clocks
.define MinValidNopMC NominalNopMC * 995 / 1000
.define MaxValidNopMC NominalNopMC * 1005 / 1000
.define Tolerance 0 ; Pass/fail tolerance in thousandths of a cycle, inclusive
.define PollOffsets 27
.define TestRuns PollOffsets * 4
; SlowROM NOP is 14 MC, so start dither ranges from 0 to 96 * 14 = 1344 MC
; A scanline has 1364 MC, so that pretty much covers it
; 97 also shares no factor with 27 (PollOffsets), so no pair of offsets repeats
.define ScanOffsets 97
.define TransferTestRuns PollOffsets * ScanOffsets ; Every poll/scanline offset pair once
.define LatencyTestRuns TransferTestRuns * 4
.define CacheMissOverhead 7
.define UnitsPerRun 256 * 100
.define CacheMissesPerRun 50
.define DMAOverheadVsProg 1 ; Extra cycles of start overhead for DMA
.define PreloadOverheadVsProg 3 ; Extra cycles of start overhead for preload
.define TransferComparePC 18 ; Covers variable start PC for transfer length dither

; Addresses
.define TextBuffer $1000 ; WRAM buffer for text before copying to BG3 tilemap
.define WRAMCode $0800 ; WRAM location for CX4 preload/run code
.define WRAMPreload WRAMCode
.define WRAMRun WRAMCode + (CX4Run - CX4WRAMCode)
.define WRAMRunDither WRAMCode + (CX4RunDither - CX4WRAMCode)
.define WRAMRunDitherTable WRAMCode + (CX4RunDitherTable - CX4WRAMCode)
.define WRAMRunDitherNopsEnd WRAMCode + (CX4RunDitherNopsEnd - CX4WRAMCode)
.define WRAMRunCount WRAMCode + (CX4RunCount - CX4WRAMCode)
.define WRAMTransfer WRAMCode + (CX4Transfer - CX4WRAMCode)
.define WRAMTimingCode WRAMCode + (CX4WRAMCodeEnd - CX4WRAMCode)
.define WRAMReadLatchedHV WRAMTimingCode + (ReadLatchedHV - TimingWRAMCode)
.define CX4ProgramsPage $10
.define CX4ProgramsBase $8000 + CX4ProgramsPage*512

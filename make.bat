wla_dx_v10.7_Win64\wla-65816.exe -I src -I src\snes -o main.obj snes\main.asm
wla_dx_v10.7_Win64\wla-cx4.exe -I src -I src\cx4 -o cx4.obj cx4\cx4.asm
wla_dx_v10.7_Win64\wlalink.exe cx4-timing-test.link cx4-timing-test.sfc
del main.obj
del cx4.obj
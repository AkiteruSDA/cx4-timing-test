wla_dx_v10.7_Win64\wla-65816.exe -I src -o main.obj main.asm
wla_dx_v10.7_Win64\wlalink.exe cx4-timing-test.link cx4-timing-test.sfc
del main.obj
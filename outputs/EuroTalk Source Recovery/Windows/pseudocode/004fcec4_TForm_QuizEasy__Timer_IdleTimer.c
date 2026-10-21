/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizEasy.Timer_IdleTimer at 0x004fcec4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizEasy__Timer_IdleTimer(int param_1)

{
  undefined4 uVar1;
  undefined4 local_48;
  undefined4 local_44;
  undefined4 local_40;
  undefined4 local_3c;
  undefined4 local_38;
  undefined4 local_34;
  undefined4 local_30;
  undefined4 local_2c;
  undefined4 local_28;
  undefined4 local_24;
  undefined4 local_20;
  undefined4 local_1c;
  undefined4 local_18;
  undefined4 local_14;
  undefined4 local_10;
  undefined4 local_c;
  undefined4 local_8;
  
  FUN_0043c6f4(*(undefined4 *)(param_1 + 0x43c),0);
  uVar1 = FUN_004de8fc(7);
  switch(uVar1) {
  case 0:
  case 1:
    local_48 = 0;
    local_44 = 1;
    local_40 = 0;
    FUN_004a6c20(*(undefined4 *)(param_1 + 0x35c),300,*(undefined4 *)(param_1 + 0x3d4),DAT_004fd0c4,
                 2,&local_48);
    break;
  case 2:
    local_3c = 0;
    local_38 = 2;
    local_34 = 0;
    local_30 = 3;
    local_2c = 0;
    FUN_004a6c20(*(undefined4 *)(param_1 + 0x35c),500,*(undefined4 *)(param_1 + 0x3d4),
                 CONCAT31((int3)((uint)&local_3c >> 8),DAT_004fd0c4),4,&local_3c);
    break;
  case 3:
    local_3c = 0;
    local_38 = 4;
    local_34 = 0;
    local_30 = 4;
    local_2c = 0;
    FUN_004a6c20(*(undefined4 *)(param_1 + 0x35c),500,*(undefined4 *)(param_1 + 0x3d4),
                 CONCAT31((int3)((uint)&local_3c >> 8),DAT_004fd0c4),4,&local_3c);
    break;
  case 4:
    local_48 = 0;
    local_44 = 5;
    local_40 = 0;
    FUN_004a6c20(*(undefined4 *)(param_1 + 0x35c),300,*(undefined4 *)(param_1 + 0x3d4),DAT_004fd0c4,
                 2,&local_48);
    break;
  case 5:
    local_3c = 0;
    local_38 = 0xc;
    local_34 = 0;
    local_30 = 0xc;
    local_2c = 0;
    FUN_004a6c20(*(undefined4 *)(param_1 + 0x35c),500,*(undefined4 *)(param_1 + 0x3d4),
                 CONCAT31((int3)((uint)&local_3c >> 8),DAT_004fd0c4),4,&local_3c);
    break;
  case 6:
    local_28 = 0;
    local_24 = 1;
    local_20 = 2;
    local_1c = 3;
    local_18 = 4;
    local_14 = 3;
    local_10 = 2;
    local_c = 1;
    local_8 = 0;
    FUN_004a6c20(*(undefined4 *)(param_1 + 0x35c),900,*(undefined4 *)(param_1 + 0x440),
                 CONCAT31((int3)((uint)&local_28 >> 8),DAT_004fd0c4),8,&local_28);
  }
  return;
}


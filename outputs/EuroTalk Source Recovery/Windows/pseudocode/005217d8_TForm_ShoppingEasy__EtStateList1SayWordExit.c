/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ShoppingEasy.EtStateList1SayWordExit at 0x005217d8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ShoppingEasy__EtStateList1SayWordExit(int param_1,undefined4 param_2,int param_3)

{
  FUN_004e8358(param_1);
  if (*(char *)(param_1 + 0x48a) == '\0') {
    switch(param_3) {
    case -5:
      FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),&DAT_005218f4);
      return;
    case -4:
      *(undefined1 *)(param_1 + 0x360) = 0;
      FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"SayWord");
      return;
    case -3:
      *(undefined1 *)(param_1 + 0x360) = 1;
      FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"SayWord");
      return;
    case -2:
      FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"SayWord");
      return;
    case -1:
      FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"ShowScore");
      return;
    }
    *(undefined1 *)(param_1 + 0x488) = 1;
    *(int *)(param_1 + 0x47c) = param_3;
    if (*(int *)(param_1 + 0x400 + param_3 * 4) == *(int *)(param_1 + 0x478)) {
      FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"Right");
    }
    return;
  }
  FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"ShowScore");
  return;
}


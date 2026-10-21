/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_BodyEasy.EtStateList1SayWordExit at 0x0051c148.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_BodyEasy__EtStateList1SayWordExit(int param_1,undefined4 param_2,int param_3)

{
  FUN_004e8358(param_1);
  if (*(char *)(param_1 + 0x4a2) == '\0') {
    switch(param_3) {
    case -5:
      FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"Spark");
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
    *(undefined1 *)(param_1 + 0x4a0) = 1;
    *(int *)(param_1 + 0x494) = param_3;
    if (*(int *)(param_1 + 0x410 + param_3 * 4) == *(int *)(param_1 + 0x490)) {
      FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"Right");
    }
    return;
  }
  FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"ShowScore");
  return;
}


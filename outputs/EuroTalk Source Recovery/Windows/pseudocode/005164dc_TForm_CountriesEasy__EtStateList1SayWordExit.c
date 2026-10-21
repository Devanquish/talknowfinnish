/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CountriesEasy.EtStateList1SayWordExit at 0x005164dc.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CountriesEasy__EtStateList1SayWordExit(int param_1,undefined4 param_2,int param_3)

{
  FUN_004e8358(param_1);
  if (*(char *)(param_1 + 0x44a) != '\0') {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"ShowScore");
    return;
  }
  if (param_3 == -4) {
    *(undefined1 *)(param_1 + 0x360) = 0;
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"SayWord");
    return;
  }
  if (param_3 == -3) {
    *(undefined1 *)(param_1 + 0x360) = 1;
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"SayWord");
    return;
  }
  if (param_3 != -2) {
    if (param_3 == -1) {
      FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"ShowScore");
      return;
    }
    *(undefined1 *)(param_1 + 0x448) = 1;
    *(int *)(param_1 + 0x43c) = param_3;
    if (*(int *)(param_1 + 0x3ec + param_3 * 4) == *(int *)(param_1 + 0x438)) {
      FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"Right");
    }
    return;
  }
  FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"SayWord");
  return;
}


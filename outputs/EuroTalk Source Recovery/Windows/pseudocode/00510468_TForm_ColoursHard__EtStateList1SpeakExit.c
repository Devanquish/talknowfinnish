/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ColoursHard.EtStateList1SpeakExit at 0x00510468.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ColoursHard__EtStateList1SpeakExit(int param_1,undefined4 param_2,int param_3)

{
  FUN_004e8358(param_1);
  if (*(char *)(param_1 + 0x4ba) != '\0') {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x40c),"ShowScore");
    return;
  }
  if (param_3 != -2) {
    if (param_3 == -1) {
      FUN_004f973c(*(undefined4 *)(param_1 + 0x40c),"ShowScore");
      return;
    }
    *(undefined1 *)(param_1 + 0x4b8) = 1;
    *(int *)(param_1 + 0x4b0) = param_3;
    if (param_3 == *(int *)(param_1 + 0x4ac)) {
      FUN_004f973c(*(undefined4 *)(param_1 + 0x40c),"Right");
    }
    return;
  }
  FUN_004f973c(*(undefined4 *)(param_1 + 0x40c),"Speak");
  return;
}


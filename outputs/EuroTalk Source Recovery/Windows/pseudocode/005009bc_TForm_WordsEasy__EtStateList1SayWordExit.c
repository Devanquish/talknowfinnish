/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_WordsEasy.EtStateList1SayWordExit at 0x005009bc.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_WordsEasy__EtStateList1SayWordExit(int param_1,undefined4 param_2,int param_3)

{
  FUN_004e8358(param_1);
  if (*(char *)(param_1 + 0x450) != '\0') {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"ShowScore");
    return;
  }
  if (param_3 != -2) {
    if (param_3 == -1) {
      FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"ShowScore");
      return;
    }
    *(undefined1 *)(param_1 + 0x44d) = 1;
    *(int *)(param_1 + 0x42c) = param_3;
    if (*(int *)(param_1 + 0x3f0 + param_3 * 4) == *(int *)(param_1 + 0x428)) {
      FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"Right");
    }
    return;
  }
  FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"SayWord");
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_TimeEasy.EtStateList1ThumbsUpExit at 0x0051d7a4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_TimeEasy__EtStateList1ThumbsUpExit(int param_1)

{
  *(int *)(param_1 + 1000) = *(int *)(param_1 + 1000) + -1;
  if (*(int *)(param_1 + 1000) == 0) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"ShowScore");
  }
  return;
}


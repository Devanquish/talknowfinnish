/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ColoursHard.EtStateList1IncScoreExit at 0x00510838.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ColoursHard__EtStateList1IncScoreExit(int param_1)

{
  *(int *)(param_1 + 0x4b4) = *(int *)(param_1 + 0x4b4) + -1;
  if (0 < *(int *)(param_1 + 0x4b4)) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x40c),"IncScore");
  }
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersEasy.EtStateList1IncScoreExit at 0x005233dc.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersEasy__EtStateList1IncScoreExit(int param_1)

{
  *(int *)(param_1 + 0x520) = *(int *)(param_1 + 0x520) + -1;
  if (0 < *(int *)(param_1 + 0x520)) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"IncScore");
  }
  return;
}


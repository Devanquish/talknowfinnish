/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_FoodEasy.EtStateList1IncScoreExit at 0x00502484.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_FoodEasy__EtStateList1IncScoreExit(int param_1)

{
  *(int *)(param_1 + 0x514) = *(int *)(param_1 + 0x514) + -1;
  if (0 < *(int *)(param_1 + 0x514)) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"IncScore");
  }
  return;
}


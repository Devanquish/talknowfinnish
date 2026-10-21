/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CountriesEasy.EtStateList1IncScoreExit at 0x00516780.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CountriesEasy__EtStateList1IncScoreExit(int param_1)

{
  *(int *)(param_1 + 0x440) = *(int *)(param_1 + 0x440) + -1;
  if (0 < *(int *)(param_1 + 0x440)) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"IncScore");
  }
  return;
}


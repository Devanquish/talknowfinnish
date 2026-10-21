/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CountriesHard.EtStateList1IncScoreExit at 0x0051fbc0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CountriesHard__EtStateList1IncScoreExit(int param_1)

{
  *(int *)(param_1 + 0x464) = *(int *)(param_1 + 0x464) + -1;
  if (0 < *(int *)(param_1 + 0x464)) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"IncScore");
  }
  return;
}


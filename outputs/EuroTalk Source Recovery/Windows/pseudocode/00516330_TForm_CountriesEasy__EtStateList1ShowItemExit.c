/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CountriesEasy.EtStateList1ShowItemExit at 0x00516330.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CountriesEasy__EtStateList1ShowItemExit(int param_1)

{
  *(int *)(param_1 + 0x430) = *(int *)(param_1 + 0x430) + 1;
  if (*(int *)(param_1 + 0x430) < 4) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"ShowItem");
  }
  return;
}


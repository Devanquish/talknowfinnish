/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_TimeEasy.EtStateList1NextExit at 0x0051d748.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_TimeEasy__EtStateList1NextExit(int param_1)

{
  FUN_004fae84(param_1,*(int *)(param_1 + 0x388) + 1);
  if (*(int *)(param_1 + 0x388) < 0xb) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"StartQuestion");
    return;
  }
  *(undefined4 *)(param_1 + 1000) = 3;
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ColoursEasy.EtStateList1ShowItemExit at 0x0051a7b4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ColoursEasy__EtStateList1ShowItemExit(int param_1)

{
  *(int *)(param_1 + 0x40c) = *(int *)(param_1 + 0x40c) + 1;
  if (*(int *)(param_1 + 0x40c) < 4) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"ShowItem");
  }
  return;
}


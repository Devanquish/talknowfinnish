/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersEasy.EtStateList1ShowItemExit at 0x00522d7c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersEasy__EtStateList1ShowItemExit(int param_1)

{
  *(int *)(param_1 + 0x510) = *(int *)(param_1 + 0x510) + 1;
  if (*(int *)(param_1 + 0x510) < 4) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"ShowItem");
  }
  return;
}


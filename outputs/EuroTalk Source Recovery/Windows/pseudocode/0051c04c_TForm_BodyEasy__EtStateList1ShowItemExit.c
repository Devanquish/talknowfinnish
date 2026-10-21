/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_BodyEasy.EtStateList1ShowItemExit at 0x0051c04c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_BodyEasy__EtStateList1ShowItemExit(int param_1)

{
  *(int *)(param_1 + 0x488) = *(int *)(param_1 + 0x488) + 1;
  if (*(int *)(param_1 + 0x488) < 4) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"ShowItem");
  }
  return;
}


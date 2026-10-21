/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_FoodEasy.EtStateList1SmashExit at 0x00502990.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_FoodEasy__EtStateList1SmashExit(int param_1)

{
  *(int *)(param_1 + 0x504) = *(int *)(param_1 + 0x504) + 1;
  if (*(int *)(param_1 + 0x504) < 0xb) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"ShowItem2");
  }
  return;
}


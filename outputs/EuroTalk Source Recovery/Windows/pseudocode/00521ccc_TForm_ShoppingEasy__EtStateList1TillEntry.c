/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ShoppingEasy.EtStateList1TillEntry at 0x00521ccc.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ShoppingEasy__EtStateList1TillEntry(int param_1)

{
  undefined4 local_c;
  undefined1 local_8;
  
  local_c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_8 = 0xb;
  FUN_004e8498(param_1,"%s\\Shopping\\Easy\\CashTill.wav",&local_c,0);
  FUN_004618a4(*(undefined4 *)(param_1 + 1000));
  FUN_004e86ac(param_1);
  return;
}


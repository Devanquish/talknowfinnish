/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersHard.EtStateList1RightExit at 0x00518a1c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersHard__EtStateList1RightExit(int param_1)

{
  int iVar1;
  
  iVar1 = *(int *)(param_1 + 0x388);
  FUN_004a6a8c(*(undefined4 *)(param_1 + 0x35c),500,*(undefined4 *)(param_1 + 0x428 + iVar1 * 4),
               *(undefined4 *)(param_1 + 0x450 + iVar1 * 8),
               *(undefined4 *)(param_1 + 0x44c + iVar1 * 8));
  *(undefined4 *)(param_1 + 0x500) = 5;
  FUN_004fb31c(param_1,5);
  return;
}


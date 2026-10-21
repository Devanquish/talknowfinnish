/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TLoginDialog.FormShow at 0x0052dfa8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TLoginDialog__FormShow(int param_1)

{
  int iVar1;
  
  iVar1 = FUN_00460d68(*(undefined4 *)(param_1 + 0x2f8));
  if (iVar1 <= *(int *)(*(int *)(param_1 + 0x300) + 0x48) +
               *(int *)(*(int *)(param_1 + 0x300) + 0x40)) {
    iVar1 = FUN_00460d68(*(undefined4 *)(param_1 + 0x2f8));
    FUN_00460b20(*(undefined4 *)(param_1 + 0x300),
                 (iVar1 - *(int *)(*(int *)(param_1 + 0x300) + 0x40)) + -5);
  }
  return;
}


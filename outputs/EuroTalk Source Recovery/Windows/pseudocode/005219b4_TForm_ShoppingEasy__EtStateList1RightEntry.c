/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ShoppingEasy.EtStateList1RightEntry at 0x005219b4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ShoppingEasy__EtStateList1RightEntry(int param_1)

{
  if (*(char *)(param_1 + 0x489) == '\0') {
    FUN_005493c8(*(undefined4 *)PTR_DAT_00552a08,7,*(undefined4 *)(param_1 + 0x478));
    *(undefined1 *)(param_1 + 0x489) = 1;
  }
  (**(code **)(**(int **)(param_1 + 0x30c) + 100))(*(int **)(param_1 + 0x30c),0);
  *(undefined4 *)(param_1 + 0x484) = 0;
  FUN_004de83c(*(undefined4 *)(param_1 + 0x37c),
               *(undefined4 *)(param_1 + 0x3f0 + *(int *)(param_1 + 0x47c) * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x37c));
  FUN_00403b3c(param_1,2);
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_WordsEasy.EtStateList1RightEntry at 0x00500b1c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_WordsEasy__EtStateList1RightEntry(int param_1)

{
  if (*(char *)(param_1 + 0x44e) == '\0') {
    FUN_005493c8(*(undefined4 *)PTR_DAT_00552a08,*(undefined1 *)(param_1 + 0x44f),
                 *(undefined4 *)(param_1 + 0x428));
    *(undefined1 *)(param_1 + 0x44e) = 1;
  }
  (**(code **)(**(int **)(param_1 + 0x30c) + 100))(*(int **)(param_1 + 0x30c),0);
  *(undefined4 *)(param_1 + 0x434) = 0;
  FUN_004de83c(*(undefined4 *)(param_1 + 0x37c),
               *(undefined4 *)(param_1 + 0x3d0 + *(int *)(param_1 + 0x42c) * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x37c));
  FUN_00403b3c(param_1,0);
  return;
}


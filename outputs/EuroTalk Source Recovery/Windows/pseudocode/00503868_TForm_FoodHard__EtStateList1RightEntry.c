/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_FoodHard.EtStateList1RightEntry at 0x00503868.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_FoodHard__EtStateList1RightEntry(int param_1)

{
  if (*(char *)(param_1 + 0x456) == '\0') {
    FUN_005493c8(*(undefined4 *)PTR_DAT_00552a08,*(undefined1 *)(param_1 + 0x457),
                 *(undefined4 *)(param_1 + 0x438));
    *(undefined1 *)(param_1 + 0x456) = 1;
  }
  (**(code **)(**(int **)(param_1 + 0x30c) + 100))(*(int **)(param_1 + 0x30c),0);
  *(undefined4 *)(param_1 + 0x444) = 0;
  FUN_00403b3c(param_1,1);
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_FoodHard.EtStateList1WrongEntry at 0x005037f8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_FoodHard__EtStateList1WrongEntry(int param_1)

{
  if (*(char *)(param_1 + 0x456) == '\0') {
    FUN_00549384(*(undefined4 *)PTR_DAT_00552a08,*(undefined1 *)(param_1 + 0x457),
                 *(undefined4 *)(param_1 + 0x438));
    *(undefined1 *)(param_1 + 0x456) = 1;
  }
  FUN_00403b3c(param_1,*(undefined4 *)(param_1 + 0x44c),
               *(undefined4 *)(param_1 + 0x3e4 + *(int *)(param_1 + 0x43c) * 4),1);
  return;
}


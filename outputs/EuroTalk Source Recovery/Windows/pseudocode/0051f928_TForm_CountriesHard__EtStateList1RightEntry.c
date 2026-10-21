/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CountriesHard.EtStateList1RightEntry at 0x0051f928.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CountriesHard__EtStateList1RightEntry(int param_1)

{
  if (*(char *)(param_1 + 0x46d) == '\0') {
    FUN_005493c8(*(undefined4 *)PTR_DAT_00552a08,8,*(undefined4 *)(param_1 + 0x45c));
    *(undefined1 *)(param_1 + 0x46d) = 1;
  }
  (**(code **)(**(int **)(param_1 + 0x30c) + 100))(*(int **)(param_1 + 0x30c),0);
  *(undefined4 *)(param_1 + 0x468) = 0;
  FUN_004de83c(*(undefined4 *)(param_1 + 0x37c),
               *(undefined4 *)(param_1 + 0x3f4 + *(int *)(param_1 + 0x460) * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x37c));
  FUN_00403b3c(param_1,2);
  return;
}


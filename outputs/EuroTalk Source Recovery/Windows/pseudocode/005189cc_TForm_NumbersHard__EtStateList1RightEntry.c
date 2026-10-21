/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersHard.EtStateList1RightEntry at 0x005189cc.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersHard__EtStateList1RightEntry(int param_1)

{
  if (*(char *)(param_1 + 0x509) == '\0') {
    FUN_005493c8(*(undefined4 *)PTR_DAT_00552a08,5,*(undefined4 *)(param_1 + 0x4f8));
    *(undefined1 *)(param_1 + 0x509) = 1;
  }
  (**(code **)(**(int **)(param_1 + 0x30c) + 100))(*(int **)(param_1 + 0x30c),0);
  *(undefined4 *)(param_1 + 0x504) = 0;
  FUN_00403b3c(param_1,2);
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersHard.EtStateList1SayWordEntry at 0x00518760.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersHard__EtStateList1SayWordEntry(int param_1)

{
  if (*(char *)(param_1 + 0x50a) != '\0') {
    FUN_004f996c(*(undefined4 *)(param_1 + 0x3a4),DAT_005187b0);
    return;
  }
  *(undefined4 *)(param_1 + 0x504) = *(undefined4 *)(param_1 + 0x4f8);
  (**(code **)(**(int **)(param_1 + 0x30c) + 100))(*(int **)(param_1 + 0x30c),1);
  FUN_004e7b08(param_1,&DAT_005187bc,*(undefined4 *)(param_1 + 0x504),3);
  return;
}


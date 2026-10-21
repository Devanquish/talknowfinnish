/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_FoodHard.EtStateList1SayWordEntry at 0x005036ec.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_FoodHard__EtStateList1SayWordEntry(int param_1)

{
  if (*(char *)(param_1 + 0x458) != '\0') {
    FUN_004f996c(*(undefined4 *)(param_1 + 0x3a4),DAT_0050373c);
    return;
  }
  *(undefined4 *)(param_1 + 0x444) = *(undefined4 *)(param_1 + 0x438);
  (**(code **)(**(int **)(param_1 + 0x30c) + 100))(*(int **)(param_1 + 0x30c),1);
  FUN_004e7b08(param_1,*(undefined4 *)(param_1 + 0x44c),*(undefined4 *)(param_1 + 0x444),1);
  return;
}


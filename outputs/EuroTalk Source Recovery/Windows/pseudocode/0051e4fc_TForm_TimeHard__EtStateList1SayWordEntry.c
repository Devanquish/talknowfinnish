/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_TimeHard.EtStateList1SayWordEntry at 0x0051e4fc.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_TimeHard__EtStateList1SayWordEntry(int param_1)

{
  if (*(char *)(param_1 + 0x44e) != '\0') {
    FUN_004f996c(*(undefined4 *)(param_1 + 0x3a4),DAT_0051e548);
    return;
  }
  *(undefined4 *)(param_1 + 0x440) = *(undefined4 *)(param_1 + 0x434);
  FUN_004e7b08(param_1,&DAT_0051e554,*(undefined4 *)(param_1 + 0x434),3);
  (**(code **)(**(int **)(param_1 + 0x30c) + 100))(*(int **)(param_1 + 0x30c),1);
  return;
}


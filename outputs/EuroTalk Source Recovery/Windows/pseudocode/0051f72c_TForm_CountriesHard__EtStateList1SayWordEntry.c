/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CountriesHard.EtStateList1SayWordEntry at 0x0051f72c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CountriesHard__EtStateList1SayWordEntry(int param_1)

{
  if (*(char *)(param_1 + 0x46e) != '\0') {
    FUN_004f996c(*(undefined4 *)(param_1 + 0x3a4),DAT_0051f778);
    return;
  }
  *(undefined4 *)(param_1 + 0x468) = *(undefined4 *)(param_1 + 0x45c);
  FUN_004e7b08(param_1,&DAT_0051f784,*(undefined4 *)(param_1 + 0x45c),3);
  (**(code **)(**(int **)(param_1 + 0x30c) + 100))(*(int **)(param_1 + 0x30c),1);
  return;
}


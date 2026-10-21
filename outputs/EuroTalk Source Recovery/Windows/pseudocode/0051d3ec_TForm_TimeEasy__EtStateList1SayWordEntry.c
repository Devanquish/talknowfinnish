/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_TimeEasy.EtStateList1SayWordEntry at 0x0051d3ec.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_TimeEasy__EtStateList1SayWordEntry(int param_1)

{
  if (*(char *)(param_1 + 0x406) != '\0') {
    FUN_004f996c(*(undefined4 *)(param_1 + 0x3a4),DAT_0051d438);
    return;
  }
  *(undefined4 *)(param_1 + 0x3fc) = *(undefined4 *)(param_1 + 0x3f0);
  FUN_004e7b08(param_1,&DAT_0051d444,*(undefined4 *)(param_1 + 0x3f0),1);
  (**(code **)(**(int **)(param_1 + 0x30c) + 100))(*(int **)(param_1 + 0x30c),1);
  return;
}


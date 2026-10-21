/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ChooseName.DIBI_ListClick at 0x0050c718.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ChooseName__DIBI_ListClick(int param_1)

{
  int iVar1;
  
  iVar1 = *(int *)(param_1 + 0x34c) / 0x12;
  if (((iVar1 < 0xd) &&
      (iVar1 = iVar1 + *(int *)(param_1 + 0x340), iVar1 <= *(int *)(param_1 + 0x350))) &&
     (iVar1 != *(int *)(param_1 + 0x348))) {
    *(int *)(param_1 + 0x348) = iVar1;
    FUN_0050c710(param_1,*(int *)(param_1 + 0x34c) % 0x12);
    FUN_00461394(*(undefined4 *)(param_1 + 0x328),0);
    (**(code **)(**(int **)(param_1 + 0x324) + 100))(*(int **)(param_1 + 0x324),1);
  }
  return;
}


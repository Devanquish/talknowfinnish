/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_WordsPractice.DIBI_ListClick at 0x004fe10c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_WordsPractice__DIBI_ListClick(int param_1)

{
  int iVar1;
  
  iVar1 = *(int *)(param_1 + 0x3b8);
  if (iVar1 < 0) {
    iVar1 = iVar1 + 0x1f;
  }
  if (iVar1 >> 5 < 8) {
    FUN_004e8dbc(param_1,0);
    iVar1 = *(int *)(param_1 + 0x3b8);
    if (iVar1 < 0) {
      iVar1 = iVar1 + 0x1f;
    }
    iVar1 = (iVar1 >> 5) + *(int *)(param_1 + 0x3ac);
    if (iVar1 != *(int *)(param_1 + 0x3b4)) {
      *(int *)(param_1 + 0x3b4) = iVar1;
      FUN_004fe19c(param_1);
      (**(code **)(**(int **)(param_1 + 0x308) + 100))(*(int **)(param_1 + 0x308),1);
      (**(code **)(**(int **)(param_1 + 0x30c) + 100))(*(int **)(param_1 + 0x30c),0);
    }
    iVar1 = *(int *)(param_1 + 0x3b4);
    if ((*(char *)(param_1 + 0x3ce) != '\0') && (0xf < iVar1)) {
      iVar1 = iVar1 + 2;
    }
    FUN_004e7b08(param_1,*(undefined4 *)(param_1 + 0x3c0),iVar1,3);
  }
  return;
}


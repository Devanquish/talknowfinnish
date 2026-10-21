/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CountriesPractice.DIBI_FlagsClick at 0x00515294.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CountriesPractice__DIBI_FlagsClick(int param_1)

{
  int iVar1;
  
  if (*(int *)(param_1 + 0x3ac) / 0x87 < 5) {
    FUN_004e8dbc(param_1,0);
    iVar1 = *(int *)(param_1 + 0x3ac) / 0x87 + *(int *)(param_1 + 0x3b0);
    if (iVar1 != *(int *)(param_1 + 0x3c0)) {
      *(int *)(param_1 + 0x3c0) = iVar1;
      FUN_005149d0(param_1,CONCAT31((int3)((uint)(*(int *)(param_1 + 0x3ac) % 0x87) >> 8),1));
      (**(code **)(**(int **)(param_1 + 0x308) + 100))(*(int **)(param_1 + 0x308),1);
      (**(code **)(**(int **)(param_1 + 0x30c) + 100))(*(int **)(param_1 + 0x30c),0);
    }
    FUN_004e7b08(param_1,&DAT_00515318,*(undefined4 *)(param_1 + 0x3c0),3);
  }
  return;
}


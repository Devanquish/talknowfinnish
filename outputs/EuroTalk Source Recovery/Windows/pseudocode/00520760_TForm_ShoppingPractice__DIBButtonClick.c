/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ShoppingPractice.DIBButtonClick at 0x00520760.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ShoppingPractice__DIBButtonClick(int param_1,undefined4 param_2)

{
  int iVar1;
  
  FUN_004e8dbc(param_1,0);
  iVar1 = FUN_00403af0(param_2,PTR_LAB_0041cbac);
  iVar1 = *(int *)(iVar1 + 0xc) + *(int *)(param_1 + 0x438) + -1;
  *(int *)(param_1 + 0x43c) = iVar1;
  if (*(int *)(&DAT_005500f4 + iVar1 * 4) != *(int *)(param_1 + 0x440)) {
    *(int *)(param_1 + 0x440) = *(int *)(&DAT_005500f4 + iVar1 * 4);
    FUN_00520414(param_1);
    (**(code **)(**(int **)(param_1 + 0x308) + 100))(*(int **)(param_1 + 0x308),1);
    (**(code **)(**(int **)(param_1 + 0x30c) + 100))(*(int **)(param_1 + 0x30c),0);
  }
  FUN_004e7b08(param_1,&DAT_005207e4,*(undefined4 *)(param_1 + 0x440),3);
  return;
}


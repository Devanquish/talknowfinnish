/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersPractice.DIBButtonClick at 0x005178d0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersPractice__DIBButtonClick(int param_1,undefined4 param_2)

{
  int iVar1;
  
  FUN_004e8dbc(param_1,0);
  iVar1 = FUN_00403af0(param_2,PTR_LAB_0041cbac);
  iVar1 = *(int *)(iVar1 + 0xc) + -1;
  if (iVar1 != *(int *)(param_1 + 0x440)) {
    *(int *)(param_1 + 0x440) = iVar1;
    FUN_005175c4(param_1);
    (**(code **)(**(int **)(param_1 + 0x308) + 100))(*(int **)(param_1 + 0x308),1);
    (**(code **)(**(int **)(param_1 + 0x30c) + 100))(*(int **)(param_1 + 0x30c),0);
  }
  FUN_004e7b08(param_1,&DAT_00517940,*(undefined4 *)(param_1 + 0x440),3);
  return;
}


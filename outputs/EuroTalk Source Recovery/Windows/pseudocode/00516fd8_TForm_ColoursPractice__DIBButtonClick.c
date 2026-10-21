/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ColoursPractice.DIBButtonClick at 0x00516fd8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ColoursPractice__DIBButtonClick(int param_1,undefined4 param_2)

{
  int iVar1;
  
  FUN_004e8dbc(param_1,0);
  iVar1 = FUN_00403af0(param_2,PTR_LAB_0041cbac);
  if (*(int *)(iVar1 + 0xc) != *(int *)(param_1 + 0x3f8)) {
    *(int *)(param_1 + 0x3f8) = *(int *)(iVar1 + 0xc);
    FUN_00516cd4(param_1);
    (**(code **)(**(int **)(param_1 + 0x308) + 100))(*(int **)(param_1 + 0x308),1);
    (**(code **)(**(int **)(param_1 + 0x30c) + 100))(*(int **)(param_1 + 0x30c),0);
  }
  FUN_004e7b08(param_1,&DAT_00517048,*(undefined4 *)(param_1 + 0x3f8),3);
  return;
}


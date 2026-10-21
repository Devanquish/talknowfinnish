/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_BodyPractice.DIBButtonStripClick at 0x0051431c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_BodyPractice__DIBButtonStripClick(int param_1,undefined4 param_2)

{
  int iVar1;
  
  FUN_004e8dbc(param_1,0);
  iVar1 = FUN_00403af0(param_2,PTR_PTR_0045ca0c);
  if (*(int *)(iVar1 + 0xc) != *(int *)(param_1 + 0x4b4)) {
    *(int *)(param_1 + 0x4b4) = *(int *)(iVar1 + 0xc);
    FUN_005143e4(param_1);
    (**(code **)(**(int **)(param_1 + 0x308) + 100))(*(int **)(param_1 + 0x308),1);
    (**(code **)(**(int **)(param_1 + 0x30c) + 100))(*(int **)(param_1 + 0x30c),0);
  }
  FUN_004e7b08(param_1,&DAT_0051438c,*(undefined4 *)(param_1 + 0x4b4),3);
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_TimePractice.DIBBS_MinClick at 0x00519784.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_TimePractice__DIBBS_MinClick(int param_1,undefined4 param_2)

{
  int iVar1;
  uint uVar2;
  undefined4 *puVar3;
  uint uVar4;
  
  FUN_004e8dbc(param_1,0);
  if (*(char *)(param_1 + 0x485) != '\0') {
    FUN_00519a08(param_1,0);
    FUN_0043c6f4(*(undefined4 *)(param_1 + 0x410),0);
  }
  iVar1 = FUN_00403af0(param_2,PTR_LAB_0041cbac);
  iVar1 = *(int *)(iVar1 + 0xc);
  *(int *)(param_1 + 0x480) = iVar1;
  iVar1 = *(int *)(param_1 + 0x47c) * 0x3c + iVar1;
  FUN_004618a4(*(undefined4 *)(param_1 + 0x408));
  if (iVar1 != *(int *)(param_1 + 0x478)) {
    FUN_004a6a18(*(undefined4 *)(param_1 + 0x35c),0);
    uVar2 = iVar1 - *(int *)(param_1 + 0x478);
    uVar4 = (int)uVar2 >> 0x1f;
    FUN_004a6c88(*(undefined4 *)(param_1 + 0x35c),((uVar2 ^ uVar4) - uVar4) * 10,
                 *(undefined4 *)(param_1 + 0x404),DAT_0051989c,&LAB_005198ac,param_1,iVar1,
                 *(int *)(param_1 + 0x478));
  }
  iVar1 = 3;
  puVar3 = &DAT_0054fe64;
  do {
    if (puVar3[*(int *)(param_1 + 0x47c) * 6 + -8] == *(int *)(param_1 + 0x480)) {
      if (puVar3[*(int *)(param_1 + 0x47c) * 6 + -7] != *(int *)(param_1 + 0x474)) {
        *(undefined4 *)(param_1 + 0x474) = puVar3[*(int *)(param_1 + 0x47c) * 6 + -7];
        FUN_00519274(param_1);
        (**(code **)(**(int **)(param_1 + 0x308) + 100))(*(int **)(param_1 + 0x308),1);
        (**(code **)(**(int **)(param_1 + 0x30c) + 100))(*(int **)(param_1 + 0x30c),0);
      }
      FUN_004e7b08(param_1,&DAT_005198a8,*(undefined4 *)(param_1 + 0x474),3);
      return;
    }
    puVar3 = puVar3 + 2;
    iVar1 = iVar1 + -1;
  } while (iVar1 != 0);
  return;
}


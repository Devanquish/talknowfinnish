/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Records.DIBBS_DeleteClick at 0x00527de0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Records__DIBBS_DeleteClick(int param_1)

{
  undefined4 uVar1;
  int iVar2;
  
  if (*(int *)PTR_DAT_00552a30 == 0) {
    uVar1 = FUN_00479ecc(PTR_LAB_00525b2c,1,*(undefined4 *)PTR_DAT_00552da0);
    *(undefined4 *)PTR_DAT_00552a30 = uVar1;
  }
  iVar2 = (**(code **)(**(int **)PTR_DAT_00552a30 + 0xec))();
  if (iVar2 == 1) {
    FUN_00542f44(*(undefined4 *)PTR_DAT_00552a08,0,0);
    FUN_0054730c(*(undefined4 *)PTR_DAT_00552a08);
    iVar2 = (**(code **)(**(int **)(*(int *)PTR_DAT_00552a08 + 0x4c8) + 0x14))();
    *(int *)(param_1 + 0x378) = iVar2;
    if (iVar2 < *(int *)(param_1 + 0x370)) {
      *(undefined4 *)(param_1 + 0x370) = 0;
      FUN_004618a4(*(undefined4 *)(param_1 + 0x334));
    }
    if ((1 < *(int *)(param_1 + 0x368)) &&
       (*(int *)(param_1 + 0x378) + -0xb < *(int *)(param_1 + 0x368))) {
      *(int *)(param_1 + 0x368) = *(int *)(param_1 + 0x368) + -1;
      FUN_004a55ec(*(undefined4 *)(param_1 + 0x310),(*(int *)(param_1 + 0x368) + -1) * 0x12);
    }
    FUN_005271f0(param_1);
    (**(code **)(**(int **)(param_1 + 0x308) + 100))
              (*(int **)(param_1 + 0x308),1 < *(int *)(param_1 + 0x368));
    (**(code **)(**(int **)(param_1 + 0x30c) + 100))
              (*(int **)(param_1 + 0x30c),
               *(int *)(param_1 + 0x368) < *(int *)(param_1 + 0x378) + -0xb);
    FUN_00527978(param_1);
  }
  return;
}


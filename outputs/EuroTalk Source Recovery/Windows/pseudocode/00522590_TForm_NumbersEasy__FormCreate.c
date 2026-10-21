/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersEasy.FormCreate at 0x00522590.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersEasy__FormCreate(int param_1)

{
  undefined1 *puVar1;
  undefined4 uVar2;
  int iVar3;
  int *piVar4;
  int iVar5;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_2c;
  undefined1 *puStack_28;
  undefined1 *puStack_24;
  undefined4 local_14;
  int local_10;
  undefined1 local_c;
  undefined4 local_8;
  
  puStack_24 = &stack0xfffffffc;
  local_14 = 0;
  local_8 = 0;
  puStack_28 = &LAB_005227c3;
  uStack_2c = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_2c;
  TForm_Game__FormCreate(param_1);
  uVar2 = FUN_004d3edc(PTR_PTR_004d3d14,1,0);
  *(undefined4 *)(param_1 + 0x3dc) = uVar2;
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x3a0),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  iVar5 = *(int *)(param_1 + 0x35c);
  *(int *)(iVar5 + 0x14) = param_1;
  *(undefined1 **)(iVar5 + 0x10) = &LAB_0052256c;
  iVar5 = 1;
  do {
    local_c = 0;
    local_10 = iVar5;
    FUN_0040aeac("DIBI_Item%d",&local_10,0,&local_8);
    uVar2 = FUN_00427938(param_1,local_8);
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_004a4910);
    *(int *)(param_1 + 0x3dc + iVar5 * 4) = iVar3;
    if (iVar3 == 0) {
      local_c = 0;
      local_10 = iVar5;
      FUN_0040e038(PTR_DAT_00408534,1,"Can\'t find DIBI_Item%d",0,&local_10);
      FUN_00404114();
    }
    *(undefined4 *)(param_1 + 0x3f8 + iVar5 * 8) =
         *(undefined4 *)(*(int *)(param_1 + 0x3dc + iVar5 * 4) + 0x40);
    *(undefined4 *)(param_1 + 0x3fc + iVar5 * 8) =
         *(undefined4 *)(*(int *)(param_1 + 0x3dc + iVar5 * 4) + 0x44);
    iVar5 = iVar5 + 1;
  } while (iVar5 != 5);
  *(undefined4 *)(param_1 + 0x420) = *(undefined4 *)(*(int *)(param_1 + 0x3e0) + 0x48);
  *(undefined4 *)(param_1 + 0x424) = *(undefined4 *)(*(int *)(param_1 + 0x3e0) + 0x4c);
  iVar5 = 1;
  do {
    local_c = 0;
    local_10 = iVar5;
    FUN_0040aeac("DIBI_Heap%d",&local_10,0,&local_14);
    uVar2 = FUN_00427938(param_1,local_14);
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_004a4910);
    *(int *)(param_1 + 0x4ec + iVar5 * 4) = iVar3;
    if (iVar3 == 0) {
      local_c = 0;
      local_10 = iVar5;
      FUN_0040e038(PTR_DAT_00408534,1,"Can\'t find DIBI_Heap%d",0,&local_10);
      FUN_00404114();
    }
    iVar5 = iVar5 + 1;
  } while (iVar5 != 6);
  iVar5 = 1;
  do {
    piVar4 = (int *)FUN_004a51a8(PTR_PTR_004a4910,1,param_1);
    *(int **)(param_1 + 0x424 + iVar5 * 4) = piVar4;
    (**(code **)(*piVar4 + 0x68))(piVar4,*(undefined4 *)(param_1 + 0x2f8));
    FUN_0049f688(*(undefined4 *)(param_1 + 0x424 + iVar5 * 4),*(undefined4 *)(param_1 + 0x3a0));
    FUN_004a5534(*(undefined4 *)(param_1 + 0x424 + iVar5 * 4),1);
    FUN_00461284(*(undefined4 *)(param_1 + 0x424 + iVar5 * 4),0);
    FUN_0049d264(*(undefined4 *)(*(int *)(param_1 + 0x424 + iVar5 * 4) + 0x224),
                 *(undefined4 *)(param_1 + 0x3a0));
    FUN_0049d250(*(undefined4 *)(*(int *)(param_1 + 0x424 + iVar5 * 4) + 0x224),(iVar5 + -1) % 5 + 7
                );
    puVar1 = puStack_24;
    iVar5 = iVar5 + 1;
  } while (iVar5 != 0x33);
  *in_FS_OFFSET = uStack_2c;
  puStack_24 = &LAB_005227ca;
  puStack_28 = (undefined1 *)0x5227ba;
  FUN_0040473c(&local_14,uStack_2c,puVar1);
  puStack_28 = (undefined1 *)0x5227c2;
  FUN_0040473c(&local_8);
  return;
}


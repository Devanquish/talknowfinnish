/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_FoodEasy.FormCreate at 0x00501744.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_FoodEasy__FormCreate(int param_1)

{
  undefined1 *puVar1;
  undefined4 uVar2;
  int iVar3;
  int iVar4;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_34;
  undefined1 *puStack_30;
  undefined1 *puStack_2c;
  undefined4 local_1c;
  undefined4 local_18;
  undefined4 local_14;
  int local_10;
  uint local_c;
  undefined4 local_8;
  
  puStack_2c = &stack0xfffffffc;
  local_8 = 0;
  local_c = 0;
  local_10 = 0;
  local_14 = 0;
  local_18 = 0;
  local_1c = 0;
  puStack_30 = &LAB_005019a2;
  uStack_34 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_34;
  TForm_Game__FormCreate(param_1);
  uVar2 = FUN_004d3edc(PTR_PTR_004d3d14,1,0);
  *(undefined4 *)(param_1 + 0x424) = uVar2;
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x3a0),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  iVar4 = *(int *)(param_1 + 0x35c);
  *(int *)(iVar4 + 0x14) = param_1;
  *(undefined1 **)(iVar4 + 0x10) = &LAB_00501720;
  iVar4 = 1;
  do {
    local_c = local_c & 0xffffff00;
    local_10 = iVar4;
    FUN_0040aeac("DIBI_Item%d",&local_10,0,&local_8);
    uVar2 = FUN_00427938(param_1,local_8);
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_004a4910);
    *(int *)(param_1 + 0x424 + iVar4 * 4) = iVar3;
    if (iVar3 == 0) {
      local_c = local_c & 0xffffff00;
      local_10 = iVar4;
      FUN_0040e038(PTR_DAT_00408534,1,"Can\'t find DIBI_Item%d",0,&local_10);
      FUN_00404114();
    }
    *(undefined4 *)(param_1 + 0x450 + iVar4 * 8) =
         *(undefined4 *)(*(int *)(param_1 + 0x424 + iVar4 * 4) + 0x40);
    *(undefined4 *)(param_1 + 0x454 + iVar4 * 8) =
         *(undefined4 *)(*(int *)(param_1 + 0x424 + iVar4 * 4) + 0x44);
    local_c = local_c & 0xffffff00;
    local_10 = iVar4;
    FUN_0040aeac("DIBBS_Button%d",&local_10,0,&local_14);
    uVar2 = FUN_00427938(param_1,local_14);
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_004e223c);
    *(int *)(param_1 + 0x434 + iVar4 * 4) = iVar3;
    if (iVar3 == 0) {
      local_c = local_c & 0xffffff00;
      local_10 = iVar4;
      FUN_0040e038(PTR_DAT_00408534,1,"Can\'t find DIBBS_Button%d",0,&local_10);
      FUN_00404114();
    }
    iVar4 = iVar4 + 1;
  } while (iVar4 != 5);
  *(undefined4 *)(param_1 + 0x478) = *(undefined4 *)(*(int *)(param_1 + 0x428) + 0x48);
  *(undefined4 *)(param_1 + 0x47c) = *(undefined4 *)(*(int *)(param_1 + 0x428) + 0x4c);
  iVar4 = 1;
  do {
    local_c = local_c & 0xffffff00;
    local_10 = iVar4;
    FUN_0040aeac("DIBI_Shelf%d",&local_10,0,&local_18);
    uVar2 = FUN_00427938(param_1,local_18);
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_004a4910);
    *(int *)(param_1 + 0x47c + iVar4 * 4) = iVar3;
    if (iVar3 == 0) {
      local_c = local_c & 0xffffff00;
      local_10 = iVar4;
      FUN_0040e038(PTR_DAT_00408534,1,"Can\'t find DIBI_Shelf%d",0,&local_10);
      FUN_00404114();
    }
    local_c = local_c & 0xffffff00;
    local_10 = iVar4;
    FUN_0040aeac("DIBI_Drop%d",&local_10,0,&local_1c);
    uVar2 = FUN_00427938(param_1,local_1c);
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_004a4910);
    *(int *)(param_1 + 0x4a4 + iVar4 * 4) = iVar3;
    if (iVar3 == 0) {
      local_c = local_c & 0xffffff00;
      local_10 = iVar4;
      FUN_0040e038(PTR_DAT_00408534,1,"Can\'t find DIBI_Drop%d",0,&local_10);
      FUN_00404114();
    }
    puVar1 = puStack_2c;
    iVar4 = iVar4 + 1;
  } while (iVar4 != 0xb);
  *in_FS_OFFSET = uStack_34;
  puStack_2c = &LAB_005019a9;
  puStack_30 = (undefined1 *)0x501999;
  FUN_00404760(&local_1c,3,puVar1);
  puStack_30 = (undefined1 *)0x5019a1;
  FUN_0040473c(&local_8);
  return;
}


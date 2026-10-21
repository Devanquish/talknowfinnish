/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizMenu.FormCreate at 0x0050f218.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizMenu__FormCreate(int param_1)

{
  undefined1 *puVar1;
  undefined4 uVar2;
  int iVar3;
  int *piVar4;
  int iVar5;
  undefined4 unaff_EBX;
  undefined4 unaff_ESI;
  undefined4 unaff_EDI;
  undefined4 *in_FS_OFFSET;
  undefined4 local_3c;
  undefined4 local_38;
  undefined4 local_34;
  undefined4 local_30;
  undefined4 local_2c;
  undefined4 *local_28;
  undefined1 *local_24;
  undefined1 *local_20;
  undefined1 *local_1c;
  undefined4 local_c;
  undefined4 local_8;
  
  local_1c = &stack0xfffffffc;
  iVar5 = 7;
  do {
    local_8 = 0;
    iVar5 = iVar5 + -1;
  } while (iVar5 != 0);
  local_20 = &LAB_0050f495;
  local_24 = (undefined1 *)*in_FS_OFFSET;
  *in_FS_OFFSET = &local_24;
  local_28 = (undefined4 *)0x50f252;
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x304),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  local_c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x33c);
  local_8 = CONCAT31(local_8._1_3_,0xb);
  local_28 = &local_c;
  local_2c = 0;
  local_30 = 0x50f281;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x304),"Labels","%s\\General\\MemLabel.png");
  local_30 = 0x50f291;
  FUN_004a6520(*(undefined4 *)(param_1 + 0x358),5);
  local_30 = 0x50f2a1;
  FUN_004a6520(*(undefined4 *)(param_1 + 0x35c),5);
  iVar5 = 1;
  do {
    local_30 = 0x50f2b0;
    FUN_00409cdc(iVar5,&stack0xffffffec);
    local_30 = 0x50f2c0;
    FUN_00404a58(&stack0xfffffff0,"Label_Easy",unaff_ESI);
    local_30 = 0x50f2ca;
    uVar2 = FUN_00427938(param_1,unaff_EBX);
    local_30 = 0x50f2d5;
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_00452c88);
    *(int *)(param_1 + 0x3cc + iVar5 * 4) = iVar3;
    if (iVar3 == 0) {
      local_30 = 0x50f2ec;
      FUN_00409cdc(iVar5,&local_1c);
      local_30 = 0x50f2fc;
      FUN_00404a58(&stack0xffffffe8,"Can\'t find Label_Easy",local_1c);
      local_30 = 0x50f30b;
      FUN_0040dffc(PTR_DAT_00408534,1,unaff_EDI);
      local_30 = 0x50f310;
      FUN_00404114();
    }
    local_30 = 0x50f31a;
    FUN_00409cdc(iVar5,&local_24);
    local_30 = 0x50f32a;
    FUN_00404a58(&local_20,"Label_Hard",local_24);
    local_30 = 0x50f334;
    uVar2 = FUN_00427938(param_1,local_20);
    local_30 = 0x50f33f;
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_00452c88);
    *(int *)(param_1 + 0x3f0 + iVar5 * 4) = iVar3;
    if (iVar3 == 0) {
      local_30 = 0x50f356;
      FUN_00409cdc(iVar5,&local_2c);
      local_30 = 0x50f366;
      FUN_00404a58(&local_28,"Can\'t find Label_Hard",local_2c);
      local_30 = 0x50f375;
      FUN_0040dffc(PTR_DAT_00408534,1,local_28);
      local_30 = 0x50f37a;
      FUN_00404114();
    }
    iVar5 = iVar5 + 1;
  } while (iVar5 != 10);
  if (*(char *)(*(int *)PTR_DAT_00552a08 + 0x35e) != '\0') {
    iVar5 = 3;
    do {
      local_30 = 0x50f3a3;
      FUN_00409cdc(iVar5,&local_34);
      local_30 = 0x50f3b3;
      FUN_00404a58(&local_30,"DIBBS_Easy",local_34);
      uVar2 = local_30;
      local_30 = 0x50f3bd;
      uVar2 = FUN_00427938(param_1,uVar2);
      local_30 = 0x50f3c8;
      piVar4 = (int *)FUN_00403af0(uVar2,PTR_PTR_004e223c);
      local_30 = 0x50f3cf;
      (**(code **)(*piVar4 + 100))(piVar4,0);
      local_30 = 0x50f3d9;
      FUN_00409cdc(iVar5,&local_3c);
      local_30 = 0x50f3e9;
      FUN_00404a58(&local_38,"DIBBS_Hard",local_3c);
      local_30 = 0x50f3f3;
      uVar2 = FUN_00427938(param_1,local_38);
      local_30 = 0x50f3fe;
      piVar4 = (int *)FUN_00403af0(uVar2,PTR_PTR_004e223c);
      local_30 = 0x50f405;
      (**(code **)(*piVar4 + 100))(piVar4,0);
      iVar5 = iVar5 + 1;
    } while (iVar5 != 10);
  }
  *(undefined4 *)(param_1 + 0x3c0) = *(undefined4 *)(param_1 + 0x358);
  *(undefined4 *)(param_1 + 0x3c4) = *(undefined4 *)(param_1 + 0x35c);
  *(undefined4 *)(param_1 + 0x3c8) = *(undefined4 *)(param_1 + 0x350);
  *(undefined4 *)(param_1 + 0x3cc) = *(undefined4 *)(param_1 + 0x354);
  local_30 = 0x14;
  local_34 = 0x50f44b;
  iVar5 = FUN_004a68e0(PTR_DAT_004a6888,1,param_1);
  *(int *)(param_1 + 0x418) = iVar5;
  *(int *)(iVar5 + 0x14) = param_1;
  *(undefined1 **)(iVar5 + 0x10) = &LAB_0050f8dc;
  *(undefined4 *)(param_1 + 0x3bc) = 0xffffffff;
  local_30 = 0x50f473;
  FUN_0050f644(param_1,1);
  local_30 = 0x50f47a;
  FUN_0050f0f8(param_1);
  puVar1 = local_24;
  *in_FS_OFFSET = local_2c;
  local_24 = &LAB_0050f49c;
  local_28 = (undefined4 *)0x50f494;
  FUN_00404760(&local_3c,0xc,puVar1);
  return;
}


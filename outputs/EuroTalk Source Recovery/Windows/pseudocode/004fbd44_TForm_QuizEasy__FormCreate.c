/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizEasy.FormCreate at 0x004fbd44.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizEasy__FormCreate(int param_1)

{
  undefined1 *puVar1;
  undefined4 uVar2;
  int iVar3;
  int iVar4;
  undefined4 unaff_EBX;
  undefined4 unaff_ESI;
  undefined4 unaff_EDI;
  undefined4 *in_FS_OFFSET;
  undefined4 local_34;
  undefined4 local_30;
  undefined4 local_2c;
  undefined4 local_28;
  undefined4 local_24;
  undefined1 *local_20;
  undefined1 *local_1c;
  undefined4 local_c;
  undefined4 local_8;
  
  local_1c = &stack0xfffffffc;
  iVar4 = 6;
  do {
    local_8 = 0;
    iVar4 = iVar4 + -1;
  } while (iVar4 != 0);
  local_20 = &LAB_004fc063;
  local_24 = *in_FS_OFFSET;
  *in_FS_OFFSET = &local_24;
  local_28 = 0x4fbd6d;
  TForm_Game__FormCreate(param_1);
  local_28 = 0x4fbd85;
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x3a0),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  local_28 = 0x4fbd91;
  uVar2 = FUN_00427938(param_1,"DIBIS_LArm");
  local_28 = 0x4fbd9c;
  iVar4 = FUN_00403af0(uVar2,PTR_PTR_004a57b0);
  *(int *)(param_1 + 0x49c) = iVar4;
  if (iVar4 == 0) {
    local_28 = 0x4fbdb9;
    FUN_0040dffc(PTR_DAT_00408534,1,"Can\'t find DIBIS_LArm");
    local_28 = 0x4fbdbe;
    FUN_00404114();
  }
  local_28 = 0x4fbdca;
  uVar2 = FUN_00427938(param_1,"DIBIS_RArm");
  local_28 = 0x4fbdd5;
  iVar4 = FUN_00403af0(uVar2,PTR_PTR_004a57b0);
  *(int *)(param_1 + 0x4a0) = iVar4;
  if (iVar4 == 0) {
    local_28 = 0x4fbdf2;
    FUN_0040dffc(PTR_DAT_00408534,1,"Can\'t find DIBIS_RArm");
    local_28 = 0x4fbdf7;
    FUN_00404114();
  }
  iVar4 = 1;
  do {
    local_28 = 0x4fbe06;
    FUN_00409cdc(iVar4,&local_c);
    local_28 = 0x4fbe16;
    FUN_00404a58(&local_8,"DIBIS_Card",local_c);
    local_28 = 0x4fbe20;
    uVar2 = FUN_00427938(param_1,local_8);
    local_28 = 0x4fbe2b;
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_004a57b0);
    *(int *)(param_1 + 0x4a0 + iVar4 * 4) = iVar3;
    if (iVar3 == 0) {
      local_28 = 0x4fbe42;
      FUN_00409cdc(iVar4,&stack0xffffffec);
      local_28 = 0x4fbe52;
      FUN_00404a58(&stack0xfffffff0,"Can\'t find DIBIS_Card",unaff_ESI);
      local_28 = 0x4fbe61;
      FUN_0040dffc(PTR_DAT_00408534,1,unaff_EBX);
      local_28 = 0x4fbe66;
      FUN_00404114();
    }
    local_28 = 0x4fbe70;
    FUN_00409cdc(iVar4,&local_1c);
    local_28 = 0x4fbe80;
    FUN_00404a58(&stack0xffffffe8,"DIBI_Pic",local_1c);
    local_28 = 0x4fbe8a;
    uVar2 = FUN_00427938(param_1,unaff_EDI);
    local_28 = 0x4fbe95;
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_004a4910);
    *(int *)(param_1 + 0x4cc + iVar4 * 4) = iVar3;
    if (iVar3 == 0) {
      local_28 = 0x4fbeac;
      FUN_00409cdc(iVar4,&local_24);
      local_28 = 0x4fbebc;
      FUN_00404a58(&local_20,"Can\'t find DIBI_Pic",local_24);
      local_28 = 0x4fbecb;
      FUN_0040dffc(PTR_DAT_00408534,1,local_20);
      local_28 = 0x4fbed0;
      FUN_00404114();
    }
    local_28 = 0x4fbeda;
    FUN_00409cdc(iVar4,&local_2c);
    local_28 = 0x4fbeea;
    FUN_00404a58(&local_28,"DIBIS_Num",local_2c);
    uVar2 = local_28;
    local_28 = 0x4fbef4;
    uVar2 = FUN_00427938(param_1,uVar2);
    local_28 = 0x4fbeff;
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_004a57b0);
    *(int *)(param_1 + 0x4f8 + iVar4 * 4) = iVar3;
    if (iVar3 == 0) {
      local_28 = 0x4fbf16;
      FUN_00409cdc(iVar4,&local_34);
      local_28 = 0x4fbf26;
      FUN_00404a58(&local_30,"Can\'t find DIBIS_Num",local_34);
      local_28 = 0x4fbf35;
      FUN_0040dffc(PTR_DAT_00408534,1,local_30);
      local_28 = 0x4fbf3a;
      FUN_00404114();
    }
    iVar4 = iVar4 + 1;
  } while (iVar4 != 0xc);
  iVar4 = *(int *)(param_1 + 0x35c);
  *(int *)(iVar4 + 0x14) = param_1;
  *(undefined1 **)(iVar4 + 0x10) = &LAB_004fc880;
  local_28 = 0x4fbf5e;
  iVar4 = FUN_004de8fc(10);
  local_28 = 0x4fbf71;
  FUN_004a55ec(*(int *)(param_1 + 0x44c),iVar4 * *(int *)(*(int *)(param_1 + 0x44c) + 0x4c));
  local_28 = 0x4fbf7b;
  iVar4 = FUN_004de8fc(10);
  local_28 = 0x4fbf8e;
  FUN_004a55ec(*(int *)(param_1 + 0x448),iVar4 * *(int *)(*(int *)(param_1 + 0x448) + 0x4c));
  local_28 = 0x4fbf98;
  iVar4 = FUN_004de8fc(10);
  local_28 = 0x4fbfab;
  FUN_004a55ec(*(int *)(param_1 + 0x444),iVar4 * *(int *)(*(int *)(param_1 + 0x444) + 0x4c));
  local_28 = 0x4fbfbb;
  uVar2 = FUN_0049cfe8(*(undefined4 *)(param_1 + 0x3a0),"PartCover");
  local_28 = 0x4fbfc6;
  uVar2 = FUN_00403af0(uVar2,PTR_LAB_004e1624);
  *(undefined4 *)(param_1 + 0x53c) = uVar2;
  local_28 = 0x4fbfdc;
  uVar2 = FUN_0049cfe8(*(undefined4 *)(param_1 + 0x3a0),"Cover");
  local_28 = 0x4fbfe7;
  iVar4 = FUN_00403af0(uVar2,PTR_LAB_004e1624);
  *(int *)(param_1 + 0x540) = iVar4;
  *(uint *)(param_1 + 0x544) = (uint)(*(ushort *)(iVar4 + 0x44) >> 1);
  *(uint *)(param_1 + 0x548) = (uint)(*(ushort *)(*(int *)(param_1 + 0x540) + 0x18) >> 1);
  *(uint *)(param_1 + 0x54c) = (uint)(*(ushort *)(*(int *)(param_1 + 0x540) + 0x44) >> 1);
  *(uint *)(param_1 + 0x550) = (uint)(*(ushort *)(*(int *)(param_1 + 0x540) + 0x18) >> 1);
  *(undefined4 *)(param_1 + 0x554) = 0xffffffff;
  local_28 = 0x4fc048;
  FUN_004fc814(param_1,DAT_0054fc1c);
  puVar1 = local_1c;
  *in_FS_OFFSET = local_24;
  local_1c = &LAB_004fc06a;
  local_20 = (undefined1 *)0x4fc062;
  FUN_00404760(&local_34,0xc,puVar1);
  return;
}


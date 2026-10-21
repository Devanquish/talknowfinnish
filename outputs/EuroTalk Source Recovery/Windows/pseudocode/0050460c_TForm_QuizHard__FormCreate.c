/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizHard.FormCreate at 0x0050460c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizHard__FormCreate(int param_1)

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
  local_20 = &LAB_0050492b;
  local_24 = *in_FS_OFFSET;
  *in_FS_OFFSET = &local_24;
  local_28 = 0x504635;
  TForm_Game__FormCreate(param_1);
  local_28 = 0x50464d;
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x3a0),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  local_28 = 0x504659;
  uVar2 = FUN_00427938(param_1,"DIBIS_LArm");
  local_28 = 0x504664;
  iVar4 = FUN_00403af0(uVar2,PTR_PTR_004a57b0);
  *(int *)(param_1 + 0x49c) = iVar4;
  if (iVar4 == 0) {
    local_28 = 0x504681;
    FUN_0040dffc(PTR_DAT_00408534,1,"Can\'t find DIBIS_LArm");
    local_28 = 0x504686;
    FUN_00404114();
  }
  local_28 = 0x504692;
  uVar2 = FUN_00427938(param_1,"DIBIS_RArm");
  local_28 = 0x50469d;
  iVar4 = FUN_00403af0(uVar2,PTR_PTR_004a57b0);
  *(int *)(param_1 + 0x4a0) = iVar4;
  if (iVar4 == 0) {
    local_28 = 0x5046ba;
    FUN_0040dffc(PTR_DAT_00408534,1,"Can\'t find DIBIS_RArm");
    local_28 = 0x5046bf;
    FUN_00404114();
  }
  iVar4 = 1;
  do {
    local_28 = 0x5046ce;
    FUN_00409cdc(iVar4,&local_c);
    local_28 = 0x5046de;
    FUN_00404a58(&local_8,"DIBIS_Card",local_c);
    local_28 = 0x5046e8;
    uVar2 = FUN_00427938(param_1,local_8);
    local_28 = 0x5046f3;
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_004a57b0);
    *(int *)(param_1 + 0x4a0 + iVar4 * 4) = iVar3;
    if (iVar3 == 0) {
      local_28 = 0x50470a;
      FUN_00409cdc(iVar4,&stack0xffffffec);
      local_28 = 0x50471a;
      FUN_00404a58(&stack0xfffffff0,"Can\'t find DIBIS_Card",unaff_ESI);
      local_28 = 0x504729;
      FUN_0040dffc(PTR_DAT_00408534,1,unaff_EBX);
      local_28 = 0x50472e;
      FUN_00404114();
    }
    local_28 = 0x504738;
    FUN_00409cdc(iVar4,&local_1c);
    local_28 = 0x504748;
    FUN_00404a58(&stack0xffffffe8,"DIBI_Pic",local_1c);
    local_28 = 0x504752;
    uVar2 = FUN_00427938(param_1,unaff_EDI);
    local_28 = 0x50475d;
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_004a4910);
    *(int *)(param_1 + 0x4cc + iVar4 * 4) = iVar3;
    if (iVar3 == 0) {
      local_28 = 0x504774;
      FUN_00409cdc(iVar4,&local_24);
      local_28 = 0x504784;
      FUN_00404a58(&local_20,"Can\'t find DIBI_Pic",local_24);
      local_28 = 0x504793;
      FUN_0040dffc(PTR_DAT_00408534,1,local_20);
      local_28 = 0x504798;
      FUN_00404114();
    }
    local_28 = 0x5047a2;
    FUN_00409cdc(iVar4,&local_2c);
    local_28 = 0x5047b2;
    FUN_00404a58(&local_28,"DIBIS_Num",local_2c);
    uVar2 = local_28;
    local_28 = 0x5047bc;
    uVar2 = FUN_00427938(param_1,uVar2);
    local_28 = 0x5047c7;
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_004a57b0);
    *(int *)(param_1 + 0x4f8 + iVar4 * 4) = iVar3;
    if (iVar3 == 0) {
      local_28 = 0x5047de;
      FUN_00409cdc(iVar4,&local_34);
      local_28 = 0x5047ee;
      FUN_00404a58(&local_30,"Can\'t find DIBIS_Num",local_34);
      local_28 = 0x5047fd;
      FUN_0040dffc(PTR_DAT_00408534,1,local_30);
      local_28 = 0x504802;
      FUN_00404114();
    }
    iVar4 = iVar4 + 1;
  } while (iVar4 != 0xc);
  iVar4 = *(int *)(param_1 + 0x35c);
  *(int *)(iVar4 + 0x14) = param_1;
  *(undefined1 **)(iVar4 + 0x10) = &LAB_0050514c;
  local_28 = 0x504826;
  iVar4 = FUN_004de8fc(10);
  local_28 = 0x504839;
  FUN_004a55ec(*(int *)(param_1 + 0x44c),iVar4 * *(int *)(*(int *)(param_1 + 0x44c) + 0x4c));
  local_28 = 0x504843;
  iVar4 = FUN_004de8fc(10);
  local_28 = 0x504856;
  FUN_004a55ec(*(int *)(param_1 + 0x448),iVar4 * *(int *)(*(int *)(param_1 + 0x448) + 0x4c));
  local_28 = 0x504860;
  iVar4 = FUN_004de8fc(10);
  local_28 = 0x504873;
  FUN_004a55ec(*(int *)(param_1 + 0x444),iVar4 * *(int *)(*(int *)(param_1 + 0x444) + 0x4c));
  local_28 = 0x504883;
  uVar2 = FUN_0049cfe8(*(undefined4 *)(param_1 + 0x3a0),"PartCover");
  local_28 = 0x50488e;
  uVar2 = FUN_00403af0(uVar2,PTR_LAB_004e1624);
  *(undefined4 *)(param_1 + 0x53c) = uVar2;
  local_28 = 0x5048a4;
  uVar2 = FUN_0049cfe8(*(undefined4 *)(param_1 + 0x3a0),"Cover");
  local_28 = 0x5048af;
  iVar4 = FUN_00403af0(uVar2,PTR_LAB_004e1624);
  *(int *)(param_1 + 0x540) = iVar4;
  *(uint *)(param_1 + 0x544) = (uint)(*(ushort *)(iVar4 + 0x44) >> 1);
  *(uint *)(param_1 + 0x548) = (uint)(*(ushort *)(*(int *)(param_1 + 0x540) + 0x18) >> 1);
  *(uint *)(param_1 + 0x54c) = (uint)(*(ushort *)(*(int *)(param_1 + 0x540) + 0x44) >> 1);
  *(uint *)(param_1 + 0x550) = (uint)(*(ushort *)(*(int *)(param_1 + 0x540) + 0x18) >> 1);
  *(undefined4 *)(param_1 + 0x554) = 0xffffffff;
  local_28 = 0x504910;
  FUN_005050e0(param_1,DAT_0054fcf4);
  puVar1 = local_1c;
  *in_FS_OFFSET = local_24;
  local_1c = &LAB_00504932;
  local_20 = (undefined1 *)0x50492a;
  FUN_00404760(&local_34,0xc,puVar1);
  return;
}


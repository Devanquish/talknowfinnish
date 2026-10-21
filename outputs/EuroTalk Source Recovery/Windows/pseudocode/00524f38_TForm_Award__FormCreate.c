/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Award.FormCreate at 0x00524f38.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Award__FormCreate(int param_1)

{
  undefined *puVar1;
  undefined1 *puVar2;
  undefined4 uVar3;
  int iVar4;
  undefined4 *in_FS_OFFSET;
  undefined4 uVar5;
  undefined1 *puStack_38;
  undefined1 *puStack_34;
  undefined1 *puStack_30;
  undefined4 local_20;
  undefined4 local_1c;
  undefined4 local_18;
  undefined4 local_14;
  undefined4 local_10;
  undefined4 local_c;
  undefined4 local_8;
  
  puVar1 = PTR_DAT_00552a08;
  puStack_30 = &stack0xfffffffc;
  local_8 = 0;
  local_c = 0;
  local_10 = 0;
  local_14 = 0;
  local_18 = 0;
  local_1c = 0;
  local_20 = 0;
  puStack_34 = &LAB_00525216;
  puStack_38 = (undefined1 *)*in_FS_OFFSET;
  *in_FS_OFFSET = &puStack_38;
  if (*(char *)(*(int *)puVar1 + 0x355) != '\0') {
    iVar4 = *(int *)(param_1 + 0x330);
    *(undefined4 *)(iVar4 + 0x264) = *(undefined4 *)PTR_DAT_00552d54;
    *(undefined1 **)(iVar4 + 0x260) = &LAB_004e7074;
    iVar4 = *(int *)(param_1 + 0x334);
    *(undefined4 *)(iVar4 + 0x264) = *(undefined4 *)PTR_DAT_00552d54;
    *(undefined1 **)(iVar4 + 0x260) = &LAB_004e7074;
    iVar4 = *(int *)(param_1 + 0x338);
    *(undefined4 *)(iVar4 + 0x264) = *(undefined4 *)PTR_DAT_00552d54;
    *(undefined1 **)(iVar4 + 0x260) = &LAB_004e7074;
    iVar4 = *(int *)(param_1 + 0x33c);
    *(undefined4 *)(iVar4 + 0x264) = *(undefined4 *)PTR_DAT_00552d54;
    *(undefined1 **)(iVar4 + 0x260) = &LAB_004e7074;
    iVar4 = *(int *)(param_1 + 0x340);
    *(undefined4 *)(iVar4 + 0x264) = *(undefined4 *)PTR_DAT_00552d54;
    *(undefined1 **)(iVar4 + 0x260) = &LAB_004e7074;
  }
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x2fc),*(undefined4 *)(*(int *)puVar1 + 0x32c));
  if (*(int *)(*(int *)puVar1 + 0x4c0) < 900) {
    local_c = *(undefined4 *)(*(int *)puVar1 + 0x33c);
    local_8 = CONCAT31(local_8._1_3_,0xb);
    uVar5 = 0;
    FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),"YesNo","%s\\general\\awardno.png",0,&local_c);
  }
  else {
    local_c = *(undefined4 *)(*(int *)puVar1 + 0x33c);
    local_8 = CONCAT31(local_8._1_3_,0xb);
    uVar5 = 0;
    FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),"YesNo","%s\\general\\awardok.png",0,&local_c);
  }
  local_c = *(undefined4 *)(*(int *)puVar1 + 0x330);
  local_8._0_1_ = 0xb;
  FUN_0040aeac("%s\\Award\\Scale.wav",&local_c,0,&local_10);
  FUN_004be108(*(undefined4 *)(param_1 + 0x330),local_10);
  uVar3 = FUN_004bde6c(*(undefined4 *)(param_1 + 0x330));
  *(undefined4 *)(param_1 + 0x350) = uVar3;
  local_c = *(undefined4 *)(*(int *)puVar1 + 0x330);
  local_8._0_1_ = 0xb;
  FUN_0040aeac("%s\\Award\\BADing.wav",&local_c,0,&local_14);
  FUN_004be108(*(undefined4 *)(param_1 + 0x334),local_14);
  local_c = *(undefined4 *)(*(int *)puVar1 + 0x330);
  local_8._0_1_ = 0xb;
  FUN_0040aeac("%s\\Award\\SADing.wav",&local_c,0,&local_18);
  FUN_004be108(*(undefined4 *)(param_1 + 0x338),local_18);
  local_c = *(undefined4 *)(*(int *)puVar1 + 0x330);
  local_8._0_1_ = 0xb;
  FUN_0040aeac("%s\\Award\\GADing.wav",&local_c,0,&local_1c);
  FUN_004be108(*(undefined4 *)(param_1 + 0x33c),local_1c);
  local_c = *(undefined4 *)(*(int *)puVar1 + 0x330);
  local_8 = CONCAT31(local_8._1_3_,0xb);
  FUN_0040aeac("%s\\Common\\Sounds\\Applause.wav",&local_c,0,&local_20);
  FUN_004be108(*(undefined4 *)(param_1 + 0x340),local_20);
  iVar4 = FUN_004a68e0(PTR_DAT_004a6888,1,param_1,0x14);
  *(int *)(param_1 + 0x348) = iVar4;
  *(int *)(iVar4 + 0x14) = param_1;
  *(undefined1 **)(iVar4 + 0x10) = &LAB_00525330;
  FUN_00546f20(*(undefined4 *)puVar1);
  FUN_0054709c(*(undefined4 *)puVar1);
  FUN_00524cec(param_1);
  FUN_00461394(*(undefined4 *)(param_1 + 0x324),*(undefined4 *)(*(int *)puVar1 + 0x4b8));
  FUN_0042ab84(*(undefined4 *)(*(int *)(param_1 + 0x324) + 0x68),
               *(undefined4 *)(*(int *)puVar1 + 0xcd4));
  FUN_0042ac8c(*(undefined4 *)(*(int *)(param_1 + 0x324) + 0x68),
               *(undefined1 *)(*(int *)puVar1 + 0xcd1));
  FUN_00461394(*(undefined4 *)(param_1 + 0x328),&DAT_00525314);
  puVar2 = puStack_38;
  *in_FS_OFFSET = uVar5;
  puStack_38 = &LAB_0052521d;
  FUN_00404760(&local_20,5,puVar2);
  return;
}


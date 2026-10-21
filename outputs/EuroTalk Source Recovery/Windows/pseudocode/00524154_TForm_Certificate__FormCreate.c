/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Certificate.FormCreate at 0x00524154.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Certificate__FormCreate(int param_1)

{
  int iVar1;
  undefined *puVar2;
  char cVar3;
  undefined4 *in_FS_OFFSET;
  undefined4 uVar4;
  undefined4 uVar5;
  undefined4 *puVar6;
  undefined4 uStack_44;
  undefined1 *puStack_40;
  undefined1 *puStack_3c;
  undefined4 local_30;
  undefined4 local_2c;
  undefined1 local_28;
  undefined4 local_24;
  undefined1 local_20;
  undefined4 local_1c;
  undefined4 local_18;
  undefined4 local_14;
  undefined4 local_10;
  undefined1 local_c;
  undefined4 local_8;
  
  puVar2 = PTR_DAT_00552a08;
  puStack_3c = &stack0xfffffffc;
  local_30 = 0;
  local_1c = 0;
  local_18 = 0;
  local_14 = 0;
  local_8 = 0;
  puStack_40 = &LAB_0052455f;
  uStack_44 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_44;
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x300),*(undefined4 *)(*(int *)puVar2 + 0x32c));
  if (*(int *)(*(int *)puVar2 + 0x334) == 0) {
LAB_005241fb:
    local_10 = *(undefined4 *)(*(int *)puVar2 + 0x330);
    local_c = 0xb;
    FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),"BotLogo","%s\\Award\\Certificate\\BotLogo.png",0,
                 &local_10);
  }
  else {
    local_10 = *(undefined4 *)(*(int *)puVar2 + 0x334);
    local_c = 0xb;
    FUN_0040aeac("%s\\Interface\\Award\\Certificate\\BotLogo.png",&local_10,0,&local_8);
    cVar3 = FUN_0040a2c8(local_8);
    if (cVar3 == '\0') goto LAB_005241fb;
    local_10 = *(undefined4 *)(*(int *)puVar2 + 0x334);
    local_c = 0xb;
    FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),"BotLogo",
                 "%s\\Interface\\Award\\Certificate\\BotLogo.png",0,&local_10);
  }
  if (*(int *)(*(int *)puVar2 + 0x334) == 0) {
LAB_0052428a:
    local_10 = *(undefined4 *)(*(int *)puVar2 + 0x330);
    local_c = 0xb;
    FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),"LeftSig","%s\\Award\\Certificate\\LeftSig.png",0,
                 &local_10);
  }
  else {
    local_10 = *(undefined4 *)(*(int *)puVar2 + 0x334);
    local_c = 0xb;
    FUN_0040aeac("%s\\Interface\\Award\\Certificate\\LeftSig.png",&local_10,0,&local_14);
    cVar3 = FUN_0040a2c8(local_14);
    if (cVar3 == '\0') goto LAB_0052428a;
    local_10 = *(undefined4 *)(*(int *)puVar2 + 0x334);
    local_c = 0xb;
    FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),"LeftSig",
                 "%s\\Interface\\Award\\Certificate\\LeftSig.png",0,&local_10);
  }
  if (*(int *)(*(int *)puVar2 + 0x334) != 0) {
    local_10 = *(undefined4 *)(*(int *)puVar2 + 0x334);
    local_c = 0xb;
    FUN_0040aeac("%s\\Interface\\Award\\Certificate\\RightSig.png",&local_10,0,&local_18);
    cVar3 = FUN_0040a2c8(local_18);
    if (cVar3 != '\0') {
      local_10 = *(undefined4 *)(*(int *)puVar2 + 0x334);
      local_c = 0xb;
      FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),"RightSig",
                   "%s\\Interface\\Award\\Certificate\\RightSig.png",0,&local_10);
      goto LAB_00524343;
    }
  }
  local_10 = *(undefined4 *)(*(int *)puVar2 + 0x330);
  local_c = 0xb;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),"RightSig","%s\\Award\\Certificate\\RightSig.png",0,
               &local_10);
LAB_00524343:
  iVar1 = *(int *)(*(int *)puVar2 + 0x4c0);
  if (iVar1 < 0x5dc) {
    if (iVar1 < 0x4b0) {
      if (iVar1 < 900) {
        FUN_0040dffc(PTR_DAT_00408534,1,"Insufficient score for award!");
        FUN_00404114();
      }
      else {
        local_10 = *(undefined4 *)(*(int *)puVar2 + 0x330);
        local_c = 0xb;
        FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),"Medal","%s\\Award\\Certificate\\Bronze.png",0
                     ,&local_10);
        local_10 = *(undefined4 *)(*(int *)puVar2 + 0x33c);
        local_c = 0xb;
        FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),&DAT_00524720,"%s\\General\\BAText.png",0,
                     &local_10);
      }
    }
    else {
      local_10 = *(undefined4 *)(*(int *)puVar2 + 0x330);
      local_c = 0xb;
      FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),"Medal","%s\\Award\\Certificate\\Silver.png",0,
                   &local_10);
      local_10 = *(undefined4 *)(*(int *)puVar2 + 0x33c);
      local_c = 0xb;
      FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),&DAT_00524720,"%s\\General\\SAText.png",0,
                   &local_10);
    }
  }
  else {
    local_10 = *(undefined4 *)(*(int *)puVar2 + 0x330);
    local_c = 0xb;
    FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),"Medal","%s\\Award\\Certificate\\Gold.png",0,
                 &local_10);
    local_10 = *(undefined4 *)(*(int *)puVar2 + 0x33c);
    local_c = 0xb;
    FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),&DAT_00524720,"%s\\General\\GAText.png",0,
                 &local_10);
  }
  puVar6 = &local_18;
  uVar5 = 0xffffffff;
  FUN_00548f00(*(undefined4 *)puVar2,&local_1c);
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),"Source",local_1c,uVar5,puVar6);
  local_2c = *(undefined4 *)(*(int *)puVar2 + 0x340);
  local_28 = 0xb;
  local_24 = *(undefined4 *)(*(int *)puVar2 + 0x34c);
  local_20 = 0;
  uVar4 = 1;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),"Target","%s\\general\\learn%d.png",1,&local_2c);
  FUN_00409cdc(*(undefined4 *)(*(int *)puVar2 + 0x4c0),&local_30);
  FUN_00461394(*(undefined4 *)(param_1 + 0x310),local_30);
  FUN_00461394(*(undefined4 *)(param_1 + 0x318),*(undefined4 *)(*(int *)puVar2 + 0x4b8));
  FUN_0042ab84(*(undefined4 *)(*(int *)(param_1 + 0x318) + 0x68),
               *(undefined4 *)(*(int *)puVar2 + 0xcd4));
  FUN_0042ac8c(*(undefined4 *)(*(int *)(param_1 + 0x318) + 0x68),
               *(undefined1 *)(*(int *)puVar2 + 0xcd1));
  *in_FS_OFFSET = uVar4;
  FUN_0040473c(&local_30,uVar4,uVar5,&LAB_00524566);
  FUN_00404760(&local_1c,3);
  FUN_0040473c(&local_8);
  return;
}


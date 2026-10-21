/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_FoodHard.EtStateList1StartQuestionEntry at 0x005033e8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_FoodHard__EtStateList1StartQuestionEntry(int param_1)

{
  bool bVar1;
  int iVar2;
  int iVar3;
  int iVar4;
  undefined4 *in_FS_OFFSET;
  int *piVar5;
  undefined4 uVar6;
  undefined4 uVar7;
  undefined4 uStack_64;
  undefined1 *puStack_60;
  undefined1 *puStack_5c;
  undefined4 local_4c;
  undefined4 local_48;
  undefined1 local_44;
  undefined4 local_40;
  undefined4 local_3c;
  undefined4 local_38;
  undefined4 local_34;
  undefined4 local_30;
  undefined4 local_2c;
  undefined1 local_28;
  undefined4 local_24;
  undefined1 local_20;
  int local_1c;
  undefined1 local_18;
  int local_14;
  int local_10;
  int local_c;
  int local_8;
  
  puStack_5c = &stack0xfffffffc;
  local_4c = 0;
  local_40 = 0;
  local_30 = 0;
  local_38 = 0;
  local_3c = 0;
  local_34 = 0;
  local_c = 0;
  local_10 = 0;
  puStack_60 = &LAB_0050367f;
  uStack_64 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_64;
  iVar2 = FUN_004de2a4(param_1 + 0x430,1);
  local_2c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_28 = 0xb;
  local_24 = *(undefined4 *)(param_1 + 0x448);
  local_20 = 0xb;
  local_18 = 0;
  uVar7 = 2;
  local_1c = iVar2 + 1;
  FUN_004e1d50(*(undefined4 *)(param_1 + 0x3a0),0,"%s\\%s\\Screens\\BG%d.png",2,&local_2c);
  local_8 = 0;
  iVar3 = 1;
  do {
    uVar6 = 0;
    piVar5 = &local_c;
    FUN_00409cdc(iVar3,&local_34);
    FUN_00404a58(&local_30,"Button",local_34,piVar5,uVar6);
    uVar6 = local_30;
    FUN_00409cdc(iVar2 + 1,&local_3c);
    FUN_00404a58(&local_38,"Screen",local_3c);
    FUN_00503280(param_1,local_38,uVar6);
    if (local_c == 0) break;
    uVar6 = FUN_004de100(&local_c,&DAT_005036d8,0);
    FUN_00460ad4(*(undefined4 *)(param_1 + 0x3c4 + iVar3 * 4),uVar6);
    uVar6 = FUN_004de100(&local_c,&DAT_005036d8,0);
    FUN_00460af8(*(undefined4 *)(param_1 + 0x3c4 + iVar3 * 4),uVar6);
    uVar6 = FUN_004de100(&local_c,&DAT_005036d8,0);
    *(undefined4 *)(param_1 + 0x3e4 + iVar3 * 4) = uVar6;
    FUN_004618a4(*(undefined4 *)(param_1 + 0x3c4 + iVar3 * 4));
    local_8 = local_8 + 1;
    iVar3 = iVar3 + 1;
  } while (iVar3 != 9);
  FUN_0040473c(&local_10);
  if (0 < local_8) {
    local_14 = local_8;
    iVar2 = 1;
    do {
      bVar1 = false;
      iVar3 = *(int *)(param_1 + 0x388) + -1;
      if (0 < iVar3) {
        iVar4 = 1;
        do {
          if (*(int *)(param_1 + 0x404 + iVar4 * 4) == *(int *)(param_1 + 0x3e4 + iVar2 * 4)) {
            bVar1 = true;
            break;
          }
          iVar4 = iVar4 + 1;
          iVar3 = iVar3 + -1;
        } while (iVar3 != 0);
      }
      if (!bVar1) {
        local_48 = *(undefined4 *)(param_1 + 0x3e4 + iVar2 * 4);
        local_44 = 0;
        FUN_0040aeac(&DAT_005036e4,&local_48,0,&local_40);
        FUN_00404a14(&local_10,local_40);
      }
      iVar2 = iVar2 + 1;
      local_14 = local_14 + -1;
    } while (local_14 != 0);
  }
  if ((local_10 == 0) && (0 < local_8)) {
    local_14 = local_8;
    iVar2 = 1;
    do {
      local_48 = *(undefined4 *)(param_1 + 0x3e4 + iVar2 * 4);
      local_44 = 0;
      FUN_0040aeac(&DAT_005036e4,&local_48,0,&local_4c);
      FUN_00404a14(&local_10,local_4c);
      iVar2 = iVar2 + 1;
      local_14 = local_14 + -1;
    } while (local_14 != 0);
  }
  uVar6 = FUN_005491f8(*(undefined4 *)PTR_DAT_00552a08,&local_10,*(undefined1 *)(param_1 + 0x457));
  *(undefined4 *)(param_1 + 0x438) = uVar6;
  *(undefined1 *)(param_1 + 0x456) = 0;
  if (0 < local_8) {
    local_14 = local_8;
    iVar2 = 1;
    do {
      if (*(int *)(param_1 + 0x3e4 + iVar2 * 4) == *(int *)(param_1 + 0x438)) {
        *(int *)(param_1 + 0x434) = iVar2;
        break;
      }
      iVar2 = iVar2 + 1;
      local_14 = local_14 + -1;
    } while (local_14 != 0);
  }
  *(undefined4 *)(param_1 + 0x404 + *(int *)(param_1 + 0x388) * 4) =
       *(undefined4 *)(param_1 + 0x438);
  *in_FS_OFFSET = uVar7;
  FUN_0040473c(&local_4c,uVar7,uVar7,&LAB_00503686);
  FUN_00404760(&local_40,5);
  FUN_00404760(&local_10,2);
  return;
}


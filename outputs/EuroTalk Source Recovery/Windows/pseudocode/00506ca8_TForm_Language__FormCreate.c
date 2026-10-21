/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Language.FormCreate at 0x00506ca8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Language__FormCreate(int param_1)

{
  undefined1 *puVar1;
  char cVar2;
  int iVar3;
  int iVar4;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_5c;
  undefined1 *puStack_58;
  undefined1 *puStack_54;
  undefined4 *puStack_50;
  undefined4 *puStack_4c;
  undefined1 *puStack_48;
  undefined1 *puStack_44;
  undefined4 uStack_40;
  undefined1 *puStack_3c;
  undefined1 *puStack_38;
  undefined4 local_28;
  undefined1 local_24;
  undefined4 local_20;
  undefined1 local_1c;
  undefined4 local_18;
  undefined4 local_14;
  undefined1 local_10;
  undefined4 local_c;
  int local_8;
  
  puStack_38 = &stack0xfffffffc;
  local_18 = 0;
  local_c = 0;
  puStack_3c = &LAB_00507018;
  uStack_40 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_40;
  if (*(char *)(*(int *)PTR_DAT_00552a08 + 0x355) != '\0') {
    iVar3 = *(int *)(param_1 + 0x328);
    *(undefined4 *)(iVar3 + 0x264) = *(undefined4 *)PTR_DAT_00552d54;
    *(undefined1 **)(iVar3 + 0x260) = &LAB_004e7074;
  }
  puStack_44 = (undefined1 *)0x506d15;
  local_8 = param_1;
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x2fc),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  puStack_48 = &LAB_00506dc6;
  puStack_4c = (undefined4 *)*in_FS_OFFSET;
  *in_FS_OFFSET = &puStack_4c;
  puStack_50 = &local_c;
  local_14 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x328);
  local_10 = 0xb;
  puStack_54 = (undefined1 *)0x506d4a;
  puStack_44 = &stack0xfffffffc;
  FUN_0040aeac("%s\\sources\\TheFlags.png",&local_14,0);
  puStack_50 = (undefined4 *)0x506d52;
  cVar2 = FUN_0040a2c8(local_c);
  if (cVar2 == '\0') {
    local_14 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c);
    local_10 = 0xb;
    puStack_50 = &local_14;
    puStack_54 = (undefined1 *)0x0;
    puStack_58 = (undefined1 *)0x506dbc;
    FUN_004e1de0(*(undefined4 *)(local_8 + 0x2fc),"Flags","%s\\sources\\TheFlags.png");
  }
  else {
    local_14 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x328);
    local_10 = 0xb;
    puStack_50 = &local_14;
    puStack_54 = (undefined1 *)0x0;
    puStack_58 = (undefined1 *)0x506d88;
    FUN_004e1de0(*(undefined4 *)(local_8 + 0x2fc),"Flags","%s\\sources\\TheFlags.png");
  }
  *in_FS_OFFSET = puStack_54;
  if (*(int *)(*(int *)PTR_DAT_00552a08 + 0x334) != 0) {
    puStack_4c = &local_18;
    local_28 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x334);
    local_24 = 0xb;
    local_20 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x34c);
    local_1c = 0;
    puStack_50 = (undefined4 *)0x506e41;
    FUN_0040aeac("%s\\Sources\\%dSource\\General\\CDFront.png",&local_28,1);
    puStack_4c = (undefined4 *)0x506e49;
    cVar2 = FUN_0040a2c8(local_18);
    if (cVar2 != '\0') {
      local_28 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x334);
      local_24 = 0xb;
      local_20 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x34c);
      local_1c = 0;
      puStack_4c = &local_28;
      puStack_50 = (undefined4 *)0x1;
      puStack_54 = (undefined1 *)0x506e93;
      FUN_004e1de0(*(undefined4 *)(local_8 + 0x2fc),&DAT_00507094,
                   "%s\\Sources\\%dSource\\General\\CDFront.png");
      goto LAB_00506ec7;
    }
  }
  local_14 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x340);
  local_10 = 0xb;
  puStack_4c = &local_14;
  puStack_50 = (undefined4 *)0x0;
  puStack_54 = (undefined1 *)0x506ec7;
  FUN_004e1de0(*(undefined4 *)(local_8 + 0x2fc),&DAT_00507094,"%s\\general\\cdfront.png");
LAB_00506ec7:
  *(undefined4 *)(local_8 + 0x340) = 1;
  *(undefined4 *)(local_8 + 0x348) = 0;
  puStack_54 = (undefined1 *)0x14;
  puStack_58 = (undefined1 *)0x506ef0;
  iVar3 = FUN_004a68e0(PTR_DAT_004a6888,1,local_8);
  *(int *)(local_8 + 0x334) = iVar3;
  *(int *)(iVar3 + 0x14) = local_8;
  *(undefined1 **)(iVar3 + 0x10) = &LAB_00507184;
  puStack_54 = (undefined1 *)0x506f10;
  FUN_00506ad4(local_8);
  iVar3 = *(int *)(local_8 + 0x350);
  if (0 < iVar3) {
    iVar4 = 1;
    do {
      if (*(int *)(*(int *)(local_8 + 0x354) + iVar4 * 4) ==
          *(int *)(*(int *)PTR_DAT_00552a08 + 0x350)) {
        *(int *)(local_8 + 0x348) = iVar4;
        puStack_54 = (undefined1 *)0x506f5b;
        iVar3 = FUN_004327f0(iVar4,*(int *)(local_8 + 0x350) + -6);
        *(int *)(local_8 + 0x340) = iVar3;
        puStack_54 = (undefined1 *)0x506f78;
        FUN_004a55ec(*(undefined4 *)(local_8 + 0x310),(iVar3 + -1) * 0x1e);
        puStack_54 = (undefined1 *)0x506f80;
        FUN_005075f0(local_8);
        break;
      }
      iVar4 = iVar4 + 1;
      iVar3 = iVar3 + -1;
    } while (iVar3 != 0);
  }
  puStack_54 = (undefined1 *)0x506fa1;
  (**(code **)(**(int **)(local_8 + 0x314) + 100))
            (*(int **)(local_8 + 0x314),1 < *(int *)(local_8 + 0x340));
  iVar3 = *(int *)(local_8 + 0x350) + -6;
  puStack_54 = (undefined1 *)0x506fca;
  (**(code **)(**(int **)(local_8 + 0x318) + 100))
            (*(int **)(local_8 + 0x318),
             CONCAT31((int3)((uint)iVar3 >> 8),*(int *)(local_8 + 0x340) < iVar3));
  puStack_58 = &LAB_00506ff0;
  uStack_5c = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_5c;
  puStack_54 = &stack0xfffffffc;
  FUN_004bf188(*(undefined4 *)(local_8 + 0x32c));
  puVar1 = puStack_48;
  *in_FS_OFFSET = uStack_5c;
  *in_FS_OFFSET = puStack_50;
  puStack_48 = &LAB_0050701f;
  puStack_4c = (undefined4 *)0x50700f;
  FUN_0040473c(&local_18,puStack_50,puVar1);
  puStack_4c = (undefined4 *)0x507017;
  FUN_0040473c(&local_c);
  return;
}


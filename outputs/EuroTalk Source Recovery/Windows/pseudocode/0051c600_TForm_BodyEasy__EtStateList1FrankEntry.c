/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_BodyEasy.EtStateList1FrankEntry at 0x0051c600.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_BodyEasy__EtStateList1FrankEntry(int param_1)

{
  undefined1 *puVar1;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_40;
  undefined1 *puStack_3c;
  undefined1 *puStack_38;
  undefined4 local_30;
  undefined4 local_2c;
  undefined4 local_28;
  undefined1 local_24;
  int local_20;
  undefined1 local_1c;
  undefined4 local_18;
  undefined4 local_14;
  undefined1 local_10;
  undefined4 local_c;
  int local_8;
  
  puStack_38 = &stack0xfffffffc;
  local_30 = 0;
  local_2c = 0;
  local_18 = 0;
  local_c = 0;
  local_8 = 0;
  puStack_3c = &LAB_0051c7a0;
  uStack_40 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_40;
  local_14 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x328);
  local_10 = 0xb;
  FUN_0040aeac("%s\\Interface\\Body\\Easy\\Frank",&local_14,0,&local_c);
  FUN_00543304(*(undefined4 *)PTR_DAT_00552a08,local_c,&local_8);
  if (local_8 == 0) {
    local_14 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
    local_10 = 0xb;
    FUN_0040aeac("%s\\Body\\Easy\\Frank",&local_14,0,&local_2c);
    FUN_00543304(*(undefined4 *)PTR_DAT_00552a08,local_2c,&local_8);
    if (local_8 == 0) {
      FUN_0040dffc(PTR_DAT_00408534,1,"Can\'t find body easy animation!");
      FUN_00404114();
    }
    else {
      local_28 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
      local_24 = 0xb;
      local_20 = local_8;
      local_1c = 0xb;
      FUN_0040aeac("%s\\Body\\Easy\\Frank.%s",&local_28,1,&local_30);
      FUN_004e35d8(*(undefined4 *)(param_1 + 0x3fc),local_30);
    }
  }
  else {
    local_28 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x328);
    local_24 = 0xb;
    local_20 = local_8;
    local_1c = 0xb;
    FUN_0040aeac("%s\\Interface\\Body\\Easy\\Frank.%s",&local_28,1,&local_18);
    FUN_004e35d8(*(undefined4 *)(param_1 + 0x3fc),local_18);
  }
  FUN_004e3674(*(undefined4 *)(param_1 + 0x3fc),1);
  FUN_004e33d4(*(undefined4 *)(param_1 + 0x3fc),DAT_0051c860);
  FUN_004618a4(*(undefined4 *)(param_1 + 0x3fc));
  puVar1 = puStack_38;
  *in_FS_OFFSET = uStack_40;
  puStack_38 = &LAB_0051c7a7;
  puStack_3c = (undefined1 *)0x51c78a;
  FUN_00404760(&local_30,2,puVar1);
  puStack_3c = (undefined1 *)0x51c792;
  FUN_0040473c(&local_18);
  puStack_3c = (undefined1 *)0x51c79f;
  FUN_00404760(&local_c,2);
  return;
}


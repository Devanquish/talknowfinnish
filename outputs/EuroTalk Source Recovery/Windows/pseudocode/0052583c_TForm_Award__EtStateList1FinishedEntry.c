/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Award.EtStateList1FinishedEntry at 0x0052583c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Award__EtStateList1FinishedEntry(int param_1)

{
  undefined1 *puVar1;
  char cVar2;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_58;
  undefined1 *puStack_54;
  undefined1 *puStack_50;
  undefined4 uStack_4c;
  undefined1 *puStack_48;
  undefined1 *puStack_44;
  undefined4 local_34;
  undefined4 local_30;
  undefined4 local_2c;
  undefined4 local_28;
  undefined4 local_24;
  undefined1 local_20;
  undefined4 local_1c;
  undefined1 local_18;
  undefined4 local_14;
  undefined1 local_10;
  undefined4 local_c;
  undefined4 local_8;
  
  puStack_44 = &stack0xfffffffc;
  local_34 = 0;
  local_30 = 0;
  local_2c = 0;
  local_28 = 0;
  local_8 = 0;
  local_c = 0;
  puStack_48 = &LAB_00525a03;
  uStack_4c = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_4c;
  puStack_50 = (undefined1 *)0x525874;
  FUN_004bdb6c(*(undefined4 *)(param_1 + 0x330));
  puStack_50 = (undefined1 *)0x52587f;
  FUN_004618a4(*(undefined4 *)(param_1 + 0x30c));
  puStack_50 = (undefined1 *)0x52589e;
  (**(code **)(**(int **)(param_1 + 800) + 100))
            (*(int **)(param_1 + 800),899 < *(int *)(*(int *)PTR_DAT_00552a08 + 0x4c0));
  puStack_54 = &LAB_005259d1;
  uStack_58 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_58;
  puStack_50 = &stack0xfffffffc;
  cVar2 = (**(code **)(**(int **)(param_1 + 800) + 0x50))();
  if (cVar2 == '\0') {
    FUN_004047d4(&local_8,&DAT_00525a28);
  }
  else {
    FUN_004047d4(&local_8,&DAT_00525a1c);
  }
  local_24 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x33c);
  local_20 = 0xb;
  local_1c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x350);
  local_18 = 0;
  local_14 = local_8;
  local_10 = 0xb;
  FUN_0040aeac("%s\\general\\aif\\%dWRD%s",&local_24,2,&local_c);
  FUN_00404a58(&local_28,local_c,&DAT_00525a54);
  cVar2 = FUN_0040a2c8(local_28);
  if (cVar2 == '\0') {
    FUN_00404a58(&local_30,local_c,&DAT_00525a64);
    cVar2 = FUN_0040a2c8(local_30);
    if (cVar2 != '\0') {
      FUN_0052547c(param_1);
      FUN_00404a58(&local_34,local_c,&DAT_00525a64);
      FUN_004e35d8(*(undefined4 *)(param_1 + 0x344),local_34);
      FUN_004e3674(*(undefined4 *)(param_1 + 0x344),1);
      FUN_004e33d4(*(undefined4 *)(param_1 + 0x344),DAT_00525a6c);
    }
  }
  else {
    FUN_00404a58(&local_2c,local_c,&DAT_00525a54);
    FUN_004be108(*(undefined4 *)(param_1 + 0x330),local_2c);
    FUN_005254b8(param_1,*(undefined4 *)(param_1 + 0x330));
  }
  puVar1 = puStack_44;
  *in_FS_OFFSET = uStack_58;
  *in_FS_OFFSET = uStack_4c;
  puStack_44 = &LAB_00525a0a;
  puStack_48 = (undefined1 *)0x5259f5;
  FUN_00404760(&local_34,4,puVar1);
  puStack_48 = (undefined1 *)0x525a02;
  FUN_00404760(&local_c,2);
  return;
}


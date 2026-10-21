/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ShoppingEasy.EtStateList1ShowItemEntry at 0x005215b0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ShoppingEasy__EtStateList1ShowItemEntry(int param_1)

{
  undefined4 uVar1;
  int iVar2;
  undefined4 *in_FS_OFFSET;
  undefined4 uVar3;
  undefined4 *puVar4;
  undefined4 uStack_34;
  undefined1 *puStack_30;
  undefined1 *puStack_2c;
  undefined4 local_1c;
  undefined4 local_18;
  undefined4 local_14;
  undefined1 local_10;
  undefined4 local_c;
  undefined1 local_8;
  
  puStack_2c = &stack0xfffffffc;
  local_18 = 0;
  local_1c = 0;
  puStack_30 = &LAB_0052168a;
  uStack_34 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_34;
  iVar2 = *(int *)(param_1 + 0x470) + 1;
  if (iVar2 == *(int *)(param_1 + 0x474)) {
    uVar1 = *(undefined4 *)(param_1 + 0x478);
    puStack_2c = &stack0xfffffffc;
  }
  else {
    uVar1 = FUN_004de2a4(param_1 + 0x468,2);
  }
  *(undefined4 *)(param_1 + 0x400 + iVar2 * 4) = uVar1;
  local_14 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_10 = 0xb;
  local_8 = 0;
  puVar4 = &local_14;
  uVar3 = 1;
  local_c = uVar1;
  FUN_00409cdc(iVar2,&local_1c);
  FUN_00404a58(&local_18,&DAT_005216a0,local_1c,uVar3);
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x3a0),local_18,"%s\\Shopping\\SmallImages\\%d.png");
  FUN_004618a4(*(undefined4 *)(param_1 + 0x3f0 + iVar2 * 4));
  FUN_00403b3c(param_1,&DAT_005216d8,uVar1);
  *in_FS_OFFSET = 3;
  FUN_00404760(&local_1c,2,puVar4,&LAB_00521691);
  return;
}


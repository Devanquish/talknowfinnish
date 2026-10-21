/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_FoodEasy.EtStateList1ShowPotEntry at 0x00502564.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_FoodEasy__EtStateList1ShowPotEntry(int *param_1)

{
  int iVar1;
  undefined4 *in_FS_OFFSET;
  undefined4 uVar2;
  undefined4 in_stack_ffffffc0;
  undefined4 uStack_38;
  undefined1 *puStack_34;
  undefined1 *puStack_30;
  undefined4 local_24;
  undefined1 local_20;
  undefined4 local_1c;
  undefined4 local_18;
  undefined4 local_14;
  undefined1 local_10;
  int local_c;
  undefined1 local_8;
  
  puStack_30 = &stack0xfffffffc;
  local_18 = 0;
  local_1c = 0;
  puStack_34 = &LAB_005026cd;
  uStack_38 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_38;
  FUN_0046189c(param_1[0xc5]);
  FUN_0046189c(param_1[0xc6]);
  (**(code **)(*param_1 + 0x88))();
  iVar1 = param_1[0x109];
  *(undefined4 *)(iVar1 + 0x78) = 500;
  (**(code **)(*param_1 + 0x44))(param_1,&local_14);
  FUN_004b21bc(iVar1,param_1,&local_14);
  iVar1 = 1;
  do {
    FUN_0046189c(param_1[iVar1 + 0x109]);
    FUN_0046189c(param_1[iVar1 + 0x10d]);
    iVar1 = iVar1 + 1;
  } while (iVar1 != 5);
  FUN_0046189c(param_1[0xfc]);
  iVar1 = 1;
  do {
    FUN_0046189c(param_1[iVar1 + 0x11f]);
    local_14 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
    local_10 = 0xb;
    local_c = param_1[iVar1 + 0x133];
    local_8 = 0;
    uStack_38 = 1;
    FUN_00409cdc(iVar1,&local_1c);
    FUN_00404a58(&local_18,&DAT_005026e4,local_1c);
    FUN_004e1de0(param_1[0xe8],local_18,"%s\\Food\\SmallImages\\FD%d.png");
    FUN_004618a4(param_1[iVar1 + 0x129]);
    iVar1 = iVar1 + 1;
  } while (iVar1 != 0xb);
  local_24 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_20 = 0xb;
  uVar2 = 0;
  FUN_004e1de0(param_1[0xe8],"Background","%s\\Food\\Easy\\CauldronBG.png",0,&local_24);
  FUN_004618a4(param_1[0xfd]);
  FUN_004b26d8(param_1[0x109]);
  *in_FS_OFFSET = uVar2;
  FUN_00404760(&local_1c,2,in_stack_ffffffc0,&LAB_005026d4);
  return;
}


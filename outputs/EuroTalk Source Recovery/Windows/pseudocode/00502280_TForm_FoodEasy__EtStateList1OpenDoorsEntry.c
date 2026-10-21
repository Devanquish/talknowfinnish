/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_FoodEasy.EtStateList1OpenDoorsEntry at 0x00502280.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_FoodEasy__EtStateList1OpenDoorsEntry(int param_1,undefined4 param_2,undefined4 param_3)

{
  undefined1 *puVar1;
  undefined4 *in_FS_OFFSET;
  undefined4 uVar2;
  undefined1 *puStack_2c;
  undefined1 *puStack_28;
  undefined1 *puStack_24;
  undefined4 local_1c;
  undefined4 local_18;
  undefined4 local_14;
  undefined1 local_10;
  undefined4 local_c;
  undefined1 local_8;
  
  puStack_24 = &stack0xfffffffc;
  local_18 = 0;
  local_1c = 0;
  puStack_28 = &LAB_00502332;
  puStack_2c = (undefined1 *)*in_FS_OFFSET;
  *in_FS_OFFSET = &puStack_2c;
  local_14 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_10 = 0xb;
  local_c = *(undefined4 *)(param_1 + 0x50c);
  local_8 = 0;
  uVar2 = 1;
  FUN_00409cdc(*(undefined4 *)(param_1 + 0x388),&local_1c,param_3,1,&local_14);
  FUN_00404a58(&local_18,"Shelf",local_1c);
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x3a0),local_18,"%s\\Food\\Easy\\Shelf\\FD%dshel.png");
  FUN_004a6bd4(*(undefined4 *)(param_1 + 0x35c),500,*(undefined4 *)(param_1 + 0x3f0),DAT_00502378,4,
               0);
  puVar1 = puStack_2c;
  *in_FS_OFFSET = uVar2;
  puStack_2c = &LAB_00502339;
  FUN_00404760(&local_1c,2,puVar1);
  return;
}


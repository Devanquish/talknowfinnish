/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_RecordsPrint.FormCreate at 0x00526b60.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_RecordsPrint__FormCreate(int param_1)

{
  undefined4 *in_FS_OFFSET;
  undefined4 uVar1;
  undefined4 uVar2;
  undefined1 *puVar3;
  undefined4 uStack_30;
  undefined1 *puStack_2c;
  undefined1 *puStack_28;
  undefined4 local_20;
  undefined1 local_1c;
  undefined4 local_18;
  undefined1 local_14;
  undefined4 local_10;
  undefined1 local_c;
  undefined4 local_8;
  
  puStack_28 = &stack0xfffffffc;
  puVar3 = &stack0xfffffffc;
  local_8 = 0;
  puStack_2c = &LAB_00526c9b;
  uStack_30 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_30;
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x300),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  uVar2 = 0xffffffff;
  FUN_00548f00(*(undefined4 *)PTR_DAT_00552a08,&local_8);
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),"Source",local_8,uVar2,puVar3);
  local_18 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x340);
  local_14 = 0xb;
  local_10 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x34c);
  local_c = 0;
  uVar1 = 1;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),"Target","%s\\general\\learn%d.png",1,&local_18);
  local_20 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x33c);
  local_1c = 0xb;
  uVar2 = 0;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),"Title","%s\\general\\printhd.png",0,&local_20);
  *(undefined4 *)(param_1 + 0x350) = *(undefined4 *)(*(int *)(param_1 + 0x314) + 0x44);
  *(undefined4 *)(param_1 + 0x354) = *(undefined4 *)(*(int *)(param_1 + 0x318) + 0x44);
  *(undefined4 *)(param_1 + 0x358) = *(undefined4 *)(*(int *)(param_1 + 0x31c) + 0x44);
  *(undefined4 *)(param_1 + 0x35c) = *(undefined4 *)(*(int *)(param_1 + 800) + 0x44);
  *(undefined4 *)(param_1 + 0x360) = *(undefined4 *)(*(int *)(param_1 + 0x324) + 0x44);
  *(undefined4 *)(param_1 + 0x364) = *(undefined4 *)(*(int *)(param_1 + 0x328) + 0x44);
  *in_FS_OFFSET = uVar2;
  FUN_0040473c(&local_8,uVar2,uVar1,&LAB_00526ca2);
  return;
}


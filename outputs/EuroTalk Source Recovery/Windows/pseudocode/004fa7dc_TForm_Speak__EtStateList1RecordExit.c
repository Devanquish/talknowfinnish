/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Speak.EtStateList1RecordExit at 0x004fa7dc.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Speak__EtStateList1RecordExit(int param_1)

{
  int iVar1;
  undefined1 *puVar2;
  undefined4 *in_FS_OFFSET;
  undefined4 uVar3;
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
  local_8 = 0;
  puStack_2c = &LAB_004fa8a4;
  uStack_30 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_30;
  iVar1 = *(int *)PTR_DAT_00552da0;
  *(undefined4 *)(iVar1 + 0xdc) = *(undefined4 *)PTR_DAT_00552a08;
  *(code **)(iVar1 + 0xd8) = FUN_00543860;
  FUN_0046189c(*(undefined4 *)(param_1 + 0x398));
  FUN_0046189c(*(undefined4 *)(param_1 + 900));
  local_10 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x398);
  local_c = 0xb;
  FUN_0040aeac("%s\\UserRecord",&local_10,0,&local_8);
  FUN_004de024(local_8);
  uVar3 = 1;
  local_20 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x398);
  local_1c = 0xb;
  local_18 = *(undefined4 *)(param_1 + 0x3e4);
  local_14 = 0;
  FUN_004e87c8(param_1,"%s\\UserRecord\\User%d.wav",&local_20);
  puVar2 = puStack_2c;
  *in_FS_OFFSET = uVar3;
  puStack_2c = &LAB_004fa8ab;
  uStack_30 = 0x4fa8a3;
  FUN_0040473c(&local_8,uVar3,puVar2);
  return;
}


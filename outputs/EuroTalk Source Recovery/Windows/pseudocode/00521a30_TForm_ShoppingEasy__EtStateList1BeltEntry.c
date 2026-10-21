/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ShoppingEasy.EtStateList1BeltEntry at 0x00521a30.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ShoppingEasy__EtStateList1BeltEntry(int param_1,undefined4 param_2,undefined4 param_3)

{
  int iVar1;
  int iVar2;
  int iVar3;
  undefined1 *puVar4;
  undefined4 *in_FS_OFFSET;
  undefined4 uVar5;
  undefined1 *puStack_34;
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
  puStack_30 = &LAB_00521b18;
  puStack_34 = (undefined1 *)*in_FS_OFFSET;
  *in_FS_OFFSET = &puStack_34;
  local_14 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_10 = 0xb;
  local_c = *(undefined4 *)(param_1 + 0x478);
  local_8 = 0;
  uVar5 = 1;
  FUN_00409cdc(*(undefined4 *)(param_1 + 0x388),&local_1c,param_3,1,&local_14);
  FUN_00404a58(&local_18,"Shelf",local_1c);
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x3a0),local_18,"%s\\Shopping\\Easy\\Conveyor\\Small%d.png"
              );
  iVar1 = *(int *)(param_1 + 0x438 + *(int *)(param_1 + 0x388) * 4);
  iVar2 = *(int *)(iVar1 + 0x40);
  FUN_00460ad4(iVar1,-*(int *)(iVar1 + 0x48));
  iVar1 = *(int *)(*(int *)(param_1 + 0x438 + *(int *)(param_1 + 0x388) * 4) + 0x40);
  FUN_004618a4();
  iVar3 = *(int *)(param_1 + 0x438 + *(int *)(param_1 + 0x388) * 4);
  FUN_004a6a8c(*(undefined4 *)(param_1 + 0x35c),iVar2 - iVar1,iVar3,*(undefined4 *)(iVar3 + 0x44),
               iVar2);
  puVar4 = puStack_34;
  *in_FS_OFFSET = uVar5;
  puStack_34 = &LAB_00521b1f;
  FUN_00404760(&local_1c,2,puVar4);
  return;
}


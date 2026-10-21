/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_WordsEasy.EtStateList1ShowWordEntry at 0x00500724.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_WordsEasy__EtStateList1ShowWordEntry(int param_1)

{
  int iVar1;
  undefined4 uVar2;
  int iVar3;
  int iVar4;
  undefined4 local_38;
  undefined1 *local_34;
  undefined4 local_30;
  undefined1 local_2c;
  undefined4 local_28;
  undefined1 local_24;
  undefined4 local_20;
  undefined1 local_1c;
  undefined4 local_18;
  undefined1 local_14;
  
  iVar1 = *(int *)(param_1 + 0x420);
  iVar4 = iVar1 + 1;
  if (iVar4 == *(int *)(param_1 + 0x424)) {
    uVar2 = *(undefined4 *)(param_1 + 0x428);
  }
  else {
    local_34 = (undefined1 *)0x500754;
    uVar2 = FUN_004de2a4(param_1 + 0x418,2);
  }
  *(undefined4 *)(param_1 + 0x3f0 + iVar4 * 4) = uVar2;
  local_34 = (undefined1 *)0x50076d;
  iVar3 = FUN_004de2a4(param_1 + 0x41c,1);
  *(undefined4 *)(param_1 + 0x3f0 + (iVar3 + 4) * 4) = uVar2;
  local_30 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x33c);
  local_2c = 0xb;
  local_28 = *(undefined4 *)(param_1 + 0x43c);
  local_24 = 0xb;
  local_20 = *(undefined4 *)(param_1 + 0x43c);
  local_1c = 0xb;
  local_14 = 0;
  local_38 = 3;
  local_34 = (undefined1 *)&local_30;
  local_18 = uVar2;
  FUN_004e1d50(*(undefined4 *)(param_1 + 0x3a0),iVar1 + 2,"%s\\%s\\%s%d.PNG");
  FUN_0049d250(*(undefined4 *)(*(int *)(param_1 + 0x3d0 + (iVar3 + 4) * 4) + 0x224),iVar1 + 2);
  local_38 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_34 = (undefined1 *)CONCAT31(local_34._1_3_,0xb);
  local_30 = *(undefined4 *)(param_1 + 0x438);
  local_2c = 0xb;
  local_28 = *(undefined4 *)(param_1 + 0x43c);
  local_24 = 0xb;
  local_1c = 0;
  local_20 = uVar2;
  FUN_004e1d50(*(undefined4 *)(param_1 + 0x3a0),1,"%s\\%s\\%s%d.png",3,&local_38);
  FUN_004618a4(*(undefined4 *)(param_1 + 0x3d0 + iVar4 * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x3a8));
  FUN_00403b3c(param_1,*(undefined4 *)(param_1 + 0x43c),uVar2,1);
  return;
}


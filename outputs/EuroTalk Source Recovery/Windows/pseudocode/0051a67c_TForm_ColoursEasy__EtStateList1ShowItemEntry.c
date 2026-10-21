/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ColoursEasy.EtStateList1ShowItemEntry at 0x0051a67c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ColoursEasy__EtStateList1ShowItemEntry(int param_1)

{
  int iVar1;
  undefined4 uVar2;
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
  puStack_30 = &LAB_0051a761;
  uStack_34 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_34;
  iVar1 = FUN_004de2a4(param_1 + 0x408,1);
  if (iVar1 == *(int *)(param_1 + 0x410)) {
    uVar2 = *(undefined4 *)(param_1 + 0x414);
  }
  else {
    uVar2 = FUN_004de2a4(param_1 + 0x404,2);
  }
  *(undefined4 *)(param_1 + 0x3ec + iVar1 * 4) = uVar2;
  local_14 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_10 = 0xb;
  local_8 = 0;
  puVar4 = &local_14;
  uVar3 = 1;
  local_c = uVar2;
  FUN_00409cdc(iVar1,&local_1c);
  FUN_00404a58(&local_18,&DAT_0051a778,local_1c,uVar3);
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x3a0),local_18,"%s\\Colours\\Easy\\Colours\\CO%d.png");
  FUN_004618a4(*(undefined4 *)(param_1 + 0x3bc + iVar1 * 4));
  FUN_00403b3c(param_1,&DAT_0051a7b0,uVar2);
  *in_FS_OFFSET = 3;
  FUN_00404760(&local_1c,2,puVar4,&LAB_0051a768);
  return;
}


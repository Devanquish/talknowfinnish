/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_WordsHard.EtStateList1ShowImageEntry at 0x004ff2ec.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_WordsHard__EtStateList1ShowImageEntry(int param_1)

{
  undefined1 *puVar1;
  int iVar2;
  undefined4 *in_FS_OFFSET;
  undefined4 uVar3;
  undefined4 *puVar4;
  undefined1 *puStack_44;
  undefined1 *puStack_40;
  undefined1 *puStack_3c;
  undefined4 local_2c;
  undefined4 local_28;
  undefined4 local_24;
  undefined1 local_20;
  undefined4 local_1c;
  undefined1 local_18;
  undefined4 local_14;
  undefined1 local_10;
  undefined4 local_c;
  undefined1 local_8;
  
  puStack_3c = &stack0xfffffffc;
  local_28 = 0;
  local_2c = 0;
  puStack_40 = &LAB_004ff3cc;
  puStack_44 = (undefined1 *)*in_FS_OFFSET;
  *in_FS_OFFSET = &puStack_44;
  iVar2 = *(int *)(param_1 + 0x438) + 1;
  if (iVar2 == *(int *)(param_1 + 0x43c)) {
    local_c = *(undefined4 *)(param_1 + 0x440);
    puStack_3c = &stack0xfffffffc;
  }
  else {
    local_c = FUN_004de2a4(param_1 + 0x434,2);
  }
  *(undefined4 *)(param_1 + 0x404 + iVar2 * 4) = local_c;
  local_24 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_20 = 0xb;
  local_1c = *(undefined4 *)(param_1 + 0x450);
  local_18 = 0xb;
  local_14 = *(undefined4 *)(param_1 + 0x454);
  local_10 = 0xb;
  local_8 = 0;
  puVar4 = &local_24;
  uVar3 = 3;
  FUN_00409cdc(iVar2,&local_2c);
  FUN_00404a58(&local_28,"Image",local_2c,uVar3,puVar4);
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x3a0),local_28,"%s\\%s\\%s%d.png");
  FUN_004618a4(*(undefined4 *)(param_1 + 0x3dc + iVar2 * 4));
  puVar1 = puStack_44;
  *in_FS_OFFSET = uVar3;
  puStack_44 = &LAB_004ff3d3;
  FUN_00404760(&local_2c,2,puVar1);
  return;
}


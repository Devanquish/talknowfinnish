/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CountriesHard.EtStateList1StartQuestionEntry at 0x0051f508.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CountriesHard__EtStateList1StartQuestionEntry(int param_1)

{
  undefined1 *puVar1;
  int iVar2;
  undefined4 uVar3;
  undefined4 *in_FS_OFFSET;
  undefined4 *puVar4;
  undefined1 *puStack_38;
  undefined1 *puStack_34;
  undefined1 *puStack_30;
  undefined4 local_20;
  undefined4 local_1c;
  undefined4 local_18;
  undefined1 local_14;
  undefined4 local_10;
  undefined1 local_c;
  undefined4 local_8;
  
  puStack_30 = &stack0xfffffffc;
  local_1c = 0;
  local_20 = 0;
  local_8 = 0;
  puStack_34 = &LAB_0051f676;
  puStack_38 = (undefined1 *)*in_FS_OFFSET;
  *in_FS_OFFSET = &puStack_38;
  iVar2 = FUN_00404a0c(*(undefined4 *)(param_1 + 0x450));
  if (iVar2 < 2) {
    FUN_00404c6c("0102030405060708091011121314151617181920212223242526272829303132333435363738394041424344454647484950"
                 ,1,0x30,param_1 + 0x450);
  }
  FUN_00404c6c("0102030405060708091011121314151617181920212223242526272829303132333435363738394041424344454647484950"
               ,1,0x30,param_1 + 0x454);
  iVar2 = FUN_004032c0(4);
  *(int *)(param_1 + 0x458) = iVar2 + 1;
  uVar3 = FUN_005491f8(*(undefined4 *)PTR_DAT_00552a08,param_1 + 0x450,8);
  *(undefined4 *)(param_1 + 0x45c) = uVar3;
  *(undefined1 *)(param_1 + 0x46d) = 0;
  uVar3 = 0x51f5c1;
  FUN_004de2f8(param_1 + 0x454,*(int *)(param_1 + 0x45c) * 2 + -1,2,&local_8);
  iVar2 = 1;
  do {
    if (iVar2 == *(int *)(param_1 + 0x458)) {
      local_10 = *(undefined4 *)(param_1 + 0x45c);
    }
    else {
      local_10 = FUN_004de2a4(param_1 + 0x454,2);
    }
    *(undefined4 *)(param_1 + 0x414 + iVar2 * 4) = local_10;
    local_18 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
    local_14 = 0xb;
    local_c = 0;
    puVar4 = &local_18;
    puStack_38 = (undefined1 *)0x1;
    FUN_00409cdc(iVar2,&local_20);
    FUN_00404a58(&local_1c,&DAT_0051f6fc,local_20,uVar3,puVar4);
    FUN_004e1de0(*(undefined4 *)(param_1 + 0x3a0),local_1c,"%s\\Countries\\Images\\CY%d.png");
    FUN_004618a4(*(undefined4 *)(param_1 + 0x3f4 + iVar2 * 4));
    puVar1 = puStack_38;
    iVar2 = iVar2 + 1;
  } while (iVar2 != 5);
  *in_FS_OFFSET = puStack_38;
  puStack_38 = &LAB_0051f67d;
  FUN_00404760(&local_20,2,puVar1);
  FUN_0040473c(&local_8);
  return;
}


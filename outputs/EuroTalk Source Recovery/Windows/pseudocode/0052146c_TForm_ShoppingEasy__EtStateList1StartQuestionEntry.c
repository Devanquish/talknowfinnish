/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ShoppingEasy.EtStateList1StartQuestionEntry at 0x0052146c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ShoppingEasy__EtStateList1StartQuestionEntry(int param_1)

{
  undefined1 *puVar1;
  int iVar2;
  undefined4 uVar3;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_18;
  undefined1 *puStack_14;
  undefined1 *puStack_10;
  undefined4 local_8;
  
  puStack_10 = &stack0xfffffffc;
  local_8 = 0;
  puStack_14 = &LAB_00521535;
  uStack_18 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_18;
  iVar2 = FUN_00404a0c(*(undefined4 *)(param_1 + 0x464));
  if (iVar2 < 2) {
    FUN_00404c6c("0102030405060708091011121314151617181920212223242526272829303132333435363738394041424344454647484950"
                 ,1,0x52,param_1 + 0x464);
  }
  FUN_00404c6c("0102030405060708091011121314151617181920212223242526272829303132333435363738394041424344454647484950"
               ,1,0x52,param_1 + 0x468);
  iVar2 = FUN_004032c0(4);
  *(int *)(param_1 + 0x474) = iVar2 + 1;
  uVar3 = FUN_005491f8(*(undefined4 *)PTR_DAT_00552a08,param_1 + 0x464,7);
  *(undefined4 *)(param_1 + 0x478) = uVar3;
  *(undefined1 *)(param_1 + 0x489) = 0;
  FUN_004de2f8(param_1 + 0x468,*(int *)(param_1 + 0x478) * 2 + -1,2,&local_8);
  puVar1 = puStack_10;
  *(undefined4 *)(param_1 + 0x470) = 0;
  *in_FS_OFFSET = uStack_18;
  puStack_10 = &LAB_0052153c;
  puStack_14 = (undefined1 *)0x521534;
  FUN_0040473c(&local_8,uStack_18,puVar1);
  return;
}


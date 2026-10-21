/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_WordsHard.EtStateList1StartQuestionEntry at 0x004ff138.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_WordsHard__EtStateList1StartQuestionEntry(int param_1)

{
  int iVar1;
  undefined4 uVar2;
  int iVar3;
  int iVar4;
  int *in_FS_OFFSET;
  undefined4 *puVar5;
  undefined4 *in_stack_ffffffcc;
  int iStack_2c;
  undefined1 *puStack_28;
  undefined1 *puStack_24;
  undefined4 local_14;
  undefined4 local_10;
  undefined4 local_c;
  undefined4 local_8;
  
  puStack_24 = &stack0xfffffffc;
  local_8 = 0;
  local_c = 0;
  local_10 = 0;
  local_14 = 0;
  puStack_28 = &LAB_004ff26b;
  iStack_2c = *in_FS_OFFSET;
  *in_FS_OFFSET = (int)&iStack_2c;
  iVar1 = FUN_00404a0c(*(undefined4 *)(param_1 + 0x430));
  if (iVar1 < 2) {
    in_stack_ffffffcc = &local_8;
    FUN_004fef0c(param_1,
                 "0102030405060708091011121314151617181920212223242526272829303132333435363738394041424344454647484950"
                 ,*(undefined4 *)(param_1 + 0x45c),in_stack_ffffffcc,
                 *(undefined4 *)(param_1 + 0x458));
    FUN_00404790(param_1 + 0x430,local_8);
  }
  puVar5 = &local_c;
  FUN_004fef0c(param_1,
               "0102030405060708091011121314151617181920212223242526272829303132333435363738394041424344454647484950"
               ,*(undefined4 *)(param_1 + 0x45c),puVar5,*(undefined4 *)(param_1 + 0x458));
  FUN_00404790(param_1 + 0x434,local_c);
  iVar1 = FUN_004032c0(10);
  *(int *)(param_1 + 0x43c) = iVar1 + 1;
  uVar2 = FUN_005491f8(*(undefined4 *)PTR_DAT_00552a08,param_1 + 0x430,
                       *(undefined1 *)(param_1 + 0x467));
  *(undefined4 *)(param_1 + 0x440) = uVar2;
  *(undefined1 *)(param_1 + 0x468) = 0;
  iVar1 = *(int *)(param_1 + 0x45c);
  if (-1 < iVar1 + -1) {
    iVar4 = 0;
    do {
      FUN_00404c6c(*(undefined4 *)(param_1 + 0x434),iVar4 * 2 + 1,2,&local_10);
      iVar3 = FUN_00409efc(local_10);
      if (iVar3 == *(int *)(param_1 + 0x440)) {
        FUN_004de2f8(param_1 + 0x434,iVar4 * 2 + 1,2,&local_14);
        break;
      }
      iVar4 = iVar4 + 1;
      iVar1 = iVar1 + -1;
    } while (iVar1 != 0);
  }
  *(undefined4 *)(param_1 + 0x438) = 0;
  *in_FS_OFFSET = (int)puVar5;
  FUN_00404760(&local_14,4,in_stack_ffffffcc,&LAB_004ff272);
  return;
}


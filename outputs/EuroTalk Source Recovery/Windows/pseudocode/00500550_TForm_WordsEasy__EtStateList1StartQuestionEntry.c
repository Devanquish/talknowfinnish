/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_WordsEasy.EtStateList1StartQuestionEntry at 0x00500550.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_WordsEasy__EtStateList1StartQuestionEntry(int param_1)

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
  puStack_28 = &LAB_00500693;
  iStack_2c = *in_FS_OFFSET;
  *in_FS_OFFSET = (int)&iStack_2c;
  iVar1 = FUN_00404a0c(*(undefined4 *)(param_1 + 0x414));
  if (iVar1 < 2) {
    in_stack_ffffffcc = &local_8;
    FUN_00500254(param_1,
                 "0102030405060708091011121314151617181920212223242526272829303132333435363738394041424344454647484950"
                 ,*(undefined4 *)(param_1 + 0x444),in_stack_ffffffcc,
                 *(undefined4 *)(param_1 + 0x440));
    FUN_00404790(param_1 + 0x414,local_8);
  }
  puVar5 = &local_c;
  FUN_00500254(param_1,
               "0102030405060708091011121314151617181920212223242526272829303132333435363738394041424344454647484950"
               ,*(undefined4 *)(param_1 + 0x444),puVar5,*(undefined4 *)(param_1 + 0x440));
  FUN_00404790(param_1 + 0x418,local_c);
  iVar1 = FUN_004032c0(4);
  *(int *)(param_1 + 0x424) = iVar1 + 1;
  uVar2 = FUN_005491f8(*(undefined4 *)PTR_DAT_00552a08,param_1 + 0x414,
                       *(undefined1 *)(param_1 + 0x44f));
  *(undefined4 *)(param_1 + 0x428) = uVar2;
  *(undefined1 *)(param_1 + 0x44e) = 0;
  iVar1 = *(int *)(param_1 + 0x444);
  if (-1 < iVar1 + -1) {
    iVar4 = 0;
    do {
      FUN_00404c6c(*(undefined4 *)(param_1 + 0x418),iVar4 * 2 + 1,2,&local_10);
      iVar3 = FUN_00409efc(local_10);
      if (iVar3 == *(int *)(param_1 + 0x428)) {
        FUN_004de2f8(param_1 + 0x418,iVar4 * 2 + 1,2,&local_14);
        break;
      }
      iVar4 = iVar4 + 1;
      iVar1 = iVar1 + -1;
    } while (iVar1 != 0);
  }
  FUN_00404790(param_1 + 0x41c,&DAT_0050071c);
  *(undefined4 *)(param_1 + 0x420) = 0;
  *in_FS_OFFSET = (int)puVar5;
  FUN_00404760(&local_14,4,in_stack_ffffffcc,&LAB_0050069a);
  return;
}


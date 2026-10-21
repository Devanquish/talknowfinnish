/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_BodyEasy.EtStateList1StartQuestionEntry at 0x0051bde0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_BodyEasy__EtStateList1StartQuestionEntry(int param_1)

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
  puStack_14 = &LAB_0051bea9;
  uStack_18 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_18;
  iVar2 = FUN_00404a0c(*(undefined4 *)(param_1 + 0x47c));
  if (iVar2 < 2) {
    FUN_00404c6c("0102030405060708091011121314151617181920212223242526272829303132333435363738394041424344454647484950"
                 ,1,0x14,param_1 + 0x47c);
  }
  FUN_00404c6c("0102030405060708091011121314151617181920212223242526272829303132333435363738394041424344454647484950"
               ,1,0x14,param_1 + 0x480);
  iVar2 = FUN_004032c0(4);
  *(int *)(param_1 + 0x48c) = iVar2 + 1;
  uVar3 = FUN_005491f8(*(undefined4 *)PTR_DAT_00552a08,param_1 + 0x47c,4);
  *(undefined4 *)(param_1 + 0x490) = uVar3;
  *(undefined1 *)(param_1 + 0x4a1) = 0;
  FUN_004de2f8(param_1 + 0x480,*(int *)(param_1 + 0x490) * 2 + -1,2,&local_8);
  puVar1 = puStack_10;
  *(undefined4 *)(param_1 + 0x488) = 0;
  *in_FS_OFFSET = uStack_18;
  puStack_10 = &LAB_0051beb0;
  puStack_14 = (undefined1 *)0x51bea8;
  FUN_0040473c(&local_8,uStack_18,puVar1);
  return;
}


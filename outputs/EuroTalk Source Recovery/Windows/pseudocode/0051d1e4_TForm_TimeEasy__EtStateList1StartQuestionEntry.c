/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_TimeEasy.EtStateList1StartQuestionEntry at 0x0051d1e4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_TimeEasy__EtStateList1StartQuestionEntry(int param_1)

{
  int iVar1;
  undefined1 *puVar2;
  int iVar3;
  undefined4 uVar4;
  int iVar5;
  uint uVar6;
  uint uVar7;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_20;
  undefined1 *puStack_1c;
  undefined1 *puStack_18;
  undefined4 local_8;
  
  puStack_18 = &stack0xfffffffc;
  local_8 = 0;
  puStack_1c = &LAB_0051d336;
  uStack_20 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_20;
  iVar3 = FUN_00404a0c(*(undefined4 *)(param_1 + 0x3e0));
  if (iVar3 < 2) {
    FUN_00404c6c("0102030405060708091011121314151617181920212223242526272829303132333435363738394041424344454647484950"
                 ,1,0x18,param_1 + 0x3e0);
  }
  FUN_00404c6c("0102030405060708091011121314151617181920212223242526272829303132333435363738394041424344454647484950"
               ,1,0x18,param_1 + 0x3e4);
  iVar3 = FUN_004032c0(4);
  *(int *)(param_1 + 0x3ec) = iVar3 + 1;
  uVar4 = FUN_005491f8(*(undefined4 *)PTR_DAT_00552a08,param_1 + 0x3e0,6);
  *(undefined4 *)(param_1 + 0x3f0) = uVar4;
  *(undefined1 *)(param_1 + 0x405) = 0;
  FUN_004de2f8(param_1 + 0x3e4,*(int *)(param_1 + 0x3f0) * 2 + -1,2,&local_8);
  iVar3 = 1;
  do {
    if (iVar3 == *(int *)(param_1 + 0x3ec)) {
      iVar5 = *(int *)(param_1 + 0x3f0);
    }
    else {
      iVar5 = FUN_004de2a4(param_1 + 0x3e4,2);
    }
    *(int *)(param_1 + 0x3cc + iVar3 * 4) = iVar5;
    iVar1 = *(int *)(param_1 + 0x35c);
    *(int *)(iVar1 + 0x14) = param_1;
    *(undefined1 **)(iVar1 + 0x10) = &LAB_0051d3b8;
    *(undefined4 *)(param_1 + 0x400) = 4;
    uVar4 = *(undefined4 *)(*(int *)(param_1 + 0x3bc + iVar3 * 4) + 0x22c);
    iVar1 = *(int *)(param_1 + 0x3bc + iVar3 * 4);
    uVar6 = *(int *)(iVar1 + 0x22c) + (iVar5 + -1) * -3;
    uVar7 = (int)uVar6 >> 0x1f;
    FUN_004a6bd4(*(undefined4 *)(param_1 + 0x35c),((uVar6 ^ uVar7) - uVar7) * 10,iVar1,
                 CONCAT31((int3)((uint)uVar4 >> 8),DAT_0051d3b4),(iVar5 + -1) * 3,uVar4);
    puVar2 = puStack_18;
    iVar3 = iVar3 + 1;
  } while (iVar3 != 5);
  *in_FS_OFFSET = uStack_20;
  puStack_18 = &LAB_0051d33d;
  puStack_1c = (undefined1 *)0x51d335;
  FUN_0040473c(&local_8,uStack_20,puVar2);
  return;
}


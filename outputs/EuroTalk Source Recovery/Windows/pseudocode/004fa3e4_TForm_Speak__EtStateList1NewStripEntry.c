/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Speak.EtStateList1NewStripEntry at 0x004fa3e4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Speak__EtStateList1NewStripEntry(int param_1)

{
  undefined1 *puVar1;
  int iVar2;
  undefined4 uVar3;
  int iVar4;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_38;
  undefined1 *puStack_34;
  undefined1 *puStack_30;
  undefined4 local_8;
  
  puStack_30 = &stack0xfffffffc;
  local_8 = 0;
  puStack_34 = &LAB_004fa535;
  uStack_38 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_38;
  iVar2 = FUN_00404a0c(*(undefined4 *)(param_1 + 0x3b4));
  if (iVar2 < *(int *)(param_1 + 0x3ac) * 2) {
    FUN_00404c6c("0102030405060708091011121314151617181920212223242526272829303132333435363738394041424344454647484950"
                 ,1,*(int *)(param_1 + 0x3f4) * 2,param_1 + 0x3b4);
    if (*(char *)(param_1 + 0x3fa) != '\0') {
      FUN_004de2f8(param_1 + 0x3b4,0x1f,4,&local_8);
    }
  }
  iVar2 = *(int *)(param_1 + 0x3ac);
  if (0 < iVar2) {
    iVar4 = 1;
    do {
      uVar3 = FUN_004de2a4(param_1 + 0x3b4,2);
      *(undefined4 *)(param_1 + 0x3b4 + iVar4 * 4) = uVar3;
      uStack_38 = 2;
      FUN_004e1d50(*(undefined4 *)(param_1 + 0x38c),iVar4 + 1,"%s\\%s%d.png");
      iVar4 = iVar4 + 1;
      iVar2 = iVar2 + -1;
    } while (iVar2 != 0);
  }
  *(undefined4 *)(param_1 + 0x3e0) = 0x7fffffff;
  FUN_004fa198(param_1,(*(int *)(param_1 + 0x3ac) + 1) * 0x7d + *(int *)(param_1 + 0x3b0));
  FUN_004a6c88(*(undefined4 *)(param_1 + 0x35c),*(int *)(param_1 + 0x3ac) * 0x32,
               *(undefined4 *)(param_1 + 0x394),
               CONCAT31((int3)((uint)*(undefined4 *)(param_1 + 0x3b0) >> 8),DAT_004fa5c8),
               &LAB_004fa1b8,param_1,*(undefined4 *)(param_1 + 0x3b0),
               *(undefined4 *)(param_1 + 0x3e0));
  puVar1 = puStack_30;
  *in_FS_OFFSET = uStack_38;
  puStack_30 = &LAB_004fa53c;
  puStack_34 = (undefined1 *)0x4fa534;
  FUN_0040473c(&local_8,uStack_38,puVar1);
  return;
}


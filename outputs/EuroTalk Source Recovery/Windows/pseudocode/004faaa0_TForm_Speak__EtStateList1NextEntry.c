/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Speak.EtStateList1NextEntry at 0x004faaa0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Speak__EtStateList1NextEntry(int param_1)

{
  int iVar1;
  
  *(int *)(param_1 + 0x3e4) = *(int *)(param_1 + 0x3e4) + 1;
  if (*(int *)(param_1 + 0x3e4) <= *(int *)(param_1 + 0x3ac)) {
    iVar1 = *(int *)(param_1 + 0x3e0) + 0x7d;
    FUN_004a6c88(*(undefined4 *)(param_1 + 0x35c),100,*(undefined4 *)(param_1 + 0x394),
                 CONCAT31((int3)((uint)iVar1 >> 8),DAT_004fab30),&LAB_004fa1b8,param_1,iVar1,
                 *(int *)(param_1 + 0x3e0));
    FUN_004f973c(*(undefined4 *)(param_1 + 0x388),*(undefined4 *)(param_1 + 1000));
    return;
  }
  FUN_004a6c88(*(undefined4 *)(param_1 + 0x35c),*(int *)(param_1 + 0x3ac) * 0x32,
               *(undefined4 *)(param_1 + 0x394),
               CONCAT31((int3)((uint)*(undefined4 *)(param_1 + 0x3b0) >> 8),DAT_004fab30),
               &LAB_004fa1b8,param_1,*(undefined4 *)(param_1 + 0x3b0),
               *(undefined4 *)(param_1 + 0x3e0));
  *(undefined1 *)(param_1 + 0x3ed) = 1;
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Speak.EtStateList1RecordEntry at 0x004fa6c0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Speak__EtStateList1RecordEntry(int param_1)

{
  int iVar1;
  
  *(undefined1 *)(param_1 + 0x3f8) = 1;
  FUN_00461284(*(undefined4 *)(param_1 + 0x374),0);
  FUN_00461284(*(undefined4 *)(param_1 + 0x378),0);
  FUN_00461284(*(undefined4 *)(param_1 + 0x37c),0);
  FUN_00461284(*(undefined4 *)(param_1 + 0x380),1);
  FUN_00461284(*(undefined4 *)(param_1 + 0x3a0),0);
  FUN_00461284(*(undefined4 *)(param_1 + 0x39c),0);
  iVar1 = FUN_004e7d00(param_1,*(undefined4 *)(param_1 + 0x3a4),
                       *(undefined4 *)(param_1 + 0x3b4 + *(int *)(param_1 + 0x3e4) * 4),
                       *(undefined1 *)(param_1 + 0x3f9));
  FUN_004e8358(param_1,(iVar1 * 0x96) % 100);
  FUN_004e87a0(param_1,(iVar1 * 0x96) / 100 + 1000);
  FUN_004618a4(*(undefined4 *)(param_1 + 0x398));
  iVar1 = *(int *)PTR_DAT_00552da0;
  *(int *)(iVar1 + 0xdc) = param_1;
  *(undefined1 **)(iVar1 + 0xd8) = &LAB_004fa788;
  return;
}


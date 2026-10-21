/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersHard.EtStateList1PopEntry at 0x00518b48.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersHard__EtStateList1PopEntry(int param_1)

{
  int iVar1;
  undefined4 local_c;
  undefined1 local_8;
  
  local_c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_8 = 0xb;
  FUN_004e8498(param_1,"%s\\numbers\\hard\\pop.wav",&local_c,0);
  FUN_004618a4(*(undefined4 *)(param_1 + 0x3a8));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x3ac));
  FUN_0046189c(*(undefined4 *)(param_1 + 0x3d4));
  iVar1 = *(int *)(param_1 + 0x3ac);
  FUN_004a6a8c(*(undefined4 *)(param_1 + 0x35c),0xfa,iVar1,-*(int *)(iVar1 + 0x4c),
               *(undefined4 *)(iVar1 + 0x40));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x428));
  FUN_004e86ac(param_1);
  return;
}


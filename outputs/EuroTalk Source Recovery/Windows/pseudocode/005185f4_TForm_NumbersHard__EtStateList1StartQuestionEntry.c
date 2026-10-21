/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersHard.EtStateList1StartQuestionEntry at 0x005185f4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersHard__EtStateList1StartQuestionEntry(int param_1)

{
  int iVar1;
  undefined4 uVar2;
  undefined4 local_c;
  undefined1 local_8;
  
  iVar1 = FUN_00404a0c(*(undefined4 *)(param_1 + 0x4f4));
  if (iVar1 < 2) {
    FUN_00404c6c("0102030405060708091011121314151617181920212223242526272829303132333435363738394041424344454647484950"
                 ,1,0x28,param_1 + 0x4f4);
  }
  uVar2 = FUN_005491f8(*(undefined4 *)PTR_DAT_00552a08,param_1 + 0x4f4,5);
  *(undefined4 *)(param_1 + 0x4f8) = uVar2;
  *(undefined1 *)(param_1 + 0x509) = 0;
  local_c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_8 = 0xb;
  FUN_004e8498(param_1,"%s\\numbers\\hard\\spin.wav",&local_c,0);
  FUN_004a6bd4(*(undefined4 *)(param_1 + 0x35c),100,*(undefined4 *)(param_1 + 0x428),DAT_00518738,1,
               0);
  FUN_004618a4(*(undefined4 *)(param_1 + 0x428));
  FUN_004e86ac(param_1);
  return;
}


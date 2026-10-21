/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersEasy.EtStateList1Safe3Entry at 0x0052365c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersEasy__EtStateList1Safe3Entry(int *param_1)

{
  int iVar1;
  undefined1 auStack_18 [16];
  
  iVar1 = param_1[0xf7];
  *(undefined4 *)(iVar1 + 0x78) = 500;
  (**(code **)(*param_1 + 0x44))(param_1,auStack_18);
  FUN_004b21bc(iVar1,param_1,auStack_18);
  FUN_0046189c(param_1[0xf0]);
  FUN_004b26d8(param_1[0xf7]);
  return;
}


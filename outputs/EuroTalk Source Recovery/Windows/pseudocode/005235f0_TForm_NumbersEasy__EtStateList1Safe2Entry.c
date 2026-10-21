/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersEasy.EtStateList1Safe2Entry at 0x005235f0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersEasy__EtStateList1Safe2Entry(int *param_1)

{
  int iVar1;
  int iVar2;
  undefined1 auStack_1c [16];
  
  iVar1 = param_1[0xf7];
  *(undefined4 *)(iVar1 + 0x78) = 2000;
  (**(code **)(*param_1 + 0x44))(param_1,auStack_1c);
  FUN_004b21bc(iVar1,param_1,auStack_1c);
  iVar1 = param_1[0xe1];
  if (0 < iVar1) {
    iVar2 = 1;
    do {
      FUN_0046189c(param_1[iVar2 + 0x109]);
      iVar2 = iVar2 + 1;
      iVar1 = iVar1 + -1;
    } while (iVar1 != 0);
  }
  FUN_004a653c(param_1[0xf0],6);
  FUN_004b26d8(param_1[0xf7]);
  return;
}


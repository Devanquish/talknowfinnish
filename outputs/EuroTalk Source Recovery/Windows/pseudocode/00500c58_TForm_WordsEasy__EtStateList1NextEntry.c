/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_WordsEasy.EtStateList1NextEntry at 0x00500c58.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_WordsEasy__EtStateList1NextEntry(int *param_1)

{
  int iVar1;
  undefined1 auStack_18 [16];
  
  FUN_004fae84(param_1,param_1[0xe2] + 1);
  if (param_1[0xe2] < 0xb) {
    FUN_004e34e8(param_1[0xc5]);
    FUN_0046189c(param_1[0xc5]);
    (**(code **)(*param_1 + 0x88))();
    iVar1 = param_1[0xf4];
    *(undefined4 *)(iVar1 + 0x78) = 500;
    (**(code **)(*param_1 + 0x44))(param_1,auStack_18);
    FUN_004b21bc(iVar1,param_1,auStack_18);
    iVar1 = 1;
    do {
      FUN_0046189c(param_1[iVar1 + 0xf4]);
      iVar1 = iVar1 + 1;
    } while (iVar1 != 9);
    FUN_0046189c(param_1[0xea]);
    FUN_0046189c(param_1[0xef]);
    FUN_004b26d8(param_1[0xf4]);
    FUN_004618a4(param_1[0xc6]);
    (**(code **)(*param_1 + 0x88))();
    FUN_004e7fdc(param_1,1);
    FUN_004f973c(param_1[0xe9],"StartQuestion");
  }
  return;
}


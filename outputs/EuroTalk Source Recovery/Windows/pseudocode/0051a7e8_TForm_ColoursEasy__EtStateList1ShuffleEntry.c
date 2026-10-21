/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ColoursEasy.EtStateList1ShuffleEntry at 0x0051a7e8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ColoursEasy__EtStateList1ShuffleEntry(int param_1)

{
  int iVar1;
  int iVar2;
  
  FUN_0046189c(*(undefined4 *)(param_1 + 0x3b8));
  *(undefined4 *)(param_1 + 0x420) = *(undefined4 *)(param_1 + 0x414);
  FUN_00404790(param_1 + 0x408,&DAT_0051a860);
  iVar2 = 1;
  do {
    iVar1 = FUN_004de2a4(param_1 + 0x408,1);
    FUN_004a6a8c(*(undefined4 *)(param_1 + 0x35c),0xfa,*(undefined4 *)(param_1 + 0x3bc + iVar2 * 4),
                 *(undefined4 *)(param_1 + 0x3cc + iVar1 * 8),
                 *(undefined4 *)(param_1 + 0x3c8 + iVar1 * 8));
    iVar2 = iVar2 + 1;
  } while (iVar2 != 5);
  return;
}


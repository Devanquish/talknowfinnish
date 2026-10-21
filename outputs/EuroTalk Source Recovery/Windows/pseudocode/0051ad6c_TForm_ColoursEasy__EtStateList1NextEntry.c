/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ColoursEasy.EtStateList1NextEntry at 0x0051ad6c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ColoursEasy__EtStateList1NextEntry(int param_1)

{
  int iVar1;
  
  FUN_0046189c(*(undefined4 *)(param_1 + 0x3bc));
  iVar1 = 1;
  do {
    FUN_0046189c(*(undefined4 *)(param_1 + 0x3bc + iVar1 * 4));
    FUN_00460ad4(*(undefined4 *)(param_1 + 0x3bc + iVar1 * 4),
                 *(undefined4 *)(param_1 + 0x3c8 + iVar1 * 8));
    FUN_00460af8(*(undefined4 *)(param_1 + 0x3bc + iVar1 * 4),
                 *(undefined4 *)(param_1 + 0x3cc + iVar1 * 8));
    iVar1 = iVar1 + 1;
  } while (iVar1 != 5);
  return;
}


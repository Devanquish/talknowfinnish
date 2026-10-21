/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ShoppingEasy.EtStateList1NextEntry at 0x00521c20.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ShoppingEasy__EtStateList1NextEntry(int param_1)

{
  int iVar1;
  
  iVar1 = 1;
  do {
    FUN_0046189c(*(undefined4 *)(param_1 + 0x3f0 + iVar1 * 4));
    FUN_00460ad4(*(undefined4 *)(param_1 + 0x3f0 + iVar1 * 4),
                 *(undefined4 *)(param_1 + 0x40c + iVar1 * 8));
    FUN_00460af8(*(undefined4 *)(param_1 + 0x3f0 + iVar1 * 4),
                 *(undefined4 *)(param_1 + 0x410 + iVar1 * 8));
    FUN_00460b20(*(undefined4 *)(param_1 + 0x3f0 + iVar1 * 4),*(undefined4 *)(param_1 + 0x434));
    FUN_00460b44(*(undefined4 *)(param_1 + 0x3f0 + iVar1 * 4),*(undefined4 *)(param_1 + 0x438));
    iVar1 = iVar1 + 1;
  } while (iVar1 != 5);
  return;
}


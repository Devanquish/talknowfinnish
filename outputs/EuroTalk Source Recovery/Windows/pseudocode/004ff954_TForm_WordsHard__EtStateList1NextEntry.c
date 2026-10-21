/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_WordsHard.EtStateList1NextEntry at 0x004ff954.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_WordsHard__EtStateList1NextEntry(int param_1)

{
  int iVar1;
  
  FUN_0046189c(*(undefined4 *)(param_1 + 0x3a8));
  FUN_0046189c(*(undefined4 *)(param_1 + 0x3b0));
  iVar1 = 1;
  do {
    FUN_0046189c(*(undefined4 *)(param_1 + 0x3dc + iVar1 * 4));
    iVar1 = iVar1 + 1;
  } while (iVar1 != 0xb);
  return;
}


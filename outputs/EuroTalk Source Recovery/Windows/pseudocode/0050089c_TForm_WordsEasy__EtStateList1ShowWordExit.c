/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_WordsEasy.EtStateList1ShowWordExit at 0x0050089c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_WordsEasy__EtStateList1ShowWordExit(int param_1)

{
  *(int *)(param_1 + 0x420) = *(int *)(param_1 + 0x420) + 1;
  if (*(int *)(param_1 + 0x420) < 4) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"ShowWord");
  }
  return;
}


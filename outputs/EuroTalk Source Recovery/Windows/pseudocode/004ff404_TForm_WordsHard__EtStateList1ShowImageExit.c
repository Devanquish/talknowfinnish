/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_WordsHard.EtStateList1ShowImageExit at 0x004ff404.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_WordsHard__EtStateList1ShowImageExit(int param_1)

{
  *(int *)(param_1 + 0x438) = *(int *)(param_1 + 0x438) + 1;
  if (*(int *)(param_1 + 0x438) < 10) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"ShowImage");
  }
  return;
}


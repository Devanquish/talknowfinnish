/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizHard.EtStateList1Deal2Exit at 0x005056a8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizHard__EtStateList1Deal2Exit(int param_1)

{
  *(int *)(param_1 + 0x460) = *(int *)(param_1 + 0x460) + 1;
  if (*(int *)(param_1 + 0x460) <= *(int *)(param_1 + 0x45c)) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3e0),"DealCard");
    return;
  }
  if (*(char *)(param_1 + 0x558) != '\0') {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3e0),"StartSpread");
  }
  return;
}


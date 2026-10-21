/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizEasy.EtStateList1SayWordExit at 0x004fcdb8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizEasy__EtStateList1SayWordExit(int param_1)

{
  FUN_004fc9ac(param_1);
  *(int *)(param_1 + 0x460) = *(int *)(param_1 + 0x460) + 1;
  if (*(int *)(param_1 + 0x460) <= *(int *)(param_1 + 0x45c)) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3e0),"DealCard");
  }
  return;
}


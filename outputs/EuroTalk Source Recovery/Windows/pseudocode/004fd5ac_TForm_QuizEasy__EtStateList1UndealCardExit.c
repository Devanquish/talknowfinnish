/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizEasy.EtStateList1UndealCardExit at 0x004fd5ac.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizEasy__EtStateList1UndealCardExit(int param_1)

{
  FUN_0046189c(*(undefined4 *)(param_1 + 0x4cc + *(int *)(param_1 + 0x460) * 4));
  FUN_0046189c(*(undefined4 *)(param_1 + 0x4a0 + *(int *)(param_1 + 0x460) * 4));
  FUN_004a653c(*(undefined4 *)
                (param_1 + 0x49c + *(int *)(&DAT_0054fbc0 + *(int *)(param_1 + 0x460) * 4) * 4),0);
  FUN_004615d4(*(undefined4 *)
                (param_1 + 0x49c + *(int *)(&DAT_0054fbc0 + *(int *)(param_1 + 0x460) * 4) * 4));
  FUN_004fca70(param_1,*(int *)(param_1 + 0x534) + -1);
  FUN_004fc814(param_1,(&DAT_0054fc1c)[*(int *)(param_1 + 0x534)]);
  *(int *)(param_1 + 0x460) = *(int *)(param_1 + 0x460) + 1;
  if (*(int *)(param_1 + 0x460) <= *(int *)(param_1 + 0x45c)) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3e0),"UndealCard");
    return;
  }
  *(int *)(param_1 + 0x45c) = *(int *)(param_1 + 0x45c) + 1;
  if (*(int *)(param_1 + 0x45c) < 0xb) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3e0),"StartRound");
  }
  return;
}


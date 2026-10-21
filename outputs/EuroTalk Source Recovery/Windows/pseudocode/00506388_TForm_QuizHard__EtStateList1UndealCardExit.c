/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizHard.EtStateList1UndealCardExit at 0x00506388.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizHard__EtStateList1UndealCardExit(int param_1)

{
  FUN_0046189c(*(undefined4 *)(param_1 + 0x4cc + *(int *)(param_1 + 0x460) * 4));
  FUN_0046189c(*(undefined4 *)(param_1 + 0x4a0 + *(int *)(param_1 + 0x460) * 4));
  FUN_004a653c(*(undefined4 *)
                (param_1 + 0x49c + *(int *)(&DAT_0054fc98 + *(int *)(param_1 + 0x460) * 4) * 4),0);
  FUN_004615d4(*(undefined4 *)
                (param_1 + 0x49c + *(int *)(&DAT_0054fc98 + *(int *)(param_1 + 0x460) * 4) * 4));
  FUN_00505354(param_1,*(int *)(param_1 + 0x534) + -1);
  *(int *)(param_1 + 0x460) = *(int *)(param_1 + 0x460) + 1;
  if (*(int *)(param_1 + 0x460) <= *(int *)(param_1 + 0x45c)) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3e0),"UndealCard");
    return;
  }
  *(int *)(param_1 + 0x45c) = *(int *)(param_1 + 0x45c) + 1;
  if (*(int *)(param_1 + 0x45c) < 0xc) {
    if ((*(int *)(param_1 + 0x45c) != 7) || (*(char *)(param_1 + 0x55a) != '\0')) {
      FUN_004f973c(*(undefined4 *)(param_1 + 0x3e0),"StartRound");
    }
  }
  else {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3e0),"ShowScore");
  }
  return;
}


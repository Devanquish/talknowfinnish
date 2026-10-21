/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizHard.EtStateList1TurnCardExit at 0x005057d8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizHard__EtStateList1TurnCardExit(int param_1)

{
  FUN_004a653c(*(undefined4 *)
                (param_1 + 0x49c + *(int *)(&DAT_0054fc98 + *(int *)(param_1 + 0x460) * 4) * 4),0);
  FUN_004615d4(*(undefined4 *)
                (param_1 + 0x49c + *(int *)(&DAT_0054fc98 + *(int *)(param_1 + 0x460) * 4) * 4));
  *(int *)(param_1 + 0x460) = *(int *)(param_1 + 0x460) + 1;
  if (*(int *)(param_1 + 0x460) <= *(int *)(param_1 + 0x45c)) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3e0),"TurnCard");
  }
  return;
}


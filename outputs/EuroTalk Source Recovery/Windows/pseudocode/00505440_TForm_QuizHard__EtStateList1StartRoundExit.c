/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizHard.EtStateList1StartRoundExit at 0x00505440.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizHard__EtStateList1StartRoundExit(int param_1)

{
  FUN_00404790(param_1 + 0x468,*(undefined4 *)(param_1 + 0x464));
  FUN_00404c6c("0102030405060708091011",1,*(int *)(param_1 + 0x45c) * 2,param_1 + 0x46c);
  *(undefined4 *)(param_1 + 0x460) = 1;
  FUN_00505354(param_1,0);
  FUN_005050e0(param_1,(&DAT_0054fcf4)[*(int *)(param_1 + 0x534)]);
  return;
}


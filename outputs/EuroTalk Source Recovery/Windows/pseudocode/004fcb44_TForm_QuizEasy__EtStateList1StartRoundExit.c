/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizEasy.EtStateList1StartRoundExit at 0x004fcb44.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizEasy__EtStateList1StartRoundExit(int param_1)

{
  FUN_00404790(param_1 + 0x468,*(undefined4 *)(param_1 + 0x464));
  FUN_00404c6c("0102030405060708091011",1,*(int *)(param_1 + 0x45c) * 2,param_1 + 0x46c);
  *(undefined4 *)(param_1 + 0x460) = 1;
  FUN_004fca70(param_1,0);
  FUN_004fc814(param_1,(&DAT_0054fc1c)[*(int *)(param_1 + 0x534)]);
  return;
}


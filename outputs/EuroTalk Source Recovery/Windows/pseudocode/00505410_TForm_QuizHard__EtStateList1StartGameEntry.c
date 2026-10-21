/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizHard.EtStateList1StartGameEntry at 0x00505410.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizHard__EtStateList1StartGameEntry(int param_1)

{
  FUN_004faeb0(param_1,0);
  if (*(char *)(param_1 + 0x55a) != '\0') {
    *(undefined4 *)(param_1 + 0x45c) = 7;
    return;
  }
  *(undefined4 *)(param_1 + 0x45c) = 2;
  return;
}


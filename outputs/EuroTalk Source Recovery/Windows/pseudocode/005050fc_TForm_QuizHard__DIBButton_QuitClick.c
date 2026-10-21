/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizHard.DIBButton_QuitClick at 0x005050fc.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizHard__DIBButton_QuitClick(int param_1)

{
  *(undefined1 *)(param_1 + 0x559) = 1;
  if (*(char *)(param_1 + 0x538) != '\0') {
    FUN_004f954c(*(undefined4 *)(param_1 + 0x3e0),0xffffffff);
    return;
  }
  FUN_004f9818(*(undefined4 *)(param_1 + 0x3e0));
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizEasy.DIBButton_QuitClick at 0x004fc830.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizEasy__DIBButton_QuitClick(int param_1)

{
  *(undefined1 *)(param_1 + 0x558) = 1;
  if (*(char *)(param_1 + 0x538) != '\0') {
    FUN_004f954c(*(undefined4 *)(param_1 + 0x3e0),0xffffffff);
    return;
  }
  FUN_004f9818(*(undefined4 *)(param_1 + 0x3e0));
  return;
}


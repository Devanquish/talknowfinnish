/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersEasy.DIBButton_QuitClick at 0x00522878.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersEasy__DIBButton_QuitClick(int param_1)

{
  *(undefined1 *)(param_1 + 0x52a) = 1;
  if (*(char *)(param_1 + 0x528) != '\0') {
    FUN_004f954c(*(undefined4 *)(param_1 + 0x3a4),0xffffffff);
    return;
  }
  FUN_004f9818(*(undefined4 *)(param_1 + 0x3a4));
  return;
}


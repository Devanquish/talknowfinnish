/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ColoursHard.DIBButton_QuitClick at 0x005101bc.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ColoursHard__DIBButton_QuitClick(int param_1)

{
  *(undefined1 *)(param_1 + 0x4ba) = 1;
  if (*(char *)(param_1 + 0x4b8) != '\0') {
    FUN_004f954c(*(undefined4 *)(param_1 + 0x40c),0xffffffff);
    return;
  }
  FUN_004f9818(*(undefined4 *)(param_1 + 0x40c));
  return;
}


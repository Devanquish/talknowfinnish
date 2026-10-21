/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CountriesHard.DIBButton_QuitClick at 0x0051f364.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CountriesHard__DIBButton_QuitClick(int param_1)

{
  *(undefined1 *)(param_1 + 0x46e) = 1;
  if (*(char *)(param_1 + 0x46c) != '\0') {
    FUN_004f954c(*(undefined4 *)(param_1 + 0x3a4),0xffffffff);
    return;
  }
  FUN_004f9818(*(undefined4 *)(param_1 + 0x3a4));
  return;
}


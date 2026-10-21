/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ShoppingEasy.DIBButton_QuitClick at 0x005212b4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ShoppingEasy__DIBButton_QuitClick(int param_1)

{
  *(undefined1 *)(param_1 + 0x48a) = 1;
  if (*(char *)(param_1 + 0x488) != '\0') {
    FUN_004f954c(*(undefined4 *)(param_1 + 0x3a4),0xffffffff);
    return;
  }
  FUN_004f9818(*(undefined4 *)(param_1 + 0x3a4));
  return;
}


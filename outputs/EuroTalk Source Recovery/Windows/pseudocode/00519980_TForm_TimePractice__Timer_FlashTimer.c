/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_TimePractice.Timer_FlashTimer at 0x00519980.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_TimePractice__Timer_FlashTimer(int param_1)

{
  if (*(char *)(param_1 + 0x484) != '\0') {
    FUN_00461284(*(int *)(param_1 + 0x394),*(byte *)(*(int *)(param_1 + 0x394) + 0x57) ^ 1);
    FUN_00461284(*(int *)(param_1 + 0x398),*(byte *)(*(int *)(param_1 + 0x398) + 0x57) ^ 1);
  }
  if (*(char *)(param_1 + 0x485) != '\0') {
    FUN_00461284(*(int *)(param_1 + 0x39c),*(byte *)(*(int *)(param_1 + 0x39c) + 0x57) ^ 1);
    FUN_00461284(*(int *)(param_1 + 0x3a0),*(byte *)(*(int *)(param_1 + 0x3a0) + 0x57) ^ 1);
  }
  return;
}


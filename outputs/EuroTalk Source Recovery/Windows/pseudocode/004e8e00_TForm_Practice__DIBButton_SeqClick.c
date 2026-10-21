/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Practice.DIBButton_SeqClick at 0x004e8e00.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Practice__DIBButton_SeqClick(int *param_1)

{
  if ((char)param_1[0xdf] != '\0') {
    FUN_004e8dbc(param_1,0);
    FUN_004e8358(param_1);
    return;
  }
  FUN_004e8dbc(param_1,1);
  (**(code **)(*param_1 + 0x104))();
  return;
}


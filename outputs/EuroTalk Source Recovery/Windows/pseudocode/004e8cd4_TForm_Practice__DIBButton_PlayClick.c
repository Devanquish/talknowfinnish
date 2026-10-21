/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Practice.DIBButton_PlayClick at 0x004e8cd4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Practice__DIBButton_PlayClick(int param_1)

{
  int iVar1;
  
  FUN_004e8dbc(param_1,0);
  FUN_004618a4(*(undefined4 *)(param_1 + 0x374));
  FUN_004e8844(param_1);
  iVar1 = *(int *)PTR_DAT_00552da0;
  *(int *)(iVar1 + 0xdc) = param_1;
  *(code **)(iVar1 + 0xd8) = FUN_004e8d0c;
  return;
}


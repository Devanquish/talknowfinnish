/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Practice.DIBButton_RecordClick at 0x004e8b90.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Practice__DIBButton_RecordClick(int param_1)

{
  int iVar1;
  
  FUN_004e8dbc(param_1,0);
  FUN_00460b20(*(undefined4 *)(param_1 + 0x370),0);
  FUN_004a55d4(*(undefined4 *)(param_1 + 0x370),*(undefined4 *)(param_1 + 0x378));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x36c));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x370));
  FUN_004e8358(param_1);
  FUN_004e87a0(param_1,0x1d4c);
  iVar1 = *(int *)PTR_DAT_00552da0;
  *(int *)(iVar1 + 0xdc) = param_1;
  *(code **)(iVar1 + 0xd8) = FUN_004e8c38;
  return;
}


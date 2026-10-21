/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_StartNew.FormCreate at 0x005422a8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_StartNew__FormCreate(int param_1)

{
  undefined4 uVar1;
  
  TForm_Start__FormCreate(param_1);
  FUN_004e1ca4(*(undefined4 *)(param_1 + 900),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  FUN_00460ad4(*(undefined4 *)(param_1 + 0x334),0x1ee);
  FUN_00460af8(*(undefined4 *)(param_1 + 0x334),0x1e1);
  FUN_00460ad4(*(undefined4 *)(param_1 + 0x380),0);
  FUN_00460af8(*(undefined4 *)(param_1 + 0x380),0);
  uVar1 = FUN_00460d68(param_1);
  FUN_00460b20(*(undefined4 *)(param_1 + 0x380),uVar1);
  uVar1 = FUN_00460dac(param_1);
  FUN_00460b44(*(undefined4 *)(param_1 + 0x380),uVar1);
  return;
}


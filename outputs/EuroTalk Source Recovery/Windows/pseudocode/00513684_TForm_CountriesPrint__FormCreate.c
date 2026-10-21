/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CountriesPrint.FormCreate at 0x00513684.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CountriesPrint__FormCreate(int param_1)

{
  TForm_Print__FormCreate(param_1);
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x390),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  *(undefined1 *)(param_1 + 0x388) = 8;
  FUN_00404790(param_1 + 0x378,"Countries\\Images\\CY");
  FUN_00404790(param_1 + 0x37c,&LAB_00513708);
  *(undefined4 *)(param_1 + 0x380) = 0x18;
  *(undefined4 *)(param_1 + 900) = 0x1d;
  return;
}


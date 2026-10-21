/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CountriesMenu.FormCreate at 0x00513974.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CountriesMenu__FormCreate(int param_1)

{
  undefined4 local_c;
  undefined1 local_8;
  
  TForm_SubMenu__FormCreate(param_1);
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x340),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  local_c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x33c);
  local_8 = 0xb;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x340),"Captions","%s\\General\\Submenu.png",0,&local_c);
  FUN_004ea1a0(param_1,8);
  return;
}


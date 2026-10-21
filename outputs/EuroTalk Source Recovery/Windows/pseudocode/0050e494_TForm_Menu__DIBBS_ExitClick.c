/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Menu.DIBBS_ExitClick at 0x0050e494.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Menu__DIBBS_ExitClick(int param_1)

{
  FUN_004a6a18(*(undefined4 *)(param_1 + 0x41c),0);
  if (*(char *)(*(int *)PTR_DAT_00552a08 + 0x35c) != '\0') {
    FUN_00542934(0,0);
    return;
  }
  FUN_00549a44(*(undefined4 *)PTR_DAT_00552a08);
  FUN_00542934(1,2);
  return;
}


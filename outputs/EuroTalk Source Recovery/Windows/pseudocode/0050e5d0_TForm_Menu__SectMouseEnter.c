/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Menu.SectMouseEnter at 0x0050e5d0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Menu__SectMouseEnter(undefined4 param_1,undefined4 param_2)

{
  int iVar1;
  
  if (*(char *)(*(int *)PTR_DAT_00552a08 + 0x35c) == '\0') {
    iVar1 = FUN_00403af0(param_2,PTR_PTR_004a57b0);
    if (((*(char *)(*(int *)PTR_DAT_00552a08 + 0x35e) == '\0') || (*(int *)(iVar1 + 0xc) < 3)) ||
       (9 < *(int *)(iVar1 + 0xc))) {
      FUN_0050e670(param_1);
      FUN_004a6520(iVar1,9);
    }
  }
  return;
}


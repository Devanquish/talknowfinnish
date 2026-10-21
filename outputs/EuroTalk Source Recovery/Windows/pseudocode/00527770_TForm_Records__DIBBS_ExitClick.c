/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Records.DIBBS_ExitClick at 0x00527770.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Records__DIBBS_ExitClick(int param_1)

{
  if (*(char *)(param_1 + 0x380) == '\0') {
    if (*(int *)PTR_DAT_00552a30 != 0) {
      FUN_0047e2d0(*(undefined4 *)PTR_DAT_00552a30);
      *(undefined4 *)PTR_DAT_00552a30 = 0;
    }
    FUN_004a6a18(*(undefined4 *)(param_1 + 0x35c),0);
    FUN_00542934(1,4);
  }
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Language.DIBBS_ExitClick at 0x005070d0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Language__DIBBS_ExitClick(int param_1)

{
  char cVar1;
  
  FUN_004a6a18(*(undefined4 *)(param_1 + 0x334),0);
  cVar1 = *(char *)(param_1 + 0x361);
  if (cVar1 == '\x01') {
    FUN_00542934(1,4);
    return;
  }
  if (cVar1 == '\x04') {
    FUN_00542934(4,5);
    return;
  }
  if (cVar1 == '\t') {
    FUN_00542934(9,5);
  }
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Language.DIBI_ListClick at 0x005076ec.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Language__DIBI_ListClick(int param_1)

{
  char cVar1;
  int iVar2;
  undefined2 extraout_var;
  
  iVar2 = *(int *)(param_1 + 0x34c) / 0x1e;
  if ((iVar2 < 8) && (iVar2 = iVar2 + *(int *)(param_1 + 0x340), iVar2 != *(int *)(param_1 + 0x348))
     ) {
    cVar1 = FUN_00548000(*(undefined4 *)PTR_DAT_00552a08,
                         *(undefined4 *)(*(int *)(param_1 + 0x354) + iVar2 * 4));
    if (cVar1 == '\0') {
      FUN_004395e0("Sorry, this language is not available in this version.",2,
                   CONCAT22(extraout_var,DAT_00507760),0);
      return;
    }
    *(int *)(param_1 + 0x348) = iVar2;
    FUN_005075f0(param_1);
    FUN_005073ac(param_1);
  }
  return;
}


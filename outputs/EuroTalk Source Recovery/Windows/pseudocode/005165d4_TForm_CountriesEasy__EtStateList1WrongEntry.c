/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CountriesEasy.EtStateList1WrongEntry at 0x005165d4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CountriesEasy__EtStateList1WrongEntry(int param_1)

{
  if (*(char *)(param_1 + 0x449) == '\0') {
    FUN_00549384(*(undefined4 *)PTR_DAT_00552a08,8,*(undefined4 *)(param_1 + 0x438));
    *(undefined1 *)(param_1 + 0x449) = 1;
  }
  FUN_004de83c(*(undefined4 *)(param_1 + 0x380),
               *(undefined4 *)(param_1 + 0x3cc + *(int *)(param_1 + 0x43c) * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x380));
  FUN_00403b3c(param_1,&DAT_0051664c,
               *(undefined4 *)(param_1 + 0x3ec + *(int *)(param_1 + 0x43c) * 4),2);
  return;
}


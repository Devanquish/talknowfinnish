/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CountriesHard.EtStateList1WrongEntry at 0x0051f880.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CountriesHard__EtStateList1WrongEntry(int param_1)

{
  if (*(char *)(param_1 + 0x46d) == '\0') {
    FUN_00549384(*(undefined4 *)PTR_DAT_00552a08,8,*(undefined4 *)(param_1 + 0x45c));
    *(undefined1 *)(param_1 + 0x46d) = 1;
  }
  FUN_004de83c(*(undefined4 *)(param_1 + 0x380),
               *(undefined4 *)(param_1 + 0x3f4 + *(int *)(param_1 + 0x460) * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x380));
  FUN_00403b3c(param_1,&DAT_0051f8f8,
               *(undefined4 *)(param_1 + 0x414 + *(int *)(param_1 + 0x460) * 4),2);
  return;
}


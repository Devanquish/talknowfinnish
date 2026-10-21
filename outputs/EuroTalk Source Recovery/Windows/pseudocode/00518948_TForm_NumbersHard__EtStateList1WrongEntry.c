/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersHard.EtStateList1WrongEntry at 0x00518948.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersHard__EtStateList1WrongEntry(int param_1)

{
  if (*(char *)(param_1 + 0x509) == '\0') {
    FUN_00549384(*(undefined4 *)PTR_DAT_00552a08,5,*(undefined4 *)(param_1 + 0x4f8));
    *(undefined1 *)(param_1 + 0x509) = 1;
  }
  FUN_00403b3c(param_1,&DAT_00518994,*(undefined4 *)(param_1 + 0x4fc),2);
  return;
}


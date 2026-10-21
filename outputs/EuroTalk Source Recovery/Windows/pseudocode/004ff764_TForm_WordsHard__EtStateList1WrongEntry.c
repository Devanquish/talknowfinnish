/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_WordsHard.EtStateList1WrongEntry at 0x004ff764.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_WordsHard__EtStateList1WrongEntry(int param_1)

{
  if (*(char *)(param_1 + 0x468) == '\0') {
    FUN_00549384(*(undefined4 *)PTR_DAT_00552a08,*(undefined1 *)(param_1 + 0x467),
                 *(undefined4 *)(param_1 + 0x440));
    *(undefined1 *)(param_1 + 0x468) = 1;
  }
  FUN_004de83c(*(undefined4 *)(param_1 + 0x380),
               *(undefined4 *)(param_1 + 0x3dc + *(int *)(param_1 + 0x444) * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x380));
  FUN_00403b3c(param_1,*(undefined4 *)(param_1 + 0x454),
               *(undefined4 *)(param_1 + 0x404 + *(int *)(param_1 + 0x444) * 4),2);
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_WordsEasy.EtStateList1WrongEntry at 0x00500a7c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_WordsEasy__EtStateList1WrongEntry(int param_1)

{
  if (*(char *)(param_1 + 0x44e) == '\0') {
    FUN_00549384(*(undefined4 *)PTR_DAT_00552a08,*(undefined1 *)(param_1 + 0x44f),
                 *(undefined4 *)(param_1 + 0x428));
    *(undefined1 *)(param_1 + 0x44e) = 1;
  }
  FUN_004de83c(*(undefined4 *)(param_1 + 0x380),
               *(undefined4 *)(param_1 + 0x3d0 + *(int *)(param_1 + 0x42c) * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x380));
  FUN_00403b3c(param_1,*(undefined4 *)(param_1 + 0x43c),
               *(undefined4 *)(param_1 + 0x3f0 + *(int *)(param_1 + 0x42c) * 4),0);
  return;
}


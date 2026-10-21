/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ShoppingEasy.EtStateList1WrongEntry at 0x0052190c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ShoppingEasy__EtStateList1WrongEntry(int param_1)

{
  if (*(char *)(param_1 + 0x489) == '\0') {
    FUN_00549384(*(undefined4 *)PTR_DAT_00552a08,7,*(undefined4 *)(param_1 + 0x478));
    *(undefined1 *)(param_1 + 0x489) = 1;
  }
  FUN_004de83c(*(undefined4 *)(param_1 + 0x380),
               *(undefined4 *)(param_1 + 0x3f0 + *(int *)(param_1 + 0x47c) * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x380));
  FUN_00403b3c(param_1,&DAT_00521984,
               *(undefined4 *)(param_1 + 0x400 + *(int *)(param_1 + 0x47c) * 4),2);
  return;
}


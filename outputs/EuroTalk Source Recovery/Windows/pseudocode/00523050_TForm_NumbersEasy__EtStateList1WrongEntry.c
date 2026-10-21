/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersEasy.EtStateList1WrongEntry at 0x00523050.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersEasy__EtStateList1WrongEntry(int param_1)

{
  if (*(char *)(param_1 + 0x529) == '\0') {
    FUN_00549384(*(undefined4 *)PTR_DAT_00552a08,5,*(undefined4 *)(param_1 + 0x518));
    *(undefined1 *)(param_1 + 0x529) = 1;
  }
  FUN_004de83c(*(undefined4 *)(param_1 + 0x380),
               *(undefined4 *)(param_1 + 0x3dc + *(int *)(param_1 + 0x51c) * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x380));
  FUN_00403b3c(param_1,&DAT_005230c8,
               *(undefined4 *)(param_1 + 0x3ec + *(int *)(param_1 + 0x51c) * 4),2);
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ColoursHard.EtStateList1WrongEntry at 0x00510520.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ColoursHard__EtStateList1WrongEntry(int param_1)

{
  if (*(char *)(param_1 + 0x4b9) == '\0') {
    FUN_00549384(*(undefined4 *)PTR_DAT_00552a08,2,*(undefined4 *)(param_1 + 0x4ac));
    *(undefined1 *)(param_1 + 0x4b9) = 1;
  }
  FUN_004de83c(*(undefined4 *)(param_1 + 0x380),
               *(undefined4 *)(param_1 + 0x40c + *(int *)(param_1 + 0x4b0) * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x380));
  FUN_00403b3c(param_1,&DAT_00510590,*(undefined4 *)(param_1 + 0x4b0),1);
  return;
}


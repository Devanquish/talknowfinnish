/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_TimeHard.EtStateList1WrongEntry at 0x0051e650.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_TimeHard__EtStateList1WrongEntry(int param_1)

{
  if (*(char *)(param_1 + 0x44d) == '\0') {
    FUN_00549384(*(undefined4 *)PTR_DAT_00552a08,6,*(undefined4 *)(param_1 + 0x434));
    *(undefined1 *)(param_1 + 0x44d) = 1;
  }
  FUN_004de83c(*(undefined4 *)(param_1 + 0x380),
               *(undefined4 *)(param_1 + 0x3dc + *(int *)(param_1 + 0x438) * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x380));
  FUN_00403b3c(param_1,&DAT_0051e6c8,
               *(undefined4 *)(param_1 + 0x3ec + *(int *)(param_1 + 0x438) * 4),2);
  return;
}


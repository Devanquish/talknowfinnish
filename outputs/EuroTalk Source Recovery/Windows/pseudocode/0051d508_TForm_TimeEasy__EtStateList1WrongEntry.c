/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_TimeEasy.EtStateList1WrongEntry at 0x0051d508.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_TimeEasy__EtStateList1WrongEntry(int param_1)

{
  if (*(char *)(param_1 + 0x405) == '\0') {
    FUN_00549384(*(undefined4 *)PTR_DAT_00552a08,6,*(undefined4 *)(param_1 + 0x3f0));
    *(undefined1 *)(param_1 + 0x405) = 1;
  }
  FUN_004de83c(*(undefined4 *)(param_1 + 0x380),
               *(undefined4 *)(param_1 + 0x3bc + *(int *)(param_1 + 0x3f4) * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x380));
  FUN_00403b3c(param_1,&DAT_0051d580,
               *(undefined4 *)(param_1 + 0x3cc + *(int *)(param_1 + 0x3f4) * 4),1);
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_FoodEasy.EtStateList1WrongEntry at 0x0050215c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_FoodEasy__EtStateList1WrongEntry(int param_1)

{
  if (*(char *)(param_1 + 0x531) == '\0') {
    FUN_00549384(*(undefined4 *)PTR_DAT_00552a08,1,*(undefined4 *)(param_1 + 0x50c));
    *(undefined1 *)(param_1 + 0x531) = 1;
  }
  FUN_004de83c(*(undefined4 *)(param_1 + 0x380),
               *(undefined4 *)(param_1 + 0x424 + *(int *)(param_1 + 0x510) * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x380));
  FUN_00403b3c(param_1,&DAT_005021d4,
               *(undefined4 *)(param_1 + 0x444 + *(int *)(param_1 + 0x510) * 4),2);
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_BodyEasy.EtStateList1WrongEntry at 0x0051c27c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_BodyEasy__EtStateList1WrongEntry(int param_1)

{
  if (*(char *)(param_1 + 0x4a1) == '\0') {
    FUN_00549384(*(undefined4 *)PTR_DAT_00552a08,4,*(undefined4 *)(param_1 + 0x490));
    *(undefined1 *)(param_1 + 0x4a1) = 1;
  }
  FUN_004de83c(*(undefined4 *)(param_1 + 0x380),
               *(undefined4 *)(param_1 + 0x400 + *(int *)(param_1 + 0x494) * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x380));
  FUN_00403b3c(param_1,&DAT_0051c2f4,
               *(undefined4 *)(param_1 + 0x410 + *(int *)(param_1 + 0x494) * 4),2);
  return;
}


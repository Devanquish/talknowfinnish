/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizEasy.EtStateList1WaitUserEntry at 0x004fce50.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizEasy__EtStateList1WaitUserEntry(int param_1)

{
  int iVar1;
  
  if (*(char *)(param_1 + 0x558) != '\0') {
    FUN_004f996c(*(undefined4 *)(param_1 + 0x3e0),DAT_004fce94);
    return;
  }
  iVar1 = *(int *)(param_1 + 0x35c);
  *(int *)(iVar1 + 0x14) = param_1;
  *(undefined1 **)(iVar1 + 0x10) = &LAB_004fc894;
  FUN_004618a4(*(undefined4 *)(param_1 + 0x440));
  FUN_004fce98(param_1);
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizHard.EtStateList1WaitUserEntry at 0x005058a0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizHard__EtStateList1WaitUserEntry(int param_1)

{
  int iVar1;
  
  if (*(char *)(param_1 + 0x559) != '\0') {
    FUN_004f996c(*(undefined4 *)(param_1 + 0x3e0),DAT_00505924);
    return;
  }
  iVar1 = *(int *)(param_1 + 0x35c);
  *(int *)(iVar1 + 0x14) = param_1;
  *(undefined1 **)(iVar1 + 0x10) = &LAB_00505160;
  FUN_004618a4(*(undefined4 *)(param_1 + 0x440));
  FUN_00505928(param_1);
  if (*(char *)(param_1 + 0x558) != '\0') {
    FUN_004a6c88(*(undefined4 *)(param_1 + 0x35c),(*(int *)(param_1 + 0x554) * 1000) / 0x1f,
                 *(undefined4 *)(param_1 + 0x454),DAT_00505924,&LAB_00505748,param_1,0,
                 *(int *)(param_1 + 0x554));
  }
  return;
}


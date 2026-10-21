/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizEasy.EtStateList1WaitUserExit at 0x004fd0c8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizEasy__EtStateList1WaitUserExit(int param_1,undefined4 param_2,int param_3)

{
  int iVar1;
  
  iVar1 = *(int *)(param_1 + 0x35c);
  *(int *)(iVar1 + 0x14) = param_1;
  *(undefined1 **)(iVar1 + 0x10) = &LAB_004fc880;
  FUN_0043c6f4(*(undefined4 *)(param_1 + 0x43c),0);
  FUN_004a6a18(*(undefined4 *)(param_1 + 0x35c),0);
  FUN_0046189c(*(undefined4 *)(param_1 + 0x440));
  if (*(char *)(param_1 + 0x558) != '\0') {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3e0),"ShowScore");
    return;
  }
  if (param_3 != -2) {
    if (param_3 == -1) {
      FUN_004f973c(*(undefined4 *)(param_1 + 0x3e0),"ShowScore");
      return;
    }
    *(undefined1 *)(param_1 + 0x538) = 1;
    *(int *)(param_1 + 0x530) = param_3;
    if (param_3 == *(int *)(param_1 + 0x52c)) {
      FUN_004f973c(*(undefined4 *)(param_1 + 0x3e0),"RightNod");
    }
    return;
  }
  FUN_004f973c(*(undefined4 *)(param_1 + 0x3e0),"SaySelected");
  return;
}


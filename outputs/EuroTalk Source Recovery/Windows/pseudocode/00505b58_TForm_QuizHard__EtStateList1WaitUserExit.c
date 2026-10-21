/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizHard.EtStateList1WaitUserExit at 0x00505b58.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizHard__EtStateList1WaitUserExit(int param_1,undefined4 param_2,int param_3)

{
  int iVar1;
  
  iVar1 = *(int *)(param_1 + 0x35c);
  *(int *)(iVar1 + 0x14) = param_1;
  *(undefined1 **)(iVar1 + 0x10) = &LAB_0050514c;
  FUN_0043c6f4(*(undefined4 *)(param_1 + 0x43c),0);
  FUN_004a6a18(*(undefined4 *)(param_1 + 0x35c),0);
  FUN_0046189c(*(undefined4 *)(param_1 + 0x440));
  if (*(char *)(param_1 + 0x559) != '\0') {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3e0),"ShowScore");
    return;
  }
  if (param_3 == -3) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3e0),"Timeout");
    return;
  }
  if (param_3 == -2) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3e0),"SaySelected");
    return;
  }
  if (param_3 == -1) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3e0),"ShowScore");
    return;
  }
  *(undefined1 *)(param_1 + 0x538) = 1;
  *(int *)(param_1 + 0x530) = param_3;
  if (*(char *)(param_1 + 0x558) != '\0') {
    if (param_3 == *(int *)(param_1 + 0x52c)) {
      FUN_004f973c(*(undefined4 *)(param_1 + 0x3e0),"RightNod");
    }
    else {
      FUN_004f973c(*(undefined4 *)(param_1 + 0x3e0),"WrongSpeak");
    }
  }
  return;
}


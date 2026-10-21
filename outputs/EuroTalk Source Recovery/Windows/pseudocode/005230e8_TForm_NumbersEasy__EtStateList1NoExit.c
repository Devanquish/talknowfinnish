/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersEasy.EtStateList1NoExit at 0x005230e8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersEasy__EtStateList1NoExit(int param_1)

{
  if (*(int *)(param_1 + 900) < 2) {
    *(int *)(param_1 + 0x520) = *(int *)(param_1 + 900);
  }
  else {
    *(undefined4 *)(param_1 + 0x520) = 2;
  }
  if (*(int *)(param_1 + 0x520) == 0) {
    FUN_004f973c(*(undefined4 *)(param_1 + 0x3a4),"SayWord");
    return;
  }
  FUN_004fb31c(param_1,-*(int *)(param_1 + 0x520));
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Speak.EtStateList1WaitButtonExit at 0x004fa298.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Speak__EtStateList1WaitButtonExit(int param_1,undefined4 param_2,undefined4 param_3)

{
  switch(param_3) {
  case 1:
    *(undefined4 *)(param_1 + 0x3ac) = 4;
    FUN_004f973c(*(undefined4 *)(param_1 + 0x388),"NewStrip");
    return;
  case 2:
    *(undefined4 *)(param_1 + 0x3ac) = 8;
    FUN_004f973c(*(undefined4 *)(param_1 + 0x388),"NewStrip");
    return;
  case 3:
    *(undefined4 *)(param_1 + 0x3ac) = 10;
    FUN_004f973c(*(undefined4 *)(param_1 + 0x388),"NewStrip");
    return;
  case 4:
    *(undefined4 *)(param_1 + 0x3e4) = 1;
    FUN_00404790(param_1 + 1000,"Listen");
    FUN_004f973c(*(undefined4 *)(param_1 + 0x388),"Listen");
    return;
  case 5:
    *(undefined4 *)(param_1 + 0x3e4) = 1;
    FUN_00404790(param_1 + 1000,"Click");
    FUN_004f973c(*(undefined4 *)(param_1 + 0x388),"Click");
    return;
  case 6:
    *(undefined4 *)(param_1 + 0x3e4) = 1;
    FUN_00404790(param_1 + 1000,"Play1");
    FUN_004f973c(*(undefined4 *)(param_1 + 0x388),"Play1");
  }
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_TimePractice.DIBBS_HourClick at 0x00519718.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_TimePractice__DIBBS_HourClick(int param_1,undefined4 param_2)

{
  int iVar1;
  
  FUN_004e8dbc(param_1,0);
  FUN_0046189c(*(undefined4 *)(param_1 + 0x408));
  iVar1 = FUN_00403af0(param_2,PTR_LAB_0041cbac);
  iVar1 = *(int *)(iVar1 + 0xc);
  *(int *)(param_1 + 0x47c) = iVar1;
  FUN_005198b4(param_1,iVar1 * 0x3c);
  FUN_004618a4(*(undefined4 *)(param_1 + 0x404));
  FUN_005196c8(param_1);
  if (*(char *)(param_1 + 0x484) != '\0') {
    FUN_005199dc(param_1,0);
    FUN_00519a08(param_1,1);
  }
  return;
}


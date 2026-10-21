/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_WordsHard.Timer_TestTimer at 0x004ff61c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_WordsHard__Timer_TestTimer(int param_1)

{
  int iVar1;
  
  FUN_0043c6f4(*(undefined4 *)(param_1 + 0x3dc),0);
  iVar1 = FUN_004032c0(100);
  if (iVar1 < *(int *)(*(int *)PTR_DAT_00552a08 + 0xce0)) {
    iVar1 = *(int *)(param_1 + 0x43c);
  }
  else {
    do {
      iVar1 = FUN_004032c0(10);
      iVar1 = iVar1 + 1;
    } while (iVar1 == *(int *)(param_1 + 0x43c));
  }
  FUN_004f955c(*(undefined4 *)(param_1 + 0x3a4),iVar1);
  return;
}


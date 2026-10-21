/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizMenu.Timer1Timer at 0x0050f724.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

int TForm_QuizMenu__Timer1Timer(int param_1)

{
  int iVar1;
  int iVar2;
  
  FUN_0043c6f4(*(undefined4 *)(param_1 + 0x368),0);
  iVar1 = FUN_004de8fc(7);
  if (iVar1 == 0) {
    iVar1 = FUN_0050f76c(param_1);
    return iVar1;
  }
  if (iVar1 - 1U < 2) {
    iVar1 = FUN_0050f84c(param_1);
    return iVar1;
  }
  iVar2 = iVar1 + -7;
  if (iVar1 - 3U < 4) {
    iVar2 = FUN_0050f894(param_1);
  }
  return iVar2;
}


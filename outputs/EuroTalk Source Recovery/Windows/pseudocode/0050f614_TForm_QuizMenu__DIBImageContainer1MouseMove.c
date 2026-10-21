/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizMenu.DIBImageContainer1MouseMove at 0x0050f614.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizMenu__DIBImageContainer1MouseMove(int param_1)

{
  uint uVar1;
  int iVar2;
  int in_stack_00000008;
  
  uVar1 = *(uint *)(*(int *)(param_1 + 0x2f8) + 0x48);
  iVar2 = (int)uVar1 >> 1;
  if (iVar2 < 0) {
    iVar2 = iVar2 + (uint)((uVar1 & 1) != 0);
  }
  if (in_stack_00000008 < iVar2) {
    FUN_0050f644(param_1,0);
  }
  else {
    FUN_0050f644(param_1,1);
  }
  return;
}


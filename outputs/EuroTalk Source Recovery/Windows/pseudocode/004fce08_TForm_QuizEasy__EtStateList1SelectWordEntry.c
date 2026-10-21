/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizEasy.EtStateList1SelectWordEntry at 0x004fce08.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizEasy__EtStateList1SelectWordEntry(int param_1)

{
  int iVar1;
  
  iVar1 = FUN_004de2a4(param_1 + 0x46c,2);
  *(int *)(param_1 + 0x52c) = iVar1;
  *(undefined4 *)(param_1 + 0x528) = *(undefined4 *)(param_1 + 0x46c + iVar1 * 4);
  *(undefined1 *)(param_1 + 0x539) = 0;
  return;
}


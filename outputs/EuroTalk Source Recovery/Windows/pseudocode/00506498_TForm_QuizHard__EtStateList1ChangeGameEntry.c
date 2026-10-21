/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizHard.EtStateList1ChangeGameEntry at 0x00506498.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizHard__EtStateList1ChangeGameEntry(int param_1)

{
  undefined4 local_c;
  undefined1 local_8;
  
  *(undefined1 *)(param_1 + 0x558) = 1;
  local_c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_8 = 0xb;
  FUN_004e8498(param_1,"%s\\memory\\hard\\dingding.wav",&local_c,0);
  FUN_004e86ac(param_1);
  return;
}


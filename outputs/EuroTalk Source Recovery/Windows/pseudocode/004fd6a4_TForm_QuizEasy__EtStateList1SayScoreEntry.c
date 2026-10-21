/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizEasy.EtStateList1SayScoreEntry at 0x004fd6a4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizEasy__EtStateList1SayScoreEntry(int param_1)

{
  undefined4 local_14;
  undefined1 local_10;
  undefined4 local_c;
  undefined1 local_8;
  
  local_14 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x338);
  local_10 = 0xb;
  local_c = *(undefined4 *)(param_1 + 900);
  local_8 = 0;
  FUN_004e8510(param_1,"%s\\SC\\MSC%d",&local_14,1);
  FUN_004e86ac(param_1);
  return;
}


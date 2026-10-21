/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizHard.EtStateList1SayScoreEntry at 0x00506508.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizHard__EtStateList1SayScoreEntry(int param_1)

{
  undefined4 local_20;
  undefined1 local_1c;
  int local_18;
  undefined1 local_14;
  undefined4 local_10;
  undefined1 local_c;
  
  if (*(int *)(param_1 + 900) < 0x33) {
    local_20 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x338);
    local_1c = 0xb;
    local_14 = 0;
    local_18 = *(int *)(param_1 + 900);
    FUN_004e8510(param_1,"%s\\SC\\MSC%d",&local_20,1);
  }
  else {
    local_10 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
    local_c = 0xb;
    FUN_004e8498(param_1,"%s\\Common\\Sounds\\Applause.wav",&local_10,0);
  }
  FUN_004e86ac(param_1);
  return;
}


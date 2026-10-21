/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CountriesEasy.EtStateList1IncScoreEntry at 0x00516714.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CountriesEasy__EtStateList1IncScoreEntry(int param_1)

{
  undefined4 local_c;
  undefined1 local_8;
  
  FUN_004faeb0(param_1,*(int *)(param_1 + 900) + 1);
  local_c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_8 = 0xb;
  FUN_004e8498(param_1,"%s\\common\\sounds\\bing.wav",&local_c,0);
  FUN_004e86ac(param_1);
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_BodyEasy.EtStateList1SparkEntry at 0x0051c550.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_BodyEasy__EtStateList1SparkEntry(int param_1)

{
  undefined4 local_c;
  undefined1 local_8;
  
  FUN_004618a4(*(undefined4 *)(param_1 + 0x3f4));
  local_c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_8 = 0xb;
  FUN_004e8498(param_1,"%s\\body\\easy\\SparkFX.wav",&local_c,0);
  FUN_004a6bd4(*(undefined4 *)(param_1 + 0x35c),100,*(undefined4 *)(param_1 + 0x3f4),DAT_0051c5d8,1,
               0);
  FUN_004e86ac(param_1);
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersEasy.EtStateList1DecScoreEntry at 0x00523138.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersEasy__EtStateList1DecScoreEntry(int param_1)

{
  undefined4 local_c;
  undefined1 local_8;
  
  FUN_004faeb0(param_1,*(int *)(param_1 + 900) + -1);
  local_c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_8 = 0xb;
  FUN_004e8498(param_1,"%s\\common\\sounds\\click.wav",&local_c,0);
  FUN_0046189c(*(undefined4 *)(param_1 + 0x428 + *(int *)(param_1 + 900) * 4));
  FUN_004e86ac(param_1);
  return;
}


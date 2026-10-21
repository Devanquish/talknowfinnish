/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersHard.EtStateList1ShowPrizeEntry at 0x00518888.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersHard__EtStateList1ShowPrizeEntry(int param_1)

{
  undefined4 local_c;
  undefined1 local_8;
  
  local_c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_8 = 0xb;
  FUN_004e8498(param_1,"%s\\common\\sounds\\click.wav",&local_c,0);
  FUN_00518c6c(param_1,*(undefined4 *)(param_1 + 0x428 + *(int *)(param_1 + 0x388) * 4),
               *(undefined4 *)(param_1 + 0x4a0 + *(int *)(param_1 + 0x4fc) * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x428 + *(int *)(param_1 + 0x388) * 4));
  FUN_004e86ac(param_1);
  return;
}


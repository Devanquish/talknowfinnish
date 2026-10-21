/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersEasy.EtStateList1IncScoreEntry at 0x00523310.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersEasy__EtStateList1IncScoreEntry(int param_1)

{
  int iVar1;
  undefined4 local_10;
  undefined1 local_c;
  
  FUN_004faeb0(param_1,*(int *)(param_1 + 900) + 1);
  local_10 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_c = 0xb;
  FUN_004e8498(param_1,"%s\\common\\sounds\\click.wav",&local_10,0);
  FUN_004615c4(*(undefined4 *)(param_1 + 0x424 + *(int *)(param_1 + 900) * 4));
  iVar1 = FUN_004de8fc(10);
  FUN_0052299c(param_1,*(undefined4 *)(param_1 + 0x424 + *(int *)(param_1 + 900) * 4),
               *(undefined4 *)(param_1 + 0x4ec + ((*(int *)(param_1 + 900) + -1) / 10 + 1) * 4),
               ((*(int *)(param_1 + 900) + -1) % 10) * 6,iVar1 + -5);
  FUN_004e86ac(param_1);
  return;
}


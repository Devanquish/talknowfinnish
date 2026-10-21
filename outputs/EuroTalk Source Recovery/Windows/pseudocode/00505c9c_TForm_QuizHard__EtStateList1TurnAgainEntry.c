/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizHard.EtStateList1TurnAgainEntry at 0x00505c9c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizHard__EtStateList1TurnAgainEntry(int param_1)

{
  undefined4 local_c;
  undefined1 local_8;
  
  local_c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_8 = 0xb;
  FUN_004e8498(param_1,"%s\\common\\sounds\\click.wav",&local_c,0);
  FUN_004615c4(*(undefined4 *)
                (param_1 + 0x49c + *(int *)(&DAT_0054fc98 + *(int *)(param_1 + 0x530) * 4) * 4));
  FUN_004a653c(*(undefined4 *)
                (param_1 + 0x49c + *(int *)(&DAT_0054fc98 + *(int *)(param_1 + 0x530) * 4) * 4),
               *(undefined4 *)(&DAT_0054fcc4 + *(int *)(param_1 + 0x530) * 4));
  FUN_004a6bd4(*(undefined4 *)(param_1 + 0x35c),300,
               *(undefined4 *)(param_1 + 0x4a0 + *(int *)(param_1 + 0x530) * 4),DAT_00505d5c,2,0);
  FUN_004e86ac(param_1);
  return;
}


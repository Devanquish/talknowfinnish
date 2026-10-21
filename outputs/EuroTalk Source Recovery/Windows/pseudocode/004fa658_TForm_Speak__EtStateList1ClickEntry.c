/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Speak.EtStateList1ClickEntry at 0x004fa658.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Speak__EtStateList1ClickEntry(int param_1)

{
  undefined4 local_c;
  undefined1 local_8;
  
  local_c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_8 = 0xb;
  FUN_004e8498(param_1,"%s\\common\\sounds\\click.wav",&local_c,0);
  FUN_004618a4(*(undefined4 *)(param_1 + 900));
  FUN_004e86ac(param_1);
  return;
}


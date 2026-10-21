/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Speak.EtStateList1Play2Entry at 0x004fa974.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Speak__EtStateList1Play2Entry(int param_1)

{
  int iVar1;
  undefined4 local_14;
  undefined1 local_10;
  undefined4 local_c;
  undefined1 local_8;
  
  local_14 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x398);
  local_10 = 0xb;
  local_c = *(undefined4 *)(param_1 + 0x3e4);
  local_8 = 0;
  FUN_004e8498(param_1,"%s\\UserRecord\\User%d.wav",&local_14,1);
  FUN_004a6bd4(*(undefined4 *)(param_1 + 0x35c),300,*(undefined4 *)(param_1 + 0x3a0),DAT_004faa18,2,
               0);
  FUN_004e86ac(param_1);
  iVar1 = *(int *)PTR_DAT_00552da0;
  *(int *)(iVar1 + 0xdc) = param_1;
  *(undefined1 **)(iVar1 + 0xd8) = &LAB_004faa1c;
  return;
}


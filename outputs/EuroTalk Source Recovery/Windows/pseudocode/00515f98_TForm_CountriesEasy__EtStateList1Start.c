/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CountriesEasy.EtStateList1Start at 0x00515f98.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CountriesEasy__EtStateList1Start(int param_1)

{
  if (*(char *)(*(int *)PTR_DAT_00552a08 + 0x35c) == '\0') {
    FUN_00402fb4();
  }
  else {
    *(undefined4 *)PTR_DAT_00552f7c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0xcc4);
  }
  *(undefined4 *)(param_1 + 0x420) = *(undefined4 *)(*(int *)(param_1 + 0x3c8) + 0x220);
  FUN_00404c6c("0102030405060708091011121314151617181920212223242526272829303132333435363738394041424344454647484950"
               ,1,0x30,param_1 + 0x424);
  FUN_004faeb0(param_1,0);
  FUN_004fae84(param_1,1);
  return;
}


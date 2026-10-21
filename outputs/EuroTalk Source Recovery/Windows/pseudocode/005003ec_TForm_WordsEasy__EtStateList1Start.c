/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_WordsEasy.EtStateList1Start at 0x005003ec.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_WordsEasy__EtStateList1Start(int param_1)

{
  undefined1 *puVar1;
  int *in_FS_OFFSET;
  undefined4 *puVar2;
  undefined1 *puStack_18;
  undefined1 *puStack_14;
  undefined1 *puStack_10;
  undefined4 local_8;
  
  puStack_10 = &stack0xfffffffc;
  local_8 = 0;
  puStack_14 = &LAB_00500484;
  puStack_18 = (undefined1 *)*in_FS_OFFSET;
  *in_FS_OFFSET = (int)&puStack_18;
  if (*(char *)(*(int *)PTR_DAT_00552a08 + 0x35c) == '\0') {
    FUN_00402fb4();
  }
  else {
    *(undefined4 *)PTR_DAT_00552f7c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0xcc4);
    puStack_10 = &stack0xfffffffc;
  }
  puVar2 = &local_8;
  FUN_00500254(param_1,
               "0102030405060708091011121314151617181920212223242526272829303132333435363738394041424344454647484950"
               ,*(undefined4 *)(param_1 + 0x444),puVar2,*(undefined4 *)(param_1 + 0x440));
  FUN_00404790(param_1 + 0x414,local_8);
  FUN_004faeb0(param_1,0);
  FUN_004fae84(param_1,1);
  puVar1 = puStack_18;
  *in_FS_OFFSET = (int)puVar2;
  puStack_18 = &LAB_0050048b;
  FUN_0040473c(&local_8,puVar2,puVar1);
  return;
}


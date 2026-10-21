/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NewUser.DIBBS_HelpClick at 0x00507f7c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NewUser__DIBBS_HelpClick(int param_1)

{
  undefined1 *puVar1;
  undefined3 uVar2;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_28;
  undefined1 *puStack_24;
  undefined1 *puStack_20;
  undefined4 local_18;
  undefined1 local_14;
  undefined4 local_10;
  undefined1 local_c;
  undefined4 local_8;
  
  puStack_20 = &stack0xfffffffc;
  local_8 = 0;
  puStack_24 = &LAB_00508057;
  uStack_28 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_28;
  (**(code **)(**(int **)(param_1 + 0x300) + 100))(*(int **)(param_1 + 0x300),0);
  FUN_0043c6f4(*(undefined4 *)(param_1 + 0x314),0);
  FUN_0046189c(*(undefined4 *)(param_1 + 0x308));
  local_18 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x33c);
  local_14 = 0xb;
  local_10 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x350);
  local_c = 0;
  FUN_0040aeac("%s\\general\\aif\\%dhelp2",&local_18,1,&local_8);
  FUN_00507d9c(param_1,local_8);
  FUN_004e909c(0x23);
  *(undefined1 *)(*(int *)PTR_DAT_00552a08 + 0xcb8) = 1;
  uVar2 = (undefined3)((uint)*(int *)PTR_DAT_00552a08 >> 8);
  if (*(char *)(*(int *)PTR_DAT_00552a08 + 0x314) == '\0') {
    FUN_00542934(CONCAT31(uVar2,9),1);
  }
  else {
    FUN_00542934(CONCAT31(uVar2,9),6);
  }
  puVar1 = puStack_20;
  *in_FS_OFFSET = uStack_28;
  puStack_20 = &LAB_0050805e;
  puStack_24 = (undefined1 *)0x508056;
  FUN_0040473c(&local_8,uStack_28,puVar1);
  return;
}


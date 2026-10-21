/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_InsertCD.BitBtn_OKClick at 0x004df2f8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_InsertCD__BitBtn_OKClick(int param_1)

{
  undefined1 *puVar1;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_18;
  undefined1 *puStack_14;
  undefined1 *puStack_10;
  undefined4 local_8;
  
  puStack_10 = &stack0xfffffffc;
  local_8 = 0;
  puStack_14 = &LAB_004df34f;
  uStack_18 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_18;
  FUN_004df084(param_1,&local_8);
  FUN_00404790(param_1 + 0x318,local_8);
  puVar1 = puStack_10;
  if (*(int *)(param_1 + 0x318) != 0) {
    *(undefined4 *)(param_1 + 0x24c) = 1;
  }
  *in_FS_OFFSET = uStack_18;
  puStack_10 = &LAB_004df356;
  puStack_14 = (undefined1 *)0x4df34e;
  FUN_0040473c(&local_8,uStack_18,puVar1);
  return;
}


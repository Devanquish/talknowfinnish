/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Award.DIBBS_PrintClick at 0x00525a70.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Award__DIBBS_PrintClick(int param_1)

{
  undefined4 uVar1;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_14;
  undefined1 *puStack_10;
  undefined1 *puStack_c;
  int local_8;
  
  puStack_c = &stack0xfffffffc;
  if (*(char *)(param_1 + 0x354) == '\0') {
    *(undefined1 *)(param_1 + 0x354) = 1;
    puStack_10 = &LAB_00525ae7;
    uStack_14 = *in_FS_OFFSET;
    *in_FS_OFFSET = &uStack_14;
    local_8 = param_1;
    uVar1 = FUN_00479ecc(PTR_LAB_00523760,1,*(undefined4 *)PTR_DAT_00552da0);
    *(undefined4 *)PTR_DAT_00552c04 = uVar1;
    FUN_00523e98(*(undefined4 *)PTR_DAT_00552c04);
    FUN_0047e2d0(*(undefined4 *)PTR_DAT_00552c04);
    *in_FS_OFFSET = uStack_14;
    *(undefined1 *)(local_8 + 0x354) = 0;
    return;
  }
  return;
}


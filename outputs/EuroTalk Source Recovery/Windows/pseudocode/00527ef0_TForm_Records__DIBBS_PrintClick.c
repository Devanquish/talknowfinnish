/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Records.DIBBS_PrintClick at 0x00527ef0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Records__DIBBS_PrintClick(int param_1)

{
  undefined4 uVar1;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_14;
  undefined1 *puStack_10;
  undefined1 *puStack_c;
  int local_8;
  
  puStack_c = &stack0xfffffffc;
  if (*(char *)(param_1 + 0x380) == '\0') {
    *(undefined1 *)(param_1 + 0x380) = 1;
    puStack_10 = &LAB_00527f74;
    uStack_14 = *in_FS_OFFSET;
    *in_FS_OFFSET = &uStack_14;
    local_8 = param_1;
    uVar1 = FUN_00479ecc(PTR_LAB_00525e28,1,*(undefined4 *)PTR_DAT_00552da0);
    *(undefined4 *)PTR_DAT_005529bc = uVar1;
    FUN_0052677c(*(undefined4 *)PTR_DAT_005529bc,*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x4c8));
    FUN_0047e2d0(*(undefined4 *)PTR_DAT_005529bc);
    *in_FS_OFFSET = uStack_14;
    *(undefined1 *)(local_8 + 0x380) = 0;
    return;
  }
  return;
}


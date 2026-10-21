/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CountriesMenu.DIBBS_PrintClick at 0x00513a58.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CountriesMenu__DIBBS_PrintClick(int param_1)

{
  undefined1 *puVar1;
  undefined4 uVar2;
  int iVar3;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_14;
  undefined1 *puStack_10;
  undefined1 *puStack_c;
  int local_8;
  
  puStack_c = &stack0xfffffffc;
  if (*(char *)(param_1 + 0x344) == '\0') {
    *(undefined1 *)(param_1 + 0x344) = 1;
    puStack_10 = &LAB_00513b15;
    uStack_14 = *in_FS_OFFSET;
    *in_FS_OFFSET = &uStack_14;
    local_8 = param_1;
    FUN_005453f8(*(undefined4 *)PTR_DAT_00552a08,0xfe);
    uVar2 = FUN_00479ecc(PTR_LAB_00513440,1,*(undefined4 *)PTR_DAT_00552da0);
    *(undefined4 *)PTR_DAT_00552f48 = uVar2;
    FUN_004f7694(*(undefined4 *)PTR_DAT_00552f48);
    FUN_0047e2d0(*(undefined4 *)PTR_DAT_00552f48);
    iVar3 = FUN_00548b4c(*(undefined4 *)PTR_DAT_00552a08,8,4);
    FUN_00461284(*(undefined4 *)(local_8 + 0x330),-1 < iVar3);
    puVar1 = puStack_c;
    *in_FS_OFFSET = uStack_14;
    puStack_c = (undefined1 *)0x513b1c;
    puStack_10 = (undefined1 *)0x513b0a;
    FUN_005453f8(*(undefined4 *)PTR_DAT_00552a08,0,puVar1);
    *(undefined1 *)(local_8 + 0x344) = 0;
    return;
  }
  return;
}


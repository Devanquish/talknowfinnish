/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ColoursMenu.DIBBS_PrintClick at 0x00511010.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ColoursMenu__DIBBS_PrintClick(int param_1)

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
    puStack_10 = &LAB_005110cd;
    uStack_14 = *in_FS_OFFSET;
    *in_FS_OFFSET = &uStack_14;
    local_8 = param_1;
    FUN_005453f8(*(undefined4 *)PTR_DAT_00552a08,0xe0);
    uVar2 = FUN_00479ecc(PTR_LAB_00510a04,1,*(undefined4 *)PTR_DAT_00552da0);
    *(undefined4 *)PTR_DAT_005529e8 = uVar2;
    FUN_004f7694(*(undefined4 *)PTR_DAT_005529e8);
    FUN_0047e2d0(*(undefined4 *)PTR_DAT_005529e8);
    iVar3 = FUN_00548b4c(*(undefined4 *)PTR_DAT_00552a08,2,4);
    FUN_00461284(*(undefined4 *)(local_8 + 0x330),-1 < iVar3);
    puVar1 = puStack_c;
    *in_FS_OFFSET = uStack_14;
    puStack_c = (undefined1 *)0x5110d4;
    puStack_10 = (undefined1 *)0x5110c2;
    FUN_005453f8(*(undefined4 *)PTR_DAT_00552a08,0,puVar1);
    *(undefined1 *)(local_8 + 0x344) = 0;
    return;
  }
  return;
}


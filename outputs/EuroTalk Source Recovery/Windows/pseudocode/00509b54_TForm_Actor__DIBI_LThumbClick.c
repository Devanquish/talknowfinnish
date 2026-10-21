/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Actor.DIBI_LThumbClick at 0x00509b54.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Actor__DIBI_LThumbClick(int param_1,undefined4 param_2)

{
  undefined1 *puVar1;
  int iVar2;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_3c;
  undefined4 *puStack_38;
  undefined1 *puStack_34;
  undefined4 local_24;
  undefined4 local_20;
  undefined4 local_1c;
  undefined4 local_18;
  undefined1 local_14;
  undefined4 local_10;
  undefined1 local_c;
  int local_8;
  
  puStack_34 = &stack0xfffffffc;
  local_1c = 0;
  local_20 = 0;
  local_24 = 0;
  puStack_38 = (undefined4 *)&LAB_00509cb4;
  uStack_3c = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_3c;
  iVar2 = FUN_00403af0(param_2,PTR_LAB_0041cbac);
  local_8 = *(int *)(iVar2 + 0xc);
  if (*(int *)(param_1 + 0x3e0) != local_8) {
    iVar2 = 3 - *(int *)(param_1 + 1000);
    FUN_0046189c(*(undefined4 *)(param_1 + 0x3cc + iVar2 * 4));
    local_18 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c);
    local_14 = 0xb;
    (**(code **)(**(int **)(*(int *)PTR_DAT_00552a08 + 0x380) + 0xc))
              (*(int **)(*(int *)PTR_DAT_00552a08 + 0x380),local_8 + -1,&local_1c);
    local_10 = local_1c;
    local_c = 0xb;
    puStack_38 = &local_18;
    uStack_3c = 1;
    FUN_00409cdc(iVar2,&local_24);
    FUN_00404a58(&local_20,&DAT_00509ccc,local_24);
    FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),local_20,"%s\\VideoM\\%s\\actor.png");
    *(undefined4 *)(*(int *)(param_1 + 0x3cc + *(int *)(param_1 + 1000) * 4) + 0xc) = 0;
    FUN_00508df4(param_1,*(undefined4 *)(param_1 + 0x3cc + *(int *)(param_1 + 1000) * 4),
                 *(undefined4 *)(param_1 + 0x370),
                 *(undefined4 *)(param_1 + 900 + *(int *)(param_1 + 0x3e0) * 4));
    *(undefined4 *)(*(int *)(param_1 + 0x3cc + iVar2 * 4) + 0xc) = 1;
    FUN_004615c4();
    FUN_00508df4(param_1,*(undefined4 *)(param_1 + 0x3cc + iVar2 * 4),
                 *(undefined4 *)(param_1 + 900 + local_8 * 4),*(undefined4 *)(param_1 + 0x370));
    FUN_00509e94(param_1,local_8);
    *(int *)(param_1 + 1000) = iVar2;
  }
  puVar1 = puStack_34;
  *in_FS_OFFSET = uStack_3c;
  puStack_34 = &LAB_00509cbb;
  puStack_38 = (undefined4 *)0x509cb3;
  FUN_00404760(&local_24,3,puVar1);
  return;
}


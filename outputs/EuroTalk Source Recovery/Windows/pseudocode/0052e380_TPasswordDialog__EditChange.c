/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TPasswordDialog.EditChange at 0x0052e380.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TPasswordDialog__EditChange(int param_1)

{
  undefined1 *puVar1;
  undefined4 uVar2;
  undefined4 *in_FS_OFFSET;
  bool bVar3;
  undefined4 uStack_1c;
  undefined1 *puStack_18;
  undefined1 *puStack_14;
  int local_8;
  
  puStack_14 = &stack0xfffffffc;
  local_8 = 0;
  puStack_18 = &LAB_0052e3fa;
  uStack_1c = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_1c;
  FUN_00461364(*(undefined4 *)(param_1 + 0x2fc),&local_8);
  bVar3 = local_8 != 0;
  (**(code **)(**(int **)(param_1 + 0x300) + 100))(*(int **)(param_1 + 0x300),bVar3);
  (**(code **)(**(int **)(param_1 + 0x304) + 100))(*(int **)(param_1 + 0x304),bVar3);
  if ((bVar3) || (*(char *)(param_1 + 0x314) != '\0')) {
    uVar2 = 1;
  }
  else {
    uVar2 = 0;
  }
  (**(code **)(**(int **)(param_1 + 0x30c) + 100))(*(int **)(param_1 + 0x30c),uVar2);
  puVar1 = puStack_14;
  *in_FS_OFFSET = uStack_1c;
  puStack_14 = &LAB_0052e401;
  puStack_18 = (undefined1 *)0x52e3f9;
  FUN_0040473c(&local_8,uStack_1c,puVar1);
  return;
}


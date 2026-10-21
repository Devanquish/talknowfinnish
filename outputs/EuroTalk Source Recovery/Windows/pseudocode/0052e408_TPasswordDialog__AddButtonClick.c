/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TPasswordDialog.AddButtonClick at 0x0052e408.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TPasswordDialog__AddButtonClick(int param_1)

{
  undefined1 *puVar1;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_18;
  undefined1 *puStack_14;
  undefined1 *puStack_10;
  undefined4 local_8;
  
  puStack_10 = &stack0xfffffffc;
  local_8 = 0;
  puStack_14 = &LAB_0052e473;
  uStack_18 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_18;
  FUN_00461364(*(undefined4 *)(param_1 + 0x2fc),&local_8);
  (**(code **)(**(int **)(param_1 + 0x318) + 0xc))(*(int **)(param_1 + 0x318),local_8);
  *(undefined1 *)(param_1 + 0x314) = 1;
  (**(code **)(**(int **)(param_1 + 0x2fc) + 0xe0))();
  (**(code **)(**(int **)(param_1 + 0x2fc) + 0xc4))();
  puVar1 = puStack_10;
  *in_FS_OFFSET = uStack_18;
  puStack_10 = &LAB_0052e47a;
  puStack_14 = (undefined1 *)0x52e472;
  FUN_0040473c(&local_8,uStack_18,puVar1);
  return;
}


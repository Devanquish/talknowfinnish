/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Actor.DIBBS_ExitClick at 0x0050993c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Actor__DIBBS_ExitClick(int param_1)

{
  undefined1 *puVar1;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_20;
  undefined1 *puStack_1c;
  undefined1 *puStack_18;
  undefined4 local_c;
  undefined4 local_8;
  
  puStack_18 = &stack0xfffffffc;
  local_8 = 0;
  local_c = 0;
  puStack_1c = &LAB_005099cf;
  uStack_20 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_20;
  (**(code **)(**(int **)(*(int *)PTR_DAT_00552a08 + 0x380) + 0xc))
            (*(int **)(*(int *)PTR_DAT_00552a08 + 0x380),*(int *)(param_1 + 0x3e0) + -1,&local_8);
  FUN_00548a90(*(undefined4 *)PTR_DAT_00552a08,local_8);
  (**(code **)(**(int **)(*(int *)PTR_DAT_00552a08 + 900) + 0xc))
            (*(int **)(*(int *)PTR_DAT_00552a08 + 900),*(int *)(param_1 + 0x3e4) + -1,&local_c);
  FUN_005489d4(*(undefined4 *)PTR_DAT_00552a08,local_c);
  FUN_00542934(9,5);
  puVar1 = puStack_18;
  *in_FS_OFFSET = uStack_20;
  puStack_18 = &LAB_005099d6;
  puStack_1c = (undefined1 *)0x5099ce;
  FUN_00404760(&local_c,2,puVar1);
  return;
}


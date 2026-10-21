/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_WordsPractice.FormCreate at 0x004fdd88.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_WordsPractice__FormCreate(int param_1)

{
  int iVar1;
  undefined1 *puVar2;
  undefined4 uVar3;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_18;
  undefined1 *puStack_14;
  undefined1 *puStack_10;
  undefined4 local_8;
  
  puStack_10 = &stack0xfffffffc;
  local_8 = 0;
  puStack_14 = &LAB_004fde3e;
  uStack_18 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_18;
  TForm_Practice__FormCreate(param_1);
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x380),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  *(undefined4 *)(param_1 + 0x3ac) = 1;
  *(undefined4 *)(param_1 + 0x3b4) = 0;
  (**(code **)(**(int **)(param_1 + 0x398) + 100))(*(int **)(param_1 + 0x398),0);
  (**(code **)(**(int **)(param_1 + 0x39c) + 100))(*(int **)(param_1 + 0x39c),1);
  iVar1 = *(int *)(param_1 + 0x35c);
  *(int *)(iVar1 + 0x14) = param_1;
  *(code **)(iVar1 + 0x10) = FUN_004fe0c0;
  FUN_00404a58(&local_8,*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x338),"\\TLIT");
  uVar3 = FUN_004de01c(local_8);
  FUN_00461284(*(undefined4 *)(param_1 + 0x390),uVar3);
  puVar2 = puStack_10;
  *in_FS_OFFSET = uStack_18;
  puStack_10 = &LAB_004fde45;
  puStack_14 = (undefined1 *)0x4fde3d;
  FUN_0040473c(&local_8,uStack_18,puVar2);
  return;
}


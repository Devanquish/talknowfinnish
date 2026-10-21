/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_iPod.FormCreate at 0x0053f7b4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_iPod__FormCreate(int param_1)

{
  undefined1 *puVar1;
  undefined4 uVar2;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_34;
  undefined1 *puStack_30;
  undefined1 *puStack_2c;
  undefined4 uStack_28;
  undefined1 *puStack_24;
  undefined1 *puStack_20;
  undefined4 local_10;
  undefined4 local_c;
  int local_8;
  
  puStack_20 = &stack0xfffffffc;
  local_c = 0;
  local_10 = 0;
  puStack_24 = &LAB_0053f8b0;
  uStack_28 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_28;
  puStack_2c = (undefined1 *)0x53f7ec;
  local_8 = param_1;
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x310),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  puStack_2c = (undefined1 *)0x53f7f8;
  uVar2 = FUN_00432a1c(PTR_PTR_0053f11c,1);
  *(undefined4 *)(local_8 + 0x330) = uVar2;
  puStack_2c = (undefined1 *)0x53f80d;
  uVar2 = FUN_004c1cc0(PTR_PTR_004c0c08,1);
  *(undefined4 *)(local_8 + 0x344) = uVar2;
  puStack_30 = &LAB_0053f85a;
  uStack_34 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_34;
  puStack_2c = &stack0xfffffffc;
  FUN_0053fa1c(local_8,"srcMessages.txt",&local_c);
  FUN_00405008(&local_10,local_c);
  (**(code **)(**(int **)(local_8 + 0x344) + 0x6c))(*(int **)(local_8 + 0x344),local_10);
  puVar1 = puStack_20;
  *in_FS_OFFSET = uStack_34;
  *in_FS_OFFSET = uStack_28;
  puStack_20 = &LAB_0053f8b7;
  puStack_24 = (undefined1 *)0x53f8a7;
  FUN_00404e58(&local_10,uStack_28,puVar1);
  puStack_24 = (undefined1 *)0x53f8af;
  FUN_0040473c(&local_c);
  return;
}


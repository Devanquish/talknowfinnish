/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ChooseName.DIBBS_ButtonClick at 0x0050c784.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ChooseName__DIBBS_ButtonClick(int param_1)

{
  undefined1 *puVar1;
  char cVar2;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_24;
  undefined1 *puStack_20;
  undefined1 *puStack_1c;
  undefined4 local_10;
  undefined4 local_c;
  int local_8;
  
  puStack_1c = &stack0xfffffffc;
  local_8 = 0;
  local_c = 0;
  local_10 = 0;
  puStack_20 = &LAB_0050c879;
  uStack_24 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_24;
  FUN_00461364(*(undefined4 *)(param_1 + 0x328),&local_c);
  FUN_00409724(local_c,&local_8);
  if (local_8 == 0) {
    if (*(int *)(param_1 + 0x348) < 1) goto LAB_0050c853;
    (**(code **)(**(int **)(*(int *)PTR_DAT_00552a08 + 0x4c8) + 0xc))
              (*(int **)(*(int *)PTR_DAT_00552a08 + 0x4c8),*(int *)(param_1 + 0x348) + -1,&local_10)
    ;
    FUN_00404790(*(int *)PTR_DAT_00552a08 + 0x4b8,local_10);
  }
  else {
    cVar2 = FUN_0054718c(*(undefined4 *)PTR_DAT_00552a08,local_8);
    if (cVar2 == '\0') {
      FUN_0040e988();
      FUN_00461394(*(undefined4 *)(param_1 + 0x328),0);
      goto LAB_0050c853;
    }
    FUN_00404790(*(int *)PTR_DAT_00552a08 + 0x4b8,local_8);
  }
  FUN_004a6a18(*(undefined4 *)(param_1 + 0x334),0);
  FUN_00548de4(*(undefined4 *)PTR_DAT_00552a08);
  FUN_00542934(8,1);
LAB_0050c853:
  puVar1 = puStack_1c;
  *in_FS_OFFSET = uStack_24;
  puStack_1c = &LAB_0050c880;
  puStack_20 = (undefined1 *)0x50c868;
  FUN_0040473c(&local_10,uStack_24,puVar1);
  puStack_20 = (undefined1 *)0x50c870;
  FUN_0040473c(&local_c);
  puStack_20 = (undefined1 *)0x50c878;
  FUN_0040473c(&local_8);
  return;
}


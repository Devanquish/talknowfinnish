/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_iPod.DIBBS_CancelClick at 0x0053f988.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_iPod__DIBBS_CancelClick(int param_1)

{
  undefined1 *puVar1;
  int iVar2;
  undefined2 extraout_var;
  undefined4 *in_FS_OFFSET;
  undefined4 uVar3;
  undefined4 uStack_1c;
  undefined1 *puStack_18;
  undefined1 *puStack_14;
  undefined4 local_c;
  undefined4 local_8;
  
  puStack_14 = &stack0xfffffffc;
  local_8 = 0;
  local_c = 0;
  puStack_18 = &LAB_0053fa09;
  uStack_1c = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_1c;
  if (*(char *)(param_1 + 0x334) == '\0') {
    *(undefined4 *)(param_1 + 0x24c) = 2;
    puStack_14 = &stack0xfffffffc;
  }
  else {
    uVar3 = 0;
    FUN_0053f938(param_1,3,&local_c,0);
    FUN_004049d4(&local_8,local_c);
    iVar2 = FUN_004395e0(local_8,0,CONCAT22(extraout_var,DAT_0053fa18),uVar3);
    if (iVar2 != 7) {
      *(undefined1 *)(param_1 + 0x335) = 1;
    }
  }
  puVar1 = puStack_14;
  *in_FS_OFFSET = uStack_1c;
  puStack_14 = &LAB_0053fa10;
  puStack_18 = (undefined1 *)0x53fa00;
  FUN_00404e58(&local_c,uStack_1c,puVar1);
  puStack_18 = (undefined1 *)0x53fa08;
  FUN_0040473c(&local_8);
  return;
}


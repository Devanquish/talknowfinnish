/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_TypeName.DIBBS_ButtonClick at 0x0050cfdc.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_TypeName__DIBBS_ButtonClick(int param_1)

{
  undefined1 *puVar1;
  char cVar2;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_1c;
  undefined1 *puStack_18;
  undefined1 *puStack_14;
  undefined4 local_c;
  undefined4 local_8;
  
  puStack_14 = &stack0xfffffffc;
  local_8 = 0;
  local_c = 0;
  puStack_18 = &LAB_0050d0aa;
  uStack_1c = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_1c;
  FUN_00461364(*(undefined4 *)(param_1 + 0x318),&local_c);
  FUN_00409724(local_c,&local_8);
  cVar2 = FUN_0054718c(*(undefined4 *)PTR_DAT_00552a08,local_8);
  if (cVar2 == '\0') {
    FUN_0040e988();
    FUN_00461394(*(undefined4 *)(param_1 + 0x318),0);
  }
  else if (*(char *)(param_1 + 800) == '\x01') {
    FUN_00404790(*(int *)PTR_DAT_00552a08 + 0x4b8,local_8);
    FUN_00548de4(*(undefined4 *)PTR_DAT_00552a08);
    FUN_00542934(8,1);
  }
  else if (*(char *)(param_1 + 800) == '\x04') {
    FUN_00404790(*(int *)PTR_DAT_00552a08 + 0x4b8,local_8);
    FUN_00542934(4,5);
  }
  puVar1 = puStack_14;
  *in_FS_OFFSET = uStack_1c;
  puStack_14 = &LAB_0050d0b1;
  puStack_18 = (undefined1 *)0x50d0a1;
  FUN_0040473c(&local_c,uStack_1c,puVar1);
  puStack_18 = (undefined1 *)0x50d0a9;
  FUN_0040473c(&local_8);
  return;
}


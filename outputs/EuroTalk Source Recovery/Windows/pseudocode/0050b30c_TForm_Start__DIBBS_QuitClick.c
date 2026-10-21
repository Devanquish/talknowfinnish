/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Start.DIBBS_QuitClick at 0x0050b30c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Start__DIBBS_QuitClick(void)

{
  undefined1 *puVar1;
  char cVar2;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_14;
  undefined1 *puStack_10;
  undefined1 *puStack_c;
  undefined4 local_8;
  
  puStack_c = &stack0xfffffffc;
  local_8 = 0;
  puStack_10 = &LAB_0050b36f;
  uStack_14 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_14;
  FUN_00404a58(&local_8,*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330),"\\end\\CustomEnd.txt");
  cVar2 = FUN_0040a2c8(local_8);
  if (cVar2 == '\0') {
    FUN_00542934(0,0);
  }
  else {
    FUN_00542934(0x40,2);
  }
  puVar1 = puStack_c;
  *in_FS_OFFSET = uStack_14;
  puStack_c = &LAB_0050b376;
  puStack_10 = (undefined1 *)0x50b36e;
  FUN_0040473c(&local_8,uStack_14,puVar1);
  return;
}


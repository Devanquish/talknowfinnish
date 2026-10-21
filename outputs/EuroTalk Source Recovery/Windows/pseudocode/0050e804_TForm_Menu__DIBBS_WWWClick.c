/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Menu.DIBBS_WWWClick at 0x0050e804.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Menu__DIBBS_WWWClick(void)

{
  undefined1 *puVar1;
  LPCSTR lpFile;
  undefined4 *in_FS_OFFSET;
  LPCSTR lpParameters;
  LPCSTR lpDirectory;
  INT nShowCmd;
  undefined4 uStack_28;
  undefined1 *puStack_24;
  undefined1 *puStack_20;
  undefined4 local_1c;
  undefined1 local_18;
  undefined4 local_14;
  undefined1 local_10;
  undefined4 local_c;
  undefined4 local_8;
  
  puStack_20 = &stack0xfffffffc;
  local_c = 0;
  local_8 = 0;
  puStack_24 = &LAB_0050e8ac;
  uStack_28 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_28;
  local_1c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x34c);
  local_18 = 0;
  local_14 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x350);
  local_10 = 0;
  FUN_0040aeac(*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x4d0),&local_1c,1,&local_c);
  FUN_00404a58(&local_8,"http://",local_c);
  nShowCmd = 1;
  lpDirectory = (LPCSTR)0x0;
  lpParameters = (LPCSTR)0x0;
  lpFile = (LPCSTR)FUN_00404c0c(local_8);
  ShellExecuteA((HWND)0x0,"open",lpFile,lpParameters,lpDirectory,nShowCmd);
  puVar1 = puStack_20;
  *in_FS_OFFSET = uStack_28;
  puStack_20 = &LAB_0050e8b3;
  puStack_24 = (undefined1 *)0x50e8ab;
  FUN_00404760(&local_c,2,puVar1);
  return;
}


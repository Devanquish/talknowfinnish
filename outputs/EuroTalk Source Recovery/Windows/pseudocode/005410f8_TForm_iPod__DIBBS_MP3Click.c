/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_iPod.DIBBS_MP3Click at 0x005410f8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_iPod__DIBBS_MP3Click(int param_1)

{
  undefined1 *puVar1;
  LPCSTR lpFile;
  int iVar2;
  undefined4 *in_FS_OFFSET;
  float10 in_ST0;
  undefined8 in_stack_ffffffd0;
  undefined8 uVar3;
  undefined4 uVar4;
  INT nShowCmd;
  undefined4 local_24;
  undefined1 *local_20;
  undefined1 *local_1c;
  undefined4 uStack_18;
  undefined1 *puStack_14;
  undefined1 *local_10;
  int local_c;
  int local_8;
  
  local_10 = &stack0xfffffffc;
  iVar2 = 7;
  do {
    iVar2 = iVar2 + -1;
  } while (iVar2 != 0);
  puStack_14 = &LAB_005412e1;
  uVar4 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_18;
  _local_1c = CONCAT44(uVar4,0x54111d);
  local_8 = param_1;
  FUN_0040c0d4();
  uStack_18 = (undefined4)((ulonglong)(double)in_ST0 >> 0x20);
  local_1c = (undefined1 *)0x54112b;
  FUN_0053f958(local_8,1);
  _local_1c = CONCAT44(uStack_18,&stack0xfffffffc);
  local_20 = &LAB_0054126a;
  local_24 = *in_FS_OFFSET;
  *in_FS_OFFSET = &local_24;
  FUN_00541374(local_8,"My Music",&local_c);
  if (local_c == 0) {
    FUN_00541374(local_8,"Desktop",&local_c);
    if (local_c == 0) {
      FUN_0040dffc(PTR_DAT_00408534,1,"Can\'t locate My Music or desktop directory");
      FUN_00404114();
    }
  }
  FUN_00404a14(&local_c,"\\EuroTalk");
  FUN_00544fec(*(undefined4 *)PTR_DAT_00552a08,&local_20);
  FUN_00404a58(&local_10,"Talk Now! ",local_20);
  FUN_00541444(local_8,local_c,local_10);
  if (*(char *)(local_8 + 0x335) == '\0') {
    FUN_0053f938(local_8,5,&stack0xffffffd0);
    FUN_004049d4(&stack0xffffffd4,(int)in_stack_ffffffd0);
    uVar4 = (undefined4)((ulonglong)in_stack_ffffffd0 >> 0x20);
    FUN_0040c0d4();
    FUN_0040cd50(&stack0xffffffc4);
    FUN_004396e4(uVar4,&stack0xffffffc8,0);
  }
  else {
    uVar4 = 0x5411ce;
    FUN_0053f938(local_8,4,&stack0xffffffd8);
    FUN_004049d4(&local_24,uVar4);
    FUN_004396d8(local_24);
  }
  if (*(char *)(local_8 + 0x335) == '\0') {
    nShowCmd = 1;
    uVar3 = 0;
    lpFile = (LPCSTR)FUN_00404c0c(local_c);
    ShellExecuteA((HWND)0x0,"explore",lpFile,(LPCSTR)uVar3,(LPCSTR)((ulonglong)uVar3 >> 0x20),
                  nShowCmd);
  }
  puVar1 = local_1c;
  *in_FS_OFFSET = local_24;
  _local_1c = CONCAT44(uStack_18,&LAB_00541271);
  local_20 = (undefined1 *)0x541269;
  FUN_0053f958(local_8,0,puVar1);
  return;
}


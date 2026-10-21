/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_iPod.DIBBS_iTunesClick at 0x0053ff44.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_iPod__DIBBS_iTunesClick(int param_1)

{
  int iVar1;
  undefined1 *puVar2;
  int *piVar3;
  LPCSTR lpFile;
  undefined2 extraout_var;
  int *in_FS_OFFSET;
  undefined4 local_68;
  undefined4 local_64;
  undefined4 local_60;
  undefined4 in_stack_ffffffa4;
  undefined4 in_stack_ffffffa8;
  undefined4 in_stack_ffffffac;
  undefined4 uVar4;
  undefined8 in_stack_ffffffb0;
  undefined8 uVar5;
  INT nShowCmd;
  undefined4 uVar6;
  int *local_44;
  int local_40;
  undefined1 *local_3c;
  int *local_38;
  int local_34;
  undefined1 *local_30;
  undefined1 *local_2c;
  int local_28;
  undefined1 *local_24;
  undefined1 *local_20;
  int local_10;
  undefined4 local_c;
  int local_8;
  
  local_20 = &stack0xfffffffc;
  local_10 = 0xc;
  do {
    local_10 = local_10 + -1;
  } while (local_10 != 0);
  local_24 = &LAB_00540299;
  local_28 = *in_FS_OFFSET;
  *in_FS_OFFSET = (int)&local_28;
  local_2c = (undefined1 *)0x53ff6d;
  local_8 = param_1;
  FUN_0040c0d4();
  local_2c = (undefined1 *)0x53ff7b;
  FUN_0053f958(local_8,1);
  local_30 = &LAB_005401d7;
  local_34 = *in_FS_OFFSET;
  *in_FS_OFFSET = (int)&local_34;
  local_3c = &LAB_0053ffc1;
  local_40 = *in_FS_OFFSET;
  *in_FS_OFFSET = (int)&local_40;
  local_44 = (int *)0x53ffa4;
  local_38 = (int *)&stack0xfffffffc;
  local_2c = &stack0xfffffffc;
  FUN_00531e60(PTR_DAT_00531e08,&local_20);
  local_44 = (int *)0x53ffb4;
  FUN_004066b4(local_8 + 0x338,local_20);
  piVar3 = local_38;
  iVar1 = local_40;
  *in_FS_OFFSET = local_40;
  local_38 = &local_34;
  local_3c = (undefined1 *)0x1;
  local_40 = 1;
  local_44 = *(int **)(local_8 + 0x338);
  (**(code **)(*local_44 + 0x58))(*local_44,iVar1,piVar3);
  FUN_004067ac();
  if ((short)local_34 == 0) {
    FUN_0053f938(local_8,1,&local_3c);
    FUN_004049d4(&local_38,local_3c);
    FUN_004395e0(local_38,1,CONCAT22(extraout_var,DAT_005402ac));
    nShowCmd = 1;
    uVar5 = 0;
    FUN_0053f938(local_8,2,&local_44);
    FUN_004049d4(&local_40,local_44);
    lpFile = (LPCSTR)FUN_00404c0c(local_40);
    local_60 = 0x5400c6;
    ShellExecuteA((HWND)0x0,"open",lpFile,(LPCSTR)uVar5,(LPCSTR)((ulonglong)uVar5 >> 0x20),nShowCmd)
    ;
    *(undefined4 *)(local_8 + 0x24c) = 2;
    FUN_004041c0();
    puVar2 = local_30;
    *in_FS_OFFSET = (int)local_38;
    local_30 = &LAB_005402a3;
    local_34 = 0x54021b;
    FUN_0040473c(&local_68,local_38,puVar2);
    local_34 = 0x540223;
    FUN_00404e58(&stack0xffffffa4);
    local_34 = 0x54022b;
    FUN_0040473c(&stack0xffffffa8);
    local_34 = 0x540233;
    FUN_00404e58(&stack0xffffffac);
    local_34 = 0x540240;
    FUN_00404760(&stack0xffffffb0,3);
    local_34 = 0x540248;
    FUN_00404e58(&local_44);
    local_34 = 0x540250;
    FUN_0040473c(&local_40);
    local_34 = 0x540258;
    FUN_00404e58(&local_3c);
    local_34 = 0x540260;
    FUN_0040473c(&local_38);
    local_34 = 0x540268;
    FUN_00404e58(&local_30);
    local_34 = 0x540270;
    FUN_0040473c(&local_2c);
    local_34 = 0x540278;
    FUN_00404e58(&local_28);
    local_34 = 0x540280;
    FUN_0040473c(&local_24);
    local_34 = 0x540288;
    FUN_0040669c(&local_20);
    local_34 = 0x540290;
    FUN_00404e58(&local_10);
    local_34 = 0x540298;
    FUN_0040473c(&local_c);
    return;
  }
  FUN_00404a58(&local_c,*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x398),"\\iPod");
  FUN_00544fec(*(undefined4 *)PTR_DAT_00552a08,&stack0xffffffb4);
  uVar6 = 0x540116;
  FUN_00404a58(&stack0xffffffb8,"Talk Now! ",(int)((ulonglong)in_stack_ffffffb0 >> 0x20));
  uVar4 = (undefined4)in_stack_ffffffb0;
  FUN_00405008(&local_10,uVar6);
  FUN_005402dc(local_8,local_c,local_10);
  if (*(char *)(local_8 + 0x335) == '\0') {
    FUN_0053f938(local_8,5,&stack0xffffffa4);
    FUN_004049d4(&stack0xffffffa8,in_stack_ffffffa4);
    FUN_0040c0d4();
    FUN_0040cd50(&local_68);
    local_64 = local_68;
    local_60 = CONCAT31(local_60._1_3_,0xb);
    FUN_004396e4(in_stack_ffffffa8,&local_64,0);
  }
  else {
    FUN_0053f938(local_8,4,&stack0xffffffac);
    FUN_004049d4(&stack0xffffffb0,in_stack_ffffffac);
    FUN_004396d8(uVar4);
  }
  puVar2 = local_3c;
  *in_FS_OFFSET = (int)local_44;
  local_3c = &DAT_005401de;
  local_40 = 0x5401bf;
  FUN_0040669c(local_8 + 0x338,local_44,puVar2);
  local_40 = 0x5401cc;
  FUN_0040669c(local_8 + 0x33c);
  local_40 = 0x5401d6;
  FUN_0053f958(local_8,0);
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NewUser.FormCreate at 0x00507be0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NewUser__FormCreate(int param_1)

{
  int iVar1;
  undefined *puVar2;
  undefined1 *puVar3;
  int iVar4;
  undefined4 *in_FS_OFFSET;
  undefined4 uVar5;
  undefined1 *puStack_2c;
  undefined1 *puStack_28;
  undefined1 *puStack_24;
  undefined4 local_14;
  undefined4 local_10;
  undefined1 local_c;
  undefined4 local_8;
  
  puVar2 = PTR_DAT_00552a08;
  puStack_24 = &stack0xfffffffc;
  local_14 = 0;
  puStack_28 = &LAB_00507d5b;
  puStack_2c = (undefined1 *)*in_FS_OFFSET;
  *in_FS_OFFSET = &puStack_2c;
  if (*(char *)(*(int *)puVar2 + 0x355) != '\0') {
    iVar1 = *(int *)(param_1 + 0x310);
    *(undefined4 *)(iVar1 + 0x264) = *(undefined4 *)PTR_DAT_00552d54;
    *(undefined1 **)(iVar1 + 0x260) = &LAB_004e7074;
  }
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x2fc),*(undefined4 *)(*(int *)puVar2 + 0x32c));
  local_10 = *(undefined4 *)(*(int *)puVar2 + 0x33c);
  local_c = 0xb;
  uVar5 = 0;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),&DAT_00507d94,"%s\\general\\welcome.png",0,&local_10
              );
  FUN_00461394(*(undefined4 *)(param_1 + 0x30c),*(undefined4 *)(*(int *)puVar2 + 0x4b8));
  FUN_0042ab84(*(undefined4 *)(*(int *)(param_1 + 0x30c) + 0x68),
               *(undefined4 *)(*(int *)puVar2 + 0xcd4));
  FUN_0042ac8c(*(undefined4 *)(*(int *)(param_1 + 0x30c) + 0x68),
               *(undefined1 *)(*(int *)puVar2 + 0xcd1));
  iVar1 = *(int *)(*(int *)(param_1 + 0x30c) + 0x160);
  local_8 = *(undefined4 *)(iVar1 + 0xc);
  FUN_0042b978(iVar1,*(undefined4 *)(*(int *)(param_1 + 0x30c) + 0x68));
  while( true ) {
    iVar1 = *(int *)(param_1 + 0x30c);
    FUN_00461364(iVar1,&local_14);
    iVar4 = FUN_0042b8b8(*(undefined4 *)(iVar1 + 0x160),local_14);
    iVar1 = *(int *)(param_1 + 0x30c);
    if (iVar4 <= *(int *)(iVar1 + 0x48)) break;
    iVar4 = FUN_0042ab3c(*(undefined4 *)(*(int *)(*(int *)(param_1 + 0x30c) + 0x160) + 0xc));
    FUN_0042ab44(*(undefined4 *)(*(int *)(iVar1 + 0x160) + 0xc),iVar4 + -1);
  }
  FUN_00461458(*(int *)(param_1 + 0x30c),
               *(undefined4 *)(*(int *)(*(int *)(param_1 + 0x30c) + 0x160) + 0xc));
  FUN_0042b978(*(undefined4 *)(*(int *)(param_1 + 0x30c) + 0x160),local_8);
  FUN_004618a4(*(undefined4 *)(param_1 + 0x30c));
  puVar3 = puStack_2c;
  *in_FS_OFFSET = uVar5;
  puStack_2c = &LAB_00507d62;
  FUN_0040473c(&local_14,uVar5,puVar3);
  return;
}


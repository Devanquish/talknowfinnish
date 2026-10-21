/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Print.FormCreate at 0x004f7b78.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Print__FormCreate(int param_1)

{
  undefined *puVar1;
  char cVar2;
  undefined4 uVar3;
  undefined4 *in_FS_OFFSET;
  undefined4 uVar4;
  undefined4 uVar5;
  undefined1 *puVar6;
  undefined4 uStack_2c;
  undefined1 *puStack_28;
  undefined1 *puStack_24;
  undefined4 local_18;
  undefined4 local_14;
  undefined1 local_10;
  undefined3 uStack_f;
  undefined4 local_c;
  undefined4 local_8;
  
  puVar1 = PTR_DAT_00552a08;
  puStack_24 = &stack0xfffffffc;
  puVar6 = &stack0xfffffffc;
  local_8 = 0;
  local_c = 0;
  local_10 = 0;
  uStack_f = 0;
  local_14 = 0;
  local_18 = 0;
  puStack_28 = &LAB_004f7d5d;
  uStack_2c = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_2c;
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x300),*(undefined4 *)(*(int *)puVar1 + 0x32c));
  uVar5 = 0xffffffff;
  FUN_00548f00(*(undefined4 *)puVar1,&local_8);
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),"Title",local_8,uVar5,puVar6);
  if (*(int *)(*(int *)puVar1 + 0x334) != 0) {
    local_14 = *(undefined4 *)(*(int *)puVar1 + 0x334);
    local_10 = 0xb;
    FUN_0040aeac("%s\\Interface\\Common\\Print\\footer.png",&local_14,0,&local_c);
    cVar2 = FUN_0040a2c8(local_c);
    if (cVar2 != '\0') {
      local_14 = *(undefined4 *)(*(int *)puVar1 + 0x334);
      _local_10 = CONCAT31(uStack_f,0xb);
      uVar4 = 0;
      FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),"Footer",
                   "%s\\Interface\\Common\\Print\\footer.png",0,&local_14);
      goto LAB_004f7c5c;
    }
  }
  local_14 = *(undefined4 *)(*(int *)puVar1 + 0x330);
  _local_10 = CONCAT31(uStack_f,0xb);
  uVar4 = 0;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x300),"Footer","%s\\Common\\Print\\footer.png",0,&local_14
              );
LAB_004f7c5c:
  FUN_00404a58(&local_18,*(undefined4 *)(*(int *)puVar1 + 0x338),"\\TLIT");
  uVar3 = FUN_004de01c(local_18);
  FUN_00461284(*(undefined4 *)(param_1 + 0x310),uVar3);
  *(undefined4 *)(param_1 + 0x348) = *(undefined4 *)(*(int *)(param_1 + 0x330) + 0x40);
  *(undefined4 *)(param_1 + 0x34c) = *(undefined4 *)(*(int *)(param_1 + 0x330) + 0x44);
  *(undefined4 *)(param_1 + 0x350) = *(undefined4 *)(*(int *)(param_1 + 0x30c) + 0x40);
  *(undefined4 *)(param_1 + 0x354) = *(undefined4 *)(*(int *)(param_1 + 0x30c) + 0x44);
  *(undefined4 *)(param_1 + 0x358) = *(undefined4 *)(*(int *)(param_1 + 0x310) + 0x40);
  *(undefined4 *)(param_1 + 0x35c) = *(undefined4 *)(*(int *)(param_1 + 0x310) + 0x44);
  *(undefined4 *)(param_1 + 0x360) = *(undefined4 *)(*(int *)(param_1 + 800) + 0x40);
  *(undefined4 *)(param_1 + 0x364) = *(undefined4 *)(*(int *)(param_1 + 800) + 0x44);
  *(undefined4 *)(param_1 + 0x368) = *(undefined4 *)(*(int *)(param_1 + 0x324) + 0x40);
  *(undefined4 *)(param_1 + 0x36c) = *(undefined4 *)(*(int *)(param_1 + 0x324) + 0x44);
  *(undefined4 *)(param_1 + 0x370) = *(undefined4 *)(*(int *)(param_1 + 0x328) + 0x40);
  *(undefined4 *)(param_1 + 0x374) = *(undefined4 *)(*(int *)(param_1 + 0x328) + 0x44);
  *in_FS_OFFSET = uVar4;
  FUN_0040473c(&local_18,uVar4,uVar5,&LAB_004f7d64);
  FUN_00404760(&local_c,2);
  return;
}


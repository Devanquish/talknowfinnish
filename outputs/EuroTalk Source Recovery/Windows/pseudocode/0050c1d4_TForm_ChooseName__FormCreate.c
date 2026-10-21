/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ChooseName.FormCreate at 0x0050c1d4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ChooseName__FormCreate(int param_1)

{
  undefined *puVar1;
  char cVar2;
  int iVar3;
  undefined4 uVar4;
  undefined4 *in_FS_OFFSET;
  undefined4 uVar5;
  undefined4 in_stack_ffffffb4;
  undefined4 *puVar6;
  undefined4 uStack_3c;
  undefined1 *puStack_38;
  undefined1 *puStack_34;
  undefined4 local_24;
  undefined4 local_20;
  undefined1 local_1c;
  undefined4 local_18;
  undefined1 local_14;
  undefined4 local_10;
  undefined1 local_c;
  undefined4 local_8;
  
  puVar1 = PTR_DAT_00552a08;
  puStack_34 = &stack0xfffffffc;
  local_24 = 0;
  local_8 = 0;
  puStack_38 = &LAB_0050c454;
  uStack_3c = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_3c;
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x2fc),*(undefined4 *)(*(int *)puVar1 + 0x32c));
  if (*(int *)(*(int *)puVar1 + 0x334) != 0) {
    local_18 = *(undefined4 *)(*(int *)puVar1 + 0x334);
    local_14 = 0xb;
    local_10 = *(undefined4 *)(*(int *)puVar1 + 0x34c);
    local_c = 0;
    FUN_0040aeac("%s\\Sources\\%dSource\\General\\CDFront.png",&local_18,1,&local_8);
    cVar2 = FUN_0040a2c8(local_8);
    if (cVar2 != '\0') {
      local_18 = *(undefined4 *)(*(int *)puVar1 + 0x334);
      local_14 = 0xb;
      local_10 = *(undefined4 *)(*(int *)puVar1 + 0x34c);
      local_c = 0;
      FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),&DAT_0050c49c,
                   "%s\\Sources\\%dSource\\General\\CDFront.png",1,&local_18);
      goto LAB_0050c2be;
    }
  }
  local_20 = *(undefined4 *)(*(int *)puVar1 + 0x340);
  local_1c = 0xb;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),&DAT_0050c49c,"%s\\general\\cdfront.png",0,&local_20
              );
LAB_0050c2be:
  if (*(char *)(*(int *)puVar1 + 0xcba) != '\0') {
    puVar6 = &local_20;
    in_stack_ffffffb4 = 0xffffffff;
    FUN_00548f00(*(undefined4 *)puVar1,&local_24);
    FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),"Label",local_24,in_stack_ffffffb4,puVar6);
  }
  FUN_00461284(*(undefined4 *)(param_1 + 0x318),*(undefined1 *)(*(int *)puVar1 + 0xcba));
  local_20 = *(undefined4 *)(*(int *)puVar1 + 0x33c);
  local_1c = 0xb;
  uVar5 = 0;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),&DAT_0050c4fc,"%s\\general\\register.png",0,
               &local_20);
  *(undefined4 *)(param_1 + 0x340) = 1;
  *(undefined4 *)(param_1 + 0x348) = 0;
  iVar3 = FUN_004a68e0(PTR_DAT_004a6888,1,param_1,0x14);
  *(int *)(param_1 + 0x334) = iVar3;
  *(int *)(iVar3 + 0x14) = param_1;
  *(undefined1 **)(iVar3 + 0x10) = &LAB_0050c5b8;
  uVar4 = (**(code **)(**(int **)(*(int *)puVar1 + 0x4c8) + 0x14))();
  *(undefined4 *)(param_1 + 0x350) = uVar4;
  FUN_0042ab84(*(undefined4 *)(*(int *)(param_1 + 800) + 0x68),
               *(undefined4 *)(*(int *)puVar1 + 0xcd4));
  FUN_0042ac8c(*(undefined4 *)(*(int *)(param_1 + 800) + 0x68),
               *(undefined1 *)(*(int *)puVar1 + 0xcd1));
  FUN_0050c034(param_1);
  FUN_00461394(*(undefined4 *)(param_1 + 0x328),0);
  FUN_0042ab84(*(undefined4 *)(*(int *)(param_1 + 0x328) + 0x68),
               *(undefined4 *)(*(int *)puVar1 + 0xcd4));
  FUN_0042ac8c(*(undefined4 *)(*(int *)(param_1 + 0x328) + 0x68),
               *(undefined1 *)(*(int *)puVar1 + 0xcd1));
  (**(code **)(**(int **)(param_1 + 0x310) + 100))
            (*(int **)(param_1 + 0x310),1 < *(int *)(param_1 + 0x340));
  (**(code **)(**(int **)(param_1 + 0x314) + 100))
            (*(int **)(param_1 + 0x314),*(int *)(param_1 + 0x340) < *(int *)(param_1 + 0x350) + -0xb
            );
  if (*(int *)(param_1 + 0x350) == 1) {
    *(undefined4 *)(param_1 + 0x348) = 1;
    FUN_0050c710(param_1);
    (**(code **)(**(int **)(param_1 + 0x324) + 100))(*(int **)(param_1 + 0x324),1);
  }
  *in_FS_OFFSET = uVar5;
  FUN_0040473c(&local_24,uVar5,in_stack_ffffffb4,&LAB_0050c45b);
  FUN_0040473c(&local_8);
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_TypeName.FormCreate at 0x0050cc6c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_TypeName__FormCreate(int param_1)

{
  undefined *puVar1;
  char cVar2;
  undefined4 *in_FS_OFFSET;
  undefined4 in_stack_ffffffb0;
  undefined4 *puVar3;
  undefined4 uVar4;
  undefined4 uStack_40;
  undefined1 *puStack_3c;
  undefined1 *puStack_38;
  undefined4 local_2c;
  int local_28;
  undefined4 local_24;
  undefined4 local_20;
  undefined1 local_1c;
  undefined4 local_18;
  undefined1 local_14;
  undefined4 local_10;
  undefined1 local_c;
  undefined4 local_8;
  
  puVar1 = PTR_DAT_00552a08;
  puStack_38 = &stack0xfffffffc;
  local_28 = 0;
  local_2c = 0;
  local_24 = 0;
  local_8 = 0;
  puStack_3c = &LAB_0050ce1e;
  uStack_40 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_40;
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
      uVar4 = 1;
      FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),&DAT_0050ce64,
                   "%s\\Sources\\%dSource\\General\\CDFront.png",1,&local_18);
      goto LAB_0050cd5b;
    }
  }
  local_20 = *(undefined4 *)(*(int *)puVar1 + 0x340);
  local_1c = 0xb;
  uVar4 = 0;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),&DAT_0050ce64,"%s\\general\\cdfront.png",0,&local_20
              );
LAB_0050cd5b:
  if (*(char *)(*(int *)puVar1 + 0xcba) != '\0') {
    puVar3 = &local_20;
    in_stack_ffffffb0 = 0xffffffff;
    FUN_00548f00(*(undefined4 *)puVar1,&local_24);
    FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),"Label",local_24,in_stack_ffffffb0,puVar3);
  }
  FUN_00461284(*(undefined4 *)(param_1 + 0x310),*(undefined1 *)(*(int *)puVar1 + 0xcba));
  FUN_0042ab84(*(undefined4 *)(*(int *)(param_1 + 0x318) + 0x68),
               *(undefined4 *)(*(int *)puVar1 + 0xcd4));
  FUN_0042ac8c(*(undefined4 *)(*(int *)(param_1 + 0x318) + 0x68),
               *(undefined1 *)(*(int *)puVar1 + 0xcd1));
  FUN_00461364(*(undefined4 *)(param_1 + 0x318),&local_2c);
  FUN_00409724(local_2c,&local_28);
  (**(code **)(**(int **)(param_1 + 0x314) + 100))(*(int **)(param_1 + 0x314),local_28 != 0);
  *in_FS_OFFSET = in_stack_ffffffb0;
  FUN_0040473c(&local_2c,in_stack_ffffffb0,uVar4,&LAB_0050ce25);
  FUN_00404760(&local_28,2);
  FUN_0040473c(&local_8);
  return;
}


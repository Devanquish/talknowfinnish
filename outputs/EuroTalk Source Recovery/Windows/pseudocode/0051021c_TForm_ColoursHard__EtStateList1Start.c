/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ColoursHard.EtStateList1Start at 0x0051021c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ColoursHard__EtStateList1Start(int param_1)

{
  undefined *puVar1;
  undefined4 uVar2;
  int iVar3;
  
  puVar1 = PTR_DAT_00552a08;
  if (*(char *)(*(int *)PTR_DAT_00552a08 + 0x35c) == '\0') {
    FUN_00402fb4();
  }
  else {
    *(undefined4 *)PTR_DAT_00552f7c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0xcc4);
  }
  *(undefined4 *)(param_1 + 0x49c) = *(undefined4 *)(*(int *)(param_1 + 0x3d8) + 0x40);
  *(undefined4 *)(param_1 + 0x4a0) = *(undefined4 *)(*(int *)(param_1 + 0x3d8) + 0x44);
  *(undefined4 *)(param_1 + 0x4a4) = *(undefined4 *)(*(int *)(param_1 + 0x3d8) + 0x48);
  *(undefined4 *)(param_1 + 0x4a8) = *(undefined4 *)(*(int *)(param_1 + 0x3d8) + 0x4c);
  FUN_00404790(param_1 + 0x498,"010203040506070809101112");
  iVar3 = 1;
  do {
    uVar2 = FUN_005491f8(*(undefined4 *)puVar1,param_1 + 0x498,2);
    *(undefined4 *)(param_1 + 0x46c + iVar3 * 4) = uVar2;
    iVar3 = iVar3 + 1;
  } while (iVar3 != 0xb);
  iVar3 = FUN_005491f8(*(undefined4 *)puVar1,param_1 + 0x498,2);
  FUN_004618a4(*(undefined4 *)(param_1 + 0x43c + iVar3 * 4));
  iVar3 = FUN_005491f8(*(undefined4 *)puVar1,param_1 + 0x498,2);
  FUN_004618a4(*(undefined4 *)(param_1 + 0x43c + iVar3 * 4));
  FUN_004faeb0(param_1,0);
  FUN_004fae84(param_1,1);
  return;
}


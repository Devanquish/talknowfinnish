/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizEasy.EtStateList1DealCardEntry at 0x004fcbc0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizEasy__EtStateList1DealCardEntry(int param_1)

{
  int *piVar1;
  undefined1 *puVar2;
  int iVar3;
  undefined4 *in_FS_OFFSET;
  undefined4 uVar4;
  undefined1 *puStack_3c;
  undefined1 *puStack_38;
  undefined1 *puStack_34;
  undefined4 local_28;
  undefined1 local_24;
  undefined4 local_20;
  undefined1 local_1c;
  undefined4 local_18;
  undefined1 local_14;
  int local_10;
  undefined1 local_c;
  undefined4 local_8;
  
  puStack_34 = &stack0xfffffffc;
  local_8 = 0;
  puStack_38 = &LAB_004fcd07;
  puStack_3c = (undefined1 *)*in_FS_OFFSET;
  *in_FS_OFFSET = &puStack_3c;
  iVar3 = FUN_004fc528(param_1,param_1 + 0x468);
  *(int *)(param_1 + 0x46c + *(int *)(param_1 + 0x460) * 4) = iVar3;
  FUN_004047d4(&local_8,(&PTR_DAT_0054fb80)[iVar3 / 100]);
  local_28 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_24 = 0xb;
  local_20 = local_8;
  local_1c = 0xb;
  local_18 = local_8;
  local_14 = 0xb;
  local_10 = iVar3 % 100;
  local_c = 0;
  uVar4 = 3;
  FUN_004e1d50(*(undefined4 *)(param_1 + 0x3a0),*(int *)(param_1 + 0x460) + 7,
               "%s\\Memory\\Pics\\%s\\%s%d.png",3,&local_28);
  FUN_004615c4(*(undefined4 *)
                (param_1 + 0x49c + *(int *)(&DAT_0054fbc0 + *(int *)(param_1 + 0x460) * 4) * 4));
  FUN_004a653c(*(undefined4 *)
                (param_1 + 0x49c + *(int *)(&DAT_0054fbc0 + *(int *)(param_1 + 0x460) * 4) * 4),
               *(undefined4 *)(&DAT_0054fbec + *(int *)(param_1 + 0x460) * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x4a0 + *(int *)(param_1 + 0x460) * 4));
  piVar1 = *(int **)(param_1 + 0x4a0 + *(int *)(param_1 + 0x460) * 4);
  (**(code **)(*piVar1 + 100))(piVar1,1);
  FUN_004a6bd4(*(undefined4 *)(param_1 + 0x35c),300,
               *(undefined4 *)(param_1 + 0x4a0 + *(int *)(param_1 + 0x460) * 4),DAT_004fcd38,2,0);
  puVar2 = puStack_3c;
  *in_FS_OFFSET = uVar4;
  puStack_3c = &LAB_004fcd0e;
  FUN_0040473c(&local_8,uVar4,puVar2);
  return;
}


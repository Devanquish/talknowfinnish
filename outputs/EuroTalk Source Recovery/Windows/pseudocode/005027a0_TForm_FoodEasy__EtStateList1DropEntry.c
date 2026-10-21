/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_FoodEasy.EtStateList1DropEntry at 0x005027a0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_FoodEasy__EtStateList1DropEntry(int param_1,undefined4 param_2,undefined4 param_3)

{
  int iVar1;
  undefined4 uVar2;
  uint uVar3;
  int iVar4;
  undefined4 local_1c;
  undefined1 local_18;
  int local_14;
  uint local_10;
  
  local_1c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_18 = 0xb;
  local_14 = FUN_004de8fc(6,param_2,param_3,1);
  local_14 = local_14 + 1;
  local_10 = local_10 & 0xffffff00;
  FUN_004e8498(param_1,"%s\\Food\\Easy\\Sounds\\pot%d.wav",&local_1c);
  *(undefined4 *)(param_1 + 0x51c) =
       *(undefined4 *)(*(int *)(param_1 + 0x4a4 + *(int *)(param_1 + 0x504) * 4) + 0x40);
  *(undefined4 *)(param_1 + 0x520) =
       *(undefined4 *)(*(int *)(param_1 + 0x4a4 + *(int *)(param_1 + 0x504) * 4) + 0x44);
  iVar1 = FUN_00460dac(param_1);
  local_10 = (iVar1 - *(int *)(param_1 + 0x47c)) - *(int *)(param_1 + 0x520);
  uVar2 = FUN_0040305c();
  *(undefined4 *)(param_1 + 0x524) = uVar2;
  uVar3 = FUN_00460d68(param_1);
  iVar1 = (int)uVar3 >> 1;
  if (iVar1 < 0) {
    iVar1 = iVar1 + (uint)((uVar3 & 1) != 0);
  }
  iVar4 = (int)*(uint *)(param_1 + 0x478) >> 1;
  if (iVar4 < 0) {
    iVar4 = iVar4 + (uint)((*(uint *)(param_1 + 0x478) & 1) != 0);
  }
  iVar4 = (iVar1 - *(int *)(param_1 + 0x51c)) - iVar4;
  *(int *)(param_1 + 0x528) = iVar4;
  *(int *)(param_1 + 0x52c) = (iVar4 * 0xf) / 300;
  FUN_004a6c88(*(undefined4 *)(param_1 + 0x35c),500,
               *(undefined4 *)(param_1 + 0x4a4 + *(int *)(param_1 + 0x504) * 4),
               CONCAT31((int3)((uint)*(undefined4 *)(param_1 + 0x524) >> 8),DAT_005028d8),
               &LAB_005028dc,param_1,*(undefined4 *)(param_1 + 0x524),0);
  return;
}


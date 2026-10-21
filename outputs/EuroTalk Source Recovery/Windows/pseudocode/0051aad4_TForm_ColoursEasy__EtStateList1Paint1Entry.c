/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ColoursEasy.EtStateList1Paint1Entry at 0x0051aad4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ColoursEasy__EtStateList1Paint1Entry(int param_1)

{
  int iVar1;
  uint uVar2;
  int iVar3;
  undefined4 local_1c;
  undefined1 *local_18;
  undefined4 local_14;
  undefined1 local_10;
  undefined4 local_c;
  undefined1 local_8;
  
  local_18 = (undefined1 *)&local_14;
  local_14 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_10 = 0xb;
  local_c = *(undefined4 *)(param_1 + 0x414);
  local_8 = 0;
  local_1c = 1;
  FUN_004e1d50(*(undefined4 *)(param_1 + 0x3a0),8,"%s\\Colours\\Easy\\Brushes\\Brush%d.png");
  local_1c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_18 = (undefined1 *)CONCAT31(local_18._1_3_,0xb);
  local_14 = *(undefined4 *)(param_1 + 0x414);
  local_10 = 0;
  FUN_004e1d50(*(undefined4 *)(param_1 + 0x3a0),1,"%s\\Colours\\Easy\\Cars\\CO%dX.png",1,&local_1c);
  FUN_0049d250(*(undefined4 *)(*(int *)(param_1 + 0x3bc) + 0x224),6);
  iVar1 = *(int *)(param_1 + 0x3bc + *(int *)(param_1 + 0x418) * 4);
  uVar2 = *(uint *)(iVar1 + 0x48);
  iVar3 = (int)uVar2 >> 1;
  if (iVar3 < 0) {
    iVar3 = iVar3 + (uint)((uVar2 & 1) != 0);
  }
  FUN_00460ad4(*(int *)(param_1 + 0x3bc),
               (*(int *)(iVar1 + 0x40) + iVar3) - *(int *)(*(int *)(param_1 + 0x3bc) + 0x48));
  iVar1 = *(int *)(param_1 + 0x3bc + *(int *)(param_1 + 0x418) * 4);
  uVar2 = *(uint *)(iVar1 + 0x4c);
  iVar3 = (int)uVar2 >> 1;
  if (iVar3 < 0) {
    iVar3 = iVar3 + (uint)((uVar2 & 1) != 0);
  }
  FUN_00460af8(*(int *)(param_1 + 0x3bc),
               (*(int *)(iVar1 + 0x44) + iVar3) - *(int *)(*(int *)(param_1 + 0x3bc) + 0x4c));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x3bc));
  return;
}


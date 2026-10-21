/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_TimeHard.EtStateList1ShowClockEntry at 0x0051e774.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_TimeHard__EtStateList1ShowClockEntry(int param_1)

{
  int iVar1;
  int iVar2;
  uint uVar3;
  int iVar4;
  int iVar5;
  
  iVar1 = FUN_00403904(PTR_LAB_0051d8d8,1);
  *(undefined4 *)(iVar1 + 4) = *(undefined4 *)(param_1 + 0x388);
  uVar3 = *(int *)(*(int *)(param_1 + 0x448) + 8) + 1;
  iVar4 = (int)uVar3 >> 1;
  if (iVar4 < 0) {
    iVar4 = iVar4 + (uint)((uVar3 & 1) != 0);
  }
  FUN_00432acc(*(int *)(param_1 + 0x448),iVar4,iVar1);
  iVar1 = *(int *)(*(int *)(param_1 + 0x448) + 8);
  if (-1 < iVar1 + -1) {
    iVar4 = 0;
    do {
      iVar2 = FUN_00432ab0(*(undefined4 *)(param_1 + 0x448),iVar4);
      iVar2 = *(int *)(param_1 + 0x3fc + *(int *)(iVar2 + 4) * 4);
      iVar5 = (int)*(uint *)(iVar2 + 0x48) >> 1;
      if (iVar5 < 0) {
        iVar5 = iVar5 + (uint)((*(uint *)(iVar2 + 0x48) & 1) != 0);
      }
      FUN_004a6a8c(*(undefined4 *)(param_1 + 0x35c),200,iVar2,0x218 - *(int *)(iVar2 + 0x4c),
                   (((iVar4 + 1) * 0x213) / (*(int *)(*(int *)(param_1 + 0x448) + 8) + 1) + 0xf0) -
                   iVar5);
      iVar4 = iVar4 + 1;
      iVar1 = iVar1 + -1;
    } while (iVar1 != 0);
  }
  return;
}


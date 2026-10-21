/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ColoursEasy.EtStateList1Paint3Entry at 0x0051ac40.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ColoursEasy__EtStateList1Paint3Entry(int param_1)

{
  int iVar1;
  int iVar2;
  int iVar3;
  int iVar4;
  
  FUN_0049d250(*(undefined4 *)(*(int *)(param_1 + 0x3bc) + 0x224),8);
  iVar1 = *(int *)(param_1 + 0x3b8);
  iVar4 = (int)*(uint *)(iVar1 + 0x48) >> 1;
  if (iVar4 < 0) {
    iVar4 = iVar4 + (uint)((*(uint *)(iVar1 + 0x48) & 1) != 0);
  }
  iVar2 = *(int *)(param_1 + 0x3bc);
  iVar3 = (int)*(uint *)(iVar1 + 0x4c) >> 1;
  if (iVar3 < 0) {
    iVar3 = iVar3 + (uint)((*(uint *)(iVar1 + 0x4c) & 1) != 0);
  }
  FUN_004a6a8c(*(undefined4 *)(param_1 + 0x35c),500,iVar2,
               (*(int *)(iVar1 + 0x44) + iVar3) - *(int *)(iVar2 + 0x4c),
               (*(int *)(iVar1 + 0x40) + iVar4) - *(int *)(iVar2 + 0x48));
  return;
}


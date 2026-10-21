/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Award.EtStateList1GoldEntry at 0x00525760.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Award__EtStateList1GoldEntry(int param_1)

{
  int iVar1;
  
  iVar1 = *(int *)(*(int *)PTR_DAT_00552a08 + 0x4c0);
  FUN_004a6c88(*(undefined4 *)(param_1 + 0x348),
               ((iVar1 + -0x5dc) * *(int *)(param_1 + 0x350)) / 0x708,
               *(undefined4 *)(param_1 + 0x310),
               CONCAT31((int3)((uint)*(int *)PTR_DAT_00552a08 >> 8),DAT_005257dc),&LAB_00525474,
               param_1,iVar1,0x5dc);
  FUN_004a6bd4(*(undefined4 *)(param_1 + 0x348),0x4b0,*(undefined4 *)(param_1 + 0x31c),DAT_005257dc,
               0xb,0);
  FUN_005254b8(param_1,*(undefined4 *)(param_1 + 0x33c));
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizHard.EtStateList1RightNodEntry at 0x0050606c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizHard__EtStateList1RightNodEntry(int param_1)

{
  int *piVar1;
  int iVar2;
  undefined4 uStack_28;
  undefined4 uStack_24;
  undefined4 uStack_20;
  undefined4 uStack_1c;
  undefined4 uStack_18;
  undefined4 uStack_14;
  undefined4 uStack_10;
  undefined4 uStack_c;
  
  if (*(char *)(param_1 + 0x539) == '\0') {
    iVar2 = *(int *)(param_1 + 0x528) / 100;
    FUN_005493c8(*(undefined4 *)PTR_DAT_00552a08,
                 CONCAT31((int3)((uint)iVar2 >> 8),(&DAT_0054fc4c)[iVar2]),
                 *(int *)(param_1 + 0x528) % 100);
    *(undefined1 *)(param_1 + 0x539) = 1;
  }
  piVar1 = *(int **)(param_1 + 0x4a0 + *(int *)(param_1 + 0x530) * 4);
  (**(code **)(*piVar1 + 100))(piVar1,0);
  FUN_004de83c(*(undefined4 *)(param_1 + 0x37c),
               *(undefined4 *)(param_1 + 0x4a0 + *(int *)(param_1 + 0x530) * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x37c));
  uStack_28 = 10;
  uStack_24 = 0;
  uStack_20 = 0xb;
  uStack_1c = 0;
  uStack_18 = 10;
  uStack_14 = 0;
  uStack_10 = 0xb;
  uStack_c = 0;
  FUN_004a6c20(*(undefined4 *)(param_1 + 0x35c),800,*(undefined4 *)(param_1 + 0x3d4),DAT_00506148,7,
               &uStack_28);
  return;
}


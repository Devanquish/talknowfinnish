/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizHard.EtStateList1WrongSpeakEntry at 0x00505de0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizHard__EtStateList1WrongSpeakEntry(int param_1)

{
  int iVar1;
  
  if (*(char *)(param_1 + 0x539) == '\0') {
    iVar1 = *(int *)(param_1 + 0x528) / 100;
    FUN_00549384(*(undefined4 *)PTR_DAT_00552a08,
                 CONCAT31((int3)((uint)iVar1 >> 8),(&DAT_0054fc4c)[iVar1]),
                 *(int *)(param_1 + 0x528) % 100);
    *(undefined1 *)(param_1 + 0x539) = 1;
  }
  FUN_00505194(param_1,*(undefined4 *)(param_1 + 0x530));
  return;
}


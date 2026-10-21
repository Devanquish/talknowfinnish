/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_QuizEasy.EtStateList1WrongSpeakEntry at 0x004fd1b8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_QuizEasy__EtStateList1WrongSpeakEntry(int param_1)

{
  int iVar1;
  
  if (*(char *)(param_1 + 0x539) == '\0') {
    iVar1 = *(int *)(param_1 + 0x528) / 100;
    FUN_00549384(*(undefined4 *)PTR_DAT_00552a08,
                 CONCAT31((int3)((uint)iVar1 >> 8),(&DAT_0054fb74)[iVar1]),
                 *(int *)(param_1 + 0x528) % 100);
    *(undefined1 *)(param_1 + 0x539) = 1;
  }
  FUN_004fc8b0(param_1,*(undefined4 *)(param_1 + 0x530));
  return;
}


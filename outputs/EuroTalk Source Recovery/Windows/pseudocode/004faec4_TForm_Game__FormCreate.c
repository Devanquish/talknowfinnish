/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Game.FormCreate at 0x004faec4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Game__FormCreate(int param_1)

{
  undefined4 extraout_EDX;
  undefined4 extraout_EDX_00;
  
  TForm_Screen__FormCreate(param_1);
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x368),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  *(undefined4 *)(param_1 + 0x38c) = *(undefined4 *)(*(int *)(param_1 + 0x36c) + 0x48);
  FUN_00460b20(*(undefined4 *)(param_1 + 0x36c),0);
  (**(code **)(**(int **)(param_1 + 0x300) + 100))
            (*(int **)(param_1 + 0x300),
             CONCAT31((int3)((uint)extraout_EDX >> 8),
                      *(undefined1 *)(*(int *)PTR_DAT_00552a08 + 0x35c)) ^ 1);
  FUN_00461284(*(undefined4 *)(param_1 + 0x300),
               CONCAT31((int3)((uint)extraout_EDX_00 >> 8),
                        *(undefined1 *)(*(int *)PTR_DAT_00552a08 + 0x35c)) ^ 1);
  return;
}


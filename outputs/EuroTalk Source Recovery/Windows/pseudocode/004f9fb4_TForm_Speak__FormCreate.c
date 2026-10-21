/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Speak.FormCreate at 0x004f9fb4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Speak__FormCreate(int param_1)

{
  uint uVar1;
  int iVar2;
  
  TForm_Screen__FormCreate(param_1);
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x390),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x38c),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  *(undefined4 *)(param_1 + 0x3a8) = 0;
  iVar2 = *(int *)(param_1 + 0x35c);
  *(int *)(iVar2 + 0x14) = param_1;
  *(undefined1 **)(iVar2 + 0x10) = &LAB_004fa1c0;
  FUN_0040473c(param_1 + 0x3b4);
  uVar1 = 0x177 - *(int *)(*(int *)(param_1 + 0x394) + 0x48);
  iVar2 = (int)uVar1 >> 1;
  if (iVar2 < 0) {
    iVar2 = iVar2 + (uint)((uVar1 & 1) != 0);
  }
  *(int *)(param_1 + 0x3b0) = iVar2;
  *(undefined1 *)(param_1 + 0x3f9) = 0;
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Debug.FormCreate at 0x004cd7f4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Debug__FormCreate(int param_1)

{
  int iVar1;
  
  iVar1 = FUN_0047f298(*(undefined4 *)PTR_DAT_00553000);
  FUN_00460ad4(param_1,iVar1 - *(int *)(param_1 + 0x48));
  iVar1 = FUN_0047f28c(*(undefined4 *)PTR_DAT_00553000);
  if (iVar1 - *(int *)(param_1 + 0x4c) < *(int *)(param_1 + 0x44)) {
    iVar1 = FUN_0047f28c(*(undefined4 *)PTR_DAT_00553000);
    FUN_00460af8(param_1,iVar1 - *(int *)(param_1 + 0x4c));
  }
  return;
}


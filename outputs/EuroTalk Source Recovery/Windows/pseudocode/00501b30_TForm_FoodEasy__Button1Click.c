/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_FoodEasy.Button1Click at 0x00501b30.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_FoodEasy__Button1Click(int param_1)

{
  int iVar1;
  
  iVar1 = 1;
  do {
    *(int *)(param_1 + 0x4cc + iVar1 * 4) = iVar1;
    iVar1 = iVar1 + 1;
  } while (iVar1 != 0xb);
  FUN_004f954c(*(undefined4 *)(param_1 + 0x3a4),0xfffffffb);
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_TypeName.Edit_NameKeyPress at 0x0050d134.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_TypeName__Edit_NameKeyPress(int param_1,undefined4 param_2,char *param_3)

{
  char cVar1;
  
  if (*param_3 == '\r') {
    cVar1 = (**(code **)(**(int **)(param_1 + 0x314) + 0x50))();
    if (cVar1 != '\0') {
      TForm_TypeName__DIBBS_ButtonClick(param_1,param_1);
    }
  }
  return;
}


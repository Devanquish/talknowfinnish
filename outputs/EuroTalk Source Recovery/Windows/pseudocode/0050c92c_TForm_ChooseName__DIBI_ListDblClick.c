/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ChooseName.DIBI_ListDblClick at 0x0050c92c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ChooseName__DIBI_ListDblClick(int param_1)

{
  char cVar1;
  
  cVar1 = (**(code **)(**(int **)(param_1 + 0x324) + 0x50))();
  if (cVar1 != '\0') {
    TForm_ChooseName__DIBBS_ButtonClick(param_1,param_1);
  }
  return;
}


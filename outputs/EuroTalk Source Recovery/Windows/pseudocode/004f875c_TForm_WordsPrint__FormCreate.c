/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_WordsPrint.FormCreate at 0x004f875c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_WordsPrint__FormCreate(int param_1)

{
  char cVar1;
  
  TForm_Print__FormCreate(param_1);
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x390),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  *(undefined1 *)(param_1 + 0x388) = 0;
  FUN_00404790(param_1 + 0x378,"FirstWords\\Images\\FW");
  FUN_00404790(param_1 + 0x37c,&LAB_004f8808);
  cVar1 = *(char *)(*(int *)PTR_DAT_00552a08 + 0x317);
  *(char *)(param_1 + 0x389) = cVar1;
  if (cVar1 == '\0') {
    *(undefined4 *)(param_1 + 0x380) = 0x2c;
  }
  else {
    *(undefined4 *)(param_1 + 0x380) = 0x2a;
  }
  *(undefined4 *)(param_1 + 900) = 1;
  return;
}


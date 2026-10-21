/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Menu.DIBI_SliderMouseMove at 0x0050e99c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Menu__DIBI_SliderMouseMove(int param_1)

{
  int iVar1;
  int in_stack_00000008;
  
  if ((((*(char *)(param_1 + 0x508) != '\0') &&
       (iVar1 = (*(int *)(*(int *)(param_1 + 0x408) + 0x40) + in_stack_00000008) -
                *(int *)(param_1 + 0x500), 0x1af < iVar1)) && (iVar1 < 0x247)) &&
     (*(int *)(*(int *)(param_1 + 0x40c) + 0x240) != 0)) {
    FUN_004bf470(*(int *)(param_1 + 0x40c),((iVar1 + -0x1b0) * 0xffff) / 0x96);
  }
  return;
}


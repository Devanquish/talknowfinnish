/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Language.DIBI_SliderMouseMove at 0x005077f0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Language__DIBI_SliderMouseMove(int param_1)

{
  int iVar1;
  int in_stack_00000008;
  
  if ((((*(char *)(param_1 + 0x360) != '\0') &&
       (iVar1 = (*(int *)(*(int *)(param_1 + 0x31c) + 0x40) + in_stack_00000008) -
                *(int *)(param_1 + 0x358), 0x1aa < iVar1)) && (iVar1 < 0x242)) &&
     (*(int *)(*(int *)(param_1 + 0x32c) + 0x240) != 0)) {
    FUN_004bf470(*(int *)(param_1 + 0x32c),((iVar1 + -0x1ab) * 0xffff) / 0x96);
  }
  return;
}


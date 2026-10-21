/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Actor.DIBI_SliderMouseMove at 0x00509aa8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Actor__DIBI_SliderMouseMove(int param_1)

{
  int iVar1;
  int in_stack_00000008;
  
  if ((((*(char *)(param_1 + 0x380) != '\0') &&
       (iVar1 = (*(int *)(*(int *)(param_1 + 0x304) + 0x40) + in_stack_00000008) -
                *(int *)(param_1 + 0x378), 0x1aa < iVar1)) && (iVar1 < 0x242)) &&
     (*(int *)(*(int *)(param_1 + 0x308) + 0x240) != 0)) {
    FUN_004bf470(*(int *)(param_1 + 0x308),((iVar1 + -0x1ab) * 0xffff) / 0x96);
  }
  return;
}


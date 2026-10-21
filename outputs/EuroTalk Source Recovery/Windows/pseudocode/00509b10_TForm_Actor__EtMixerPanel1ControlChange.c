/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Actor.EtMixerPanel1ControlChange at 0x00509b10.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Actor__EtMixerPanel1ControlChange(int param_1)

{
  uint uVar1;
  
  if (*(int *)(*(int *)(param_1 + 0x308) + 0x240) != 0) {
    uVar1 = FUN_004bf488(*(int *)(param_1 + 0x308));
    FUN_00460ad4(*(undefined4 *)(param_1 + 0x304),((uVar1 & 0xffff) * 0x96) / 0xffff + 0x1ab);
  }
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Menu.EtMixerPanel1ControlChange at 0x0050ea04.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Menu__EtMixerPanel1ControlChange(int param_1)

{
  uint uVar1;
  
  if (*(int *)(*(int *)(param_1 + 0x40c) + 0x240) != 0) {
    uVar1 = FUN_004bf488(*(int *)(param_1 + 0x40c));
    FUN_00460ad4(*(undefined4 *)(param_1 + 0x408),((uVar1 & 0xffff) * 0x96) / 0xffff + 0x1b0);
  }
  return;
}


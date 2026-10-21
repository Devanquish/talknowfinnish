/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ColoursHard.EtStateList1ShowPicEntry at 0x0051032c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ColoursHard__EtStateList1ShowPicEntry(int param_1)

{
  undefined4 local_14;
  undefined1 local_10;
  undefined4 local_c;
  undefined1 local_8;
  
  *(undefined4 *)(param_1 + 0x4ac) =
       *(undefined4 *)(param_1 + 0x46c + *(int *)(param_1 + 0x388) * 4);
  *(undefined1 *)(param_1 + 0x4b9) = 0;
  local_14 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_10 = 0xb;
  local_c = *(undefined4 *)(param_1 + 0x4ac);
  local_8 = 0;
  FUN_004e1d50(*(undefined4 *)(param_1 + 0x3a0),0xd,"%s\\Colours\\Hard\\Cars\\Car%dB.png",1,
               &local_14);
  FUN_00460ad4(*(undefined4 *)(param_1 + 0x3d8),*(undefined4 *)(param_1 + 0x49c));
  FUN_00460af8(*(undefined4 *)(param_1 + 0x3d8),*(undefined4 *)(param_1 + 0x4a0));
  FUN_00460b20(*(undefined4 *)(param_1 + 0x3d8),*(undefined4 *)(param_1 + 0x4a4));
  FUN_00460b44(*(undefined4 *)(param_1 + 0x3d8),*(undefined4 *)(param_1 + 0x4a8));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x3d8));
  return;
}


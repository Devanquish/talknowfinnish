/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ColoursHard.EtStateList1RightEntry at 0x005105c0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ColoursHard__EtStateList1RightEntry(int param_1)

{
  undefined4 local_14;
  undefined1 local_10;
  undefined4 local_c;
  undefined1 local_8;
  
  if (*(char *)(param_1 + 0x4b9) == '\0') {
    FUN_005493c8(*(undefined4 *)PTR_DAT_00552a08,2,*(undefined4 *)(param_1 + 0x4ac));
    *(undefined1 *)(param_1 + 0x4b9) = 1;
  }
  FUN_004de83c(*(undefined4 *)(param_1 + 0x37c),
               *(undefined4 *)(param_1 + 0x40c + *(int *)(param_1 + 0x4b0) * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x37c));
  local_14 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_10 = 0xb;
  local_c = *(undefined4 *)(param_1 + 0x4b0);
  local_8 = 0;
  FUN_004e1d50(*(undefined4 *)(param_1 + 0x3a0),0xe,"%s\\Colours\\Hard\\Cameras\\Camera%d.png",1,
               &local_14);
  FUN_004de83c(*(undefined4 *)(param_1 + 0x3a4),
               *(undefined4 *)(param_1 + 0x40c + *(int *)(param_1 + 0x4b0) * 4));
  FUN_004618a4(*(undefined4 *)(param_1 + 0x3a4));
  FUN_004a6b24(*(undefined4 *)(param_1 + 0x35c),500,*(undefined4 *)(param_1 + 0x3a4),0,
               *(undefined4 *)(param_1 + 0x3d8));
  return;
}


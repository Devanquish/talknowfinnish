/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersEasy.EtStateList1ShuffleEntry at 0x00522db0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersEasy__EtStateList1ShuffleEntry(int param_1)

{
  int iVar1;
  int iVar2;
  undefined4 local_10;
  undefined1 local_c;
  
  local_10 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_c = 0xb;
  FUN_004e8498(param_1,"%s\\numbers\\hard\\spin.wav",&local_10,0);
  FUN_004a6bd4(*(undefined4 *)(param_1 + 0x35c),100,*(undefined4 *)(param_1 + 0x3c4),DAT_00522e98,1,
               0);
  FUN_004618a4(*(undefined4 *)(param_1 + 0x3c4));
  FUN_004e86ac(param_1);
  *(undefined4 *)(param_1 + 0x524) = *(undefined4 *)(param_1 + 0x518);
  FUN_00404790(param_1 + 0x50c,&DAT_00522ea4);
  iVar2 = 1;
  do {
    iVar1 = FUN_004de2a4(param_1 + 0x50c,1);
    FUN_004a6a8c(*(undefined4 *)(param_1 + 0x35c),0xfa,*(undefined4 *)(param_1 + 0x3dc + iVar2 * 4),
                 *(undefined4 *)(param_1 + 0x3fc + iVar1 * 8),
                 *(undefined4 *)(param_1 + 0x3f8 + iVar1 * 8));
    iVar2 = iVar2 + 1;
  } while (iVar2 != 5);
  return;
}


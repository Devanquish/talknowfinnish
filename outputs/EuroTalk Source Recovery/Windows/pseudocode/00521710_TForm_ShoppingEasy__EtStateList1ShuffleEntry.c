/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ShoppingEasy.EtStateList1ShuffleEntry at 0x00521710.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ShoppingEasy__EtStateList1ShuffleEntry(int param_1)

{
  int iVar1;
  int iVar2;
  
  *(undefined4 *)(param_1 + 0x484) = *(undefined4 *)(param_1 + 0x478);
  FUN_00404790(param_1 + 0x46c,&DAT_00521780);
  iVar2 = 1;
  do {
    iVar1 = FUN_004de2a4(param_1 + 0x46c,1);
    FUN_004a6a8c(*(undefined4 *)(param_1 + 0x35c),0xfa,*(undefined4 *)(param_1 + 0x3f0 + iVar2 * 4),
                 *(undefined4 *)(param_1 + 0x410 + iVar1 * 8),
                 *(undefined4 *)(param_1 + 0x40c + iVar1 * 8));
    iVar2 = iVar2 + 1;
  } while (iVar2 != 5);
  return;
}


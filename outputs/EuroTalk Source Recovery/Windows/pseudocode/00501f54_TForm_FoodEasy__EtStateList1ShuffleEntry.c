/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_FoodEasy.EtStateList1ShuffleEntry at 0x00501f54.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_FoodEasy__EtStateList1ShuffleEntry(int param_1)

{
  int iVar1;
  int iVar2;
  
  *(undefined4 *)(param_1 + 0x518) = *(undefined4 *)(param_1 + 0x50c);
  FUN_00404790(param_1 + 0x500,&DAT_00501fd0);
  iVar2 = 1;
  do {
    iVar1 = FUN_004de2a4(param_1 + 0x500,1);
    FUN_004a6a8c(*(undefined4 *)(param_1 + 0x35c),0xfa,*(undefined4 *)(param_1 + 0x424 + iVar2 * 4),
                 *(undefined4 *)(param_1 + 0x454 + iVar1 * 8),
                 *(undefined4 *)(param_1 + 0x450 + iVar1 * 8));
    *(int *)(*(int *)(param_1 + 0x434 + iVar1 * 4) + 0xc) = iVar2;
    iVar2 = iVar2 + 1;
  } while (iVar2 != 5);
  return;
}


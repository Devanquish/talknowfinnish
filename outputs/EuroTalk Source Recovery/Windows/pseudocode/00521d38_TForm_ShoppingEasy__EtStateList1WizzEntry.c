/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ShoppingEasy.EtStateList1WizzEntry at 0x00521d38.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ShoppingEasy__EtStateList1WizzEntry(int param_1)

{
  int iVar1;
  int iVar2;
  int iVar3;
  int iVar4;
  
  iVar1 = *(int *)(param_1 + 0x48);
  iVar2 = *(int *)(*(int *)(param_1 + 0x3b8) + 0x40);
  iVar4 = 1;
  do {
    iVar3 = *(int *)(param_1 + 0x438 + iVar4 * 4);
    FUN_004a6a8c(*(undefined4 *)(param_1 + 0x35c),1000,iVar3,*(undefined4 *)(iVar3 + 0x44),
                 *(int *)(iVar3 + 0x40) + (iVar1 - iVar2));
    iVar4 = iVar4 + 1;
  } while (iVar4 != 0xb);
  return;
}


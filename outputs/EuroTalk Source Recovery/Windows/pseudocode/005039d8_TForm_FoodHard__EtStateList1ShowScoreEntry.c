/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_FoodHard.EtStateList1ShowScoreEntry at 0x005039d8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_FoodHard__EtStateList1ShowScoreEntry(int param_1)

{
  int iVar1;
  undefined4 local_18;
  undefined1 local_14;
  undefined4 local_10;
  undefined1 local_c;
  
  iVar1 = 1;
  do {
    FUN_0046189c(*(undefined4 *)(param_1 + 0x3c4 + iVar1 * 4));
    iVar1 = iVar1 + 1;
  } while (iVar1 != 9);
  local_18 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_14 = 0xb;
  local_10 = *(undefined4 *)(param_1 + 0x448);
  local_c = 0xb;
  FUN_004e1d50(*(undefined4 *)(param_1 + 0x3a0),0,"%s\\%s\\BG.png",1,&local_18);
  FUN_004fb050(param_1,*(undefined4 *)(param_1 + 900));
  return;
}


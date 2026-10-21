/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CountriesEasy.EtStateList1ScreenDownEntry at 0x00516364.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CountriesEasy__EtStateList1ScreenDownEntry(int param_1)

{
  int iVar1;
  int iVar2;
  undefined4 local_1c;
  undefined1 local_18;
  undefined4 local_14;
  undefined1 local_10;
  
  *(undefined4 *)(param_1 + 0x444) = *(undefined4 *)(param_1 + 0x438);
  local_1c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_18 = 0xb;
  local_14 = *(undefined4 *)(param_1 + 0x438);
  local_10 = 0;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x3a0),&DAT_00516468,"%s\\Countries\\Easy\\Maps\\Map%d.png"
               ,1,&local_1c);
  FUN_00404790(param_1 + 0x42c,&DAT_00516474);
  iVar2 = 1;
  do {
    iVar1 = FUN_004de2a4(param_1 + 0x42c,1);
    FUN_004a6a8c(*(undefined4 *)(param_1 + 0x35c),0xfa,*(undefined4 *)(param_1 + 0x3cc + iVar2 * 4),
                 *(undefined4 *)(param_1 + 0x3fc + iVar1 * 8),
                 *(undefined4 *)(param_1 + 0x3f8 + iVar1 * 8));
    *(int *)(*(int *)(param_1 + 0x3dc + iVar1 * 4) + 0xc) = iVar2;
    iVar2 = iVar2 + 1;
  } while (iVar2 != 5);
  FUN_004a6b8c(*(undefined4 *)(param_1 + 0x35c),500,*(undefined4 *)(param_1 + 0x3c8),0,0);
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_BodyEasy.EtStateList1ShuffleEntry at 0x0051c080.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_BodyEasy__EtStateList1ShuffleEntry(int param_1)

{
  int iVar1;
  int iVar2;
  
  *(undefined4 *)(param_1 + 0x49c) = *(undefined4 *)(param_1 + 0x490);
  FUN_00404790(param_1 + 0x484,&DAT_0051c0f0);
  iVar2 = 1;
  do {
    iVar1 = FUN_004de2a4(param_1 + 0x484,1);
    FUN_004a6a8c(*(undefined4 *)(param_1 + 0x35c),0xfa,*(undefined4 *)(param_1 + 0x400 + iVar2 * 4),
                 *(undefined4 *)(param_1 + 0x420 + iVar1 * 8),
                 *(undefined4 *)(param_1 + 0x41c + iVar1 * 8));
    iVar2 = iVar2 + 1;
  } while (iVar2 != 5);
  return;
}


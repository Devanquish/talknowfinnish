/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersEasy.Button1Click at 0x005228e0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersEasy__Button1Click(int param_1)

{
  int iVar1;
  int iVar2;
  int iVar3;
  
  FUN_004faeb0(param_1,0x32);
  iVar3 = *(int *)(param_1 + 900);
  if (0 < iVar3) {
    iVar2 = 1;
    do {
      iVar1 = FUN_004de8fc(10);
      FUN_0052299c(param_1,*(undefined4 *)(param_1 + 0x424 + iVar2 * 4),
                   *(undefined4 *)(param_1 + 0x4ec + ((iVar2 + -1) / 10 + 1) * 4),
                   ((iVar2 + -1) % 10) * 6,iVar1 + -5);
      FUN_004615c4(*(undefined4 *)(param_1 + 0x424 + iVar2 * 4));
      FUN_004618a4(*(undefined4 *)(param_1 + 0x424 + iVar2 * 4));
      iVar2 = iVar2 + 1;
      iVar3 = iVar3 + -1;
    } while (iVar3 != 0);
  }
  FUN_004f954c(*(undefined4 *)(param_1 + 0x3a4),0xfffffffb);
  return;
}


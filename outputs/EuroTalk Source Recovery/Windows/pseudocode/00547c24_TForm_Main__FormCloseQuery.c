/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Main.FormCloseQuery at 0x00547c24.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Main__FormCloseQuery(int param_1)

{
  char cVar1;
  undefined4 uVar2;
  undefined4 uVar3;
  
  FUN_00549a44(param_1);
  if ((*(char *)(param_1 + 0x354) != '\0') && (*(char *)(param_1 + 0x355) != '\0')) {
    cVar1 = FUN_004e6720(*(undefined4 *)PTR_DAT_00552d54);
    if (cVar1 != '\0') {
      if (*(char *)(param_1 + 0x35c) != '\0') {
        uVar2 = FUN_004e6c28(*(undefined4 *)PTR_DAT_00552d54);
        *(undefined4 *)(param_1 + 0x4c4) = uVar2;
      }
      uVar2 = FUN_005499d8(param_1);
      uVar2 = FUN_00547bf4(param_1,uVar2);
      uVar3 = FUN_005499d8(param_1);
      FUN_004e6bb0(*(undefined4 *)PTR_DAT_00552d54,uVar3,uVar2);
      FUN_004e6650(*(undefined4 *)PTR_DAT_00552d54,*(undefined1 *)(param_1 + 0x368));
    }
  }
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Main.FormDestroy at 0x00547ca8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Main__FormDestroy(int param_1)

{
  HWND hWnd;
  bool bVar1;
  int nCmdShow;
  
  FUN_005438f4(param_1);
  if (*(char *)(param_1 + 0x354) != '\0') {
    FUN_004de4d8(*(undefined4 *)(param_1 + 0x398));
    bVar1 = *(char *)(param_1 + 0x30c) == '\0';
    if (!bVar1) {
      FUN_00404b58(*(undefined4 *)(param_1 + 0x32c),*(undefined4 *)(param_1 + 0x324));
      if (bVar1) {
        FUN_00542c04(param_1,"Defaults",&DAT_00547d68,0);
      }
      else {
        FUN_00542c04(param_1,"Defaults",&DAT_00547d68,*(undefined4 *)(param_1 + 0x32c));
      }
    }
  }
  FUN_00403934(*(undefined4 *)(param_1 + 0x4c8));
  FUN_00403934(*(undefined4 *)(param_1 + 0x380));
  FUN_00403934(*(undefined4 *)(param_1 + 900));
  FUN_00403934(*(undefined4 *)(param_1 + 0x37c));
  nCmdShow = 0;
  hWnd = (HWND)FUN_00467c14(param_1);
  ShowWindow(hWnd,nCmdShow);
  if (*(char *)(param_1 + 0x30d) != '\0') {
    ChangeDisplaySettingsA((DEVMODEA *)0x0,0);
  }
  return;
}


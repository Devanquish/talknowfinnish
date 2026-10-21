/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CustomStart.DIBImageContainer1Click at 0x005285b8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CustomStart__DIBImageContainer1Click(int param_1)

{
  BOOL BVar1;
  LPCSTR lpFile;
  undefined2 extraout_var;
  undefined2 extraout_var_00;
  LPCSTR lpParameters;
  LPCSTR lpDirectory;
  INT nShowCmd;
  
  BVar1 = PtInRect((RECT *)(param_1 + 0x304),*(POINT *)(param_1 + 0x328));
  if (BVar1 != 0) {
    FUN_0047f7e8(*(undefined4 *)PTR_DAT_00553000,CONCAT22(extraout_var,0xfff5));
    nShowCmd = 1;
    lpDirectory = (LPCSTR)0x0;
    lpParameters = (LPCSTR)0x0;
    lpFile = (LPCSTR)FUN_00404c0c(*(undefined4 *)(param_1 + 0x324));
    ShellExecuteA((HWND)0x0,"open",lpFile,lpParameters,lpDirectory,nShowCmd);
    FUN_0047f7e8(*(undefined4 *)PTR_DAT_00553000,CONCAT22(extraout_var_00,0xffeb));
    return;
  }
  BVar1 = PtInRect((RECT *)(param_1 + 0x314),*(POINT *)(param_1 + 0x328));
  if (BVar1 != 0) {
    FUN_0047f7e8(*(undefined4 *)PTR_DAT_00553000,0);
    FUN_00542934(1,1);
  }
  return;
}


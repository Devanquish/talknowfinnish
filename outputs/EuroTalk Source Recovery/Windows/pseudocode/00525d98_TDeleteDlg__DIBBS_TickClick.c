/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TDeleteDlg.DIBBS_TickClick at 0x00525d98.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TDeleteDlg__DIBBS_TickClick(int *param_1)

{
  if ((char)param_1[0xc3] == '\0') {
    *(undefined1 *)(param_1 + 0xc3) = 1;
    FUN_004a6520(param_1[0xc0],1);
    (**(code **)(*param_1 + 0x88))();
    Sleep(0xfa);
    param_1[0x93] = 1;
  }
  return;
}


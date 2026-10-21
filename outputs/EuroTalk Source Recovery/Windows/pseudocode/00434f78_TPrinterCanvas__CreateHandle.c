/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TPrinterCanvas.CreateHandle at 0x00434f78.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TPrinterCanvas__CreateHandle(int param_1)

{
  FUN_004350bc(*(undefined4 *)(param_1 + 0x58),1);
  TPrinterCanvas__UpdateFont(param_1);
  FUN_0042bafc(param_1,*(undefined4 *)(*(int *)(param_1 + 0x58) + 0x20));
  return;
}


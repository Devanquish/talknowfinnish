/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TPrinterCanvas.UpdateFont at 0x00434fbc.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TPrinterCanvas__UpdateFont(int param_1)

{
  int iVar1;
  undefined4 uVar2;
  int iVar3;
  
  iVar1 = GetDeviceCaps(*(HDC *)(*(int *)(param_1 + 0x58) + 0x20),0x5a);
  if (iVar1 != *(int *)(*(int *)(param_1 + 0xc) + 0x1c)) {
    uVar2 = FUN_0042abe0(*(int *)(param_1 + 0xc));
    iVar3 = GetDeviceCaps(*(HDC *)(*(int *)(param_1 + 0x58) + 0x20),0x5a);
    iVar1 = *(int *)(param_1 + 0xc);
    *(int *)(iVar1 + 0x1c) = iVar3;
    FUN_0042abfc(iVar1,uVar2);
  }
  return;
}


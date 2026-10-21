/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_InsertCD.FormCreate at 0x004df428.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_InsertCD__FormCreate(int param_1)

{
  UINT UVar1;
  
  UVar1 = RegisterWindowMessageA("QueryCancelAutoPlay");
  *(UINT *)(param_1 + 0x328) = UVar1;
  return;
}


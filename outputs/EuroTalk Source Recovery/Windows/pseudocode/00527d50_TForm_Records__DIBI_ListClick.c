/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Records.DIBI_ListClick at 0x00527d50.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Records__DIBI_ListClick(int param_1)

{
  int iVar1;
  
  iVar1 = *(int *)(param_1 + 0x374) / 0x12;
  if (((iVar1 < 0xd) &&
      (iVar1 = iVar1 + *(int *)(param_1 + 0x368), iVar1 <= *(int *)(param_1 + 0x378))) &&
     (iVar1 != *(int *)(param_1 + 0x370))) {
    *(int *)(param_1 + 0x370) = iVar1;
    FUN_00527978(param_1,*(int *)(param_1 + 0x374) % 0x12);
  }
  return;
}


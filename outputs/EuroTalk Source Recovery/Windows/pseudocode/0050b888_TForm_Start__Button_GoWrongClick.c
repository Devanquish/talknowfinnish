/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Start.Button_GoWrongClick at 0x0050b888.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Start__Button_GoWrongClick(undefined4 param_1)

{
  undefined1 *puVar1;
  int *piVar2;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_18;
  undefined1 *puStack_14;
  undefined1 *puStack_10;
  
  puStack_10 = (undefined1 *)0x50b89d;
  piVar2 = (int *)FUN_004bcac8(PTR_LAB_004bc828,1,param_1);
  puStack_10 = (undefined1 *)0x50b8aa;
  (**(code **)(*piVar2 + 0x68))(piVar2,param_1);
  puStack_14 = &LAB_0050b8d6;
  uStack_18 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_18;
  puStack_10 = &stack0xfffffffc;
  FUN_004be140(piVar2);
  puVar1 = puStack_10;
  *in_FS_OFFSET = uStack_18;
  puStack_10 = &LAB_0050b8dd;
  puStack_14 = (undefined1 *)0x50b8d5;
  FUN_00403934(piVar2,uStack_18,puVar1);
  return;
}


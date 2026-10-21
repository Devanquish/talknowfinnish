/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Debug.Button_SaveClick at 0x004cd92c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Debug__Button_SaveClick(int param_1)

{
  int *piVar1;
  undefined1 *puVar2;
  char cVar3;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_18;
  undefined1 *puStack_14;
  undefined1 *puStack_10;
  undefined4 local_8;
  
  puStack_10 = &stack0xfffffffc;
  local_8 = 0;
  puStack_14 = &LAB_004cd989;
  uStack_18 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_18;
  cVar3 = (**(code **)(**(int **)(param_1 + 0x304) + 0x3c))();
  if (cVar3 != '\0') {
    FUN_004384b8(*(undefined4 *)(param_1 + 0x304),&local_8);
    piVar1 = *(int **)(*(int *)(param_1 + 0x2f8) + 0x218);
    (**(code **)(*piVar1 + 0x74))(piVar1,local_8);
  }
  puVar2 = puStack_10;
  *in_FS_OFFSET = uStack_18;
  puStack_10 = &LAB_004cd990;
  puStack_14 = (undefined1 *)0x4cd988;
  FUN_0040473c(&local_8,uStack_18,puVar2);
  return;
}


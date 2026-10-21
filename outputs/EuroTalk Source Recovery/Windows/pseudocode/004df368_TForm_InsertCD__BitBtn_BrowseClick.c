/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_InsertCD.BitBtn_BrowseClick at 0x004df368.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_InsertCD__BitBtn_BrowseClick(int param_1)

{
  undefined1 *puVar1;
  char cVar2;
  int iVar3;
  undefined4 uVar4;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_1c;
  undefined1 *puStack_18;
  undefined1 *puStack_14;
  undefined4 local_c;
  int local_8;
  
  puStack_14 = &stack0xfffffffc;
  local_8 = 0;
  local_c = 0;
  puStack_18 = &LAB_004df41a;
  uStack_1c = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_1c;
  cVar2 = (**(code **)(**(int **)(param_1 + 0x304) + 0x3c))();
  if (cVar2 != '\0') {
    FUN_004384b8(*(undefined4 *)(param_1 + 0x304),&local_c);
    FUN_0040a5bc(local_c,&local_8);
    iVar3 = FUN_00404a0c(local_8);
    if (*(char *)(local_8 + -1 + iVar3) == '\\') {
      uVar4 = FUN_00404a0c(local_8);
      FUN_00404cac(&local_8,uVar4,1);
    }
    cVar2 = (**(code **)(param_1 + 800))(*(undefined4 *)(param_1 + 0x324),local_8);
    if (cVar2 != '\0') {
      FUN_00404790(param_1 + 0x318,local_8);
      *(undefined4 *)(param_1 + 0x24c) = 1;
    }
  }
  puVar1 = puStack_14;
  *in_FS_OFFSET = uStack_1c;
  puStack_14 = &LAB_004df421;
  puStack_18 = (undefined1 *)0x4df411;
  FUN_0040473c(&local_c,uStack_1c,puVar1);
  puStack_18 = (undefined1 *)0x4df419;
  FUN_0040473c(&local_8);
  return;
}


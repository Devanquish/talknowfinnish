/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ChooseName.Edit_NameChange at 0x0050c888.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ChooseName__Edit_NameChange(int param_1)

{
  undefined1 *puVar1;
  char cVar2;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_1c;
  undefined1 *puStack_18;
  undefined1 *puStack_14;
  undefined4 local_c;
  int local_8;
  
  puStack_14 = &stack0xfffffffc;
  local_8 = 0;
  local_c = 0;
  puStack_18 = &LAB_0050c920;
  uStack_1c = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_1c;
  cVar2 = FUN_004569c8(*(undefined4 *)(param_1 + 0x328));
  if (cVar2 != '\0') {
    FUN_00461364(*(undefined4 *)(param_1 + 0x328),&local_c);
    FUN_00409724(local_c,&local_8);
    if (local_8 == 0) {
      (**(code **)(**(int **)(param_1 + 0x324) + 100))(*(int **)(param_1 + 0x324),0);
    }
    else {
      if (*(int *)(param_1 + 0x348) != 0) {
        *(undefined4 *)(param_1 + 0x348) = 0;
        FUN_0050c710(param_1);
      }
      (**(code **)(**(int **)(param_1 + 0x324) + 100))(*(int **)(param_1 + 0x324),1);
    }
  }
  puVar1 = puStack_14;
  *in_FS_OFFSET = uStack_1c;
  puStack_14 = &LAB_0050c927;
  puStack_18 = (undefined1 *)0x50c917;
  FUN_0040473c(&local_c,uStack_1c,puVar1);
  puStack_18 = (undefined1 *)0x50c91f;
  FUN_0040473c(&local_8);
  return;
}


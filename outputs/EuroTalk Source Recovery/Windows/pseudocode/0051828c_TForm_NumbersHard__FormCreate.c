/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersHard.FormCreate at 0x0051828c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersHard__FormCreate(int param_1)

{
  undefined1 *puVar1;
  undefined4 uVar2;
  int iVar3;
  int iVar4;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_2c;
  undefined1 *puStack_28;
  undefined1 *puStack_24;
  undefined4 local_14;
  int local_10;
  undefined1 local_c;
  undefined4 local_8;
  
  puStack_24 = &stack0xfffffffc;
  local_14 = 0;
  local_8 = 0;
  puStack_28 = &LAB_005183f4;
  uStack_2c = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_2c;
  TForm_Game__FormCreate(param_1);
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x3a0),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  iVar4 = *(int *)(param_1 + 0x35c);
  *(int *)(iVar4 + 0x14) = param_1;
  *(undefined1 **)(iVar4 + 0x10) = &LAB_00518268;
  iVar4 = 1;
  do {
    local_c = 0;
    local_10 = iVar4;
    FUN_0040aeac("DIBI_Prize%d",&local_10,0,&local_8);
    uVar2 = FUN_00427938(param_1,local_8);
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_004a4910);
    *(int *)(param_1 + 0x428 + iVar4 * 4) = iVar3;
    if (iVar3 == 0) {
      local_c = 0;
      local_10 = iVar4;
      FUN_0040e038(PTR_DAT_00408534,1,"Can\'t find DIBImage%d",0,&local_10);
      FUN_00404114();
    }
    *(undefined4 *)(param_1 + 0x44c + iVar4 * 8) =
         *(undefined4 *)(*(int *)(param_1 + 0x428 + iVar4 * 4) + 0x40);
    *(undefined4 *)(param_1 + 0x450 + iVar4 * 8) =
         *(undefined4 *)(*(int *)(param_1 + 0x428 + iVar4 * 4) + 0x44);
    iVar4 = iVar4 + 1;
  } while (iVar4 != 0xb);
  iVar4 = 1;
  do {
    local_c = 0;
    local_10 = iVar4;
    FUN_0040aeac("Paintbox%d",&local_10,0,&local_14);
    uVar2 = FUN_00427938(param_1,local_14);
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_00439e18);
    *(int *)(param_1 + 0x4a0 + iVar4 * 4) = iVar3;
    if (iVar3 == 0) {
      local_c = 0;
      local_10 = iVar4;
      FUN_0040e038(PTR_DAT_00408534,1,"Can\'t find Paintbox%d",0,&local_10);
      FUN_00404114();
    }
    puVar1 = puStack_24;
    iVar4 = iVar4 + 1;
  } while (iVar4 != 0x15);
  *in_FS_OFFSET = uStack_2c;
  puStack_24 = &LAB_005183fb;
  puStack_28 = (undefined1 *)0x5183eb;
  FUN_0040473c(&local_14,uStack_2c,puVar1);
  puStack_28 = (undefined1 *)0x5183f3;
  FUN_0040473c(&local_8);
  return;
}


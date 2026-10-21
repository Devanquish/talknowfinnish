/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_FoodHard.FormCreate at 0x00502fb0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_FoodHard__FormCreate(int param_1)

{
  undefined1 *puVar1;
  undefined4 uVar2;
  int iVar3;
  int iVar4;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_28;
  undefined1 *puStack_24;
  undefined1 *puStack_20;
  int local_10;
  undefined1 local_c;
  undefined4 local_8;
  
  puStack_20 = &stack0xfffffffc;
  local_8 = 0;
  puStack_24 = &LAB_0050307d;
  uStack_28 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_28;
  TForm_Game__FormCreate(param_1);
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x3a0),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  iVar4 = *(int *)(param_1 + 0x35c);
  *(int *)(iVar4 + 0x14) = param_1;
  *(undefined1 **)(iVar4 + 0x10) = &LAB_00502f8c;
  iVar4 = 1;
  do {
    local_c = 0;
    local_10 = iVar4;
    FUN_0040aeac("DIBBS_%d",&local_10,0,&local_8);
    uVar2 = FUN_00427938(param_1,local_8);
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_004e223c);
    *(int *)(param_1 + 0x3c4 + iVar4 * 4) = iVar3;
    if (iVar3 == 0) {
      local_c = 0;
      local_10 = iVar4;
      FUN_0040e038(PTR_DAT_00408534,1,"Can\'t find DIBBS_%d",0,&local_10);
      FUN_00404114();
    }
    puVar1 = puStack_20;
    iVar4 = iVar4 + 1;
  } while (iVar4 != 9);
  *in_FS_OFFSET = uStack_28;
  puStack_20 = &LAB_00503084;
  puStack_24 = (undefined1 *)0x50307c;
  FUN_0040473c(&local_8,uStack_28,puVar1);
  return;
}


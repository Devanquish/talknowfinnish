/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ShoppingPractice.FormCreate at 0x005205b0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ShoppingPractice__FormCreate(int param_1)

{
  undefined1 *puVar1;
  undefined4 uVar2;
  int iVar3;
  int iVar4;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_30;
  undefined1 *puStack_2c;
  undefined1 *puStack_28;
  undefined4 local_18;
  undefined4 local_14;
  undefined4 local_10;
  undefined4 local_c;
  undefined4 local_8;
  
  puStack_28 = &stack0xfffffffc;
  local_8 = 0;
  local_c = 0;
  local_10 = 0;
  local_14 = 0;
  local_18 = 0;
  puStack_2c = &LAB_005206bc;
  uStack_30 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_30;
  TForm_Practice__FormCreate(param_1);
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x380),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  iVar4 = 1;
  do {
    FUN_00409cdc(iVar4,&local_c);
    FUN_00404a58(&local_8,"DIBButton",local_c);
    uVar2 = FUN_00427938(param_1,local_8);
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_004e223c);
    *(int *)(param_1 + 0x3ec + iVar4 * 4) = iVar3;
    if (iVar3 == 0) {
      FUN_00409cdc(iVar4,&local_14);
      FUN_00404a58(&local_10,"Can\'t find DIBButton",local_14);
      FUN_0040dffc(PTR_DAT_00408534,1,local_10);
      FUN_00404114();
    }
    iVar4 = iVar4 + 1;
  } while (iVar4 != 0x13);
  *(undefined4 *)(param_1 + 0x438) = 1;
  FUN_005201d8(param_1);
  FUN_00404a58(&local_18,*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x338),"\\TLIT");
  uVar2 = FUN_004de01c(local_18);
  FUN_00461284(*(undefined4 *)(param_1 + 0x3e4),uVar2);
  puVar1 = puStack_28;
  *in_FS_OFFSET = uStack_30;
  puStack_28 = &LAB_005206c3;
  puStack_2c = (undefined1 *)0x5206bb;
  FUN_00404760(&local_18,5,puVar1);
  return;
}


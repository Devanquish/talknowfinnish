/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_TimePractice.FormCreate at 0x005193a4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_TimePractice__FormCreate(int param_1)

{
  uint uVar1;
  undefined1 *puVar2;
  undefined4 uVar3;
  int iVar4;
  undefined4 unaff_EBX;
  int iVar5;
  undefined4 unaff_ESI;
  undefined4 unaff_EDI;
  undefined4 *in_FS_OFFSET;
  undefined4 local_28;
  undefined1 *local_24;
  undefined1 *local_20;
  int local_10;
  undefined4 local_c;
  undefined4 local_8;
  
  local_20 = &stack0xfffffffc;
  local_10 = 4;
  do {
    local_8 = 0;
    local_10 = local_10 + -1;
  } while (local_10 != 0);
  local_24 = &LAB_005195cd;
  local_28 = *in_FS_OFFSET;
  *in_FS_OFFSET = &local_28;
  TForm_Practice__FormCreate(param_1);
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x380),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  iVar5 = 1;
  do {
    FUN_00409cdc(iVar5,&local_c);
    FUN_00404a58(&local_8,"DIBBS_Hour",local_c);
    uVar3 = FUN_00427938(param_1,local_8);
    iVar4 = FUN_00403af0(uVar3,PTR_PTR_004e223c);
    *(int *)(param_1 + 0x410 + iVar5 * 4) = iVar4;
    if (iVar4 == 0) {
      FUN_00409cdc(iVar5,&stack0xffffffec);
      FUN_00404a58(&local_10,"Can\'t find DIBBS_Hour",unaff_EBX);
      FUN_0040dffc(PTR_DAT_00408534,1,local_10);
      FUN_00404114();
    }
    iVar5 = iVar5 + 1;
  } while (iVar5 != 0xd);
  iVar5 = 0;
  do {
    FUN_00409cdc(iVar5 * 5,&stack0xffffffe4);
    FUN_00404a58(&stack0xffffffe8,"DIBBS_Min",unaff_EDI);
    uVar3 = FUN_00427938(param_1,unaff_ESI);
    iVar4 = FUN_00403af0(uVar3,PTR_PTR_004e223c);
    *(int *)(param_1 + 0x444 + iVar5 * 4) = iVar4;
    if (iVar4 == 0) {
      FUN_00409cdc(iVar5 * 5,&local_24);
      FUN_00404a58(&local_20,"Can\'t find DIBBS_Min",local_24);
      FUN_0040dffc(PTR_DAT_00408534,1,local_20);
      FUN_00404114();
    }
    iVar5 = iVar5 + 1;
  } while (iVar5 != 0xc);
  FUN_00404a58(&local_28,*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x338),"\\TLIT");
  uVar3 = FUN_004de01c(local_28);
  FUN_00461284(*(undefined4 *)(param_1 + 0x38c),uVar3);
  uVar1 = *(uint *)(*(int *)(param_1 + 0x408) + 0x48);
  iVar5 = (int)uVar1 >> 1;
  if (iVar5 < 0) {
    iVar5 = iVar5 + (uint)((uVar1 & 1) != 0);
  }
  FUN_00460ad4(*(int *)(param_1 + 0x408),0x1ff - iVar5);
  uVar1 = *(uint *)(*(int *)(param_1 + 0x408) + 0x4c);
  iVar5 = (int)uVar1 >> 1;
  if (iVar5 < 0) {
    iVar5 = iVar5 + (uint)((uVar1 & 1) != 0);
  }
  FUN_00460af8(*(int *)(param_1 + 0x408),0x1b2 - iVar5);
  uVar1 = *(uint *)(*(int *)(param_1 + 0x404) + 0x48);
  iVar5 = (int)uVar1 >> 1;
  if (iVar5 < 0) {
    iVar5 = iVar5 + (uint)((uVar1 & 1) != 0);
  }
  FUN_00460ad4(*(int *)(param_1 + 0x404),0x1ff - iVar5);
  uVar1 = *(uint *)(*(int *)(param_1 + 0x404) + 0x4c);
  iVar5 = (int)uVar1 >> 1;
  if (iVar5 < 0) {
    iVar5 = iVar5 + (uint)((uVar1 & 1) != 0);
  }
  FUN_00460af8(*(int *)(param_1 + 0x404),0x1b2 - iVar5);
  uVar1 = *(uint *)(*(int *)(param_1 + 0x40c) + 0x48);
  iVar5 = (int)uVar1 >> 1;
  if (iVar5 < 0) {
    iVar5 = iVar5 + (uint)((uVar1 & 1) != 0);
  }
  FUN_00460ad4(*(int *)(param_1 + 0x40c),0x1ff - iVar5);
  uVar1 = *(uint *)(*(int *)(param_1 + 0x40c) + 0x4c);
  iVar5 = (int)uVar1 >> 1;
  if (iVar5 < 0) {
    iVar5 = iVar5 + (uint)((uVar1 & 1) != 0);
  }
  FUN_00460af8(*(int *)(param_1 + 0x40c),0x1b2 - iVar5);
  puVar2 = local_20;
  *in_FS_OFFSET = local_28;
  local_20 = &LAB_005195d4;
  local_24 = (undefined1 *)0x5195cc;
  FUN_00404760(&local_28,9,puVar2);
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_BodyPractice.FormCreate at 0x005140e4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_BodyPractice__FormCreate(int param_1)

{
  undefined1 *puVar1;
  undefined4 uVar2;
  int iVar3;
  undefined4 unaff_EBX;
  int iVar4;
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
  local_24 = &LAB_00514253;
  local_28 = *in_FS_OFFSET;
  *in_FS_OFFSET = &local_28;
  TForm_Practice__FormCreate(param_1);
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x380),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  iVar4 = 1;
  do {
    FUN_00409cdc(iVar4,&local_c);
    FUN_00404a58(&local_8,"DIBButtonStrip",local_c);
    uVar2 = FUN_00427938(param_1,local_8);
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_004e223c);
    *(int *)(param_1 + 0x420 + iVar4 * 4) = iVar3;
    if (iVar3 == 0) {
      FUN_00409cdc(iVar4,&stack0xffffffec);
      FUN_00404a58(&local_10,"Can\'t find DIBButtonStrip",unaff_EBX);
      FUN_0040dffc(PTR_DAT_00408534,1,local_10);
      FUN_00404114();
    }
    FUN_00409cdc(iVar4,&stack0xffffffe4);
    FUN_00404a58(&stack0xffffffe8,"DIBImage",unaff_EDI);
    uVar2 = FUN_00427938(param_1,unaff_ESI);
    iVar3 = FUN_00403af0(uVar2,PTR_PTR_004a4910);
    *(int *)(param_1 + 0x468 + iVar4 * 4) = iVar3;
    if (iVar3 == 0) {
      FUN_00409cdc(iVar4,&local_24);
      FUN_00404a58(&local_20,"Can\'t find DIBImage",local_24);
      FUN_0040dffc(PTR_DAT_00408534,1,local_20);
      FUN_00404114();
    }
    iVar4 = iVar4 + 1;
  } while (iVar4 != 0x13);
  FUN_00404a58(&local_28,*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x338),"\\TLIT");
  uVar2 = FUN_004de01c(local_28);
  FUN_00461284(*(undefined4 *)(param_1 + 0x41c),uVar2);
  puVar1 = local_20;
  *in_FS_OFFSET = local_28;
  local_20 = &LAB_0051425a;
  local_24 = (undefined1 *)0x514252;
  FUN_00404760(&local_28,9,puVar1);
  return;
}


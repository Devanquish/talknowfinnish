/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Start.ListBox_LangDrawItem at 0x0050b928.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Start__ListBox_LangDrawItem
               (int *param_1,undefined4 param_2,undefined4 param_3,byte param_4,int *param_5)

{
  int *piVar1;
  undefined4 uVar2;
  undefined1 *puVar3;
  HDC hdc;
  uint uVar4;
  undefined4 *in_FS_OFFSET;
  int iVar5;
  undefined4 uStack_44;
  undefined1 *puStack_40;
  undefined1 *puStack_3c;
  undefined4 local_2c;
  undefined4 local_28;
  undefined4 local_24;
  int local_20;
  int local_1c;
  int local_18;
  int local_14;
  int local_10;
  int local_c;
  undefined4 local_8;
  
  puStack_3c = &stack0xfffffffc;
  local_2c = 0;
  local_28 = 0;
  local_24 = 0;
  local_20 = *param_5;
  local_1c = param_5[1];
  local_18 = param_5[2];
  local_14 = param_5[3];
  puStack_40 = &LAB_0050bad9;
  uStack_44 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_44;
  local_8 = param_3;
  (**(code **)(*param_1 + 0xf8))(param_1,param_3,&local_20);
  iVar5 = 1;
  hdc = (HDC)FUN_0042ba7c(*(undefined4 *)(param_1[0xd8] + 0x228));
  SetBkMode(hdc,iVar5);
  if ((param_4 & 1) == 0) {
    FUN_0042a95c(*(undefined4 *)(*(int *)(param_1[0xd8] + 0x228) + 0xc),0x663366);
  }
  else {
    FUN_0042a95c(*(undefined4 *)(*(int *)(param_1[0xd8] + 0x228) + 0xc),0x6666ff);
  }
  FUN_0042ac28(*(undefined4 *)(*(int *)(param_1[0xd8] + 0x228) + 0xc),DAT_0050baec);
  FUN_0042ab44(*(undefined4 *)(*(int *)(param_1[0xd8] + 0x228) + 0xc),0x14);
  iVar5 = param_1[0xd8];
  piVar1 = *(int **)(iVar5 + 0x218);
  (**(code **)(*piVar1 + 0xc))(piVar1,local_8,&local_24);
  FUN_0042b874(*(undefined4 *)(iVar5 + 0x228),local_24,&local_10);
  while (local_18 - local_20 < local_10 + 10) {
    uVar2 = *(undefined4 *)(*(int *)(param_1[0xd8] + 0x228) + 0xc);
    iVar5 = FUN_0042ab3c(uVar2);
    FUN_0042ab44(uVar2,iVar5 + -1);
    (**(code **)(**(int **)(param_1[0xd8] + 0x218) + 0xc))
              (*(int **)(param_1[0xd8] + 0x218),local_8,&local_28);
    FUN_0042b874(*(undefined4 *)(param_1[0xd8] + 0x228),local_28,&local_10);
  }
  uVar4 = (local_14 - local_1c) - local_c;
  iVar5 = (int)uVar4 >> 1;
  if (iVar5 < 0) {
    iVar5 = iVar5 + (uint)((uVar4 & 1) != 0);
  }
  (**(code **)(**(int **)(param_1[0xd8] + 0x218) + 0xc))
            (*(int **)(param_1[0xd8] + 0x218),local_8,&local_2c);
  FUN_0042b7e8(*(undefined4 *)(param_1[0xd8] + 0x228),local_20 + 10,local_1c + iVar5,local_2c);
  puVar3 = puStack_3c;
  *in_FS_OFFSET = uStack_44;
  puStack_3c = &LAB_0050bae0;
  puStack_40 = (undefined1 *)0x50bad8;
  FUN_00404760(&local_2c,3,puVar3);
  return;
}


/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Records.FormCreate at 0x00527390.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Records__FormCreate(int param_1)

{
  undefined4 uVar1;
  int iVar2;
  int iVar3;
  undefined4 *in_FS_OFFSET;
  undefined4 uVar4;
  undefined4 uVar5;
  undefined4 uStack_2c;
  undefined1 *puStack_28;
  undefined1 *puStack_24;
  undefined4 local_14;
  undefined4 local_10;
  undefined1 local_c;
  int local_8;
  
  puStack_24 = &stack0xfffffffc;
  local_14 = 0;
  puStack_28 = &LAB_0052768f;
  uStack_2c = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_2c;
  FUN_00460ad4(*(undefined4 *)(param_1 + 0x334),0x20b);
  FUN_00460af8(*(undefined4 *)(param_1 + 0x334),0xa9);
  FUN_0042ab84(*(undefined4 *)(*(int *)(param_1 + 0x358) + 0x68),
               *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0xcd4));
  FUN_0042ac8c(*(undefined4 *)(*(int *)(param_1 + 0x358) + 0x68),
               *(undefined1 *)(*(int *)PTR_DAT_00552a08 + 0xcd1));
  uVar1 = FUN_0042ab3c(*(undefined4 *)(*(int *)(param_1 + 0x358) + 0x68));
  *(undefined4 *)(param_1 + 0x37c) = uVar1;
  FUN_0042ab84(*(undefined4 *)(*(int *)(param_1 + 0x314) + 0x68),
               *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0xcd4));
  FUN_0042ac8c(*(undefined4 *)(*(int *)(param_1 + 0x314) + 0x68),
               *(undefined1 *)(*(int *)PTR_DAT_00552a08 + 0xcd1));
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x2fc),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  local_10 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x33c);
  local_c = 0xb;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),"Label1","%s\\general\\studrec1.png",0,&local_10);
  local_10 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x33c);
  local_c = 0xb;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),"Label2","%s\\general\\studrec2.png",0,&local_10);
  local_10 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x33c);
  local_c = 0xb;
  uVar5 = 0;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),"Label3","%s\\general\\studrec3.png",0,&local_10);
  local_10 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x33c);
  local_c = 0xb;
  uVar4 = 0;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),"Label4","%s\\general\\studrec4.png",0,&local_10);
  *(undefined4 *)(param_1 + 0x368) = 1;
  *(undefined4 *)(param_1 + 0x370) = 0;
  iVar2 = FUN_004a68e0(PTR_DAT_004a6888,1,param_1,0x14);
  *(int *)(param_1 + 0x35c) = iVar2;
  *(int *)(iVar2 + 0x14) = param_1;
  *(undefined1 **)(iVar2 + 0x10) = &LAB_00527820;
  uVar1 = (**(code **)(**(int **)(*(int *)PTR_DAT_00552a08 + 0x4c8) + 0x14))();
  *(undefined4 *)(param_1 + 0x378) = uVar1;
  FUN_005271f0(param_1);
  if ((*(int *)(*(int *)PTR_DAT_00552a08 + 0x4b8) != 0) && (-1 < *(int *)(param_1 + 0x378) + -1)) {
    iVar2 = 0;
    local_8 = *(int *)(param_1 + 0x378);
    do {
      (**(code **)(**(int **)(*(int *)PTR_DAT_00552a08 + 0x4c8) + 0xc))
                (*(int **)(*(int *)PTR_DAT_00552a08 + 0x4c8),iVar2,&local_14);
      iVar3 = FUN_00409514(local_14,*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x4b8));
      if (iVar3 == 0) {
        *(int *)(param_1 + 0x370) = iVar2 + 1;
        uVar1 = FUN_004327f0(iVar2 + 1,*(int *)(param_1 + 0x378) + -0xb);
        *(undefined4 *)(param_1 + 0x368) = uVar1;
        if (*(int *)(param_1 + 0x368) < 1) {
          *(undefined4 *)(param_1 + 0x368) = 1;
        }
        FUN_004a55ec(*(undefined4 *)(param_1 + 0x310),(*(int *)(param_1 + 0x368) + -1) * 0x12);
        FUN_00527978(param_1);
        break;
      }
      iVar2 = iVar2 + 1;
      local_8 = local_8 + -1;
    } while (local_8 != 0);
  }
  (**(code **)(**(int **)(param_1 + 0x308) + 100))
            (*(int **)(param_1 + 0x308),1 < *(int *)(param_1 + 0x368));
  (**(code **)(**(int **)(param_1 + 0x30c) + 100))
            (*(int **)(param_1 + 0x30c),*(int *)(param_1 + 0x368) < *(int *)(param_1 + 0x378) + -0xb
            );
  (**(code **)(**(int **)(param_1 + 0x32c) + 100))
            (*(int **)(param_1 + 0x32c),*(undefined1 *)(*(int *)PTR_DAT_00552a08 + 0xcbd));
  *in_FS_OFFSET = uVar4;
  FUN_0040473c(&local_14,uVar4,uVar5,&LAB_00527696);
  return;
}


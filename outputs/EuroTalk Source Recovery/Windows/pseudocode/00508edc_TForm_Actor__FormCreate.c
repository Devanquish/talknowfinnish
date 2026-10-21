/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Actor.FormCreate at 0x00508edc.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Actor__FormCreate(int param_1)

{
  undefined4 *puVar1;
  undefined1 *puVar2;
  undefined4 uVar3;
  int iVar4;
  int iVar5;
  undefined4 *in_FS_OFFSET;
  undefined4 local_a4;
  undefined4 local_a0;
  undefined4 local_9c;
  undefined1 *local_98;
  undefined4 local_94;
  undefined4 local_90;
  undefined4 local_8c;
  undefined1 *local_88;
  undefined4 local_84;
  undefined4 local_80;
  undefined1 *local_7c;
  undefined4 local_78;
  undefined4 local_74;
  undefined1 *local_70;
  undefined4 local_6c;
  undefined4 local_68;
  undefined4 local_64;
  undefined4 local_60;
  undefined4 local_5c;
  undefined4 local_58;
  undefined4 local_54;
  undefined4 local_50;
  undefined4 local_4c;
  undefined4 local_48;
  undefined4 local_44;
  undefined4 local_40;
  undefined4 local_3c;
  undefined4 *local_38;
  undefined1 *local_34;
  undefined4 *local_30;
  undefined4 local_2c;
  undefined4 *local_28;
  undefined1 *local_24;
  undefined1 *local_20;
  undefined1 *local_1c;
  int local_c;
  
  local_1c = &stack0xfffffffc;
  iVar5 = 0x14;
  do {
    iVar5 = iVar5 + -1;
  } while (iVar5 != 0);
  local_20 = &LAB_0050960d;
  local_24 = (undefined1 *)*in_FS_OFFSET;
  *in_FS_OFFSET = &local_24;
  if (*(char *)(*(int *)PTR_DAT_00552a08 + 0x355) != '\0') {
    iVar5 = *(int *)(param_1 + 0x310);
    *(undefined4 *)(iVar5 + 0x264) = *(undefined4 *)PTR_DAT_00552d54;
    *(undefined1 **)(iVar5 + 0x260) = &LAB_004e7074;
  }
  local_28 = (undefined4 *)0x508f4d;
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x2fc),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  local_28 = (undefined4 *)0x508f5f;
  local_28 = (undefined4 *)(**(code **)(**(int **)(*(int *)PTR_DAT_00552a08 + 900) + 0x14))();
  local_2c = 0x508f72;
  uVar3 = (**(code **)(**(int **)(*(int *)PTR_DAT_00552a08 + 0x380) + 0x14))();
  puVar1 = local_28;
  local_28 = (undefined4 *)0x508f78;
  uVar3 = FUN_004327f0(uVar3,puVar1);
  local_28 = (undefined4 *)0x508f82;
  local_24 = (undefined1 *)FUN_004327f0(uVar3,8);
  *(undefined1 **)(param_1 + 900) = local_24;
  local_20 = (undefined1 *)((uint)local_20 & 0xffffff00);
  local_28 = &local_2c;
  local_2c = 1;
  local_30 = (undefined4 *)0x508fc6;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),"Thumbs","%s\\ChooseAct\\%dthumbs.png");
  local_c = 1;
  do {
    local_30 = (undefined4 *)0x508fd6;
    FUN_00409cdc(local_c,&local_34);
    local_30 = (undefined4 *)0x508fe6;
    FUN_00404a58(&local_30,"DIBI_LPic",local_34);
    puVar1 = local_30;
    local_30 = (undefined4 *)0x508ff1;
    uVar3 = FUN_00427938(param_1,puVar1);
    local_30 = (undefined4 *)0x508ffc;
    uVar3 = FUN_00403af0(uVar3,PTR_PTR_004a4910);
    *(undefined4 *)(param_1 + 0x3cc + local_c * 4) = uVar3;
    if (*(int *)(param_1 + 0x3cc + local_c * 4) == 0) {
      local_30 = (undefined4 *)0x509021;
      FUN_00409cdc(local_c,&local_3c);
      local_30 = (undefined4 *)0x509031;
      FUN_00404a58(&local_38,"Can\'t find DIBI_LPic",local_3c);
      local_30 = (undefined4 *)0x509040;
      FUN_0040dffc(PTR_DAT_00408534,1,local_38);
      local_30 = (undefined4 *)0x509045;
      FUN_00404114();
    }
    local_30 = (undefined4 *)0x50904f;
    FUN_00409cdc(local_c,&local_44);
    local_30 = (undefined4 *)0x50905f;
    FUN_00404a58(&local_40,"DIBI_RPic",local_44);
    local_30 = (undefined4 *)0x50906a;
    uVar3 = FUN_00427938(param_1,local_40);
    local_30 = (undefined4 *)0x509075;
    uVar3 = FUN_00403af0(uVar3,PTR_PTR_004a4910);
    *(undefined4 *)(param_1 + 0x3d4 + local_c * 4) = uVar3;
    if (*(int *)(param_1 + 0x3d4 + local_c * 4) == 0) {
      local_30 = (undefined4 *)0x50909a;
      FUN_00409cdc(local_c,&local_4c);
      local_30 = (undefined4 *)0x5090aa;
      FUN_00404a58(&local_48,"Can\'t find DIBI_RPic",local_4c);
      local_30 = (undefined4 *)0x5090b9;
      FUN_0040dffc(PTR_DAT_00408534,1,local_48);
      local_30 = (undefined4 *)0x5090be;
      FUN_00404114();
    }
    local_c = local_c + 1;
  } while (local_c != 3);
  *(int *)(param_1 + 0x3c8) =
       *(int *)(*(int *)(param_1 + 0x31c) + 0x40) - *(int *)(*(int *)(param_1 + 0x35c) + 0x40);
  *(int *)(param_1 + 0x3cc) =
       *(int *)(*(int *)(param_1 + 0x31c) + 0x44) - *(int *)(*(int *)(param_1 + 0x35c) + 0x44);
  local_c = 1;
  do {
    local_30 = (undefined4 *)0x50911b;
    FUN_00409cdc(local_c,&local_54);
    local_30 = (undefined4 *)0x50912b;
    FUN_00404a58(&local_50,"DIBI_LThumb",local_54);
    local_30 = (undefined4 *)0x509136;
    uVar3 = FUN_00427938(param_1,local_50);
    local_30 = (undefined4 *)0x509141;
    uVar3 = FUN_00403af0(uVar3,PTR_PTR_004a4910);
    *(undefined4 *)(param_1 + 900 + local_c * 4) = uVar3;
    if (*(int *)(param_1 + 900 + local_c * 4) == 0) {
      local_30 = (undefined4 *)0x509166;
      FUN_00409cdc(local_c,&local_5c);
      local_30 = (undefined4 *)0x509176;
      FUN_00404a58(&local_58,"Can\'t find DIBI_LThumb",local_5c);
      local_30 = (undefined4 *)0x509185;
      FUN_0040dffc(PTR_DAT_00408534,1,local_58);
      local_30 = (undefined4 *)0x50918a;
      FUN_00404114();
    }
    local_30 = (undefined4 *)0x509194;
    FUN_00409cdc(local_c,&local_64);
    local_30 = (undefined4 *)0x5091a4;
    FUN_00404a58(&local_60,"DIBI_RThumb",local_64);
    local_30 = (undefined4 *)0x5091af;
    uVar3 = FUN_00427938(param_1,local_60);
    local_30 = (undefined4 *)0x5091ba;
    uVar3 = FUN_00403af0(uVar3,PTR_PTR_004a4910);
    *(undefined4 *)(param_1 + 0x3a4 + local_c * 4) = uVar3;
    if (*(int *)(param_1 + 0x3a4 + local_c * 4) == 0) {
      local_30 = (undefined4 *)0x5091df;
      FUN_00409cdc(local_c,&local_6c);
      local_30 = (undefined4 *)0x5091ef;
      FUN_00404a58(&local_68,"Can\'t find DIBI_RThumb",local_6c);
      local_30 = (undefined4 *)0x5091fe;
      FUN_0040dffc(PTR_DAT_00408534,1,local_68);
      local_30 = (undefined4 *)0x509203;
      FUN_00404114();
    }
    local_c = local_c + 1;
  } while (local_c != 9);
  iVar5 = *(int *)(param_1 + 900);
  if (0 < iVar5) {
    local_c = 1;
    do {
      local_2c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c);
      local_28._0_1_ = 0xb;
      local_30 = (undefined4 *)0x509251;
      (**(code **)(**(int **)(*(int *)PTR_DAT_00552a08 + 0x380) + 0xc))
                (*(int **)(*(int *)PTR_DAT_00552a08 + 0x380),local_c + -1,&local_70);
      local_24 = local_70;
      local_20._0_1_ = 0xb;
      local_30 = &local_2c;
      local_34 = (undefined1 *)0x1;
      local_38 = (undefined4 *)0x50926b;
      FUN_00409cdc(local_c,&local_78);
      local_38 = (undefined4 *)0x50927b;
      FUN_00404a58(&local_74,&DAT_00509728,local_78);
      local_38 = (undefined4 *)0x509291;
      FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),local_74,"%s\\VideoM\\%s\\thumb.png");
      local_2c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c);
      local_28 = (undefined4 *)CONCAT31(local_28._1_3_,0xb);
      local_38 = (undefined4 *)0x5092bd;
      (**(code **)(**(int **)(*(int *)PTR_DAT_00552a08 + 900) + 0xc))
                (*(int **)(*(int *)PTR_DAT_00552a08 + 900),local_c + -1,&local_7c);
      local_24 = local_7c;
      local_20 = (undefined1 *)CONCAT31(local_20._1_3_,0xb);
      local_28 = &local_2c;
      local_2c = 1;
      local_30 = (undefined4 *)0x5092d7;
      FUN_00409cdc(local_c,&local_84);
      local_30 = (undefined4 *)0x5092e7;
      FUN_00404a58(&local_80,&DAT_00509758,local_84);
      local_30 = (undefined4 *)0x5092fd;
      FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),local_80,"%s\\VideoF\\%s\\thumb.png");
      local_c = local_c + 1;
      iVar5 = iVar5 + -1;
    } while (iVar5 != 0);
  }
  iVar5 = *(int *)(param_1 + 900);
  iVar4 = iVar5;
  if (4 < iVar5) {
    if (iVar5 < 7) {
      iVar4 = 3;
    }
    else {
      iVar4 = 4;
    }
  }
  local_1c = (undefined1 *)(iVar5 - iVar4);
  iVar5 = iVar4;
  if (0 < iVar4) {
    do {
      local_34 = (undefined1 *)0x50936c;
      local_30 = (undefined4 *)&stack0xfffffffc;
      FUN_00508e50();
      iVar5 = iVar5 + -1;
    } while (iVar5 != 0);
  }
  if ((0 < (int)local_1c) && (iVar4 + 1 <= *(int *)(param_1 + 900))) {
    iVar5 = (*(int *)(param_1 + 900) - (iVar4 + 1)) + 1;
    do {
      local_34 = (undefined1 *)0x5093ad;
      local_30 = (undefined4 *)&stack0xfffffffc;
      FUN_00508e50();
      iVar5 = iVar5 + -1;
    } while (iVar5 != 0);
  }
  iVar5 = *(int *)(param_1 + 900);
  if (0 < iVar5) {
    local_c = 1;
    do {
      local_2c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c);
      local_28 = (undefined4 *)CONCAT31(local_28._1_3_,0xb);
      local_30 = (undefined4 *)0x5093f9;
      (**(code **)(**(int **)(*(int *)PTR_DAT_00552a08 + 0x380) + 0xc))
                (*(int **)(*(int *)PTR_DAT_00552a08 + 0x380),local_c + -1,&local_88);
      local_24 = local_88;
      local_20 = (undefined1 *)CONCAT31(local_20._1_3_,0xb);
      local_30 = &local_2c;
      local_34 = (undefined1 *)0x1;
      local_38 = (undefined4 *)0x509419;
      FUN_00409cdc(local_c,&local_90);
      local_38 = (undefined4 *)0x50942f;
      FUN_00404a58(&local_8c,&DAT_00509728,local_90);
      local_38 = (undefined4 *)0x509448;
      FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),local_8c,"%s\\VideoM\\%s\\thumb.png");
      local_38 = (undefined4 *)0x509463;
      (**(code **)(**(int **)(*(int *)PTR_DAT_00552a08 + 0x380) + 0xc))
                (*(int **)(*(int *)PTR_DAT_00552a08 + 0x380),local_c + -1,&local_94);
      local_38 = (undefined4 *)0x50947c;
      iVar4 = FUN_004093fc(local_94,*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x388));
      if (iVar4 == 0) {
        local_38 = (undefined4 *)0x50948a;
        FUN_00509e94(param_1,local_c);
      }
      local_2c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c);
      local_28 = (undefined4 *)CONCAT31(local_28._1_3_,0xb);
      local_38 = (undefined4 *)0x5094b9;
      (**(code **)(**(int **)(*(int *)PTR_DAT_00552a08 + 900) + 0xc))
                (*(int **)(*(int *)PTR_DAT_00552a08 + 900),local_c + -1,&local_98);
      local_24 = local_98;
      local_20 = (undefined1 *)CONCAT31(local_20._1_3_,0xb);
      local_38 = &local_2c;
      local_3c = 1;
      local_40 = 0x5094d9;
      FUN_00409cdc(local_c,&local_a0);
      local_40 = 0x5094ef;
      FUN_00404a58(&local_9c,&DAT_00509758,local_a0);
      local_40 = 0x509508;
      FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),local_9c,"%s\\VideoF\\%s\\thumb.png");
      local_40 = 0x509523;
      (**(code **)(**(int **)(*(int *)PTR_DAT_00552a08 + 900) + 0xc))
                (*(int **)(*(int *)PTR_DAT_00552a08 + 900),local_c + -1,&local_a4);
      local_30 = (undefined4 *)0x50953c;
      iVar4 = FUN_004093fc(local_a4,*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x38c));
      if (iVar4 == 0) {
        local_30 = (undefined4 *)0x50954a;
        FUN_00509edc(param_1,local_c);
      }
      local_c = local_c + 1;
      iVar5 = iVar5 + -1;
    } while (iVar5 != 0);
  }
  if (*(int *)(param_1 + 0x3e0) == 0) {
    local_30 = (undefined4 *)0x50956c;
    FUN_00509e94(param_1,1);
  }
  if (*(int *)(param_1 + 0x3e4) == 0) {
    local_30 = (undefined4 *)0x509585;
    FUN_00509edc(param_1,1);
  }
  local_c = *(int *)(param_1 + 900) + 1;
  if (local_c < 9) {
    do {
      local_30 = (undefined4 *)0x5095a7;
      FUN_0046189c(*(undefined4 *)(param_1 + 900 + local_c * 4));
      local_30 = (undefined4 *)0x5095b8;
      FUN_0046189c(*(undefined4 *)(param_1 + 0x3a4 + local_c * 4));
      local_c = local_c + 1;
    } while (local_c != 9);
  }
  local_34 = &LAB_005095e5;
  local_38 = (undefined4 *)*in_FS_OFFSET;
  *in_FS_OFFSET = &local_38;
  local_3c = 0x5095db;
  local_30 = (undefined4 *)&stack0xfffffffc;
  FUN_004bf188(*(undefined4 *)(param_1 + 0x308));
  puVar2 = local_24;
  *in_FS_OFFSET = local_38;
  *in_FS_OFFSET = local_2c;
  local_24 = &LAB_00509614;
  local_28 = (undefined4 *)0x50960c;
  FUN_00404760(&local_a4,0x1e,puVar2);
  return;
}


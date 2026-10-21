/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Start.FormCreate at 0x0050ab78.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Start__FormCreate(int *param_1)

{
  undefined *puVar1;
  char cVar2;
  int iVar3;
  undefined4 uVar4;
  int *in_FS_OFFSET;
  undefined4 *puVar5;
  int iStack_98;
  undefined1 *puStack_94;
  undefined4 *puStack_90;
  ushort *puStack_8c;
  undefined4 uStack_88;
  undefined4 *puStack_84;
  undefined4 uStack_80;
  undefined4 *puStack_7c;
  undefined4 uStack_78;
  undefined4 *puStack_74;
  int iStack_70;
  undefined1 *puStack_6c;
  undefined1 *puStack_68;
  undefined4 local_58;
  undefined4 local_54;
  undefined4 local_50;
  undefined4 local_4c;
  uint local_48;
  undefined1 local_44;
  uint local_40;
  undefined1 local_3c;
  uint local_38;
  undefined1 local_34;
  uint local_30;
  undefined1 local_2c;
  undefined4 local_28;
  undefined4 local_24;
  undefined4 local_20;
  undefined4 local_1c;
  undefined1 local_18;
  undefined4 local_14;
  int *local_10;
  ushort local_c;
  ushort local_a;
  ushort local_8;
  ushort local_6;
  
  puVar1 = PTR_DAT_00552a08;
  puStack_68 = &stack0xfffffffc;
  local_54 = 0;
  local_58 = 0;
  local_50 = 0;
  local_4c = 0;
  local_28 = 0;
  local_24 = 0;
  local_20 = 0;
  local_14 = 0;
  puStack_6c = &LAB_0050afff;
  iStack_70 = *in_FS_OFFSET;
  *in_FS_OFFSET = (int)&iStack_70;
  puStack_74 = (undefined4 *)0x50abc1;
  FUN_00460ad4(param_1[0xd5],0xf);
  puStack_74 = (undefined4 *)0x50abce;
  FUN_00460ad4(param_1[0xd4],0);
  puStack_74 = (undefined4 *)0x50abde;
  FUN_00460ad4(param_1[0xd3],0x150);
  puStack_74 = (undefined4 *)0x50abee;
  FUN_00460ad4(param_1[0xd1],0x156);
  puStack_74 = (undefined4 *)0x50abfe;
  FUN_00460ad4(param_1[0xcc],0x156);
  puStack_74 = (undefined4 *)0x50ac0e;
  FUN_00460ad4(param_1[0xce],0x159);
  puStack_74 = (undefined4 *)0x50ac1e;
  FUN_00460ad4(param_1[0xcd],0x1e9);
  puStack_74 = (undefined4 *)0x50ac2e;
  FUN_00460ad4(param_1[0xd2],100);
  puStack_74 = (undefined4 *)0x50ac3c;
  iVar3 = FUN_004d3edc(PTR_PTR_004d3d14,1,0);
  param_1[0xda] = iVar3;
  puStack_74 = (undefined4 *)0x50ac55;
  FUN_004e1ca4(param_1[0xbf],*(undefined4 *)(*(int *)puVar1 + 0x32c));
  if ((*(char *)(*(int *)puVar1 + 0xcb9) == '\0') && (*(int *)(*(int *)puVar1 + 0x334) != 0)) {
    puStack_74 = &local_14;
    local_1c = *(undefined4 *)(*(int *)puVar1 + 0x334);
    local_18 = 0xb;
    uStack_78 = 0x50ac95;
    FUN_0040aeac("%s\\Interface\\start\\IntroBG.png",&local_1c,0);
    puStack_74 = (undefined4 *)0x50ac9d;
    cVar2 = FUN_0040a2c8(local_14);
    if (cVar2 != '\0') {
      *(undefined1 *)(param_1 + 0xdb) = 1;
      local_1c = *(undefined4 *)(*(int *)puVar1 + 0x334);
      local_18 = 0xb;
      puStack_74 = &local_1c;
      uStack_78 = 0;
      puStack_7c = (undefined4 *)0x50acd6;
      FUN_004e1de0(param_1[0xbf],&DAT_0050b040,"%s\\Interface\\start\\IntroBG.png");
      puStack_7c = (undefined4 *)0x50ace1;
      FUN_004618a4(param_1[0xd4]);
      puStack_7c = (undefined4 *)0x50acec;
      FUN_004618a4(param_1[0xd3]);
      puStack_7c = &local_20;
      local_1c = *(undefined4 *)(*(int *)puVar1 + 0x334);
      local_18 = 0xb;
      uStack_80 = 0x50ad0e;
      FUN_0040aeac("%s\\Interface\\start\\Intro.mpg",&local_1c,0);
      puStack_7c = (undefined4 *)0x50ad1c;
      FUN_004e35d8(param_1[0xd3],local_20);
      puStack_7c = (undefined4 *)0x50ad29;
      FUN_004e3674(param_1[0xd3],1);
      goto LAB_0050ad55;
    }
  }
  local_1c = *(undefined4 *)(*(int *)puVar1 + 0x330);
  local_18 = 0xb;
  puStack_74 = &local_1c;
  uStack_78 = 0;
  puStack_7c = (undefined4 *)0x50ad55;
  FUN_004e1de0(param_1[0xbf],&DAT_0050b040,"%s\\start\\Box.png");
LAB_0050ad55:
  if (*(int *)(*(int *)puVar1 + 0x334) != 0) {
    puStack_7c = &local_24;
    local_1c = *(undefined4 *)(*(int *)puVar1 + 0x334);
    local_18 = 0xb;
    uStack_80 = 0x50ad86;
    FUN_0040aeac("%s\\Interface\\start\\StartLogo.png",&local_1c,0);
    puStack_7c = (undefined4 *)0x50ad8e;
    cVar2 = FUN_0040a2c8(local_24);
    if (cVar2 != '\0') {
      *(undefined1 *)((int)param_1 + 0x36d) = 1;
      local_1c = *(undefined4 *)(*(int *)puVar1 + 0x334);
      local_18 = 0xb;
      puStack_7c = &local_1c;
      uStack_80 = 0;
      puStack_84 = (undefined4 *)0x50adc3;
      FUN_004e1de0(param_1[0xbf],"StartLogo","%s\\Interface\\start\\StartLogo.png");
      local_1c = *(undefined4 *)(*(int *)puVar1 + 0x334);
      local_18 = 0xb;
      puStack_84 = &local_1c;
      uStack_88 = 0;
      puStack_8c = (ushort *)0x50aded;
      FUN_004e1de0(param_1[0xbf],"StartLogoDark","%s\\Interface\\start\\StartLogoDark.png");
      puStack_8c = (ushort *)0x50adf8;
      FUN_004618a4(param_1[0xd6]);
    }
  }
  if ((char)param_1[0xdb] == '\0') {
    puStack_8c = (ushort *)0x50ae0b;
    (**(code **)(*param_1 + 0xf4))();
  }
  puStack_8c = (ushort *)0x50ae1e;
  FUN_00461284(param_1[0xc4],*(undefined1 *)(*(int *)puVar1 + 0xcba));
  puStack_8c = (ushort *)0x50ae25;
  FUN_0050a4c4(param_1);
  puStack_8c = (ushort *)0x50ae2e;
  uVar4 = FUN_00549410(*(undefined4 *)puVar1,0);
  puStack_8c = (ushort *)0x50ae3b;
  (**(code **)(*(int *)param_1[0xc6] + 100))((int *)param_1[0xc6],uVar4);
  puStack_8c = (ushort *)0x50ae47;
  uVar4 = FUN_00549410(*(undefined4 *)puVar1,1);
  puStack_8c = (ushort *)0x50ae54;
  (**(code **)(*(int *)param_1[199] + 100))((int *)param_1[199],uVar4);
  puStack_8c = (ushort *)0x50ae60;
  uVar4 = FUN_00549410(*(undefined4 *)puVar1,2);
  puStack_8c = (ushort *)0x50ae6d;
  (**(code **)(*(int *)param_1[200] + 100))((int *)param_1[200],uVar4);
  puStack_8c = (ushort *)0x50ae79;
  uVar4 = FUN_00549410(*(undefined4 *)puVar1,3);
  puStack_8c = (ushort *)0x50ae86;
  (**(code **)(*(int *)param_1[0xc9] + 100))((int *)param_1[0xc9],uVar4);
  puStack_8c = (ushort *)0x50ae99;
  (**(code **)(*(int *)param_1[0xca] + 100))
            ((int *)param_1[0xca],*(undefined1 *)(*(int *)puVar1 + 0xcbd));
  puStack_8c = (ushort *)0x50aea3;
  (**(code **)(*param_1 + 0x108))();
  puStack_8c = (ushort *)0x50aead;
  (**(code **)(*param_1 + 0xfc))();
  puStack_8c = &local_c;
  puStack_90 = (undefined4 *)0x50aebf;
  FUN_004de914(&local_6,&local_8,&local_a);
  puStack_90 = &local_28;
  local_48 = (uint)local_6;
  local_44 = 0;
  local_40 = (uint)local_8;
  local_3c = 0;
  local_38 = (uint)local_a;
  local_34 = 0;
  local_30 = (uint)local_c;
  local_2c = 0;
  puStack_94 = (undefined1 *)0x50af01;
  FUN_0040aeac("PC version %d.%d.%d build %d",&local_48,3);
  puStack_90 = (undefined4 *)0x50af14;
  FUN_00404790(param_1[0xcf] + 0x80,local_28);
  puStack_90 = (undefined4 *)0x50af29;
  FUN_00404a58(&local_4c,*(undefined4 *)(*(int *)puVar1 + 0x32c),"\\created.txt");
  puStack_90 = (undefined4 *)0x50af31;
  cVar2 = FUN_0040a2c8(local_4c);
  if (cVar2 != '\0') {
    puStack_90 = (undefined4 *)0x50af45;
    local_10 = (int *)FUN_00403904(PTR_PTR_0041c318,1);
    puStack_94 = &LAB_0050afbd;
    iStack_98 = *in_FS_OFFSET;
    *in_FS_OFFSET = (int)&iStack_98;
    puStack_90 = (undefined4 *)&stack0xfffffffc;
    FUN_00404a58(&local_50,*(undefined4 *)(*(int *)puVar1 + 0x32c),"\\created.txt");
    (**(code **)(*local_10 + 0x68))(local_10,local_50);
    puVar5 = &local_54;
    (**(code **)(*local_10 + 0xc))(local_10,0,&local_58,puVar5);
    local_1c = local_58;
    local_18 = 0xb;
    FUN_0040aeac(", CD %s",&local_1c,0,puVar5);
    FUN_00404a14(param_1[0xcf] + 0x80,local_54);
    puVar5 = puStack_90;
    *in_FS_OFFSET = iStack_98;
    puStack_90 = (undefined4 *)0x50afcf;
    FUN_00403934(local_10,iStack_98,puVar5);
  }
  puVar5 = puStack_84;
  *in_FS_OFFSET = (int)puStack_8c;
  puStack_84 = (undefined4 *)&LAB_0050b006;
  uStack_88 = 0x50afe9;
  FUN_00404760(&local_58,4,puVar5);
  uStack_88 = 0x50aff6;
  FUN_00404760(&local_28,3);
  uStack_88 = 0x50affe;
  FUN_0040473c(&local_14);
  return;
}


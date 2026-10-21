/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Menu.FormCreate at 0x0050de54.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Menu__FormCreate(int param_1)

{
  int *piVar1;
  undefined1 **ppuVar2;
  undefined1 *puVar3;
  undefined4 uVar4;
  int iVar5;
  int iVar6;
  undefined4 *in_FS_OFFSET;
  undefined4 local_50;
  undefined4 local_4c;
  undefined4 local_48;
  undefined4 local_44;
  undefined1 *local_40;
  undefined1 *local_3c;
  undefined4 local_38;
  undefined4 *local_34;
  undefined1 *local_30;
  undefined1 **local_2c;
  undefined4 local_28;
  undefined1 *local_24;
  undefined1 *local_20;
  undefined1 *local_c;
  undefined4 local_8;
  
  local_20 = &stack0xfffffffc;
  iVar6 = 9;
  do {
    local_8 = 0;
    iVar6 = iVar6 + -1;
  } while (iVar6 != 0);
  local_24 = &LAB_0050e34c;
  local_28 = *in_FS_OFFSET;
  *in_FS_OFFSET = &local_28;
  if (*(char *)(*(int *)PTR_DAT_00552a08 + 0x355) != '\0') {
    iVar6 = *(int *)(param_1 + 0x410);
    *(undefined4 *)(iVar6 + 0x264) = *(undefined4 *)PTR_DAT_00552d54;
    *(undefined1 **)(iVar6 + 0x260) = &LAB_004e7074;
  }
  puVar3 = &stack0xfffffffc;
  if (*(char *)(*(int *)PTR_DAT_00552a08 + 0xcb8) != '\0') {
    local_2c = &local_c;
    local_30 = (undefined1 *)0x50def2;
    FUN_0040aeac("%s\\general\\aif\\%dhelp3",&stack0xffffffe4,1);
    local_2c = (undefined1 **)0x50defc;
    FUN_0050daa8(param_1,local_c);
    *(undefined1 *)(*(int *)PTR_DAT_00552a08 + 0xcb8) = 0;
    puVar3 = local_20;
  }
  local_20 = puVar3;
  iVar6 = 1;
  do {
    local_2c = (undefined1 **)0x50df19;
    FUN_00409cdc(iVar6,&local_24);
    local_2c = (undefined1 **)0x50df29;
    FUN_00404a58(&local_20,"DIBIS_Sect",local_24);
    local_2c = (undefined1 **)0x50df33;
    uVar4 = FUN_00427938(param_1,local_20);
    local_2c = (undefined1 **)0x50df3e;
    iVar5 = FUN_00403af0(uVar4,PTR_PTR_004a57b0);
    *(int *)(param_1 + 0x41c + iVar6 * 4) = iVar5;
    if (iVar5 == 0) {
      local_2c = (undefined1 **)0x50df55;
      FUN_00409cdc(iVar6,&local_2c);
      ppuVar2 = local_2c;
      local_2c = (undefined1 **)0x50df65;
      FUN_00404a58(&local_28,"Can\'t find DIBIS_Section",ppuVar2);
      local_2c = (undefined1 **)0x50df74;
      FUN_0040dffc(PTR_DAT_00408534,1,local_28);
      local_2c = (undefined1 **)0x50df79;
      FUN_00404114();
    }
    iVar6 = iVar6 + 1;
  } while (iVar6 != 0xb);
  if (*(char *)(*(int *)PTR_DAT_00552a08 + 0x35e) != '\0') {
    iVar6 = 3;
    do {
      piVar1 = *(int **)(param_1 + 0x41c + iVar6 * 4);
      local_2c = (undefined1 **)0x50dfa2;
      (**(code **)(*piVar1 + 100))(piVar1,0);
      local_2c = (undefined1 **)0x50dfb0;
      FUN_0049f084(*(undefined4 *)(param_1 + 0x41c + iVar6 * 4),0x40);
      iVar6 = iVar6 + 1;
    } while (iVar6 != 10);
    local_2c = (undefined1 **)0x50dfc6;
    FUN_00461394(*(undefined4 *)(param_1 + 0x414),"Demo Version");
    local_2c = (undefined1 **)0x50dfd1;
    FUN_004618a4(*(undefined4 *)(param_1 + 0x414));
  }
  iVar6 = 1;
  do {
    iVar5 = 1;
    do {
      local_2c = (undefined1 **)0x50dfeb;
      FUN_00409cdc((iVar6 + -1) * 5 + iVar5,&local_34);
      local_2c = (undefined1 **)0x50dffb;
      FUN_00404a58(&local_30,"DIBIS_Light",local_34);
      local_2c = (undefined1 **)0x50e005;
      uVar4 = FUN_00427938(param_1,local_30);
      local_2c = (undefined1 **)0x50e010;
      uVar4 = FUN_00403af0(uVar4,PTR_PTR_004a57b0);
      *(undefined4 *)(param_1 + iVar6 * 0x14 + 0x430 + iVar5 * 4) = uVar4;
      if (*(int *)(param_1 + iVar6 * 0x14 + 0x430 + iVar5 * 4) == 0) {
        local_2c = (undefined1 **)0x50e03d;
        FUN_00409cdc((iVar6 + -1) * 5 + iVar5,&local_3c);
        local_2c = (undefined1 **)0x50e04d;
        FUN_00404a58(&local_38,"Can\'t find DIBIS_Light",local_3c);
        local_2c = (undefined1 **)0x50e05c;
        FUN_0040dffc(PTR_DAT_00408534,1,local_38);
        local_2c = (undefined1 **)0x50e061;
        FUN_00404114();
      }
      iVar5 = iVar5 + 1;
    } while (iVar5 != 6);
    iVar6 = iVar6 + 1;
  } while (iVar6 != 10);
  local_2c = (undefined1 **)0x14;
  local_30 = (undefined1 *)0x50e085;
  uVar4 = FUN_004a68e0(PTR_DAT_004a6888,1,param_1);
  *(undefined4 *)(param_1 + 0x41c) = uVar4;
  local_2c = (undefined1 **)0x50e0a3;
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x2fc),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  local_2c = &local_3c;
  local_30 = (undefined1 *)0xffffffff;
  local_34 = (undefined4 *)0x50e0b8;
  FUN_00548f00(*(undefined4 *)PTR_DAT_00552a08,&local_40);
  local_34 = (undefined4 *)0x50e0cb;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),"Label",local_40);
  local_48 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x33c);
  local_44 = CONCAT31(local_44._1_3_,0xb);
  local_34 = &local_48;
  local_38 = 0;
  local_3c = (undefined1 *)0x50e0fa;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),"Menu1","%s\\general\\menu1.png");
  local_3c = (undefined1 *)0x50e112;
  FUN_00461394(*(undefined4 *)(param_1 + 0x338),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x4b8));
  local_3c = (undefined1 *)0x50e12d;
  FUN_0042ab84(*(undefined4 *)(*(int *)(param_1 + 0x338) + 0x68),
               *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0xcd4));
  local_3c = (undefined1 *)0x50e148;
  FUN_0042ac8c(*(undefined4 *)(*(int *)(param_1 + 0x338) + 0x68),
               *(undefined1 *)(*(int *)PTR_DAT_00552a08 + 0xcd1));
  iVar6 = *(int *)(*(int *)(param_1 + 0x338) + 0x160);
  local_8 = *(undefined4 *)(iVar6 + 0xc);
  local_3c = (undefined1 *)0x50e162;
  FUN_0042b978(iVar6,*(undefined4 *)(*(int *)(param_1 + 0x338) + 0x68));
  while( true ) {
    iVar6 = *(int *)(param_1 + 0x338);
    local_3c = (undefined1 *)0x50e199;
    FUN_00461364(iVar6,&local_4c);
    local_3c = (undefined1 *)0x50e1a7;
    iVar5 = FUN_0042b8b8(*(undefined4 *)(iVar6 + 0x160),local_4c);
    iVar6 = *(int *)(param_1 + 0x338);
    if (iVar5 <= *(int *)(iVar6 + 0x48)) break;
    local_3c = (undefined1 *)0x50e178;
    iVar5 = FUN_0042ab3c(*(undefined4 *)(*(int *)(*(int *)(param_1 + 0x338) + 0x160) + 0xc));
    local_3c = (undefined1 *)0x50e189;
    FUN_0042ab44(*(undefined4 *)(*(int *)(iVar6 + 0x160) + 0xc),iVar5 + -1);
  }
  local_3c = (undefined1 *)0x50e1c6;
  FUN_00461458(*(int *)(param_1 + 0x338),
               *(undefined4 *)(*(int *)(*(int *)(param_1 + 0x338) + 0x160) + 0xc));
  local_3c = (undefined1 *)0x50e1da;
  FUN_0042b978(*(undefined4 *)(*(int *)(param_1 + 0x338) + 0x160),local_8);
  local_3c = (undefined1 *)0x50e1e6;
  uVar4 = FUN_005499d8(*(undefined4 *)PTR_DAT_00552a08);
  local_3c = (undefined1 *)0x50e1ee;
  FUN_00409cdc(uVar4,&local_50);
  local_3c = (undefined1 *)0x50e1fc;
  FUN_00461394(*(undefined4 *)(param_1 + 0x33c),local_50);
  local_3c = (undefined1 *)0x50e203;
  FUN_0050da54(param_1);
  local_3c = (undefined1 *)0x50e21f;
  (**(code **)(**(int **)(param_1 + 0x34c) + 100))
            (*(int **)(param_1 + 0x34c),*(int *)(*(int *)PTR_DAT_00552a08 + 0x4d0) != 0);
  local_3c = (undefined1 *)0x50e237;
  (**(code **)(**(int **)(param_1 + 0x348) + 100))
            (*(int **)(param_1 + 0x348),*(undefined1 *)(*(int *)PTR_DAT_00552a08 + 0xcbd));
  local_3c = (undefined1 *)0x50e24f;
  (**(code **)(**(int **)(param_1 + 0x340) + 100))
            (*(int **)(param_1 + 0x340),*(undefined1 *)(*(int *)PTR_DAT_00552a08 + 0xcbe));
  if (*(char *)(*(int *)PTR_DAT_00552a08 + 0x35c) != '\0') {
    local_3c = (undefined1 *)0x50e270;
    (**(code **)(**(int **)(param_1 + 0x34c) + 100))(*(int **)(param_1 + 0x34c),0);
    local_3c = (undefined1 *)0x50e27d;
    (**(code **)(**(int **)(param_1 + 0x348) + 100))(*(int **)(param_1 + 0x348),0);
    local_3c = (undefined1 *)0x50e28a;
    (**(code **)(**(int **)(param_1 + 0x340) + 100))(*(int **)(param_1 + 0x340),0);
    local_3c = (undefined1 *)0x50e297;
    (**(code **)(**(int **)(param_1 + 0x344) + 100))(*(int **)(param_1 + 0x344),0);
    local_3c = (undefined1 *)0x50e2a4;
    (**(code **)(**(int **)(param_1 + 0x304) + 100))(*(int **)(param_1 + 0x304),0);
    local_3c = (undefined1 *)0x50e2b1;
    (**(code **)(**(int **)(param_1 + 0x300) + 100))(*(int **)(param_1 + 0x300),0);
    iVar6 = 1;
    do {
      piVar1 = *(int **)(param_1 + 0x41c + iVar6 * 4);
      local_3c = (undefined1 *)0x50e2c4;
      (**(code **)(*piVar1 + 100))(piVar1,0);
      iVar6 = iVar6 + 1;
    } while (iVar6 != 0xb);
    local_3c = (undefined1 *)0x50e2da;
    FUN_00461394(*(undefined4 *)(param_1 + 0x414),"Please wait for the Quiz!");
    local_3c = (undefined1 *)0x50e2e5;
    FUN_004618a4(*(undefined4 *)(param_1 + 0x414));
  }
  local_3c = (undefined1 *)0x50e2ec;
  FUN_0050dbe0(param_1);
  local_40 = &LAB_0050e30f;
  local_44 = *in_FS_OFFSET;
  *in_FS_OFFSET = &local_44;
  local_48 = 0x50e305;
  local_3c = &stack0xfffffffc;
  FUN_004bf188(*(undefined4 *)(param_1 + 0x40c));
  puVar3 = local_30;
  *in_FS_OFFSET = local_44;
  *in_FS_OFFSET = local_38;
  local_30 = &LAB_0050e353;
  local_34 = (undefined4 *)0x50e32e;
  FUN_0040473c(&local_50,local_38,puVar3);
  local_34 = (undefined4 *)0x50e336;
  FUN_0040473c(&local_4c);
  local_34 = (undefined4 *)0x50e343;
  FUN_00404760(&local_40,9);
  local_34 = (undefined4 *)0x50e34b;
  FUN_0040473c(&local_c);
  return;
}


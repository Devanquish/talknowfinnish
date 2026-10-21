/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Start.EtMedia_IntroMediaComplete at 0x0050b218.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Start__EtMedia_IntroMediaComplete(int *param_1)

{
  int iVar1;
  undefined1 auStack_20 [16];
  undefined4 uStack_10;
  undefined1 uStack_c;
  
  iVar1 = *(int *)PTR_DAT_00552da0;
  *(undefined4 *)(iVar1 + 0xdc) = *(undefined4 *)PTR_DAT_00552a08;
  *(code **)(iVar1 + 0xd8) = FUN_00543860;
  FUN_0046189c(param_1[0xd3]);
  (**(code **)(*param_1 + 0x88))();
  *(undefined1 *)(*(int *)PTR_DAT_00552a08 + 0xcb9) = 1;
  *(undefined1 *)(param_1 + 0xdb) = 0;
  iVar1 = param_1[0xda];
  *(undefined4 *)(iVar1 + 0x78) = 500;
  (**(code **)(*param_1 + 0x44))(param_1,auStack_20);
  FUN_004b21bc(iVar1,param_1,auStack_20);
  FUN_0046189c(param_1[0xd4]);
  (**(code **)(*param_1 + 0xf4))();
  FUN_004b26d8(param_1[0xda]);
  uStack_10 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  uStack_c = 0xb;
  FUN_004e1de0(param_1[0xbf],&DAT_0050b308,"%s\\start\\Box.png",0,&uStack_10);
  return;
}

